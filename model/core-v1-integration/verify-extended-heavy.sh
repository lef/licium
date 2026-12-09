#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: execute every retained extended-heavy living-test entrypoint once from the inventory
# Globals: delegated suites may use their documented pinned tool variables
# Arguments: none
# Outputs: delegated markers followed by CORE_V1_EXTENDED_HEAVY_VALID
# Returns: zero only when both retained long-running suites complete
# State Effects: delegated suites create only their documented fresh temporary state
# Idempotency: repeated runs preserve tracked state and semantic observations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
sh "$root/bin/run-living-test-tier.sh" run extended-heavy
printf 'CORE_V1_EXTENDED_HEAVY_VALID\n'
