#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/scenario.md
# Description: exercise Root closure and stored Publication non-acceptance ordering
# Globals: none
# Arguments: WORKSPACE REPORT
# Outputs: writes the normalized E85 report
# Returns: zero only when incomplete Root remains unavailable
# State Effects: creates isolated peers, cuts, and one incremental session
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
    'e85-attestation	attestation	authority	-	-	-	e85-publication	-	-	-' \
    'e85-member	fact	alice	secret	selected	line-secret	-	-	-	-' \
    'e85-publication	publication	authority	-	-	-	e85-r	-	-	-' \
    'e85-r	root	authority	-	-	-	-	r0	e85-member,g0	-' >"$work/source.tsv"
put_bundle "$work/A" "$work/source.tsv"
capture_cut "$work/A" "$work/cut-a" cut-a
capture_cut "$work/B" "$work/cut-b" cut-b
plan_session "$work/cut-a" "$work/cut-b" "$work/session" A B
evaluate="$SYNC_PROJECT_ROOT/bin/evaluate.sh"
printf '' >"$work/accepted-heads.tsv"

transfer_session "$work/session" "$work/B" 2 reverse
if "$evaluate" root-view "$work/B" e85-r >"$work/partial.view" 2>"$work/partial.err"; then
    printf '%s\n' SYNC_PARTIAL_ROOT_VISIBLE >&2
    exit 1
fi
[ ! -s "$work/partial.view" ] || { printf '%s\n' SYNC_PARTIAL_ROOT_VISIBLE >&2; exit 1; }
grep -q SYNC_ROOT_UNAVAILABLE "$work/partial.err" || exit 1
_e85_publication=$("$evaluate" publication-status "$work/B" e85-publication "$work/accepted-heads.tsv")
printf '%s\n' 'partial	e85-r	unavailable	publication-stored-not-accepted' >"$work/report.tsv"
transfer_session "$work/session" "$work/B" all normal
"$evaluate" root-view "$work/B" e85-r >"$work/complete.view"
grep -q '^e85-member.*selected$' "$work/complete.view" || exit 1
[ "$_e85_publication" = stored-not-accepted ] || exit 1
[ ! -s "$work/accepted-heads.tsv" ] || { printf '%s\n' SYNC_PUBLICATION_AUTO_ACCEPTED >&2; exit 1; }
printf '%s\n' 'complete	e85-r	complete	publication-stored-not-accepted' >>"$work/report.tsv"
LC_ALL=C sort "$work/report.tsv" >"$report"
