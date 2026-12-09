#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: compare bidirectional multi-writer Sync execution orders
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E83 report
# Returns: zero only when both local writes survive both execution orders
# State Effects: creates two isolated two-peer variants
# Idempotency: a fresh workspace yields the same report
set -eu

SYNC_PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
export SYNC_PROJECT_ROOT
# shellcheck source=../lib/common.sh
. "$SYNC_PROJECT_ROOT/lib/common.sh"
work="$1"
report="$2"
mkdir -p "$work"

run_variant() {
    _e83_name="$1"
    _e83_dir="$work/$_e83_name"
    init_peer "$_e83_dir/A" sqlite
    init_peer "$_e83_dir/B" flatfile
    printf '%s\n' 'e83-a	fact	alice	local-a	A	line-a	-	-	-	-' >"$_e83_dir/a.tsv"
    printf '%s\n' 'e83-b	fact	alice	local-b	B	line-b	-	-	-	-' >"$_e83_dir/b.tsv"
    put_bundle "$_e83_dir/A" "$_e83_dir/a.tsv"
    put_bundle "$_e83_dir/B" "$_e83_dir/b.tsv"
    capture_cut "$_e83_dir/A" "$_e83_dir/cut-a" cut-a
    capture_cut "$_e83_dir/B" "$_e83_dir/cut-b" cut-b
    plan_session "$_e83_dir/cut-a" "$_e83_dir/cut-b" "$_e83_dir/ab" A B
    plan_session "$_e83_dir/cut-b" "$_e83_dir/cut-a" "$_e83_dir/ba" B A
    if [ "$_e83_name" = a-first ]; then
        transfer_session "$_e83_dir/ab" "$_e83_dir/B" all normal
        transfer_session "$_e83_dir/ba" "$_e83_dir/A" all reverse
    else
        transfer_session "$_e83_dir/ba" "$_e83_dir/A" all reverse
        transfer_session "$_e83_dir/ab" "$_e83_dir/B" all normal
    fi
    for _e83_peer in A B; do
        _e83_ids=$(peer_export "$_e83_dir/$_e83_peer" | awk -F '\t' '$1 ~ /^e83-/ { print $1 }' | paste -sd, -)
        printf '%s\t%s\t%s\t%s\n' "$_e83_name" "$_e83_peer" \
            "$(peer_count "$_e83_dir/$_e83_peer")" "$_e83_ids"
    done
}

{
    run_variant a-first
    run_variant b-first
} | LC_ALL=C sort >"$report"
