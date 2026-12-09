#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: checker
# SPEC: MAPPING.md
# Description: compare complete model/profile partitions with one mapped record
# Globals: none
# Arguments: MODEL_EXPECTED PROFILE_EXPECTED ACTUAL
# Outputs: MATCH on stdout or complete differing relation groups on stderr
# Returns: zero only for an exact disjoint-union match
# State Effects: creates and removes private scratch only
# Idempotency: repeated checks produce the same result for unchanged input
set -eu
bad() { printf 'INVALID\t%s\n' "$1" >&2; exit 1; }
[ "$#" -eq 3 ] || bad 'MALFORMED arguments'
model=$1 profile=$2 actual=$3
here=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=model/conformance-pilot/lib/record-validator.sh
. "$here/lib/record-validator.sh"
record_file "$model" model || exit 1
record_file "$profile" profile || exit 1
record_file "$actual" actual || exit 1
for f in "$model" "$profile" "$actual"; do
    [ -f "$f" ] || bad "MISSING_REQUIRED $f"
    if [ -s "$f" ]; then
        last=$(tail -c 1 "$f" | od -An -t x1 | tr -d ' \n')
        [ "$last" = 0a ] || bad "MALFORMED final-lf $f"
    fi
done
work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-check.XXXXXX") || bad 'MISSING_REQUIRED scratch'
trap 'rm -rf "$work"' EXIT HUP INT TERM
for f in "$model" "$profile" "$actual"; do
    awk -F '\t' 'NF<2 || $0=="" || seen[$0]++ {exit 1}' "$f" || bad "MALFORMED duplicate-or-shape $f"
done
LC_ALL=C sort "$model" "$profile" > "$work/expected.tsv"
LC_ALL=C sort "$actual" > "$work/actual.tsv"
awk -F '\t' 'seen[$0]++ {exit 1}' "$work/expected.tsv" || bad 'MALFORMED duplicate expected union'
if cmp -s "$work/expected.tsv" "$work/actual.tsv"; then
    printf 'MATCH\n'
    exit 0
fi
LC_ALL=C comm -3 "$work/expected.tsv" "$work/actual.tsv" | awk -F '\t' '
    {line=$0; if (substr(line,1,1)=="\t") line=substr(line,2); split(line,a,"\t"); seen[a[1]]=1}
    function class(g) { return (g ~ /^(hook|raw\.|channel|result\.summary$)/ ? "S5_PROFILE" : "MODEL") }
    END {for (group in seen) print "MISMATCH\t" class(group) "\t" group}
' | LC_ALL=C sort >&2
exit 1
