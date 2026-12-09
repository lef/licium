#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
identity=e44-negative-arbitrary-lww
output=${TMPDIR:-/tmp}/licium-e44-negative-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
E44_HEADSET_LABEL=$identity \
E44_HEADSET_EVALUATOR=$root/experiments/e44-offline-multi-head/evaluate-negative-arbitrary-lww.sql \
    "$root/publication-view/run-e44-offline-multi-head.sh" > "$output" 2>&1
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
echo '1 e44 negative identity passed'

