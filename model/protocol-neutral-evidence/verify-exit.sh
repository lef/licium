#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run E118-E124 gates and full immediate predecessor regression
# Globals: CONTEXTUS_DEV_SH, NODE22, and OPENSSL may select pinned tools
# Arguments: none
# Outputs: delegated markers followed by E118_E124_EXIT_VALID
# Returns: zero only when current and predecessor gates pass
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-all.sh"
sh "$root/../authentication-evidence-resolution/verify-all.sh"
printf 'E118_E124_EXIT_VALID\n'
