#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: compare two fresh E125-E131 runs with frozen expected relations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/run.sh" "$tmp/a"
sh "$root/bin/run.sh" "$tmp/b"
for name in e125-registry e126-deletion e127-closure e128-negation e129-validation e130-equivalence e131-list-pressure; do
  cmp "$root/expected/$name.tsv" "$tmp/a/reports/$name.tsv"
  cmp "$tmp/a/reports/$name.tsv" "$tmp/b/reports/$name.tsv"
done
if grep -E -i '(recommended|selected|rejected|ranking)' "$tmp/a/reports/e131-list-pressure.tsv" >/dev/null 2>&1; then
  printf 'List decision leak\n' >&2; exit 1
fi
printf 'E125_E131_VERIFY_VALID\n'
