#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/resource-guard.md
# Description: test normal completion and proactive owned-session termination without creating host pressure
# Globals: TMPDIR may select the temporary-file parent
# Arguments: none
# Outputs: guard child and E140_RESOURCE_GUARD_SELF_TEST_VALID markers
# Returns: zero only when success, abort, and refusal controls behave exactly
# State Effects: creates and removes temporary guard sessions and files
# Idempotency: repeated runs use fresh temporary work and preserve tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/licium-e140-guard-self.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
E140_GUARD_MAX_LOAD_X100=100000 E140_GUARD_INTERVAL_SECONDS=1 \
    sh "$root/resource-guard.sh" "$tmp/pass" sh -c 'printf "%s\n" GUARD_CHILD_OK'
set +e
E140_GUARD_MAX_LOAD_X100=100000 E140_GUARD_INTERVAL_SECONDS=1 E140_GUARD_BREACH_SAMPLES=2 \
E140_GUARD_MAX_TASKS=0 E140_GUARD_TIMEOUT_SECONDS=20 \
    sh "$root/resource-guard.sh" "$tmp/abort" sh -c 'sleep 20' >"$tmp/abort.out" 2>"$tmp/abort.err"
status=$?
set -e
[ "$status" -eq 75 ] || { printf 'E140_GUARD_SELF_ABORT_STATUS: %s\n' "$status" >&2; exit 1; }
grep -F 'E140_RESOURCE_GUARD_ABORTED' "$tmp/abort.err" >/dev/null
set +e
E140_GUARD_MAX_LOAD_X100=100000 E140_GUARD_MIN_MEM_AVAILABLE_PCT=101 \
    sh "$root/resource-guard.sh" "$tmp/refuse" sh -c 'exit 99' >"$tmp/refuse.out" 2>"$tmp/refuse.err"
status=$?
set -e
[ "$status" -eq 76 ] || { printf 'E140_GUARD_SELF_REFUSE_STATUS: %s\n' "$status" >&2; exit 1; }
grep -F 'E140_GUARD_START_REFUSED' "$tmp/refuse.err" >/dev/null
printf '%s\n' E140_RESOURCE_GUARD_SELF_TEST_VALID
