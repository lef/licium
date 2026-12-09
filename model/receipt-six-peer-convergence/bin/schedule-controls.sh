#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive duplicate, prefix, and P01 controls from actual schedule sessions
# Globals: E140_ONLY_SCHEDULE may limit evaluation to one declared schedule
# Arguments: schedule-state root and fresh control work directory
# Outputs: deterministic schedule-control TSV
# Returns: zero only when required session and probe observations are available
# State Effects: creates probe evaluation state under the work directory
# Idempotency: a fresh work directory yields the same normalized control rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
states=${1:?schedule state root required}
work=${2:?work required}
mkdir -p "$work"
printf 'schedule_id\tduplicate_replay_effect\tprefix_first_status\tprefix_pending\tcomplete_receipt_before\tprefix_final_status\tcomplete_receipt_after\tprobe_initial\tprobe_final\tbyte_identical\n'
for topology in ring star asymmetric-strong; do
for order in forward reverse; do
for duplicate in once twice; do
for checkpoint in no-pause prefix-one receipt-probe; do
for placement in local-only synchronized; do
    sid="s-$topology-$order-$duplicate-$checkpoint-$placement"
    if [ -n "${E140_ONLY_SCHEDULE:-}" ] && [ "$sid" != "$E140_ONLY_SCHEDULE" ]; then continue; fi
    case_dir="$states/$topology-$order-$duplicate-$checkpoint-$placement"
    state="$case_dir/state.tsv"
    summary="$case_dir/session-summary.tsv"
    [ -f "$summary" ]
    awk -F '\t' '$1=="A"{print $2}' "$state" | LC_ALL=C sort >"$work/base.ids"
    identical=1
    for peer in B C D E F; do
        awk -F '\t' -v p="$peer" '$1==p{print $2}' "$state" | LC_ALL=C sort >"$work/$peer.ids"
        cmp -s "$work/base.ids" "$work/$peer.ids" || identical=0
    done
    duplicate_effect=$(awk -F '\t' 'FNR>1{n+=$8}END{print n+0}' "$summary")
    prefix_first=not-applicable; pending=0; before=0; prefix_final=not-applicable; after=0
    if [ "$checkpoint" = prefix-one ]; then
        prefix_first=$(awk -F '\t' 'FNR>1&&$2>1{print $3;exit}' "$summary")
        pending=$(awk -F '\t' 'FNR>1&&$2>1{print $5;exit}' "$summary")
        before=$(awk -F '\t' 'FNR>1&&$2>1{print $4;exit}' "$summary")
        prefix_final=$(awk -F '\t' 'FNR>1&&$2>1{print $6;exit}' "$summary")
        after=$(awk -F '\t' 'FNR>1&&$2>1{print $7;exit}' "$summary")
    fi
    probe_initial=not-applicable; probe_final=not-applicable
    if [ "$checkpoint" = receipt-probe ]; then
        probe_initial=$(sh "$root/bin/probe-evaluation.sh" "$placement" initial "$work/probe-$sid-initial")
        probe_final=$(sh "$root/bin/probe-evaluation.sh" "$placement" final "$work/probe-$sid-final")
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$sid" "$duplicate_effect" "$prefix_first" "$pending" "$before" "$prefix_final" "$after" \
      "$probe_initial" "$probe_final" "$identical"
done
done
done
done
done
printf '\n'
