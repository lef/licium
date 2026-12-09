#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: add the complete E102-E110 transitive regression to the fast E111-E117 gate
# Globals: CONTEXTUS_DEV_SH may select the exact pinned tool project
# Arguments: none
# Outputs: delegated evidence markers followed by E111_E117_EXIT_VALID
# Returns: zero only when current and predecessor full gates pass
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-all.sh"
sh "$root/../oidc-evidence-topologies/verify-exit.sh"
printf 'E111_E117_EXIT_VALID\n'
