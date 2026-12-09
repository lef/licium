#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-helper
# SPEC: specs/testing.md
# Description: compare one generated portable relation with its frozen expected bytes
# Globals: none
# Arguments: EXPECTED ACTUAL
# Outputs: stable PASS or a bounded unified diff
# Returns: zero only for byte-identical regular files
# State Effects: none
# Idempotency: repeated comparisons are stable
set -eu

[ "$#" -eq 2 ] || { printf 'E156_ASSERT_USAGE\n' >&2; exit 2; }
expected=$1
actual=$2
[ -f "$expected" ] || { printf 'E156_EXPECTED_MISSING: %s\n' "$expected" >&2; exit 1; }
[ -f "$actual" ] || { printf 'E156_ACTUAL_MISSING: %s\n' "$actual" >&2; exit 1; }
if cmp -s "$expected" "$actual"; then
    printf 'PASS\t%s\n' "$(basename "$expected")"
    exit 0
fi
printf 'E156_RELATION_MISMATCH: expected=%s actual=%s\n' "$expected" "$actual" >&2
diff -u "$expected" "$actual" | sed -n '1,120p' >&2 || :
exit 1
