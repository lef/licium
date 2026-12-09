#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: preserve the expected-first missing-implementation RED for E170-E177
# Globals: none
# Arguments: none
# Outputs: stable missing implementation marker
# Returns: one while evaluator implementation is absent
# State Effects: none
# Idempotency: stable
set -eu

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
[ ! -x "$root/bin/verify-quick.sh" ] || { printf 'E170_RED_OBSOLETE\n' >&2; exit 2; }
printf 'E170_E177_IMPLEMENTATION_MISSING\n' >&2
exit 1
