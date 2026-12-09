#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: compare independent SQLite and POSIX validation executors
# Globals: none
# Arguments: fresh validator-agreement work directory
# Outputs: deterministic per-executor count relation
# Returns: zero only when both executors produce identical validation rows
# State Effects: creates executor outputs under the work directory
# Idempotency: a fresh work directory yields the same agreement relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
work=${1:?work required}
mkdir -p "$work"
sh "$root/bin/validate-posix.sh" >"$work/posix.tsv"
sh "$root/bin/validate-sqlite.sh" >"$work/sqlite.tsv"
awk 'NF{print}' "$work/posix.tsv" >"$work/posix.normalized"
awk 'NF{print}' "$work/sqlite.tsv" >"$work/sqlite.normalized"
cmp "$work/posix.normalized" "$work/sqlite.normalized"
printf 'executor\trows\taccepted\tretained\trejected\n'
for executor in sqlite posix; do
    awk -F '\t' -v e="$executor" 'FNR>1 && NF {n++; c[$8]++} END {print e "\t" n "\t" c["accepted"]+0 "\t" c["retained"]+0 "\t" c["rejected"]+0}' "$work/$executor.tsv"
done
printf '\n'
