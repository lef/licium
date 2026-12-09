#!/bin/sh
# shellcheck shell=sh
# tier: 2
# role: test-runner
# SPEC: specs/aggregate.md
# Description: prove the gate rejects invalid trace vocabulary and evidence expectations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
printf 'UNKNOWN\tA\n' >"$tmp/invalid.tsv"
cp "$tmp/invalid.tsv" "$tmp/invalid.before.tsv"
if sh "$root/bin/scheduler.sh" "$tmp/invalid.tsv" "$tmp/work" >"$tmp/out" 2>"$tmp/err"; then
    printf 'SCHEDULER_UNKNOWN_OPERATION_ACCEPTED\n' >&2; exit 1
fi
grep -F -q SCHEDULER_OPERATION_INVALID "$tmp/err"
cmp "$tmp/invalid.before.tsv" "$tmp/invalid.tsv"
awk -F '\t' 'BEGIN { OFS="\t" } $1=="bad-signature" { $4="accepted" } { print }' \
    "$root/fixtures/e101-negative.tsv" >"$tmp/mutated.tsv"
if awk -F '\t' 'NF!=4 || $3!="invalid" || $4!="rejected" { exit 1 } END { exit NR==9 ? 0 : 1 }' "$tmp/mutated.tsv"; then
    printf 'FEDERATION_INVALID_EXPECTATION_ACCEPTED\n' >&2; exit 1
fi
printf 'E88_E101_SELF_TEST_VALID\n'
