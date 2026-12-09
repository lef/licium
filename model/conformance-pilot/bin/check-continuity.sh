#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: continuity-checker
# SPEC: MAPPING.md
# Description: independently check input continuity in one mapped record
# Globals: none
# Arguments: ACTUAL
# Outputs: MATCH on stdout or named continuity mismatch on stderr
# Returns: zero only when checked, attempted and consumed input/root agree
# State Effects: creates and removes private scratch only
# Idempotency: repeated checks produce the same result for unchanged input
set -eu
bad() { printf 'INVALID\t%s\n' "$1" >&2; exit 1; }
[ "$#" -eq 1 ] || bad 'MALFORMED arguments'
actual=$1
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=model/conformance-pilot/lib/record-validator.sh
. "$here/lib/record-validator.sh"
record_file "$actual" actual || exit 1
work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-continuity.XXXXXX") || bad 'MISSING_REQUIRED scratch'
trap 'rm -rf "$work"' EXIT HUP INT TERM
set +e
awk -F '\t' '
    NF<2 || $0=="" {bad="MALFORMED shape"; next}
    $1=="input.checked" {checked[$2]++}
    $1=="input.attempted" {attempted[$2]++}
    $1=="input.consumed" {consumed[$2]++}
    $1=="root.requested" {requested[$2]++}
    $1=="root.checked" {rootchecked[$2]++}
    $1=="root.attempted" {rootattempted[$2]++}
    END {
        if (bad) {print "INVALID\t" bad > "/dev/stderr"; exit 2}
        for (x in checked) if (checked[x]!=attempted[x] || checked[x]!=consumed[x]) mismatch=1
        for (x in attempted) if (!(x in checked) || attempted[x]!=consumed[x]) mismatch=1
        for (x in consumed) if (!(x in checked)) mismatch=1
        for (x in requested) if (!(x in rootchecked) || !(x in rootattempted)) mismatch=1
        for (x in rootchecked) if (!(x in requested) || !(x in rootattempted)) mismatch=1
        for (x in rootattempted) if (!(x in requested) || !(x in rootchecked)) mismatch=1
        if (mismatch) {print "MISMATCH\tINPUT_CONTINUITY" > "/dev/stderr"; exit 1}
        print "MATCH"
    }
' "$actual" > "$work/result" 2> "$work/error"
rc=$?
cat "$work/result"
cat "$work/error" >&2
exit "$rc"
