#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: portability, profile, ShellSpec, and exact-manifest verifier
# SPEC: specs/contract.md
# Description:portability, profile, ShellSpec, and exact-manifest verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_STATIC_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
sh "$bin/profile-check.sh"
find "$component" -type f -name '*.sh' -print | LC_ALL=C sort |
while IFS= read -r source; do
    yash -n "$source"
    dash -n "$source"
    busybox sh -n "$source"
    shellcheck --shell=sh --severity=warning "$source"
done
(cd "$component" && shellspec --shell yash)
(cd "$component" && shellspec --shell dash)
(cd "$component" && shellspec --shell 'busybox sh')
sh "$bin/verify-manifest.sh"
printf 'E186_E193_STATIC_VALID shells=3 examples=6\n'
