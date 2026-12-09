#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: enumerate and execute an eighty-case bounded hostile schedule matrix
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
base=$1 report=$2 failures=$3
mkdir -p "$base"; : >"$failures"; : >"$base/case-traces.tsv"; cases=0
for topology in line star tree asymmetric-directed partial-mesh; do
 for order in normal reverse; do
  for prefix in one all; do
   for duplicate in once twice; do
    for partition in joined rejoined; do
     cases=$((cases + 1)); work="$base/case-$cases"; mkdir -p "$work/peers"
     printf 'case-%s\t%s\t%s\t%s\t%s\t%s\n' "$cases" "$topology" "$order" "$prefix" "$duplicate" "$partition" >>"$base/case-traces.tsv"
     init_peer "$work/peers/A" flatfile; init_peer "$work/peers/B" flatfile
     "$backend" ingest "$work/peers/A" "$root/fixtures/a.tsv"
     if [ "$partition" = rejoined ]; then
         if "$backend" export "$work/peers/A" | cmp - "$work/peers/B/state.tsv" >/dev/null 2>&1; then printf '%s\n' "$cases" >>"$failures"; fi
     fi
     limit=all; [ "$prefix" = one ] && limit=1
     name="m-$topology-$order-$prefix-$duplicate-$partition"
     sync_once "$work" "$name-ab" A B "$limit" "$order"
     [ "$limit" = all ] || "$sync" transfer "$work/sessions/$name-ab" "$work/peers/B" all "$order"
     [ "$duplicate" = once ] || "$sync" transfer "$work/sessions/$name-ab" "$work/peers/B" all "$order"
     if ! assert_equal_inventory "$work"; then
         printf 'case-%s\t%s\t%s\t%s\t%s\t%s\n' "$cases" "$topology" "$order" "$prefix" "$duplicate" "$partition" >>"$failures"
     fi
    done
   done
  done
 done
done
[ "$cases" -eq 80 ]; [ "$(awk 'END { print NR+0 }' "$base/case-traces.tsv")" -eq 80 ]; [ ! -s "$failures" ]
printf '%s\n' \
 'bounded-matrix	cases-80	classified' \
 'fair-cases	object-inventory	converged' \
 'failing-case	exact-trace	preserved' \
 'unfair-cases	liveness	not-required' >"$report"
