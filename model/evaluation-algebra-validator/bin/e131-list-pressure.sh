#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: observe projection collisions across three List candidates
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
input=$root/fixtures/list-sequences.tsv
project() {
  representation=$1 scenario=$2 variant=$3 output=$4
  case $representation in
    no-list) awk -F '\t' -v s="$scenario" -v v="$variant" '$1==s&&$2==v{print $5}' "$input" | LC_ALL=C sort -u > "$output" ;;
    typed-sequence) awk -F '\t' -v s="$scenario" -v v="$variant" '$1==s&&$2==v{print $4 "\t" $5}' "$input" | LC_ALL=C sort > "$output" ;;
    sequence-graph) awk -F '\t' -v s="$scenario" -v v="$variant" '$1==s&&$2==v{print $3 "\t" $4 "\t" $5 "\t" $6 "\t" $7}' "$input" | LC_ALL=C sort > "$output" ;;
  esac
}
compare_pair() {
  scenario=$1 left=$2 right=$3 representation=$4
  project "$representation" "$scenario" "$left" "$tmp/l"
  project "$representation" "$scenario" "$right" "$tmp/r"
  if cmp -s "$tmp/l" "$tmp/r"; then printf '%s\t%s\tcollision\n' "$scenario" "$representation"; else printf '%s\t%s\tdistinct\n' "$scenario" "$representation"; fi
}
for r in no-list typed-sequence sequence-graph; do compare_pair order ab ba "$r"; compare_pair duplicate one two "$r"; compare_pair provenance left right "$r"; done
for r in no-list typed-sequence sequence-graph; do
  project "$r" concurrent left "$tmp/l"
  project "$r" concurrent right "$tmp/r"
  cmp -s "$tmp/l" "$tmp/r" && { printf 'concurrent branches collapsed: %s\n' "$r" >&2; exit 1; }
done
printf '%s\n' 'concurrent	no-list	merge-obligation-hidden' 'concurrent	typed-sequence	divergent-sequences-merge-unresolved' 'concurrent	sequence-graph	fork-observed-merge-unresolved'
