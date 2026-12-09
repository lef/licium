#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact retained E170-E177 living-test leaf
# SPEC: specs/contract.md
# Description:exact retained E170-E177 living-test leaf
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E170_RETAINED_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH='' cd -- "$bin/../../.." && pwd)
sh "$repo/model/semantic-composition-audit/bin/verify-all.sh"
printf 'E170_E177_RETAINED_VALID\n'
