#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd)
output=${TMPDIR:-/tmp}/licium-e21-self-test-$$.output
trap 'rm -f "$output"' 0 1 2 3 15
check() { dir=$1; marker=$2; set +e; sh "$root/run-experiments.sh" "$dir" >"$output" 2>&1; s=$?; set -e; cat "$output"; test "$s" -eq 1 || exit 1; grep -q "not ok $marker (output mismatch)" "$output" || exit 1; }
check "$root/e21-pending-retraction-self-test/pair-wide" e21-negative-pair-wide-retract
check "$root/e21-pending-retraction-self-test/order-sensitive" e21-negative-add-must-precede-retract
echo 'ok e21-pending-retraction-negative-controls'
