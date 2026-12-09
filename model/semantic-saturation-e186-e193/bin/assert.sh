#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact relation assertion
# SPEC: specs/contract.md
# Description:exact relation assertion
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 2 ] || exit 64
expected=$1
actual=$2
if ! cmp -s "$expected" "$actual"; then
    diff -u "$expected" "$actual" >&2 || :
    exit 1
fi
printf 'PASS %s\n' "$(basename "$expected")"
