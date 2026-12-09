#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: validate and summarize the exact operation registry
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$root/../.." && pwd)
registry=$root/fixtures/operation-registry.tsv
while IFS="$(printf '\t')" read -r operation class experiment artifact meaning; do
  test -n "$operation" && test -n "$class" && test -n "$experiment" && test -n "$meaning"
  test -f "$repo/$artifact" || { printf 'missing artifact: %s\n' "$artifact" >&2; exit 1; }
done < "$registry"
awk -F '\t' '{k=$1 SUBSEP $2; count[k]++} END {for (k in count) {split(k,a,SUBSEP); status=(a[2]=="semantic"?"candidate":"excluded"); print a[1] "\t" a[2] "\t" count[k] "\t" status}}' "$registry" | LC_ALL=C sort
