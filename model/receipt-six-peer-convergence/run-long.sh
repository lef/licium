#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/resource-guard.md
# Description: compatibility entrypoint for the guarded, de-duplicated regression gate
# Globals: E140_GUARD_* variables are forwarded by the delegated gate
# Arguments: none
# Outputs: regression and E140_E147_LONG_VALID markers
# Returns: zero only when the guarded regression gate succeeds
# State Effects: delegates temporary state to run-gated.sh
# Idempotency: repeated runs use fresh guarded work
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/run-gated.sh" regressions
printf '%s\n' E140_E147_LONG_VALID
