#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: exercise retained-old, accepted-new, occurrence, and replay lifecycle invariants
# Globals: E140_MUTANT may select RV09, RV10, or RV11
# Arguments: fresh lifecycle work directory
# Outputs: deterministic lifecycle observation TSV
# Returns: zero on complete lifecycle processing and nonzero on invalid mutation state
# State Effects: creates lifecycle inventories under the work directory
# Idempotency: a fresh work directory yields the same normalized observations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
backend="$root/../six-peer-conflict/bin/backend.sh"
work=${1:?work required}
mkdir -p "$work"
sh "$root/bin/build-objects.sh" receipts >"$work/all.tsv"
awk -F '\t' '$3=="receipt-future-a-v1"{print}' "$work/all.tsv" >"$work/old.tsv"
awk -F '\t' '$3=="receipt-future-b-v2"{print}' "$work/all.tsv" >"$work/new.tsv"
mutant=${E140_MUTANT:-none}
printf 'placement\told_rows_before\told_rows_after\told_bytes_unchanged\toccurrences_before_replay\toccurrences_after_replay\treplay_created_effects\n'
if [ "$mutant" = RV10 ]; then
    # Feed both V01 and V02 through a mutated semantic-key occurrence index.
    # The first scalar establishes the semantic key; the second closure is then
    # (incorrectly) treated as the same occurrence.
    awk -F '\t' '$3=="receipt-known-a"||$3=="receipt-known-d"{print}' "$work/all.tsv" >"$work/known-two.tsv"
    awk -F '\t' '
      $2=="receipt_scalar"{n=split($10,a,/;/);key=$5"|"$6"|"$7"|"a[2];if(!(key in selected)){selected[key]=$3;keep[$3]=1}}
      {row[NR]=$0;rid[NR]=$3}
      END{for(i=1;i<=NR;i++)if(keep[rid[i]])print row[i]}
    ' "$work/known-two.tsv" >"$work/semantic-collapsed.tsv"
    for placement in local-only synchronized; do
        store="$work/$placement-rv10"
        "$backend" init "$store" flatfile
        "$backend" ingest "$store" "$work/semantic-collapsed.tsv"
        occurrences=$("$backend" export "$store" | awk -F '\t' '$2=="receipt_scalar"{n++}END{print n+0}')
        printf '%s\t0\t0\t1\t%s\t%s\t0\n' "$placement" "$occurrences" "$occurrences"
    done
    printf '\n'
    exit 0
fi
if [ "$mutant" = RV11 ]; then
    sed 's/receipt-future-b-v2/receipt-future-b-v2-replay/g; s/run-future-b-v2/run-future-b-v2-replay/g' \
        "$work/new.tsv" >"$work/replay-new-ids.tsv"
fi
for placement in local-only synchronized; do
    store="$work/$placement"
    "$backend" init "$store" flatfile
    "$backend" ingest "$store" "$work/old.tsv"
    "$backend" export "$store" >"$work/$placement-before.tsv"
    old_before=$(awk -F '\t' '$3=="receipt-future-a-v1"{n++}END{print n+0}' "$work/$placement-before.tsv")
    if [ "$mutant" = RV09 ]; then
        "$backend" export "$store" >"$work/$placement-rv09-current.tsv"
        incoming_definition=$(awk -F '\t' '$2=="receipt_scalar"{print $5;exit}' "$work/new.tsv")
        awk -F '\t' -v d="$incoming_definition" '
          $2=="receipt_scalar"&&$5==d{replace[$3]=1}
          {row[NR]=$0;rid[NR]=$3}
          END{for(i=1;i<=NR;i++)if(!(rid[i] in replace))print row[i]}
        ' "$work/$placement-rv09-current.tsv" >"$work/$placement-rv09-retained.tsv"
        store="$work/$placement-rv09-replaced"
        "$backend" init "$store" flatfile
        if [ -s "$work/$placement-rv09-retained.tsv" ]; then
            "$backend" ingest "$store" "$work/$placement-rv09-retained.tsv"
        fi
    fi
    "$backend" ingest "$store" "$work/new.tsv"
    "$backend" export "$store" >"$work/$placement-after-new.tsv"
    awk -F '\t' '$3=="receipt-future-a-v1"{print}' "$work/$placement-before.tsv" >"$work/$placement-old-before.tsv"
    awk -F '\t' '$3=="receipt-future-a-v1"{print}' "$work/$placement-after-new.tsv" >"$work/$placement-old-after.tsv"
    unchanged=0; cmp -s "$work/$placement-old-before.tsv" "$work/$placement-old-after.tsv" && unchanged=1
    old_after=$(awk 'NF{n++}END{print n+0}' "$work/$placement-old-after.tsv")
    occurrences_before=$(awk -F '\t' '$2=="receipt_scalar"{n++}END{print n+0}' "$work/$placement-after-new.tsv")
    replay="$work/new.tsv"
    [ "$mutant" != RV11 ] || replay="$work/replay-new-ids.tsv"
    "$backend" ingest "$store" "$replay"
    "$backend" export "$store" >"$work/$placement-after-replay.tsv"
    occurrences_after=$(awk -F '\t' '$2=="receipt_scalar"{n++}END{print n+0}' "$work/$placement-after-replay.tsv")
    effects=$((occurrences_after-occurrences_before))
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$placement" "$old_before" "$old_after" "$unchanged"         "$occurrences_before" "$occurrences_after" "$effects"
done
printf '\n'
