#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")" && pwd); o=${TMPDIR:-/tmp}/licium-e28-self-$$; trap 'rm -f "$o"' 0 1 2 3 15
check() { d=$1; m=$2; set +e; sh "$root/run-experiments.sh" "$d" >"$o" 2>&1; s=$?; set -e; cat "$o"; test "$s" -eq 1; grep -q "not ok $m (output mismatch)" "$o"; }
check "$root/e28-immutable-put-contract-self-test/representation-lww" e28-negative-representation-lww
check "$root/e28-immutable-put-contract-self-test/semantic-storage-collapse" e28-negative-semantic-storage-collapse
echo 'ok e28-immutable-put-contract-negative-controls'
