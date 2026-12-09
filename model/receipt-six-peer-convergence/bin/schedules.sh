#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: execute all 72 fair-cut schedule combinations over explicit object sets
# Globals: E140_MAX_ROUNDS, E140_ONLY_SCHEDULE, and E140_MUTANT select bounded declared controls
# Arguments: fresh schedule-state root
# Outputs: deterministic 72-row schedule relation and per-session state
# Returns: zero on bounded quiescence and nonzero with NONQUIESCENT otherwise
# State Effects: creates schedule, manifest, receipt, and receiver state under the work root
# Idempotency: a fresh work root and identical fixtures produce the same normalized relation
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
max_rounds=${E140_MAX_ROUNDS:-12}

edges_for() {
    awk -F '\t' -v name="$1" 'NR > 1 && NF && $1 == name { gsub(/,/, " "); print $2 }' "$root/fixtures/topologies.tsv"
}

seed_initial() {
    _state="$1"; _placement="$2"
    : >"$_state"
    for p in A B C D E F; do
        i=1
        while [ "$i" -le 6 ]; do printf '%s\tcommon-base-%02d\n' "$p" "$i" >>"$_state"; i=$((i+1)); done
    done
    for id in def-left r-left pub-left; do printf 'B\tcommon:%s\n' "$id" >>"$_state"; done
    for id in def-right r-right pub-right; do printf 'E\tcommon:%s\n' "$id" >>"$_state"; done
    if [ "$_placement" = synchronized ]; then
        for spec in A:8 B:16 D:8 E:12; do
            p=${spec%:*}; n=${spec#*:}; i=1
            while [ "$i" -le "$n" ]; do printf '%s\treceipt-initial-%s-%02d\n' "$p" "$p" "$i" >>"$_state"; i=$((i+1)); done
        done
    fi
    LC_ALL=C sort -u -o "$_state" "$_state"
}

add_merge() {
    _state="$1"; _placement="$2"
    for id in def-merge r-merge pub-merge; do printf 'B\tcommon:%s\n' "$id" >>"$_state"; done
    if [ "$_placement" = synchronized ]; then
        i=1
        while [ "$i" -le 5 ]; do printf 'B\treceipt-merge-B-%02d\n' "$i" >>"$_state"; i=$((i+1)); done
    fi
    LC_ALL=C sort -u -o "$_state" "$_state"
}

run_to_quiescence() {
    _state="$1"; _topology="$2"; _order="$3"; _work="$4"
    _duplicate="$5"; _checkpoint="$6"; _phase="$7"
    round=0
    last=0
    edge_list=$(edges_for "$_topology")
    [ "$_order" = forward ] || edge_list=$(printf '%s\n' "$edge_list" | awk '{ a[NR]=$0 } END { for(i=NR;i>=1;i--) print a[i] }')
    while [ "$round" -lt "$max_rounds" ]; do
        round=$((round+1))
        cp "$_state" "$_work/cut.tsv"
        cp "$_state" "$_work/next.tsv"
        for edge in $edge_list; do
            sender=${edge%>*}; receiver=${edge#*>}
            awk -F '\t' -v s="$sender" -v r="$receiver" '
                $1==r { have[$2]=1 }
                $1==s { send[$2]=1 }
                END { for (id in send) if (!(id in have)) print r "\t" id }
            ' "$_work/cut.tsv" >"$_work/delta.tsv"
            LC_ALL=C sort "$_work/delta.tsv" >"$_work/manifest.tsv"
            if [ "$_order" = reverse ]; then
                awk '{row[NR]=$0}END{for(i=NR;i>=1;i--)print row[i]}' "$_work/manifest.tsv" >"$_work/manifest-reverse.tsv"
                manifest="$_work/manifest-reverse.tsv"
            else
                manifest="$_work/manifest.tsv"
            fi
            manifest_count=$(awk 'NF{n++}END{print n+0}' "$manifest")
            [ "$manifest_count" -gt 0 ] || continue
            session_id="$_phase-r$round-$sender-$receiver"
            pending=0; pending_after_first=0; first_status=complete; complete_before=1
            if [ "$_checkpoint" = prefix-one ]; then
                sed -n '1p' "$manifest" >>"$_work/next.tsv"
                pending=$((manifest_count-1)); first_status=incomplete; complete_before=0
                pending_after_first=$pending
                if [ "${E140_MUTANT:-none}" = RV22 ] || [ "$pending" -eq 0 ]; then
                    printf '%s\tcomplete\tpending=%s\n' "$session_id" "$pending" >"$_work/transfer-$session_id-first.tsv"
                    complete_before=1
                fi
                sed -n '2,$p' "$manifest" >>"$_work/next.tsv"
                pending=0
            else
                awk '1' "$manifest" >>"$_work/next.tsv"
            fi
            LC_ALL=C sort -u "$_work/next.tsv" >"$_work/next.first-union.tsv"
            mv "$_work/next.first-union.tsv" "$_work/next.tsv"
            printf '%s\tcomplete\tpending=0\n' "$session_id" >"$_work/transfer-$session_id.tsv"
            duplicate_effect=0
            if [ "$_duplicate" = twice ]; then
                before_replay=$(awk 'NF{n++}END{print n+0}' "$_work/next.tsv")
                awk '1' "$manifest" >>"$_work/next.tsv"
                if [ "${E140_MUTANT:-none}" != RV23 ]; then
                    LC_ALL=C sort -u "$_work/next.tsv" >"$_work/next.unique.tsv"
                    mv "$_work/next.unique.tsv" "$_work/next.tsv"
                fi
                after_replay=$(awk 'NF{n++}END{print n+0}' "$_work/next.tsv")
                duplicate_effect=$((after_replay-before_replay))
            fi
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                "$session_id" "$manifest_count" "$first_status" "$complete_before" "$pending_after_first" complete 1 "$duplicate_effect" \
                >>"$_work/session-summary.tsv"
        done
        LC_ALL=C sort -u "$_work/next.tsv" >"$_work/semantic.tsv"
        LC_ALL=C sort -u "$_state" >"$_work/prior-semantic.tsv"
        if [ "${E140_MUTANT:-none}" = RV23 ]; then
            LC_ALL=C sort "$_work/next.tsv" >"$_work/persisted.tsv"
        else
            cp "$_work/semantic.tsv" "$_work/persisted.tsv"
        fi
        if cmp -s "$_work/prior-semantic.tsv" "$_work/semantic.tsv"; then
            mv "$_work/persisted.tsv" "$_state"
            printf '%s\t%s\n' "$last" "$round"
            return 0
        fi
        last=$round
        mv "$_work/persisted.tsv" "$_state"
    done
    printf '%s\n' NONQUIESCENT >&2
    return 1
}

printf 'schedule_id\ttopology\torder\tduplicate\tcheckpoint\tplacement\tinitial_last_change\tinitial_quiescence\tpost_last_change\tpost_quiescence\tcommon_objects\treceipt_objects\n'
case_counter=0
for topology in ring star asymmetric-strong; do
    for order in forward reverse; do
        for duplicate in once twice; do
            for checkpoint in no-pause prefix-one receipt-probe; do
                for placement in local-only synchronized; do
                    case_dir="$1/$topology-$order-$duplicate-$checkpoint-$placement"
                    if [ -n "${E140_ONLY_SCHEDULE:-}" ] && [ "s-$topology-$order-$duplicate-$checkpoint-$placement" != "$E140_ONLY_SCHEDULE" ]; then
                        continue
                    fi
                    mkdir -p "$case_dir"
                    printf 'session_id\tmanifest_objects\tfirst_status\tcomplete_before\tpending_after_first\tfinal_status\tcomplete_after\tduplicate_replay_effect\n' >"$case_dir/session-summary.tsv"
                    state="$case_dir/state.tsv"
                    seed_initial "$state" "$placement"
                    round_result=$(run_to_quiescence "$state" "$topology" "$order" "$case_dir" "$duplicate" "$checkpoint" initial)
                    ilast=$(printf '%s\n' "$round_result" | cut -f 1)
                    iquiet=$(printf '%s\n' "$round_result" | cut -f 2)
                    add_merge "$state" "$placement"
                    round_result=$(run_to_quiescence "$state" "$topology" "$order" "$case_dir" "$duplicate" "$checkpoint" post)
                    plast=$(printf '%s\n' "$round_result" | cut -f 1)
                    pquiet=$(printf '%s\n' "$round_result" | cut -f 2)
                    common=$(awk -F '\t' '$2 ~ /^common/ { seen[$2]=1 } END { print length(seen) }' "$state")
                    receipts=$(awk -F '\t' '$2 ~ /^receipt/ { seen[$2]=1 } END { print length(seen) }' "$state")
                    sid="s-$topology-$order-$duplicate-$checkpoint-$placement"
                    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n'                         "$sid" "$topology" "$order" "$duplicate" "$checkpoint" "$placement"                         "$ilast" "$iquiet" "$plast" "$pquiet" "$common" "$receipts"
                    case_counter=$((case_counter+1))
                    sleep 2
                done
            done
        done
    done
done
printf '\n'
