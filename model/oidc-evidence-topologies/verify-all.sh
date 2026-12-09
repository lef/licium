#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run fast E102-E110 gates and targeted E95-E101 regression
# Globals: NODE22 and CONTEXTUS_DEV_SH may select exact pinned tools
# Arguments: none
# Outputs: delegated evidence markers followed by E102_E110_ALL_VALID
# Returns: zero only when profile, static, behavior, negative, and targeted regression pass
# State Effects: creates and removes temporary test state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
node22=${NODE22:-"$HOME/.local/share/mise/installs/node/22.22.2/bin/node"}
sh "$root/bin/profile-check.sh"
find "$root" -type f -name '*.sh' -print | LC_ALL=C sort | while IFS= read -r source; do yash -n "$source"; dash -n "$source"; shellcheck --shell=sh --severity=warning "$source"; done
"$node22" --check "$repo/model/protocol-integration-proof/engine-selection/oidc-provider/topology/run.mjs"
printf 'E102_E110_STATIC_VALID\n'
(cd "$root" && shellspec --shell yash)
(cd "$root" && shellspec --shell dash)
(cd "$root" && shellspec --shell "busybox sh")
printf 'E102_E110_SHELLSPEC_VALID\n'
sh "$root/verify.sh"
sh "$root/self-test.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$repo/model/hostile-scheduler-federation/bin/run-federation-suite.sh" "$tmp/e95-e101"
printf 'E102_E110_ALL_VALID\n'
