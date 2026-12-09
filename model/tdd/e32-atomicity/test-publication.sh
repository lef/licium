#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e32-publish-$$.sqlite
actual_current=${TMPDIR:-/tmp}/licium-e32-publish-$$.current
actual_proposal=${TMPDIR:-/tmp}/licium-e32-publish-$$.proposal
actual_audit=${TMPDIR:-/tmp}/licium-e32-publish-$$.audit
output=${TMPDIR:-/tmp}/licium-e32-publish-$$.output
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual_current" "$actual_proposal" "$actual_audit" "$output"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-a encoding-a alice locale:ja
"$kernel" put-occurrence "$db" object-b encoding-b occ-a alice role:operator
"$kernel" create-root "$db" r0 object-a
"$kernel" create-root "$db" r1 object-a object-b
"$kernel" bootstrap-current "$db" scope-main r0

set +e
LICIUM_FAIL_AFTER_PUBLISH_UPDATE=1 "$kernel" publish-attempt "$db" scope-main r0 r1 attempt-failed >"$output" 2>&1
status=$?
set -e

if test "$status" -eq 0
then
    echo 'not ok e32-publication-atomicity: failpoint was ignored' >&2
    exit 1
fi

"$kernel" current "$db" scope-main >"$actual_current"
"$kernel" resolve-root "$db" r1 >"$actual_proposal"
sqlite3 -batch -noheader -tabs "$db" "SELECT 'publication-events',COUNT(*) FROM publication_event;" >"$actual_audit"
diff -u "$root/tdd/e32-atomicity/expected-publish-rollback-current.tsv" "$actual_current"
diff -u "$root/tdd/e32-atomicity/expected-retained-proposal.tsv" "$actual_proposal"
diff -u "$root/tdd/e32-atomicity/expected-publish-rollback-audit.tsv" "$actual_audit"

echo 'ok e32-publication-atomicity'
