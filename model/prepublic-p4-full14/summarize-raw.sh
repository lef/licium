#!/usr/bin/env bash
# Read-only mechanical summary of one finished raw full14 run.
set -euo pipefail
export PATH=/usr/bin:/bin LC_ALL=C LANG=C TZ=UTC
repo=$(pwd -P)
here=$repo/model/prepublic-p4-full14
p4=$repo/model/core-reference-semantics-preparation/cycle-01/p4
batch=$p4/ops/qualification/batch-14
baseline=$batch/preflight/reproduction14-successor-20261201/PRIMARY-BASELINE.tsv
id=${1:?raw run ID required}
[[ $id =~ ^[a-zA-Z0-9_-]+$ && $# == 1 ]]
raw=$here/runs/$id
[[ -f $raw/end.utc ]]

hash() { local digest; digest=$(sha256sum -- "$1"); printf '%s' "${digest%% *}"; }
stats() {
    awk '/^[0-9]+ states generated, [0-9]+ distinct states found, [0-9]+ states left on queue\.$/ {g=$1; d=$4; q=$8; counts++}
        /^The depth of the complete state graph search is [0-9]+\.$/ {depth=$10; sub(/\.$/, "", depth); depths++}
        END {if(counts==1 && depths==1) print g "\t" d "\t" q "\t" depth; else print "-\t-\t-\t-"}' "$1"
}
trace_hash() {
    awk '/^State 1: / {body=1} /^[0-9]+ states generated,/ {body=0} body {print}' "$1" | sha256sum | awk '{print $1}'
}

printf '%s\n' $'case\tmodule\tconfigured_invariant\texit\tgenerated\tdistinct\tqueue\treported_depth\tfinal_trace_state\tstderr_bytes\tpeak_rss_kb\thistorical_stats\thistorical_trace_body\tclassification'
while IFS=$'\t' read -r name _path _digest module mode _peer _slot _dup invariant expected kind; do
    [[ $name != case ]] || continue
    d=$raw/cases/$name
    rc=- marks=- errsize=- rss=- g=- distinct=- q=- depth=- historic=- trace=- class=INCONCLUSIVE
    if [[ -f $d/exit && -f $d/stdout && -f $d/stderr ]]; then
        rc=$(<"$d/exit")
        IFS=$'\t' read -r g distinct q depth < <(stats "$d/stdout")
        marks=$(awk '/^State [0-9]+: / {s=$2; sub(/:$/, "", s)} END {print (s=="" ? "-" : s)}' "$d/stdout")
        errsize=$(wc -c < "$d/stderr")
        rss=$(awk '/Maximum resident set size/ {print $NF}' "$d/time.txt")
        observed_config=$(awk '$1=="INVARIANT" {printf "%s%s", sep, $2; sep=","}' "$raw/source/$name.cfg")
        prior=$(awk -F '\t' -v c="$name" '$2==c {print $6 "\t" $9; n++} END {exit n!=1}' "$baseline")
        IFS=$'\t' read -r prior_sha prior_run <<< "$prior"
        prior_raw=$batch/captures/$prior_run/$name/tlc.stdout
        historic=UNVERIFIED
        if [[ -f $prior_raw && $(hash "$prior_raw") == "$prior_sha" ]]; then
            historic=DIFFERS
            [[ $(stats "$prior_raw") != $(stats "$d/stdout") ]] || historic=MATCH
            if [[ $kind == target-witness ]]; then
                trace=DIFFERS
                [[ $(trace_hash "$prior_raw") != $(trace_hash "$d/stdout") ]] || trace=MATCH
            fi
        fi
        if [[ $rc == "$expected" && $g != - && $observed_config == "$invariant" && $errsize == 0 && ! -f $d/guard && ! -s $d/process-group.after ]] &&
            sha256sum -c "$d/output.sha256" >/dev/null &&
            grep -q '^Finished in ' "$d/stdout"; then
            if [[ $kind == complete-search && $q == 0 && $marks == - ]] &&
                grep -Fxq 'Model checking completed. No error has been found.' "$d/stdout"; then
                class=N_COMPLETE_RAW
            elif [[ $kind == target-witness && $marks =~ ^[1-9][0-9]*$ ]] &&
                grep -Fxq "Error: Invariant $invariant is violated." "$d/stdout" &&
                grep -Fxq 'Error: The behavior up to this point is:' "$d/stdout"; then
                if [[ $mode == N ]]; then class=H_TARGET_STOP_RAW; else class=M_TARGET_VIOLATION_RAW; fi
            fi
        fi
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$name" "$module" "$invariant" "$rc" "$g" "$distinct" "$q" "$depth" "$marks" "$errsize" "${rss:--}" "$historic" "$trace" "$class"
done < "$raw/case-bindings.tsv"
