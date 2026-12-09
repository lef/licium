#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
experiment=$root/experiments/e42-unaccepted-root-non-leakage
runner=$root/publication-view/run-sqlite-relations.sh
identity=e42-negative-unaccepted-root-union-leak
output=${TMPDIR:-/tmp}/licium-e42-negative-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
"$runner" "$experiment/source.sql" -- \
    "$identity" \
    "$experiment/evaluate-negative-unaccepted-root-union-leak.sql" \
    "$experiment/expected-published-view.tsv" > "$output" 2>&1
status=$?
set -e

marker="not ok $identity (output mismatch)"
if test "$status" -ne 1 ||
   ! grep -F "$marker" "$output" >/dev/null ||
   ! grep -F 'must-not-leak-unpublished' "$output" >/dev/null ||
   ! grep -F 'must-not-leak-unaccepted' "$output" >/dev/null
then
    cat "$output" >&2
    printf 'negative identity failed: %s status=%s\n' "$identity" "$status" >&2
    exit 1
fi

printf 'ok %s\n' "$identity"
echo '1 e42 negative identity and 2 leak sentinels passed'

