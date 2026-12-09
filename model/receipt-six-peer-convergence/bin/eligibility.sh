#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: expose the primary POSIX eligibility relation
# Globals: evaluator globals are forwarded to eligibility-posix.sh
# Arguments: optional evaluator mode
# Outputs: deterministic request-placement eligibility TSV
# Returns: the delegated evaluator status
# State Effects: delegates temporary state to eligibility-posix.sh
# Idempotency: repeated execution over the same relations produces identical rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-eligibility.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/eligibility-agreement.sh" "$tmp/agreement" >"$tmp/agreement.tsv"
awk 'NF{print}' "$tmp/agreement/posix.tsv"
printf '\n'
