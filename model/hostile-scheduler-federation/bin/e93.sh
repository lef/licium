#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: preserve concurrent Publications and reduce only through explicit merge ancestry
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
work=$1 report=$2; mkdir -p "$work/peers"
init_peer "$work/peers/A" sqlite; init_peer "$work/peers/B" flatfile
"$backend" ingest "$work/peers/A" "$root/fixtures/head-a.tsv"
"$backend" ingest "$work/peers/B" "$root/fixtures/head-b.tsv"
sync_once "$work" ab A B all reverse; sync_once "$work" ba B A all normal
"$backend" export "$work/peers/A" >"$work/union.tsv"
[ "$(awk -F '\t' '$2=="publication" && ($7=="root-a" || $7=="root-b") { n++ } END { print n+0 }' "$work/union.tsv")" -eq 2 ]
[ "$(awk -F '\t' '$2=="publication" && $7 ~ /^root-[ab]$/ { head[$7]=1 } END { for (x in head) n++; print n+0 }' "$work/union.tsv")" -eq 2 ]
[ "$(awk -F '\t' '$2=="fact" && $3=="alice" && $4=="role" { v[$5]=1 } END { for (x in v) n++; print n+0 }' "$work/union.tsv")" -eq 2 ]
printf '%s\n' \
 'arbitrary-winner	implicit	forbidden' \
 'concurrent-heads	rejoin	preserved' \
 'definition-evaluation	multi-head	typed-conflict' >"$report"
"$backend" ingest "$work/peers/A" "$root/fixtures/merge.tsv"
sync_once "$work" merge A B all normal
"$backend" export "$work/peers/B" >"$work/merged.tsv"
awk -F '\t' '$1=="root-merge" && $8=="root-a,root-b" { merge=1 } $1=="pub-merge" && $7=="root-merge" { publication=1 } END { exit merge && publication ? 0 : 1 }' "$work/merged.tsv"
[ "$(awk -F '\t' '
 $2=="publication" { published[$7]=1 }
 $2=="root" { parents[$1]=$8 }
 END {
   for (root in published) { n=split(parents[root], p, ","); for (i=1;i<=n;i++) if (p[i] in published) ancestor[p[i]]=1 }
   for (root in published) if (!(root in ancestor)) heads++
   print heads+0
 }' "$work/merged.tsv")" -eq 1 ]
printf 'explicit-merge\tancestry\tsingle-head\n' >>"$report"
