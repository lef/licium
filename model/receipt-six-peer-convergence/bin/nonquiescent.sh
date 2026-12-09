#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: exercise the bounded one-round NONQUIESCENT negative control
# Globals: E140_MAX_ROUNDS is set for the delegated schedule execution
# Arguments: fresh control work directory
# Outputs: deterministic typed nonquiescent control TSV
# Returns: zero only when the insufficient bound fails with the expected identity
# State Effects: creates bounded schedule state under the work directory
# Idempotency: a fresh work directory yields the same control relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
work=${1:?work required}
mkdir -p "$work"
set +e
E140_MAX_ROUNDS=4 sh "$root/bin/schedules.sh" "$work/cases" >"$work/out" 2>"$work/err"
status=$?
set -e
[ "$status" -ne 0 ]
grep -Fx NONQUIESCENT "$work/err" >/dev/null
printf 'control\tmax_rounds\tstatus\nring-too-short\t4\tNONQUIESCENT\n\n'
