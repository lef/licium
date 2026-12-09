#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e29-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
check() { d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q "not ok $m (output mismatch)" "$o"; }
check "$root/e29-conditional-publication-self-test/unconditional-lww" e29-negative-unconditional-lww
check "$root/e29-conditional-publication-self-test/winner-only-storage" e29-negative-winner-only-storage
echo 'ok e29-conditional-publication-negative-controls'
