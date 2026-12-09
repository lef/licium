#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: porcelain
# SPEC: specs/scenario.md
# Description: compare normal and reverse fresh Sync scenarios with frozen expected TSV
# Globals: none
# Arguments: none
# Outputs: per-report PASS markers followed by E81_E87_VERIFY_VALID
# Returns: zero only when expected and schedule-independent outputs match
# State Effects: creates and removes two isolated scenario workspaces
# Idempotency: repeated runs leave tracked and caller state unchanged
set -eu

project_root=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$project_root/bin/scenario.sh" "$work/normal" normal >/dev/null
"$project_root/bin/scenario.sh" "$work/reverse" reverse >/dev/null

for _verify_expected in "$project_root"/expected/*.tsv; do
    _verify_name=$(basename "$_verify_expected")
    cmp "$_verify_expected" "$work/normal/reports/$_verify_name" || {
        printf '%s: %s\n' E81_E87_EXPECTED_MISMATCH "$_verify_name" >&2; exit 1;
    }
    cmp "$work/normal/reports/$_verify_name" "$work/reverse/reports/$_verify_name" || {
        printf '%s: %s\n' E81_E87_SCHEDULE_DRIFT "$_verify_name" >&2; exit 1;
    }
    printf 'PASS\t%s\n' "$_verify_name"
done
printf '%s\n' E81_E87_VERIFY_VALID
