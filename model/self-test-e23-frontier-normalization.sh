#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e23-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
set +e; sh "$root/run-experiments.sh" "$root/e23-frontier-normalization-self-test" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q 'not ok e23-negative-naive-head-append (output mismatch)' "$o"; echo 'ok e23-frontier-normalization-negative-control'
