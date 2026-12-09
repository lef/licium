#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: add the complete E88-E101 aggregate to the fast E102-E110 gate
# Globals: NODE22 and CONTEXTUS_DEV_SH may select exact pinned tools
# Arguments: none
# Outputs: delegated markers followed by E102_E110_EXIT_VALID
# Returns: zero only when current and complete prior aggregates pass
# State Effects: creates and removes temporary verification state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-all.sh"
sh "$root/../hostile-scheduler-federation/verify-all.sh"
printf 'E102_E110_EXIT_VALID\n'
