#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: expose the frozen validation occurrence ledger
# Globals: none
# Arguments: none
# Outputs: deterministic validation-event TSV
# Returns: zero when the frozen ledger can be read
# State Effects: reads frozen fixtures without modifying them
# Idempotency: repeated execution produces identical ledger rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-ledger.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/validator-agreement.sh" "$tmp/validators" >"$tmp/agreement.tsv"
awk 'NF{print}' "$tmp/validators/posix.tsv"
printf '\n'
