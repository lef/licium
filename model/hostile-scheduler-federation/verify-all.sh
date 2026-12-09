#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run the complete E88-E101 gate and required E81-E87 regression
# Globals: NODE22 and CONTEXTUS_DEV_SH may select exact pinned tools
# Arguments: none
# Outputs: delegated evidence markers followed by E88_E101_ALL_VALID
# Returns: zero only when profile, behavior, evidence, self-test, and regression pass
# State Effects: creates and removes temporary verification state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
    yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"
done
printf 'E88_E101_STATIC_VALID\n'
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell "busybox sh")
printf 'E88_E101_SHELLSPEC_VALID\n'
sh "$root/verify.sh"
sh "$root/self-test.sh"
sh "$root/../filesystem-sync-contract/verify-all.sh"
printf 'E88_E101_ALL_VALID\n'
