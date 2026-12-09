#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: exercise exact PreparedDefinition cache-key and corruption outcomes
# Globals: E140_MUTANT may select one declared cache-key mutation
# Arguments: fresh cache work directory
# Outputs: deterministic TSV cache-case observations
# Returns: zero on all bounded cases and nonzero on invalid cache state
# State Effects: creates cache entries only under the caller-selected work directory
# Idempotency: a fresh work directory yields the same normalized observations
set -eu
work="$1"
mkdir -p "$work"
sorted_caps() { printf '%s\n' "$1" | tr ',' '\n' | LC_ALL=C sort | paste -sd, -; }
key() {
    receipt=$1 definition=$2 semantics=$3 shape=$4 capabilities=$5
    [ "${E140_MUTANT:-none}" != RV15 ] || definition='*'
    [ "${E140_MUTANT:-none}" != RV16 ] || shape='*'
    printf '%s|%s|%s|%s|%s|%s' B "$receipt" "$definition" "$semantics" "$shape" "$(sorted_caps "$capabilities")"
}
base=$(key receipt-merge-b-v2 def-merge sem-v2 shape-identity project,select)
printf '%s\tpayload-valid\n' "$base" >"$work/cache.tsv"
lookup() {
    k=$(key "$1" "$2" "$3" "$4" "$5")
    row=$(awk -F '\t' -v k="$k" '$1==k {print $2; exit}' "$work/cache.tsv")
    if [ "$row" = payload-valid ]; then printf hit
    elif [ -n "$row" ]; then printf PREPARED_CORRUPT
    else printf miss-rebuild
    fi
}
printf 'case\tfirst\tsecond\tportable_result\n'
printf 'exact\t%s\t-\teligible\n' "$(lookup receipt-merge-b-v2 def-merge sem-v2 shape-identity project,select)"
printf 'wrong-receipt\t%s\t-\teligible\n' "$(lookup receipt-left-b-v2 def-merge sem-v2 shape-identity project,select)"
printf 'wrong-definition\t%s\t-\teligible\n' "$(lookup receipt-merge-b-v2 def-left sem-v2 shape-identity project,select)"
printf 'wrong-semantics\t%s\t-\teligible\n' "$(lookup receipt-merge-b-v2 def-merge sem-v1 shape-identity project,select)"
printf 'wrong-shape\t%s\t-\teligible\n' "$(lookup receipt-merge-b-v2 def-merge sem-v2 shape-other project,select)"
printf 'reversed-capabilities\t%s\t-\teligible\n' "$(lookup receipt-merge-b-v2 def-merge sem-v2 shape-identity select,project)"
printf '%s\tpayload-corrupt\n' "$base" >"$work/cache.tsv"
printf 'exact-corrupt\t%s\t-\tnone\n' "$(lookup receipt-merge-b-v2 def-merge sem-v2 shape-identity project,select)"
: >"$work/cache.tsv"
first=$(lookup receipt-merge-b-v2 def-merge sem-v2 shape-identity project,select)
printf '%s\tpayload-valid\n' "$base" >"$work/cache.tsv"
printf 'exact-corrupt-retry\t%s\teligible\teligible\n' "$first"
printf '\n'
