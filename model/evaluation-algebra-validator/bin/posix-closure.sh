#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: independently evaluate finite positive closure with POSIX awk
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
awk -F '\t' '
FNR==NR {limit[$1]=$2; next}
{case_id[NR]=$1; src[NR]=$3; dst[NR]=$4; count[$1]++; cases[$1]=1}
END {
  for (c in cases) {
    if (count[c]>limit[c]) {print c "\tstatus\t-\t-\tresource-limit"; continue}
    delete reach
    for (n in case_id) if (case_id[n]==c) reach[src[n] SUBSEP dst[n]]=1
    changed=1
    while (changed) {
      changed=0
      for (r in reach) {
        split(r,p,SUBSEP)
        for (n in case_id) if (case_id[n]==c && p[2]==src[n]) {
          k=p[1] SUBSEP dst[n]
          if (!(k in reach)) {new[k]=1; changed=1}
        }
      }
      for (k in new) {reach[k]=1; delete new[k]}
    }
    for (r in reach) {split(r,p,SUBSEP); print c "\trelation\t" p[1] "\t" p[2] "\t-"}
    print c "\tstatus\t-\t-\tcomplete"
  }
}' "$root/fixtures/closure-limits.tsv" "$root/fixtures/closure-edges.tsv" | LC_ALL=C sort
