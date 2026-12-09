#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/aggregate.md
# Description: run the complete E81-E87 gate and required prior regressions
# Globals: NODE may select Node.js for the delegated protocol regression
# Arguments: none
# Outputs: delegated evidence markers followed by E81_E87_ALL_VALID
# Returns: zero only when every profile, behavior, evidence, and regression gate passes
# State Effects: creates and removes temporary test and scenario state
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
"$project_root/bin/profile-check.sh"
find "$project_root" -type f -name '*.sh' -print | LC_ALL=C sort |
    while IFS= read -r _aggregate_script; do
        yash -n "$_aggregate_script"
        dash -n "$_aggregate_script"
        shellcheck --shell=sh --severity=warning "$_aggregate_script"
    done
printf '%s\n' E81_E87_STATIC_VALID
(cd "$project_root" && shellspec --shell yash)
(cd "$project_root" && shellspec --shell dash)
(cd "$project_root" && shellspec --shell "busybox sh")
printf '%s\n' E81_E87_SHELLSPEC_VALID
"$project_root/verify.sh"
"$project_root/self-test.sh"
sh "$project_root/../six-peer-conflict/verify-all.sh"
sh "$project_root/../run-publication-view-tests.sh"
printf '%s\n' E81_E87_ALL_VALID
