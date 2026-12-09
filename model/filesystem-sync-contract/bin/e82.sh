#!/bin/sh
# shellcheck shell=sh
# shellcheck disable=SC2154
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: exercise interrupted incremental transfer, restart, resume, and replay
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E82 report
# Returns: zero only when accepted prefix survives and replay is idempotent
# State Effects: creates isolated peers, cuts, and a persistent session
# Idempotency: a fresh workspace yields the same report
set -eu

SYNC_PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
export SYNC_PROJECT_ROOT
# shellcheck source=../lib/common.sh
. "$SYNC_PROJECT_ROOT/lib/common.sh"
work="$1"
report="$2"
mkdir -p "$work"
init_peer "$work/C" sqlite
init_peer "$work/D" flatfile
printf '%s\n' \
    'e82-1	fact	alice	one	1	line-1	-	-	-	-' \
    'e82-2	fact	alice	two	2	line-2	-	-	-	-' \
    'e82-3	fact	alice	three	3	line-3	-	-	-	-' >"$work/source.tsv"
put_bundle "$work/C" "$work/source.tsv"
capture_cut "$work/C" "$work/cut-c" cut-c
capture_cut "$work/D" "$work/cut-d" cut-d
plan_session "$work/cut-c" "$work/cut-d" "$work/session" C D
transfer_session "$work/session" "$work/D" 1 normal
"$sync_command" status "$work/session" |
    awk -F '\t' '{ print "interrupted\t" $2 "\t" $3 "\t" $5 "\t" $6 "\t" $1 }' >"$work/report.tsv"
# Simulate the exact next Object arriving through another peer/session before
# this session resumes. Resume must accept the replay without amplification.
awk -F '\t' '$1=="e82-2" { print }' "$work/source.tsv" >"$work/early.tsv"
put_bundle "$work/D" "$work/early.tsv"
transfer_session "$work/session" "$work/D" all reverse
"$sync_command" status "$work/session" |
    awk -F '\t' '{ print "resumed\t" $2 "\t" $3 "\t" $5 "\t" $6 "\t" $1 }' >>"$work/report.tsv"
transfer_session "$work/session" "$work/D" all normal
"$sync_command" status "$work/session" |
    awk -F '\t' '{ print "replayed\t" $2 "\t" $3 "\t" $5 "\t" $6 "\t" $1 }' >>"$work/report.tsv"
[ "$(peer_count "$work/D")" -eq 5 ] || { printf '%s\n' SYNC_DUPLICATE_AMPLIFICATION >&2; exit 1; }
peer_export "$work/D" | awk -F '\t' '$1 ~ /^e82-/ { print $1 }' >"$work/final.ids"
printf '%s\n' e82-1 e82-2 e82-3 | cmp - "$work/final.ids" || {
    printf '%s\n' SYNC_DUPLICATE_AMPLIFICATION >&2
    exit 1
}
LC_ALL=C sort "$work/report.tsv" >"$report"
