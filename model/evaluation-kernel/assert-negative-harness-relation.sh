#!/bin/sh
set -eu
if test "$#" -ne 6; then echo 'usage: assert-negative-harness-relation.sh ID SOURCE HARNESS EVALUATOR EXPECTED MARKER' >&2; exit 2; fi
identity=$1; source_sql=$2; harness_sql=$3; evaluator=$4; expected=$5; marker=$6
actual=${TMPDIR:-/tmp}/licium-negative-harness-$$.tsv
trap 'rm -f "$actual"' 0 1 2 3 15
{ cat "$source_sql"; cat "$harness_sql"; cat "$evaluator"; } | sqlite3 -batch -noheader -tabs :memory: > "$actual"
if diff -u "$expected" "$actual" >/dev/null 2>&1; then echo "negative identity failed: $identity matched Accepted output" >&2; exit 1; fi
printf 'ok %s %s\n' "$identity" "$marker"
