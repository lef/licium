#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run pinned profile, portable syntax, ShellCheck, and three-shell ShellSpec gates
# Globals: CONTEXTUS_DEV_SH may select the pinned consumer checkout
# Arguments: none
# Outputs: delegated markers followed by E156_E164_STATIC_VALID
# Returns: zero only when all static and shell portability gates pass
# State Effects: ShellSpec creates only private temporary state
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E156_STATIC_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project_dir=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
sh "$bin_dir/profile-check.sh"
sh "$bin_dir/verify-manifest.sh"
find "$project_dir" -type f -name '*.sh' -print | LC_ALL=C sort |
while IFS= read -r source; do
    yash -n "$source"
    dash -n "$source"
    busybox sh -n "$source"
    shellcheck --shell=sh --severity=warning "$source"
done
(cd "$project_dir" && shellspec --shell yash)
(cd "$project_dir" && shellspec --shell dash)
(cd "$project_dir" && shellspec --shell 'busybox sh')
printf 'E156_E164_STATIC_VALID\n'
