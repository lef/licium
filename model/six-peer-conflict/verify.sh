#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: run two fresh scenarios and compare all reports with frozen expected TSV
# Globals: none
# Arguments: none
# Outputs: per-report PASS markers and E74_E80_VERIFY_VALID
# Returns: zero only when expected and fresh-run determinism both hold
# State Effects: creates and removes two temporary scenario workspaces
# Idempotency: repeated runs leave the tracked repository unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM

"$project_root/bin/scenario.sh" "$work/run-a" >/dev/null
"$project_root/bin/scenario.sh" "$work/run-b" >/dev/null

for _expected in "$project_root"/expected/*.tsv; do
    _name=$(basename "$_expected")
    cmp "$_expected" "$work/run-a/reports/$_name" || {
        printf '%s: %s\n' E74_E80_EXPECTED_MISMATCH "$_name" >&2; exit 1;
    }
    cmp "$work/run-a/reports/$_name" "$work/run-b/reports/$_name" || {
        printf '%s: %s\n' E74_E80_FRESH_RUN_DRIFT "$_name" >&2; exit 1;
    }
    printf 'PASS\t%s\n' "$_name"
done

printf '%s\n' E74_E80_VERIFY_VALID
