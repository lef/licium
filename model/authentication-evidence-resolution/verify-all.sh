#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run fast E111-E117 gates and targeted predecessor regressions
# Globals: CONTEXTUS_DEV_SH may select the exact pinned tool project
# Arguments: none
# Outputs: delegated evidence markers followed by E111_E117_ALL_VALID
# Returns: zero only when all fast gates pass
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
    yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"
done
printf 'E111_E117_STATIC_VALID\n'
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell "busybox sh")
printf 'E111_E117_SHELLSPEC_VALID\n'
sh "$root/verify.sh"
sh "$root/self-test.sh"
sh "$repo/model/run-evaluation-kernel-tests.sh"
sh "$repo/model/filesystem-sync-contract/verify.sh"
sh "$repo/model/oidc-evidence-topologies/verify-all.sh"
printf 'E111_E117_ALL_VALID\n'
