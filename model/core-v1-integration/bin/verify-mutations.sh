#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: execute all non-OIDC Core v1 decision mutations and compare their dedicated markers
# Globals: none
# Arguments: none
# Outputs: one stable success marker
# Returns: zero only when IV01 through IV14 are killed exactly once
# State Effects: delegates fresh temporary state to mutant-case.sh
# Idempotency: repeated runs produce the same marker relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
actual=$(mktemp "${TMPDIR:-/tmp}/core-v1-mutants.XXXXXX")
expected=$(mktemp "${TMPDIR:-/tmp}/core-v1-mutants-expected.XXXXXX")
trap 'rm -f "$actual" "$expected"' EXIT HUP INT TERM
for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14; do sh "$root/bin/mutant-case.sh" "IV$n"; done >"$actual"
sed -n '1,14p' "$root/expected/mutation-markers.tsv" >"$expected"
cmp "$expected" "$actual" || { diff -u "$expected" "$actual" >&2 || :; exit 1; }
printf 'CORE_V1_MUTATIONS_VALID\n'
