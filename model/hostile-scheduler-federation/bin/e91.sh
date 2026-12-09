#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 2
# role: test
# SPEC: specs/scheduler.md
# Description: interleave stale, prefix, reverse, and duplicate sessions
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
HSF_ROOT=$root; export HSF_ROOT
# shellcheck source=../lib/common.sh
. "$root/lib/common.sh"
work=$1 report=$2; mkdir -p "$work/peers" "$work/cuts" "$work/sessions"
init_peer "$work/peers/A" sqlite; init_peer "$work/peers/B" flatfile; init_peer "$work/peers/C" sqlite
"$backend" ingest "$work/peers/A" "$root/fixtures/a.tsv"
"$sync" cut "$work/peers/A" "$work/cuts/stale-s" stale-s
"$sync" cut "$work/peers/B" "$work/cuts/stale-r" stale-r
"$backend" ingest "$work/peers/A" "$root/fixtures/b.tsv"
"$sync" plan "$work/cuts/stale-s" "$work/cuts/stale-r" "$work/sessions/stale" A B
"$sync" transfer "$work/sessions/stale" "$work/peers/B" all normal
! "$backend" export "$work/peers/B" | cut -f1 | grep -Fx fb >/dev/null
sync_once "$work" fresh A B 1 reverse
"$sync" transfer "$work/sessions/fresh" "$work/peers/B" all reverse
before=$("$backend" count "$work/peers/B")
"$sync" transfer "$work/sessions/fresh" "$work/peers/B" all normal
[ "$("$backend" count "$work/peers/B")" -eq "$before" ]
"$backend" ingest "$work/peers/C" "$root/fixtures/c.tsv"
sync_once "$work" ca C A all normal; sync_once "$work" bc B C all reverse
sync_once "$work" ab A B all normal; sync_once "$work" ca2 C A all reverse
sync_once "$work" bc2 B C all normal; assert_equal_inventory "$work"
printf '%s\n' \
 'duplicate-delivery	object-count	unchanged' \
 'interleaved-sessions	fair-drain	converged' \
 'reverse-prefix	resume	complete' \
 'stale-cut	new-object	next-session' >"$report"
