#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: require all EA1-EA15 mutations to violate frozen report oracles
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
for id in EA1 EA2 EA3 EA4 EA5 EA6 EA7 EA8 EA9 EA10 EA11 EA12 EA13 EA14 EA15; do
  MUTANT=$id sh "$root/bin/run.sh" "$tmp/$id"
  caught=0
  for name in e125-registry e126-deletion e127-closure e128-negation e129-validation e130-equivalence e131-list-pressure; do
    if ! cmp -s "$root/expected/$name.tsv" "$tmp/$id/reports/$name.tsv"; then caught=1; break; fi
  done
  test "$caught" -eq 1 || { printf 'surviving mutant: %s\n' "$id" >&2; exit 1; }
  printf 'caught %s\n' "$id"
done
printf 'E125_E131_SELF_TEST_VALID\n'
