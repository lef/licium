#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: specs/testing.md
# Description: execute one Core v1 tier inside the existing owned-session resource guard
# Globals: E140_GUARD variables configure the reused guard contract
# Arguments: quick, static, integration, extended, extended-heavy, or all
# Outputs: selected gate output and owned-session remaining-zero marker
# Returns: selected gate status or guarded refusal/abort status
# State Effects: creates one guard work directory; a failed run retains it for diagnosis
# Idempotency: every invocation uses a fresh guarded session
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
guard_root="$root/../receipt-six-peer-convergence"
mode=${1:-quick}
case $mode in
    quick) target="$root/verify-quick.sh"; timeout=300; tmp=524288; tasks=64 ;;
    static) target="$root/verify-static.sh"; timeout=300; tmp=524288; tasks=64 ;;
    integration) target="$root/verify-integration.sh"; timeout=1800; tmp=1048576; tasks=96 ;;
    extended) target="$root/verify-extended.sh"; timeout=2400; tmp=2097152; tasks=96 ;;
    extended-heavy) target="$root/verify-extended-heavy.sh"; timeout=14400; tmp=4194304; tasks=96 ;;
    all) target="$root/verify-all.sh"; timeout=18000; tmp=5242880; tasks=96 ;;
    *) printf 'CORE_V1_GATE_MODE_INVALID: %s\n' "$mode" >&2; exit 64;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-core-v1-guard-${mode}.XXXXXX")
cleanup=1
trap 'if [ "$cleanup" -eq 1 ]; then chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"; fi' EXIT HUP INT TERM
E140_GUARD_TIMEOUT_SECONDS=$timeout E140_GUARD_MAX_TMP_KB=$tmp E140_GUARD_MAX_TASKS=$tasks \
    sh "$guard_root/resource-guard.sh" "$work" sh "$target" || {
        status=$?; cleanup=0
        printf 'CORE_V1_GUARD_ARTIFACT_RETAINED\t%s\n' "$work" >&2
        exit "$status"
    }
printf 'CORE_V1_GATED_VALID\tmode=%s\n' "$mode"
