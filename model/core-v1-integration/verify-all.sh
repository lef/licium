#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: execute each Core v1 acceptance tier once
# Globals: delegated gates may use their documented pinned tool variables
# Arguments: none
# Outputs: delegated markers followed by CORE_V1_ALL_VALID
# Returns: zero only when quick, static, OIDC integration, and relevant living regressions pass
# State Effects: delegated gates create only fresh temporary state
# Idempotency: repeated runs preserve tracked state and portable observations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/verify-quick.sh"
sh "$root/verify-static.sh"
sh "$root/verify-integration.sh"
sh "$root/verify-extended.sh"
sh "$root/verify-extended-heavy.sh"
printf 'CORE_V1_ALL_VALID\n'
