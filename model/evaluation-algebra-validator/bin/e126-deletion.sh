#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: delete each primitive and test frozen candidate coverage
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
registry=$root/fixtures/operation-registry.tsv
expected=$root/expected/e125-registry.tsv

awk -F '\t' '$2=="semantic" {count[$1]++} END {for (k in count) print k "\t" count[k]}' "$registry" |
  LC_ALL=C sort > "$tmp/counts"
while IFS="$(printf '\t')" read -r operation witness_count; do
  awk -F '\t' -v operation="$operation" '$1 != operation' "$registry" > "$tmp/mutant"
  if awk -F '\t' -v operation="$operation" '$1==operation && $2=="semantic" {found=1} END {exit !found}' "$tmp/mutant"; then
    outcome=survived
  elif awk -F '\t' -v operation="$operation" '$1==operation && $2=="semantic" && $4=="candidate" {found=1} END {exit !found}' "$expected"; then
    outcome=killed
  else
    printf 'candidate baseline missing: %s\n' "$operation" >&2
    exit 1
  fi
  printf '%s\t%s\t%s\t%s\n' "$operation" "$witness_count" "$outcome" "$(test "$witness_count" -eq 1 && printf yes || printf no)"
done < "$tmp/counts"
