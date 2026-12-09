#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: exercise inventory cuts and post-cut delta exclusion for E81
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E81 report
# Returns: zero only when post-cut Objects wait for the next cut
# State Effects: creates isolated peer, cut, and session directories
# Idempotency: a fresh workspace yields the same report
set -eu

SYNC_PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
export SYNC_PROJECT_ROOT
# shellcheck source=../lib/common.sh
. "$SYNC_PROJECT_ROOT/lib/common.sh"
work="$1"
report="$2"
mkdir -p "$work"
init_peer "$work/A" sqlite
init_peer "$work/B" flatfile

printf '%s\n' \
    'e81-a1	fact	alice	email	a@example.test	line-email	-	-	-	-' \
    'e81-ra1	root	authority	-	-	-	-	r0	e81-a1,g0	-' >"$work/a1.tsv"
put_bundle "$work/A" "$work/a1.tsv"
capture_cut "$work/A" "$work/cut-a1" cut-a1

printf '%s\n' \
    'e81-a2	fact	alice	phone	+61	line-phone	-	-	-	-' \
    'e81-ra2	root	authority	-	-	-	-	e81-ra1	e81-a1,e81-a2,g0	-' >"$work/a2.tsv"
put_bundle "$work/A" "$work/a2.tsv"
capture_cut "$work/B" "$work/cut-b0" cut-b0
plan_session "$work/cut-a1" "$work/cut-b0" "$work/s1" A B
ids1=$(manifest_ids "$work/s1")
transfer_session "$work/s1" "$work/B" all normal

if peer_export "$work/B" | cut -f 1 | grep -Fqx e81-a2; then
    printf '%s\n' SYNC_POST_CUT_LEAK >&2
    exit 1
fi

capture_cut "$work/A" "$work/cut-a2" cut-a2
capture_cut "$work/B" "$work/cut-b1" cut-b1
plan_session "$work/cut-a2" "$work/cut-b1" "$work/s2" A B
ids2=$(manifest_ids "$work/s2")
transfer_session "$work/s2" "$work/B" all reverse

{
    printf 'cut-1\tA\tB\t2\t%s\n' "$ids1"
    printf 'cut-2\tA\tB\t2\t%s\n' "$ids2"
    printf '%s\n' 'post-cut	A	B	e81-a2	excluded'
} | LC_ALL=C sort >"$report"
