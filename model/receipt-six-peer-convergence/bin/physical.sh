#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: converge one local-only and one synchronized arm over mixed SQLite/flat stores
# Globals: delegated backend variables may select the pinned SQLite executable
# Arguments: fresh physical-state work directory
# Outputs: deterministic per-arm per-peer inventory summary TSV
# Returns: zero only when both mixed-backend arms converge
# State Effects: creates six physical stores per arm under the work directory
# Idempotency: a fresh work directory yields the same normalized inventories
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
backend="$root/../six-peer-conflict/bin/backend.sh"

mkdir -p "$1"
common="$1/common.tsv"
phase_map="$1/phases.tsv"
receipts="$1/receipts.tsv"
sh "$root/bin/build-objects.sh" common "$phase_map" >"$common"
sh "$root/bin/build-objects.sh" receipts >"$receipts"

select_ids() {
    _ids="$1"; _source="$2"; _out="$3"
    awk -F '\t' 'FILENAME==ARGV[1] && NF { want[$1]=1; next } $1 in want { print }' "$_ids" "$_source" >"$_out"
}

round_ring() {
    _arm="$1"; _round="$2"; _work="$3"
    mkdir -p "$_work/cuts" "$_work/bundles"
    for p in A B C D E F; do "$backend" export "$_arm/$p" >"$_work/cuts/$p.tsv"; done
    changed=0
    for edge in A:B B:C C:D D:E E:F F:A; do
        s=${edge%:*}; r=${edge#*:}
        awk -F '\t' 'FILENAME==ARGV[1] { have[$1]=$0; next } !(($1 in have) && have[$1]==$0) { print }'             "$_work/cuts/$r.tsv" "$_work/cuts/$s.tsv" >"$_work/bundles/$s-$r.tsv"
        n=$(awk 'NF { n++ } END { print n+0 }' "$_work/bundles/$s-$r.tsv")
        if [ "$n" -gt 0 ]; then
            "$backend" ingest "$_arm/$r" "$_work/bundles/$s-$r.tsv"
            changed=$((changed+n))
        fi
    done
    printf '%s\n' "$changed"
}

drain_ring() {
    _arm="$1"; _phase="$2"
    round=0
    while [ "$round" -lt 12 ]; do
        round=$((round+1))
        change=$(round_ring "$_arm" "$round" "$_arm/round-$_phase-$round")
        sleep 2
        [ "$change" -ne 0 ] || { printf '%s\n' "$round"; return 0; }
    done
    die E142_PHYSICAL_QUIESCENCE_LIMIT "$_arm"
}

printf 'placement\tpeer\tcommon_objects\treceipt_objects\ttotal_repository_objects\n'
for placement in local-only synchronized; do
    arm="$1/$placement"
    mkdir -p "$arm/local"
    for p in A B C D E F; do
        kind=$(awk -F '\t' -v p="$p" 'NR>1 && NF && $1==p { print $2 }' "$root/fixtures/peers.tsv")
        [ "$kind" = flat ] && kind=flatfile
        "$backend" init "$arm/$p" "$kind"
        awk -F '\t' 'FILENAME==ARGV[1] && $1=="base" { ids[$2]=1; next } $1 in ids { print }'             "$phase_map" "$common" >"$arm/base-$p.tsv"
        "$backend" ingest "$arm/$p" "$arm/base-$p.tsv"
    done
    awk -F '\t' 'FILENAME==ARGV[1] && $1=="partition" && ($2 ~ /left/) { ids[$2]=1; next } $1 in ids { print }'         "$phase_map" "$common" >"$arm/left.tsv"
    awk -F '\t' 'FILENAME==ARGV[1] && $1=="partition" && ($2 ~ /right/) { ids[$2]=1; next } $1 in ids { print }'         "$phase_map" "$common" >"$arm/right.tsv"
    "$backend" ingest "$arm/B" "$arm/left.tsv"
    "$backend" ingest "$arm/E" "$arm/right.tsv"
    for p in A B D E; do
        awk -F '\t' -v p="$p" '$2=="receipt_scalar" { producer[$3]=$7 } $2=="validator_output" && $7==p { rid[$3]=1 } { row[NR]=$0; rr[NR]=$3 } END { for(i=1;i<=NR;i++) if(rr[i] in rid) print row[i] }'             "$receipts" >"$arm/local/$p.tsv"
        # Keep only pre-merge receipts before the first drain.
        awk -F '\t' '$3!="receipt-merge-b-v2" { print }' "$arm/local/$p.tsv" >"$arm/local/$p.initial.tsv"
        if [ "$placement" = synchronized ] && [ -s "$arm/local/$p.initial.tsv" ]; then
            "$backend" ingest "$arm/$p" "$arm/local/$p.initial.tsv"
        fi
    done
    initial_round=$(drain_ring "$arm" initial)
    [ "$initial_round" -eq 6 ] || die E142_PHYSICAL_INITIAL_ROUND "$initial_round"
    awk -F '\t' 'FILENAME==ARGV[1] && $1=="merge" { ids[$2]=1; next } $1 in ids { print }'         "$phase_map" "$common" >"$arm/merge.tsv"
    "$backend" ingest "$arm/B" "$arm/merge.tsv"
    if [ "$placement" = synchronized ]; then
        awk -F '\t' '$3=="receipt-merge-b-v2" { print }' "$receipts" >"$arm/merge-receipt.tsv"
        "$backend" ingest "$arm/B" "$arm/merge-receipt.tsv"
    fi
    post_round=$(drain_ring "$arm" post)
    [ "$post_round" -eq 6 ] || die E142_PHYSICAL_POST_ROUND "$post_round"
    for p in A B C D E F; do
        "$backend" export "$arm/$p" >"$arm/final-$p.tsv"
        receipt_count=$(awk -F '\t' '$2 ~ /^receipt_/ || $2=="validator_output" { n++ } END { print n+0 }' "$arm/final-$p.tsv")
        total=$(awk 'NF { n++ } END { print n+0 }' "$arm/final-$p.tsv")
        common_count=$((total-receipt_count))
        printf '%s\t%s\t%s\t%s\t%s\n' "$placement" "$p" "$common_count" "$receipt_count" "$total"
    done
    for p in B C D E F; do
        cmp "$arm/final-A.tsv" "$arm/final-$p.tsv" || die E142_PHYSICAL_INVENTORY_MISMATCH "$placement:$p"
    done
done
printf '\n'
