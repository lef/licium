#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: separate logical Value Conflict from Object identity failure
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E86 report
# Returns: zero only when logical variants persist and identity variant fails
# State Effects: creates isolated peers and a deliberately failed session
# Idempotency: a fresh workspace yields the same report
set -eu

SYNC_PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
export SYNC_PROJECT_ROOT
# shellcheck source=../lib/common.sh
. "$SYNC_PROJECT_ROOT/lib/common.sh"
work="$1"
report="$2"
mkdir -p "$work"
init_peer "$work/E" sqlite
init_peer "$work/F" flatfile
printf '%s\n' 'e86-collision	fact	alice	collision	local	line-local	-	-	-	-' >"$work/local.tsv"
put_bundle "$work/F" "$work/local.tsv"
printf '%s\n' \
    'e86-collision	fact	alice	collision	remote	line-remote	-	-	-	-' \
    'e86-definition	definition	-	-	-	-	-	-	-	unique-role' \
    'e86-left	fact	alice	role	admin	line-role	-	-	-	-' \
    'e86-right	fact	alice	role	revoked	line-role	-	-	-	-' \
    'e86-root	root	authority	-	-	-	-	r0	e86-definition,e86-left,e86-right,e86-safe,g0	-' \
    'e86-safe	fact	alice	safe	accepted	line-safe	-	-	-	-' >"$work/remote.tsv"
put_bundle "$work/E" "$work/remote.tsv"
capture_cut "$work/E" "$work/cut-e" cut-e
capture_cut "$work/F" "$work/cut-f" cut-f
plan_session "$work/cut-e" "$work/cut-f" "$work/session" E F
if transfer_session "$work/session" "$work/F" all reverse >"$work/out" 2>"$work/err"; then
    printf '%s\n' SYNC_OBJECT_ID_VARIANT_ACCEPTED >&2
    exit 1
fi
grep -q SYNC_OBJECT_ID_VARIANT "$work/err" || exit 1
peer_export "$work/F" >"$work/final.tsv"
awk -F '\t' '$1=="e86-collision" && $5=="local" { found=1 } END { exit found ? 0 : 1 }' \
    "$work/final.tsv" || exit 1
_e86_conflicts=$(awk -F '\t' '
    $1=="e86-definition" && $10=="unique-role" { definition=1 }
    $1=="e86-root" && $9 ~ /e86-definition/ && $9 ~ /e86-left/ && $9 ~ /e86-right/ { root=1 }
    $1 ~ /^e86-(left|right)$/ && $3=="alice" && $4=="role" { value[$5]=1 }
    END { for (v in value) n++; print definition && root ? n+0 : 0 }
' "$work/final.tsv")
[ "$_e86_conflicts" -eq 2 ] || exit 1
awk -F '\t' '$1=="e86-safe" { found=1 } END { exit found ? 0 : 1 }' "$work/final.tsv" || exit 1
{
    printf '%s\n' 'identity-variant	e86-collision	failed	local-preserved'
    printf 'logical-conflict\trole\t%s\tconflict-derived\n' "$_e86_conflicts"
    printf '%s\n' 'valid-prefix	e86-safe	retained	before-failure'
} | LC_ALL=C sort >"$report"
