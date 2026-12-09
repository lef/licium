#!/bin/sh
# Read-only comparison of batch-02's fixed plan, receipt rows, and TLC stdout.
# Run from the repository root. Never prints arbitrary file content.
set -eu
LC_ALL=C
export LC_ALL

base=model/prepublic-p4-wider-2
host=$base/host
batch=$host/runs/batch-02
plan=$host/plan.tsv
summary=$batch/summary.tsv
failed=0
reconciled=0
summary_rows=0

timeout_record_matches() {
    timeout_exit=$1 timeout_phase=$2 timeout_wall=$3 timeout_cap=$4
    case "$timeout_wall:$timeout_cap" in *[!0-9:]*|:*) return 1;; esac
    [ "$timeout_exit" = 124 ] && [ "$timeout_phase" != final ]
}

if [ "${1:-}" = --self-test ]; then
    if timeout_record_matches 124 progress 1807 1800 \
        && ! timeout_record_matches 0 progress 1807 1800 \
        && ! timeout_record_matches 124 final 1807 1800; then
        echo 'synthetic_timeout=accepted_outer_wall_above_inner_cap'
        exit 0
    fi
    echo 'synthetic_timeout=failed' >&2
    exit 1
fi
if [ "$#" -ne 0 ]; then
    echo 'usage: sh model/prepublic-p4-wider-2/read-batch.sh [--self-test]' >&2
    exit 2
fi

if [ ! -f "$summary" ]; then
    echo 'summary=missing'
    exit 2
fi

# Freeze the expected id/case order and resource plan; this prevents an edited
# plan or reordered summary from silently redefining what this check accepts.
if ! awk -F '\t' '
BEGIN { n=0; bad=0 }
NR==1 { if ($0!="id\tcase\tgc\theap_mib\tcap_s") bad=1; next }
{
    n++
    if (n==1) ok=($1=="baseline" && $2=="N" && $3=="Serial" && $4==512 && $5==600)
    else if (n==2) ok=($1=="serial512" && $2=="Row3" && $3=="Serial" && $4==512 && $5==1800)
    else if (n==3) ok=($1=="parallel512" && $2=="Row3" && $3=="Parallel" && $4==512 && $5==1800)
    else if (n==4) ok=($1=="parallel768" && $2=="Row3" && $3=="Parallel" && $4==768 && $5==1800)
    else if (n==5) ok=($1=="dup3-long" && $2=="Dup3" && $3=="Parallel" && $4==768 && $5==10800)
    else if (n==6) ok=($1=="row3-long" && $2=="Row3" && $3=="Parallel" && $4==768 && $5==10800)
    else if (n==7) ok=($1=="peer3-long" && $2=="Peer3" && $3=="Parallel" && $4==768 && $5==10800)
    else if (n==8) ok=($1=="slot3-long" && $2=="Slot3" && $3=="Parallel" && $4==768 && $5==10800)
    else ok=0
    if (!ok) bad=1
}
END { if (n!=8 || bad) exit 1 }
' "$plan"; then
    echo 'plan=unqualified'
    exit 2
fi
if ! grep -F '"/usr/bin/timeout", "-k", "3", row["cap_s"],' "$host/scheduler.py" >/dev/null; then
    echo 'cap_enforcement=unqualified'
    exit 2
fi
if ! grep -F 'RELEASE = "17.0.20.1+1"' "$host/scheduler.py" >/dev/null \
    || ! grep -F 'row.update(jdk=RELEASE, workers="1", symmetry="none"' "$host/scheduler.py" >/dev/null \
    || ! grep -F '"-workers", "1"' "$host/scheduler.py" >/dev/null; then
    echo 'runner_plan=jdk-workers-symmetry-unqualified'
    exit 2
fi
echo 'plan=verified-fixed-eight; cap_source=frozen-plan-through-timeout-wrapper; runner_plan=jdk17-workers1-symmetry-none'

if ! awk -F '\t' '
BEGIN { n=0; bad=0 }
NR==1 { if ($1!="id" || $6!="jdk" || $7!="workers" || $8!="symmetry" || $16!="disposition") bad=1; next }
{
    n++
    if (n==1) ok=($1=="baseline")
    else if (n==2) ok=($1=="serial512")
    else if (n==3) ok=($1=="parallel512")
    else if (n==4) ok=($1=="parallel768")
    else if (n==5) ok=($1=="dup3-long")
    else if (n==6) ok=($1=="row3-long")
    else if (n==7) ok=($1=="peer3-long")
    else if (n==8) ok=($1=="slot3-long")
    else ok=0
    if (!ok || NF!=16) bad=1
}
END { if (bad || n>8) exit 1; print n+0 }
' "$summary" > /dev/null; then
    echo 'summary_order=unqualified'
    exit 2
fi
summary_rows=$(awk 'NR>1 {n++} END {print n+0}' "$summary")

batch_state=$(awk 'NR==1 {print $1, $2}' "$batch/status" 2>/dev/null || true)
running_id=$(printf '%s\n' "$batch_state" | awk '$1=="running" {print $2}')

elapsed_relation() {
    # summary wall_s spans scheduler setup through child drain/cleanup; cap_s
    # bounds the wrapped child. This is only same-clock corroboration from the
    # scheduler's exit sample, not an independent clock measurement.
    run_dir=$1 wall_value=$2
    if [ ! -f "$run_dir/samples.tsv" ]; then
        printf 'not-independently-checked'
        return
    fi
    sample_wall=$(awk -F '\t' 'NR>1 && $1=="exit" {value=$3} END {if (value ~ /^[0-9]+$/) print value}' "$run_dir/samples.tsv")
    case "$sample_wall" in ''|*[!0-9]*) printf 'not-independently-checked'; return;; esac
    if [ "$sample_wall" -le "$wall_value" ]; then
        printf 'same-clock-exit-sample'
    else
        printf 'not-independently-checked'
    fi
}

stdout_counts() {
    awk '
    function num(x) {gsub(/,/,"",x); return (x ~ /^[0-9]+$/ ? x : "NA")}
    /^Progress\([0-9]+\).* states generated .*distinct states found .*states left on queue\.$/ {
        depth=$1; sub(/^Progress\(/,"",depth); sub(/\)$/,"",depth); depth=num(depth)
        for (i=1;i<=NF;i++) {
            if ($i=="generated") g=num($(i-2))
            if ($i=="distinct") n=num($(i-1))
            if ($i=="left") q=num($(i-2))
        }
        phase="progress"
    }
    /^[0-9,]+ states generated, [0-9,]+ distinct states found, [0-9,]+ states left on queue\.$/ {
        g=num($1); n=num($4); q=num($8); phase="final"
    }
    /^The depth of the complete state graph search is [0-9]+\.$/ {d=$NF; sub(/\.$/,"",d); final_depth=num(d)}
    /^Model checking completed\. No error has been found\.$/ {complete=1}
    END {
        if (phase=="final") print "final",g,n,q,(final_depth==""?"NA":final_depth),complete+0
        else if (phase=="progress") print "progress",g,n,q,depth,complete+0
        else print "unreported NA NA NA NA",complete+0
    }' "$1"
}

check_one() {
    id=$1 case_name=$2 gc=$3 heap=$4 cap=$5
    run=$batch/$id
    n=$(awk -F '\t' -v id="$id" 'NR>1 && $1==id {n++} END {print n+0}' "$summary")
    if [ "$n" -gt 1 ]; then
        printf '%s state=unqualified reason=duplicate-summary-rows\n' "$id"
        failed=1
        return
    fi
    if [ "$n" -eq 0 ]; then
        if [ -f "$run/start.utc" ] && [ ! -f "$run/exit" ]; then
            if [ -f "$run/stdout" ]; then counts=$(stdout_counts "$run/stdout"); else counts='unreported NA NA NA NA 0'; fi
            printf '%s state=in-progress counts=%s\n' "$id" "$counts"
        elif [ "$running_id" = "$id" ] || { [ -n "$running_id" ] && [ "$id" = "slot3-long" ]; }; then
            printf '%s state=pending\n' "$id"
        else
            printf '%s state=not-run\n' "$id"
        fi
        return
    fi
    row=$(awk -F '\t' -v id="$id" 'NR>1 && $1==id {print $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16}' "$summary")
    set -- $row
    rid=$1 rcase=$2 rgc=$3 rheap=$4 rcap=$5 rjdk=$6 rworkers=$7 rsymmetry=$8 sg=$9 sn=${10} sq=${11} sd=${12} source=${13} wall=${14} exitcode=${15} disposition=${16}
    if [ "$rid" != "$id" ] || [ "$rcase" != "$case_name" ] || [ "$rgc" != "$gc" ] || [ "$rheap" != "$heap" ] || [ "$rcap" != "$cap" ]; then
        printf '%s state=unqualified reason=plan-summary-mismatch\n' "$id"
        failed=1
        return
    fi
    if [ "$rjdk" != 17.0.20.1+1 ] || [ "$rworkers" != 1 ] || [ "$rsymmetry" != none ]; then
        printf '%s state=unqualified reason=jdk-workers-symmetry-mismatch\n' "$id"
        failed=1
        return
    fi
    if [ ! -f "$run/jvm-arguments" ] || [ ! -f "$run/exit" ] || [ ! -f "$run/disposition" ] || [ ! -f "$run/stdout" ] || [ ! -f "$run/stderr" ]; then
        printf '%s state=unqualified reason=missing-child-receipt\n' "$id"
        failed=1
        return
    fi
    if ! awk -v x="-Xmx${heap}m" -v g="-XX:+Use${gc}GC" '$0==x {h=1} $0==g {c=1} $0=="-workers" {getline; if($0=="1") w=1} END {exit !(h&&c&&w)}' "$run/jvm-arguments"; then
        printf '%s state=unqualified reason=jvm-heap-gc-workers-mismatch\n' "$id"
        failed=1
        return
    fi
    if grep -E '^[[:space:]]*SYMMETRY([[:space:]]|$)' "$host/cases/$case_name/N.cfg" >/dev/null; then
        printf '%s state=unqualified reason=unexpected-config-symmetry\n' "$id"
        failed=1
        return
    fi
    fexit=$(awk 'NR==1 {print $1}' "$run/exit")
    fdisp=$(awk 'NR==1 {print $1}' "$run/disposition")
    if [ "$fexit" != "$exitcode" ] || [ "$fdisp" != "$disposition" ]; then
        printf '%s state=unqualified reason=summary-child-mismatch\n' "$id"
        failed=1
        return
    fi
    case "$wall" in ''|*[!0-9]*) printf '%s state=unqualified reason=wall-time-unknown\n' "$id"; failed=1; return;; esac
    wall_check=$(elapsed_relation "$run" "$wall")
    counts=$(stdout_counts "$run/stdout")
    set -- $counts
    phase=$1 og=$2 on=$3 oq=$4 od=$5 complete=$6
    case "$source" in
        final) expected_source=final ;;
        last-progress) expected_source=progress ;;
        unreported) expected_source=unreported ;;
        *) expected_source=unknown ;;
    esac
    if [ "$phase" = "unreported" ]; then
        count_match=0
        if [ "$source" = unreported ] && [ "$sg" = NA ] && [ "$sn" = NA ] && [ "$sq" = NA ] && [ "$sd" = NA ]; then count_match=1; fi
    else
        count_match=0
        if [ "$sg" = "$og" ] && [ "$sn" = "$on" ] && [ "$sq" = "$oq" ] && [ "$sd" = "$od" ] && [ "$expected_source" = "$phase" ]; then count_match=1; fi
    fi
    if [ "$count_match" -ne 1 ]; then
        printf '%s state=unqualified reason=stdout-summary-count-mismatch\n' "$id"
        failed=1
        return
    fi
    case "$disposition" in
        exhausted)
            if [ "$exitcode" != 0 ] || [ "$phase" != final ] || [ "$oq" != 0 ] || [ "$od" = NA ] || [ "$complete" != 1 ]; then
                printf '%s state=unqualified reason=exhausted-receipt-inconsistent\n' "$id"
                failed=1
                return
            fi
            ;;
        timeout)
            if ! timeout_record_matches "$exitcode" "$phase" "$wall" "$cap"; then
                printf '%s state=unqualified reason=timeout-receipt-inconsistent\n' "$id"
                failed=1
                return
            fi
            ;;
        fatal-SIGSEGV)
            if ! grep -q 'SIGSEGV' "$run/stdout" "$run/stderr" || { [ "$exitcode" != 134 ] && [ "$exitcode" != 139 ] && [ "$exitcode" != -6 ] && [ "$exitcode" != -11 ]; }; then
                printf '%s state=unqualified reason=hotspot-signal-receipt-inconsistent\n' "$id"
                failed=1
                return
            fi
            ;;
        memory-guard|disk-free-guard|scratch-size-guard)
            :
            ;;
        *)
            printf '%s state=unqualified reason=unsupported-disposition\n' "$id"
            failed=1
            return
            ;;
    esac
    printf '%s state=reconciled cap_s=%s outer_wall_s=%s wall_check=%s jdk=%s workers=%s symmetry=%s source=%s exit=%s disposition=%s generated=%s distinct=%s queue=%s depth=%s\n' \
        "$id" "$cap" "$wall" "$wall_check" "$rjdk" "$rworkers" "$rsymmetry" "$phase" "$exitcode" "$disposition" "$og" "$on" "$oq" "$od"
    reconciled=$((reconciled + 1))
}

check_one baseline N Serial 512 600
check_one serial512 Row3 Serial 512 1800
check_one parallel512 Row3 Parallel 512 1800
check_one parallel768 Row3 Parallel 768 1800
check_one dup3-long Dup3 Parallel 768 10800
check_one row3-long Row3 Parallel 768 10800
check_one peer3-long Peer3 Parallel 768 10800
check_one slot3-long Slot3 Parallel 768 10800

if [ "$summary_rows" -eq 8 ] && [ "$reconciled" -eq 8 ] && [ "$failed" -eq 0 ]; then
    echo 'batch_check=8-of-8-reconciled'
else
    printf 'batch_check=partial summary_rows=%s reconciled=%s\n' "$summary_rows" "$reconciled"
fi
[ "$failed" -eq 0 ]
