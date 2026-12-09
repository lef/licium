#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: bounded semantic quick gate
# SPEC: specs/contract.md
# Description:bounded semantic quick gate
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 1 ] || { printf 'E186_QUICK_USAGE\n' >&2; exit 64; }
work=$1
[ ! -e "$work" ] || { printf 'E186_QUICK_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$work"
sh "$bin/verify-inherited-evidence.sh"
sh "$bin/verify-normal.sh" "$work/normal"
sh "$bin/verify-lifecycle-artifacts.sh" "$work/normal"
sh "$bin/verify-mixed-peers.sh" "$work/mixed"
printf 'E186_E193_QUICK_VALID\n'
