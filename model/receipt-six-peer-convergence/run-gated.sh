#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/resource-guard.md
# Description: select a guarded quick, behavior, or regression gate
# Globals: E140_GUARD_* variables may override documented resource limits
# Arguments: optional quick, behavior, or regressions mode
# Outputs: selected gate and resource-guard markers
# Returns: zero only when the selected guarded gate succeeds
# State Effects: creates and normally removes one temporary guard work directory
# Idempotency: repeated runs create fresh work and preserve tracked state
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
mode=${1:-quick}
case "$mode" in
    quick) target="$root/verify-quick.sh"; default_timeout=120; default_tmp=262144; default_tasks=48 ;;
    behavior) target="$root/verify-behavior.sh"; default_timeout=1200; default_tmp=1048576; default_tasks=96 ;;
    regressions) target="$root/verify-regressions.sh"; default_timeout=1800; default_tmp=2097152; default_tasks=96 ;;
    *) printf 'E140_GATE_MODE_INVALID: %s\n' "$mode" >&2; exit 64 ;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e140-guard-$mode.XXXXXX")
cleanup=1
trap 'if [ "$cleanup" -eq 1 ]; then rm -rf "$work"; fi' EXIT HUP INT TERM
E140_GUARD_TIMEOUT_SECONDS=${E140_GUARD_TIMEOUT_SECONDS:-$default_timeout} E140_GUARD_MAX_TMP_KB=${E140_GUARD_MAX_TMP_KB:-$default_tmp} E140_GUARD_MAX_TASKS=${E140_GUARD_MAX_TASKS:-$default_tasks} sh "$root/resource-guard.sh" "$work" sh "$target" || {
    status=$?
    cleanup=0
    printf 'E140_GUARD_ARTIFACT_RETAINED\t%s\n' "$work" >&2
    exit "$status"
}
printf 'E140_GATE_VALID\tmode=%s\n' "$mode"
