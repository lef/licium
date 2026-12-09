#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run the complete E74-E80 gate and bounded existing regressions
# Globals: NODE may select the Node.js executable for protocol regression
# Arguments: none
# Outputs: delegated evidence markers followed by E74_E80_ALL_VALID
# Returns: zero only when every profile, static, behavior, evidence, and smoke gate passes
# State Effects: creates and removes temporary test and scenario state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
repo_root=$(CDPATH='' cd -- "$project_root/../.." && pwd)

"$project_root/bin/profile-check.sh"

find "$project_root" -type f -name '*.sh' -print | LC_ALL=C sort |
    while IFS= read -r _script; do
        yash -n "$_script"
        dash -n "$_script"
        shellcheck --shell=sh --severity=warning "$_script"
    done
printf '%s\n' E74_E80_STATIC_VALID

(cd "$project_root" && shellspec --shell yash)
(cd "$project_root" && shellspec --shell dash)
(cd "$project_root" && shellspec --shell "busybox sh")
printf '%s\n' E74_E80_SHELLSPEC_VALID

"$project_root/verify.sh"
"$project_root/self-test.sh"
sh "$repo_root/model/backend-conformance-v0/runner/verify-bc01-contract.sh"

if [ -z "${NODE:-}" ] && [ -x "$HOME"/.local/share/mise/installs/node/22.22.2/bin/node ]; then
    NODE="$HOME"/.local/share/mise/installs/node/22.22.2/bin/node
    export NODE
fi
sh "$repo_root/model/protocol-integration-proof/verify-all.sh"

printf '%s\n' E74_E80_ALL_VALID
