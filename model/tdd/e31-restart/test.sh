#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e31-$$.sqlite
actual_current=${TMPDIR:-/tmp}/licium-e31-$$.current
actual_resolved=${TMPDIR:-/tmp}/licium-e31-$$.resolved
trap 'rm -f "$db" "$db-wal" "$db-shm" "$actual_current" "$actual_resolved"' 0 1 2 3 15

if ! test -x "$kernel"
then
    echo 'not ok e31-restart: kernel prototype missing' >&2
    exit 1
fi

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-locale encoding-locale alice locale:ja
"$kernel" put-occurrence "$db" object-role encoding-role occ-a alice role:operator
"$kernel" create-root "$db" r0 object-locale
"$kernel" create-root "$db" r1 object-locale object-role
"$kernel" bootstrap-current "$db" scope-main r0
"$kernel" publish-attempt "$db" scope-main r0 r1 attempt-restart >/dev/null

sh -c 'exec "$1" current "$2" scope-main' sh "$kernel" "$db" >"$actual_current"
sh -c 'exec "$1" resolve-current "$2" scope-main' sh "$kernel" "$db" >"$actual_resolved"

diff -u "$root/tdd/e31-restart/expected-current.tsv" "$actual_current"
diff -u "$root/tdd/e31-restart/expected-resolved.tsv" "$actual_resolved"

echo 'ok e31-real-file-restart'
