#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare two fresh E111-E117 runs with frozen expected relations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/run.sh" "$tmp/a"
sh "$root/bin/run.sh" "$tmp/b"
for name in e111-identity e112-closure e113-placement e114-process-sync e115-ancestry-replay e116-independence e117-materialization; do
    cmp "$root/expected/$name.tsv" "$tmp/a/reports/$name.tsv"
    cmp "$tmp/a/reports/$name.tsv" "$tmp/b/reports/$name.tsv"
done
printf 'E111_E117_VERIFY_VALID\n'
