#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e24-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
set +e; sh "$root/run-experiments.sh" "$root/e24-single-owner-enrollment-self-test" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q 'not ok e24-negative-arbitrary-owner (output mismatch)' "$o"; echo 'ok e24-single-owner-enrollment-negative-control'
