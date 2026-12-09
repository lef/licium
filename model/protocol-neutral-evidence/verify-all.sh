#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run static, ShellSpec, behavioral, and targeted E118-E124 gates
# Globals: CONTEXTUS_DEV_SH, NODE22, and OPENSSL may select pinned tools
# Arguments: none
# Outputs: delegated markers followed by E118_E124_ALL_VALID
# Returns: zero only when every fast gate passes
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
  yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"
done
printf 'E118_E124_STATIC_VALID\n'
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell "busybox sh")
printf 'E118_E124_SHELLSPEC_VALID\n'
sh "$root/verify.sh"
sh "$root/self-test.sh"
printf 'E118_E124_ALL_VALID\n'
