#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive semantic grouping without collapsing Receipt occurrences
# Globals: none
# Arguments: none
# Outputs: deterministic semantic-group membership TSV
# Returns: zero on complete frozen-fixture processing
# State Effects: reads frozen fixtures without modifying them
# Idempotency: repeated execution produces identical grouping rows
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-semantic-groups.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
sh "$root/bin/receipt-inventory.sh" >"$tmp/receipts.tsv"
awk -F '\t' '
  BEGIN{OFS="\t"}
  FILENAME==ARGV[1]&&FNR>1&&NF{wanted[$7]=1;next}
  !($3 in wanted){next}
  $2=="receipt_scalar"{
    rid=$3;definition[rid]=$5;semantics[rid]=$6;sub(/^semantics=/,"",semantics[rid]);revision[rid]=$7;sub(/^validator=/,"",revision[rid]);
    n=split($10,parts,/;/);result[rid]=parts[2];sub(/^result=/,"",result[rid]);seen[rid]=1
  }
  $2=="receipt_finding"{finding[$3]=$5}
  END{
    for(rid in seen){key=definition[rid]"|"semantics[rid]"|"revision[rid]"|"result[rid]"|"finding[rid];count[key]++;ids[key]=(ids[key]==""?rid:ids[key]","rid)}
    for(key in count)print key,count[key],ids[key]
  }
' "$root/fixtures/validation-events.tsv" "$tmp/receipts.tsv" | while IFS='	' read -r key count ids; do
    sorted_ids=$(printf '%s\n' "$ids" | tr ',' '\n' | LC_ALL=C sort | paste -sd, -)
    printf '%s\t%s\t%s\n' "$key" "$count" "$sorted_ids"
  done | LC_ALL=C sort >"$tmp/groups.tsv"
printf 'group_key\toccurrences\treceipt_ids\n'
awk '1' "$tmp/groups.tsv"
printf '\n'
