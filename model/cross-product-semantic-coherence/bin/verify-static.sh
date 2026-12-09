#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: run pinned profile, manifest, syntax, ShellCheck, and ShellSpec gates
# Globals: CONTEXTUS_DEV_SH may select the pinned checkout
# Arguments: none
# Outputs: delegated markers and E165_E169_STATIC_VALID
# Returns: zero only when all static and portability gates pass
# State Effects: ShellSpec creates only private temporary state
# Idempotency: repeated runs leave tracked state unchanged
set -eu

[ "$#" -eq 0 ] || { printf 'E165_STATIC_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
sh "$bin_dir/profile-check.sh"
sh "$bin_dir/verify-manifest.sh"
find "$project" -type f -name '*.sh' -print | LC_ALL=C sort |
while IFS= read -r source; do
    yash -n "$source"
    dash -n "$source"
    busybox sh -n "$source"
    shellcheck --shell=sh --severity=warning "$source"
done
(cd "$project" && shellspec --shell yash)
(cd "$project" && shellspec --shell dash)
(cd "$project" && shellspec --shell 'busybox sh')
printf 'E165_E169_STATIC_VALID\n'
