#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: verify staged atomic Result, Prepared, and Receipt publication at the bounded resource decision
# Globals: none
# Arguments: none
# Outputs: exact relation PASS rows and E158_RESOURCE_PUBLICATION_VALID
# Returns: zero only when complete publishes all artifacts and overflow publishes only typed status
# State Effects: creates and removes fresh evaluator output trees
# Idempotency: repeated runs observe the same artifact inventory and bytes
set -eu

[ "$#" -eq 0 ] || { printf 'E158_RESOURCE_PUBLICATION_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e158-resource.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

sh "$bin_dir/evaluate-posix.sh" "$work/posix" >/dev/null
sh "$bin_dir/evaluate-sqlite.sh" "$work/sqlite" >/dev/null
for executor in posix sqlite; do
    root=$work/$executor/resource-publication
    complete=$root/resource-complete
    overflow=$root/resource-overflow
    [ "$(sed -n '2p' "$complete/status.tsv")" = complete ]
    [ "$(awk 'END { print NR - 1 }' "$complete/result.tsv")" -eq 8 ]
    [ "$(awk 'END { print NR - 1 }' "$complete/prepared.tsv")" -eq 1 ]
    [ "$(awk 'END { print NR - 1 }' "$complete/receipt.tsv")" -eq 1 ]
    [ "$(sed -n '2p' "$overflow/status.tsv")" = RESOURCE_LIMIT ]
    [ ! -e "$overflow/result.tsv" ]
    [ ! -e "$overflow/prepared.tsv" ]
    [ ! -e "$overflow/receipt.tsv" ]
    sh "$bin_dir/assert.sh" "$project/expected/e158-resource-boundary.tsv" \
        "$work/$executor/e158-resource-boundary.tsv"
done
cmp "$work/posix/e158-resource-boundary.tsv" "$work/sqlite/e158-resource-boundary.tsv"
for name in result.tsv prepared.tsv receipt.tsv status.tsv; do
    cmp "$work/posix/resource-publication/resource-complete/$name" \
        "$work/sqlite/resource-publication/resource-complete/$name"
done
cmp "$work/posix/resource-publication/resource-overflow/status.tsv" \
    "$work/sqlite/resource-publication/resource-overflow/status.tsv"

if LICIUM_SQLITE_FAIL_REPORT=e156-version-binding \
    sh "$bin_dir/evaluate-sqlite.sh" "$work/sqlite-failure" >/dev/null 2>"$work/sqlite-failure.err"; then
    printf 'E158_SQLITE_INJECTED_FAILURE_ACCEPTED\n' >&2
    exit 1
fi
[ ! -e "$work/sqlite-failure/e156-version-binding.tsv" ] || {
    printf 'E158_SQLITE_PARTIAL_REPORT_PUBLISHED\n' >&2
    exit 1
}
grep -F 'licium_injected_missing_table' "$work/sqlite-failure.err" >/dev/null
printf 'E158_RESOURCE_PUBLICATION_VALID complete=3 overflow=0 executors=2\n'
