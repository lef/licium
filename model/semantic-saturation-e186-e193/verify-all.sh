#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: complete E186-E193 finite-batch aggregate
# SPEC: specs/contract.md
# Description:complete E186-E193 finite-batch aggregate
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_ALL_USAGE\n' >&2; exit 64; }
component=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
bin=$component/bin
work=$(mktemp -d)
trap 'find "$work" -depth -delete 2>/dev/null || true' EXIT HUP INT TERM
sh "$bin/verify-static.sh"
sh "$bin/verify-quick.sh" "$work/quick"
sh "$bin/verify-protocol-integration.sh" "$work/protocol"
sh "$bin/verify-living-inventory.sh" "$work/living"
sh "$bin/verify-cold-start.sh" "$work/cold"
sh "$bin/verify-mutations.sh" "$work/mutations"
sh "$bin/run-gated.sh" "$work/long-state" "$work/long-first"
sh "$bin/run-gated.sh" "$work/long-state" "$work/long-resume"
grep -Fxq "executed$(printf '\t')0" "$work/long-state/run-receipt.tsv"
grep -Fxq "executor_invocations$(printf '\t')0" "$work/long-state/run-receipt.tsv"
printf 'E186_E193_ALL_VALID fields=62 mutations=46 living=19 cold_runtime=2 resume_invocations=0\n'
