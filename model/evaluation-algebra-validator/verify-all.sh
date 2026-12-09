#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run static, ShellSpec, behavioral, and CS-MD E125-E131 gates
# Globals: CONTEXTUS_DEV_SH may select the local contextus-dev-sh checkout
# Arguments: none
# Outputs: delegated markers followed by E125_E131_ALL_VALID
# Returns: zero only when every static and behavioral gate passes
# State Effects: creates and removes temporary test state
# Idempotency: repeated verification changes no tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
  yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"
done
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell "busybox sh")
sh "$root/verify.sh"
sh "$root/self-test.sh"
printf 'E125_E131_ALL_VALID\n'
