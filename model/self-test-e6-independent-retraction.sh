#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")" && pwd)
output=${TMPDIR:-/tmp}/licium-e6-self-test-$$.output
trap 'rm -f "$output"' 0 1 2 3 15

set +e
sh "$root/run-experiments.sh" "$root/e6-independent-retraction-self-test" > "$output" 2>&1
status=$?
set -e

cat "$output"
test "$status" -eq 1 || { echo "not ok e6-negative-control: expected status 1, got $status" >&2; exit 1; }
grep -q 'not ok e6-negative-pair-wide (output mismatch)' "$output" || {
    echo 'not ok e6-negative-control: expected marker absent' >&2
    exit 1
}
echo 'ok e6-independent-retraction-negative-control'
