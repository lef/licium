#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e35-forget-$$.sqlite
actual_state=${TMPDIR:-/tmp}/licium-e35-forget-$$.state
actual_events=${TMPDIR:-/tmp}/licium-e35-forget-$$.events
actual_old=${TMPDIR:-/tmp}/licium-e35-forget-$$.old
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual_state" "$actual_events" "$actual_old"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-current encoding-current alice locale:ja
"$kernel" put-bare "$db" object-old encoding-old alice locale:en
"$kernel" create-root "$db" r-current object-current
"$kernel" create-root "$db" r-old object-old
"$kernel" bootstrap-current "$db" scope-main r-current

if ! "$kernel" pin "$db" pin-old r-old
then
    echo 'not ok e35-forget: pin operation unavailable' >&2
    exit 1
fi
"$kernel" forget "$db" pin-old
"$kernel" resolve-root "$db" r-old >"$actual_old"

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'event-count',COUNT(*) FROM retention_event
UNION ALL SELECT 'fact-count-old',COUNT(*) FROM resolved_root_fact WHERE root_id='r-old'
UNION ALL SELECT 'pin-count',COUNT(*) FROM retention_pin
UNION ALL SELECT 'root-count-old',COUNT(*) FROM root WHERE root_id='r-old'
ORDER BY 1;" >"$actual_state"
sqlite3 -batch -noheader -tabs "$db" "SELECT sequence,action,pin_name,root_id FROM retention_event ORDER BY sequence;" >"$actual_events"

diff -u "$root/tdd/e35-retention/expected-forget-state.tsv" "$actual_state"
diff -u "$root/tdd/e35-retention/expected-retention-events.tsv" "$actual_events"
test -s "$actual_old"

echo 'ok e35-forget-is-logical-only'
