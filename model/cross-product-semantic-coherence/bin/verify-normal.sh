#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: verify independent POSIX and SQLite E165-E168 normal relations
# Globals: TMPDIR may select temporary storage
# Arguments: none
# Outputs: per-relation PASS rows and E165_E168_NORMAL_VALID
# Returns: zero only for frozen expected and cross-executor byte parity
# State Effects: creates and removes a fresh temporary directory
# Idempotency: fresh runs produce the same reports
set -eu

[ "$#" -eq 0 ] || { printf 'E165_NORMAL_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e165-normal.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

sh "$bin_dir/evaluate-posix.sh" "$work/posix"
sh "$bin_dir/evaluate-sqlite.sh" "$work/sqlite"

reports='archive-replay authority-decisions candidate-differences candidate-result-stability classification-proposals context-delegation-views generated-receipts head-consumption-controls head-control-artifacts head-results identity-results merge-results validation-results'
for name in $reports; do
    sh "$bin_dir/assert.sh" "$root/expected/$name.tsv" "$work/posix/$name.tsv"
    sh "$bin_dir/assert.sh" "$root/expected/$name.tsv" "$work/sqlite/$name.tsv"
    cmp "$work/posix/$name.tsv" "$work/sqlite/$name.tsv"
done

printf 'E165_E168_NORMAL_VALID reports=13 executors=2\n'
