#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e30-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
check() { d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q "not ok $m (output mismatch)" "$o"; }
check "$root/e30-layout-completeness-self-test/partial-as-complete" e30-negative-partial-as-complete
check "$root/e30-layout-completeness-self-test/missing-as-empty" e30-negative-missing-as-empty
echo 'ok e30-layout-completeness-negative-controls'
