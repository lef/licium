#!/bin/sh
# contextus-dev-sh: tier=3 role=guarded-runner spec=model/semantic-composition-audit/specs/testing.md
set -eu
[ "$#" -eq 2 ] || exit 2
state=$1
work=$2
[ ! -e "$work" ] || { printf 'E170_E177_GUARD_WORK_NOT_FRESH\n' >&2; exit 73; }
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../../.." && pwd)
c=$root/model/semantic-composition-audit
guard=$root/model/receipt-six-peer-convergence/resource-guard.sh
[ -f "$guard" ] || { printf 'E170_E177_RESOURCE_GUARD_MISSING\n' >&2; exit 1; }
mkdir -p "$work"
output=$work/launcher-output.tmp.$$

set +e
E140_GUARD_TIMEOUT_SECONDS=43200 sh "$guard" "$work/guard" \
  env E170_REQUIRE_PRIORITY=1 nice -n 4 sh "$c/bin/verify-long.sh" "$state" >"$output" 2>&1
status=$?
set -e
cat "$output"
[ "$status" -eq 0 ] || exit "$status"
grep -q 'E140_RESOURCE_GUARD_VALID.*remaining=0' "$output"
[ -f "$state/run-receipt.tsv" ]
[ "$(awk -F '\t' '$1=="observed_nice"{print $2}' "$state/run-receipt.tsv")" -eq 19 ]
io=$(awk -F '\t' '$1=="observed_io"{print $2}' "$state/run-receipt.tsv")
[ "$io" = idle ] || [ "$io" = unavailable ]
executed=$(awk -F '\t' '$1=="executed"{print $2}' "$state/run-receipt.tsv")
skipped=$(awk -F '\t' '$1=="skipped"{print $2}' "$state/run-receipt.tsv")
receipt=$state/gated-receipt.tsv
receipt_tmp=$receipt.tmp.$$
printf 'field\tvalue\ntimeout_seconds\t43200\neffective_nice\t19\nio_class\t%s\nresource_guard_remaining\t0\nexecuted\t%s\nskipped\t%s\n' \
  "$io" "$executed" "$skipped" >"$receipt_tmp"
mv "$receipt_tmp" "$receipt"
printf 'E170_E177_GUARDED_VALID timeout_seconds=43200 nice=19 io=%s remaining=0\n' "$io"
