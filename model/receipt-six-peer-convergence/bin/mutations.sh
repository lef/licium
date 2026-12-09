#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: kill RV01-RV24 using dedicated illegal-observation detectors
# Globals: TMPDIR may select delegated temporary state
# Arguments: baseline reports directory
# Outputs: the frozen RV01-RV24 marker relation
# Returns: zero only when every dedicated mutant is killed by its exact detector
# State Effects: delegates isolated temporary state to mutant-case.sh
# Idempotency: repeated execution against the same baseline reports yields identical markers
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
reports=${1:?reports required}
printf 'id\tmarker\n'
awk -F '\t' 'NR>1 && NF {print $1 "\t" $2}' "$root/expected/mutants.tsv" |
while IFS='	' read -r id marker; do
    row=$(sh "$root/bin/mutant-case.sh" "$id" "$reports" "$marker")
    expected_row=$(printf '%s\t%s' "$id" "$marker")
    [ "$row" = "$expected_row" ] || { printf '%s\n' E147_DETECTOR_WRONG_CASE >&2; exit 1; }
    printf '%s\n' "$row"
done
printf '\n'
