#!/bin/sh

set -eu

if test "$#" -ne 5
then
    echo 'usage: assert-negative-relation.sh IDENTITY RUNNER SOURCE EVALUATOR EXPECTED' >&2
    exit 2
fi

identity=$1
runner=$2
source_sql=$3
evaluator=$4
expected=$5
output=${TMPDIR:-/tmp}/licium-negative-relation-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
"$runner" "$source_sql" -- \
    "$identity" "$evaluator" "$expected" > "$output" 2>&1
status=$?
set -e

marker="not ok $identity (output mismatch)"
if test "$status" -ne 1 || ! grep -F "$marker" "$output" >/dev/null
then
    cat "$output" >&2
    printf 'negative identity failed: %s status=%s\n' "$identity" "$status" >&2
    exit 1
fi

printf 'ok %s\n' "$identity"

