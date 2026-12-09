#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/profile.md
# Description: verify Core v1 profiles, portable shell syntax, ShellCheck, and ShellSpec under three shells
# Globals: CONTEXTUS_DEV_SH and SHELLSPEC_OPTS may select pinned tool locations
# Arguments: none
# Outputs: delegated profile and ShellSpec rows followed by CORE_V1_STATIC_VALID
# Returns: zero only when every static and three-shell gate passes
# State Effects: ShellSpec creates only its declared temporary test state
# Idempotency: repeated execution changes no tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/profile-check.sh"
sh "$root/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do
    yash -n "$source"
    dash -n "$source"
    busybox sh -n "$source"
    shellcheck --shell=sh --severity=warning "$source"
done
"${NODE:-$HOME/.local/share/mise/installs/node/22.22.2/bin/node}" --check "$root/oidc/run.mjs"
for shell in yash dash 'busybox sh'; do (cd "$root" && shellspec --shell "$shell"); done
printf 'CORE_V1_STATIC_VALID\n'
