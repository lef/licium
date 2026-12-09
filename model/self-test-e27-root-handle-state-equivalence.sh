#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e27-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
check() { d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q "not ok $m (output mismatch)" "$o"; }
check "$root/e27-root-handle-state-equivalence-self-test/handle-is-state" e27-negative-handle-is-state
check "$root/e27-root-handle-state-equivalence-self-test/state-collapse-provenance" e27-negative-state-collapse-provenance
echo 'ok e27-root-handle-state-equivalence-negative-controls'
