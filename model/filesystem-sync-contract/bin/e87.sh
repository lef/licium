#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: exercise normalized Sync receipt states and claim boundaries
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E87 report
# Returns: zero only when restart preserves receipt and inventory
# State Effects: creates isolated peers, cuts, and one persistent session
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
    'e87-1	fact	alice	receipt	one	line-one	-	-	-	-' \
    'e87-2	fact	alice	receipt	two	line-two	-	-	-	-' >"$work/source.tsv"
put_bundle "$work/A" "$work/source.tsv"
capture_cut "$work/A" "$work/cut-a" cut-a
capture_cut "$work/B" "$work/cut-b" cut-b
plan_session "$work/cut-a" "$work/cut-b" "$work/session" A B
"$sync_command" status "$work/session" | cut -f 1-6 >"$work/planned"
transfer_session "$work/session" "$work/B" 1 normal
"$sync_command" status "$work/session" | cut -f 1-6 >"$work/partial"
transfer_session "$work/session" "$work/B" all reverse
"$sync_command" status "$work/session" | cut -f 1-6 >"$work/complete"
peer_export "$work/B" >"$work/before-restart.tsv"
"$sync_command" status "$work/session" | cut -f 1-6 >"$work/restart"
peer_export "$work/B" >"$work/after-restart.tsv"
cmp "$work/before-restart.tsv" "$work/after-restart.tsv" || {
    printf '%s\n' SYNC_RESTART_DRIFT >&2
    exit 1
}
awk -F '\t' '$2=="receipt" { found=1 } END { exit found ? 1 : 0 }' \
    "$work/after-restart.tsv" || { printf '%s\n' SYNC_RECEIPT_OVERCLAIM >&2; exit 1; }
{
    printf '%s\n' 'claims	A	B	-	-	-	retention-trust-head-unclaimed'
    awk -F '\t' '{ print "planned\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 "\t" $1 }' "$work/planned"
    awk -F '\t' '{ print "partial\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 "\t" $1 }' "$work/partial"
    awk -F '\t' '{ print "complete\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 "\t" $1 }' "$work/complete"
    awk -F '\t' '{ print "restart\t" $2 "\t" $3 "\t" $4 "\t" $5 "\t" $6 "\t" $1 }' "$work/restart"
} | LC_ALL=C sort >"$report"
