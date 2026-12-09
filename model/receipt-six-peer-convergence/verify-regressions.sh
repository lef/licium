#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/executor.md
# Description: run each required prior behavioral regression once, without nested verify-all
# Globals: component-specific environment variables may select pinned tools
# Arguments: none
# Outputs: delegated regression and E140_E147_REGRESSIONS_VALID markers
# Returns: zero only when current behavior and every required prior regression succeed
# State Effects: creates delegated temporary experiment state only
# Idempotency: repeated runs use fresh work and preserve tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-behavior.sh"
sh "$root/../six-peer-conflict/verify.sh"
sh "$root/../filesystem-sync-contract/verify.sh"
sh "$root/../hostile-scheduler-federation/verify.sh"
sh "$root/../evaluation-algebra-validator/verify-adversarial.sh"
printf '%s\n' E140_E147_REGRESSIONS_VALID
