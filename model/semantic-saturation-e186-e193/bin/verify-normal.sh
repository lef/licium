#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: independent normal-oracle and backend-parity verifier
# SPEC: specs/contract.md
# Description:independent normal-oracle and backend-parity verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 1 ] || { printf 'E186_NORMAL_USAGE\n' >&2; exit 64; }
work=$1
[ ! -e "$work" ] || { printf 'E186_NORMAL_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
mkdir -p "$work"
sh "$bin/evaluate-posix.sh" "$work/posix"
sh "$bin/evaluate-sqlite.sh" "$work/sqlite"
reports='e187-observation.tsv e188-headsets.tsv e188-publication-trace.tsv e189-cache.tsv e189-capability.tsv e190-algebra.tsv e190-post-merge.tsv e190-sequence.tsv e191-layering.tsv e191-peer-state.tsv e191-delivery-trace.tsv e192-restart.tsv e192-attempt-idempotency.tsv e192-archive-replay.tsv'
count=0
for report in $reports; do
    sh "$bin/assert.sh" "$component/expected/$report" "$work/posix/$report"
    sh "$bin/assert.sh" "$component/expected/$report" "$work/sqlite/$report"
    sh "$bin/assert.sh" "$work/posix/$report" "$work/sqlite/$report"
    count=$((count + 1))
done
sh "$bin/verify-renaming.sh" "$work/posix" "$work/sqlite" "$work/renaming"
printf 'E186_E193_NORMAL_VALID reports=%s backends=2 rename_gate=1\n' "$count"
