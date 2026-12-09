#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
identity=e46-negative-fused-store-and-accept
output=${TMPDIR:-/tmp}/licium-e46-negative-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
E46_COMPARISON_LABEL=$identity \
E46_COMPARISON_EVALUATOR=$root/experiments/e46-executor-equivalence/evaluate-negative-fused-store-and-accept.sql \
    "$root/publication-view/run-e46-executor-equivalence.sh" > "$output" 2>&1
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
echo '1 e46 negative identity passed'

