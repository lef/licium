#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/testing.md
# Description: run one bounded E165-E169 gate through the owned-session resource guard
# Globals: E140_GUARD_* tune only documented guard thresholds
# Arguments: MODE where MODE is quick, static, or all
# Outputs: delegated and guard markers followed by E165_E169_GATED_VALID
# Returns: delegated status or resource-guard status
# State Effects: creates one retained guard artifact under TMPDIR
# Idempotency: each invocation creates a new isolated guard artifact
set -eu

[ "$#" -eq 1 ] || { printf 'E165_GATED_USAGE\n' >&2; exit 2; }
mode=$1
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
case $mode in
    quick) command=$root/bin/verify-quick.sh ;;
    static) command=$root/bin/verify-static.sh ;;
    all) command=$root/bin/verify-all.sh ;;
    *) printf 'E165_GATED_MODE_INVALID: %s\n' "$mode" >&2; exit 2 ;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e165-guard-$mode.XXXXXX")
sh "$repo/model/receipt-six-peer-convergence/resource-guard.sh" "$work" sh "$command"
printf 'E165_E169_GATED_VALID mode=%s\n' "$mode"
