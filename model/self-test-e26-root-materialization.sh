#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e26-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
check() { d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q "not ok $m (output mismatch)" "$o"; }
check "$root/e26-root-materialization-self-test/first-parent-only" e26-negative-first-parent-only
check "$root/e26-root-materialization-self-test/one-level-only" e26-negative-one-level-only
echo 'ok e26-root-materialization-negative-controls'
