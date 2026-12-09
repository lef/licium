#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: compare independent SQLite and POSIX eligibility evaluations
# Globals: inherited evaluator inputs may select explicit fixture relations
# Arguments: fresh agreement work directory
# Outputs: deterministic agreement summary TSV
# Returns: zero only when both evaluators agree on every row
# State Effects: creates evaluator outputs under the work directory
# Idempotency: a fresh work directory yields the same agreement relation
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
work=${1:?work required}
mkdir -p "$work"
for executor in sqlite posix; do
  sh "$root/bin/eligibility-$executor.sh" >"$work/$executor.tsv"
  sh "$root/bin/eligibility-$executor.sh" audit >"$work/$executor-audit.tsv"
  awk 'NF{print}' "$work/$executor.tsv" >"$work/$executor.normalized"
  awk 'NF{print}' "$work/$executor-audit.tsv" >"$work/$executor-audit.normalized"
done
cmp "$work/sqlite.normalized" "$work/posix.normalized"
cmp "$work/sqlite-audit.normalized" "$work/posix-audit.normalized"
printf 'executor\trows\teligible\trejected_or_retained_eligible\n'
for executor in sqlite posix; do
  rows=$(awk -F '\t' 'FNR>1&&NF{n++}END{print n+0}' "$work/$executor.tsv")
  eligible=$(awk -F '\t' 'FNR>1&&$3=="eligible"{n++}END{print n+0}' "$work/$executor.tsv")
  bad=$(awk -F '\t' 'FNR>1&&$3=="eligible"{n++}END{print n+0}' "$work/$executor-audit.tsv")
  printf '%s\t%s\t%s\t%s\n' "$executor" "$rows" "$eligible" "$bad"
done
printf '\n'
