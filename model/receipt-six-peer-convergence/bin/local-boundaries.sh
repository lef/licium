#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: verify local-only binding, executor, Prepared, and TransferReceipt boundaries
# Globals: E140_MUTANT may select a declared local-export mutation
# Arguments: physical-state root and fresh local-boundary work directory
# Outputs: deterministic local-boundary observation TSV
# Returns: zero on complete boundary evaluation and nonzero on backend failure
# State Effects: creates local stores and sync sessions under the work directory
# Idempotency: a fresh work directory yields the same normalized observations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
backend="$root/../six-peer-conflict/bin/backend.sh"
sync="$root/../filesystem-sync-contract/bin/sync.sh"
physical=${1:?physical root required}
work=${2:?work required}
mkdir -p "$work"
printf 'placement\tcategory\tseeded\tremote_repository_hits\n'
for placement in local-only synchronized; do
    source_arm="$physical/$placement"
    arm="$work/$placement/stores"
    mkdir -p "$arm"
    for peer in A B C D E F; do
        kind=$(awk -F '\t' -v p="$peer" 'NR>1&&$1==p{print $2}' "$root/fixtures/peers.tsv")
        [ "$kind" = flat ] && kind=flatfile
        "$backend" init "$arm/$peer" "$kind"
        "$backend" export "$source_arm/$peer" >"$work/$placement-$peer-source.tsv"
        "$backend" ingest "$arm/$peer" "$work/$placement-$peer-source.tsv"
    done
    local_rows="$work/$placement-local.tsv"
    : >"$local_rows"
    for peer in A B C D E F; do
        printf 'local-binding:%s\taccepted-binding\t%s\tlocal\t-\t-\t-\t-\t-\t-\n' "$peer" "$peer" >>"$local_rows"
        printf 'local-executor:%s\texecutor-capability\t%s\tlocal\t-\t-\t-\t-\t-\t-\n' "$peer" "$peer" >>"$local_rows"
    done
    printf 'local-prepared:A\tprepared-definition\tA\tlocal\t-\t-\t-\t-\t-\t-\n' >>"$local_rows"
    printf 'local-transfer:A\ttransfer-receipt\tA\tlocal\t-\t-\t-\t-\t-\t-\n' >>"$local_rows"
    cp "$local_rows" "$arm/A/local-observations.tsv"

    if [ "${E140_MUTANT:-none}" = RV12 ] && [ "$placement" = local-only ]; then
        sh "$root/bin/build-objects.sh" receipts |
            awk -F '\t' '$3=="receipt-known-a"{print}' >"$work/local-receipt-export.tsv"
        "$backend" ingest "$arm/A" "$work/local-receipt-export.tsv"
    fi
    if [ "${E140_MUTANT:-none}" = RV14 ]; then
        awk -F '\t' '$2=="prepared-definition"{print}' "$local_rows" >"$work/prepared-export.tsv"
        "$backend" ingest "$arm/A" "$work/prepared-export.tsv"
    fi

    mkdir -p "$work/$placement/cuts" "$work/$placement/session"
    "$sync" cut "$arm/A" "$work/$placement/cuts/A" "$placement-A"
    "$sync" cut "$arm/B" "$work/$placement/cuts/B" "$placement-B"
    "$sync" plan "$work/$placement/cuts/A" "$work/$placement/cuts/B" "$work/$placement/session/A-B" A B
    "$sync" transfer "$work/$placement/session/A-B" "$arm/B" all normal
    for category in accepted-binding executor-capability prepared-definition transfer-receipt; do
        case "$category" in accepted-binding|executor-capability) seeded=6 ;; *) seeded=1 ;; esac
        hits=0
        for peer in A B C D E F; do
            count=$("$backend" export "$arm/$peer" | awk -F '\t' -v c="$category" '$2==c{n++}END{print n+0}')
            hits=$((hits+count))
        done
        printf '%s\t%s\t%s\t%s\n' "$placement" "$category" "$seeded" "$hits"
    done
done
printf '\n'
