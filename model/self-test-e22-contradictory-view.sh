#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); output=${TMPDIR:-/tmp}/licium-e22-self-test-$$.output; trap 'rm -f "$output"' 0 1 2 3 15
check(){ d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$output" 2>&1; s=$?; set -e; cat "$output"; test "$s" -eq 1 || exit 1; grep -q "not ok $m (output mismatch)" "$output" || exit 1; }
check "$root/e22-contradictory-view-self-test/storage-lww" e22-negative-storage-lww
check "$root/e22-contradictory-view-self-test/value-keyed" e22-negative-value-keyed-selection
echo 'ok e22-contradictory-view-negative-controls'
