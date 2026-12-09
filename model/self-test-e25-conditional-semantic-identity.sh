#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e25-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
set +e; sh "$root/run-experiments.sh" "$root/e25-conditional-semantic-identity-self-test" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q 'not ok e25-negative-storage-id-as-occurrence (output mismatch)' "$o"; echo 'ok e25-conditional-semantic-identity-negative-control'
