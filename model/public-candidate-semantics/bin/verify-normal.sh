#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run independent POSIX, SQLite, and List evaluators against frozen normal relations
# Globals: SQLITE3 may select the SQLite CLI
# Arguments: none
# Outputs: component PASS rows and E156_E162_NORMAL_VALID
# Returns: zero only for frozen expected and cross-executor parity
# State Effects: creates and removes a fresh temporary directory
# Idempotency: fresh runs produce the same reports
set -eu

[ "$#" -eq 0 ] || { printf 'E156_NORMAL_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e156-normal.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

sh "$bin_dir/evaluate-posix.sh" "$work/posix"
sh "$bin_dir/evaluate-sqlite.sh" "$work/sqlite"
sh "$bin_dir/evaluate-list.sh" "$work/list"

shared='e156-version-binding e158-operation-retention e158-resource-boundary e158-diagnostic-envelope e159-identities e159-context-controls e160-delegation-results e160-domain-selection e161-evolution e162-headsets e162-evidence'
for name in $shared; do
    sh "$bin_dir/assert.sh" "$project_dir/expected/$name.tsv" "$work/posix/$name.tsv"
    sh "$bin_dir/assert.sh" "$project_dir/expected/$name.tsv" "$work/sqlite/$name.tsv"
    cmp "$work/posix/$name.tsv" "$work/sqlite/$name.tsv"
done

for name in e157-representation-matrix e157-list-decision; do
    sh "$bin_dir/assert.sh" "$project_dir/expected/$name.tsv" "$work/list/$name.tsv"
done

sh "$bin_dir/evaluate-portability.sh" "$work/posix" "$work/sqlite" \
    "$work/e161-portable-comparison.tsv"
sh "$bin_dir/assert.sh" "$project_dir/expected/e161-portable-comparison.tsv" \
    "$work/e161-portable-comparison.tsv"

printf 'E156_E162_NORMAL_VALID\n'
