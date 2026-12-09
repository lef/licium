#!/bin/sh
# contextus-dev-sh: tier=3 role=resume-verifier spec=model/semantic-composition-audit/specs/testing.md
set -eu
[ "$#" -eq 1 ] || exit 2
state=$1
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit
[ -f "$state/binding.tsv" ] || { printf 'E170_E177_RESUME_STATE_MISSING\n' >&2; exit 1; }

before=$(find "$state/segments" -type f -name '*.complete.tsv' -print | LC_ALL=C sort | xargs sha256sum | sha256sum | awk '{print $1}')
log=$state/resume-verification.log.tmp.$$
trap 'rm -f "$log"' EXIT HUP INT TERM
"$c/bin/verify-long.sh" "$state" >"$log"
after=$(find "$state/segments" -type f -name '*.complete.tsv' -print | LC_ALL=C sort | xargs sha256sum | sha256sum | awk '{print $1}')
[ "$before" = "$after" ] || { printf 'E170_E177_RESUME_LEDGER_CHANGED\n' >&2; exit 1; }
[ "$(awk -F '\t' '$1=="executed"{print $2}' "$state/run-receipt.tsv")" -eq 0 ]
[ "$(awk -F '\t' '$1=="skipped"{print $2}' "$state/run-receipt.tsv")" -eq 64 ]
grep -q 'E170_E177_LONG_VALID.*executed=0 skipped=64' "$log"
cat "$log"
trap - EXIT HUP INT TERM
rm -f "$log"
printf 'E170_E177_RESUME_VALID executed=0 skipped=64\n'
