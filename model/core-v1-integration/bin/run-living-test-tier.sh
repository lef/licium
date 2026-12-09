#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: plan or sequentially execute each retained living-test entrypoint in one declared tier exactly once
# Globals: delegated entrypoints may use their documented pinned tool variables
# Arguments: plan|run TIER
# Outputs: exact routing or execution rows, delegated output, and one tier marker
# Returns: zero only when the manifest tier is nonempty and every selected entrypoint succeeds once
# State Effects: run delegates only to the declared entrypoints and uses fresh capture files
# Idempotency: plan is read-only; run preserves tracked state and delegates fresh-state contracts
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 2 ] || { printf 'CORE_V1_LIVING_TIER_USAGE\n' >&2; exit 2; }
mode=$1
tier=$2
case $mode in plan|run) ;; *) printf 'CORE_V1_LIVING_TIER_MODE_INVALID: %s\n' "$mode" >&2; exit 2;; esac
case $tier in quick|integration|extended|extended-heavy) ;; *) printf 'CORE_V1_LIVING_TIER_INVALID: %s\n' "$tier" >&2; exit 2;; esac

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_dir=$(CDPATH='' cd -- "$project_dir/../.." && pwd)
manifest="$project_dir/fixtures/living-tests.tsv"
work=$(mktemp -d "${TMPDIR:-/tmp}/core-v1-living-${tier}.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM

awk -F '\t' -v tier="$tier" '
    NR > 1 && $8 == "retained" && $12 == tier {print $1 "\t" $2 "\t" $12}
' "$manifest" >"$work/selected.tsv"
count=$(awk 'END {print NR+0}' "$work/selected.tsv")
[ "$count" -gt 0 ] || { printf 'CORE_V1_LIVING_TIER_EMPTY: %s\n' "$tier" >&2; exit 1; }

while IFS="$(printf '\t')" read -r suite entrypoint declared_tier; do
    printf 'CORE_V1_LIVING_TEST_PLAN\tsuite=%s\ttier=%s\tentrypoint=%s\n' \
        "$suite" "$declared_tier" "$entrypoint"
    [ "$mode" = run ] || continue
    stdout="$work/$suite.stdout"
    stderr="$work/$suite.stderr"
    printf 'CORE_V1_LIVING_TEST_START\tsuite=%s\ttier=%s\tinvocation=1\n' \
        "$suite" "$declared_tier"
    if sh "$repo_dir/$entrypoint" >"$stdout" 2>"$stderr"; then
        sed -n 'p' "$stdout"
        sed -n 'p' "$stderr" >&2
    else
        status=$?
        sed -n 'p' "$stdout"
        sed -n 'p' "$stderr" >&2
        printf 'CORE_V1_LIVING_TEST_FAILED\tsuite=%s\ttier=%s\tstatus=%s\n' \
            "$suite" "$declared_tier" "$status" >&2
        exit "$status"
    fi
    printf 'CORE_V1_LIVING_TEST_PASS\tsuite=%s\ttier=%s\tinvocation=1\n' \
        "$suite" "$declared_tier"
done <"$work/selected.tsv"

if [ "$mode" = plan ]; then
    printf 'CORE_V1_LIVING_TEST_TIER_PLANNED\ttier=%s\trows=%s\n' "$tier" "$count"
else
    printf 'CORE_V1_LIVING_TEST_TIER_VALID\ttier=%s\trows=%s\n' "$tier" "$count"
fi
