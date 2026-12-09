#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: independently separate truth statuses and negative dependency cycles with POSIX awk
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
awk -F '\t' '{if ($2=="incomplete") print $1 "\ttruth\tUnavailable\tINCOMPLETE_INPUT"; else if ($3=="false") print $1 "\ttruth\tFalseExplicit\tEXPLICIT_FALSE"; else print $1 "\ttruth\tFalseByAbsence\tCOMPLETE_ABSENCE"}' "$root/fixtures/truth-cases.tsv" > "$tmp/truth"
awk -F '\t' '
{cases[$1]=1; reach[$1 SUBSEP $2 SUBSEP $3]=($4=="negative");}
END {
 changed=1
 while(changed){changed=0; for(a in reach){split(a,x,SUBSEP); for(b in reach){split(b,y,SUBSEP); if(x[1]==y[1]&&x[3]==y[2]){k=x[1] SUBSEP x[2] SUBSEP y[3]; n=(reach[a]||reach[b]); if(!(k in reach)||n>reach[k]){add[k]=n;changed=1}}}} for(k in add){reach[k]=add[k];delete add[k]}}
 for(c in cases){bad=0; for(k in reach){split(k,x,SUBSEP); if(x[1]==c&&x[2]==x[3]&&reach[k])bad=1} print c "\tdefinition\t" (bad?"rejected":"accepted") "\t" (bad?"NEGATIVE_CYCLE":"ACCEPTED")}
}' "$root/fixtures/dependencies.tsv" > "$tmp/defs"
cat "$tmp/truth" "$tmp/defs" | LC_ALL=C sort
