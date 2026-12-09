#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/testing.md
# Description: run one bounded public-candidate gate through the existing owned-session resource guard
# Globals: E140_GUARD_* tune only documented guard thresholds
# Arguments: MODE where MODE is static, quick, integration, or all
# Outputs: delegated and guard markers followed by E156_E164_GATED_VALID
# Returns: delegated status or resource-guard status
# State Effects: creates one retained guard artifact under TMPDIR
# Idempotency: each invocation creates a new isolated guard artifact
set -eu

[ "$#" -eq 1 ] || { printf 'E156_GATED_USAGE\n' >&2; exit 2; }
mode=$1
root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
case $mode in
    static) command=$root/bin/verify-static.sh ;;
    quick) command=$root/bin/verify-quick.sh ;;
    integration) command=$root/bin/verify-integration.sh ;;
    all) command=$root/verify-all.sh ;;
    *) printf 'E156_GATED_MODE_INVALID: %s\n' "$mode" >&2; exit 2 ;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e156-guard-$mode.XXXXXX")
sh "$repo/model/receipt-six-peer-convergence/resource-guard.sh" "$work" sh "$command"
printf 'E156_E164_GATED_VALID mode=%s\n' "$mode"
