#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: compare one portable Core v1 relation with its independently frozen expected relation
# Globals: LC_ALL is fixed for diagnostics
# Arguments: ACTUAL EXPECTED
# Outputs: one PASS row or a stable mismatch
# Returns: zero only on byte equality
# State Effects: none
# Idempotency: repeated comparison is stable
set -eu
[ "$#" -eq 2 ] || { printf 'CORE_V1_ASSERT_USAGE\n' >&2; exit 2; }
if cmp "$2" "$1"; then
    printf 'PASS\t%s\n' "$(basename "$1")"
else
    printf 'CORE_V1_RELATION_MISMATCH: %s\n' "$1" >&2
    diff -u "$2" "$1" >&2 || true
    exit 1
fi
