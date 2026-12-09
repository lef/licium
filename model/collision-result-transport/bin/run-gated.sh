#!/bin/sh
# Tier: 3
# Role: guarded long-run launcher
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
[ "$#" -eq 2 ] || exit 64
state=$1
work=$2
[ ! -e "$work" ] || exit 73
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
repo=$(CDPATH='' cd -- "$c/../.." && pwd)
guard=$repo/model/receipt-six-peer-convergence/resource-guard.sh
mkdir -p "$work"
output=$work/output.tmp.$$
set +e
E140_GUARD_TIMEOUT_SECONDS=43200 sh "$guard" "$work/guard" env nice -n 19 ionice -c3 sh "$c/bin/verify-long.sh" "$state" >"$output" 2>&1
status=$?
set -e
cat "$output"
[ "$status" -eq 0 ] || exit "$status"
grep -q 'E140_RESOURCE_GUARD_VALID.*remaining=0' "$output"
awk -F '\t' '$1=="observed_nice"&&$2==19{n=1}$1=="observed_io"&&($2=="idle"||$2=="unavailable"){i=1}END{exit !(n&&i)}' "$state/run-receipt.tsv"
printf '%s\n' 'E178_E185_GUARDED_VALID timeout_seconds=43200 nice=19 remaining=0'
