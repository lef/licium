#!/bin/sh

set -eu

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
kernel=$root/kernel-prototype/kernel.sh
db=${TMPDIR:-/tmp}/licium-e33-$$.sqlite
gate=${TMPDIR:-/tmp}/licium-e33-$$.gate
out_a=${TMPDIR:-/tmp}/licium-e33-$$.a
out_b=${TMPDIR:-/tmp}/licium-e33-$$.b
actual=${TMPDIR:-/tmp}/licium-e33-$$.actual
trap 'rm -f "$db" "$db-wal" "$db-shm" "$gate" "$out_a" "$out_b" "$actual"' 0 1 2 3 15

"$kernel" init "$db" normalized
"$kernel" put-bare "$db" object-base encoding-base alice locale:ja
"$kernel" put-occurrence "$db" object-a encoding-a occ-a alice role:a
"$kernel" put-occurrence "$db" object-b encoding-b occ-b alice role:b
"$kernel" create-root "$db" r0 object-base
"$kernel" create-root "$db" ra object-base object-a
"$kernel" create-root "$db" rb object-base object-b
"$kernel" bootstrap-current "$db" scope-main r0

(
    while ! test -e "$gate"; do :; done
    "$kernel" publish-attempt "$db" scope-main r0 ra attempt-a >"$out_a"
) &
pid_a=$!
(
    while ! test -e "$gate"; do :; done
    "$kernel" publish-attempt "$db" scope-main r0 rb attempt-b >"$out_b"
) &
pid_b=$!

: >"$gate"
status=0
wait "$pid_a" || status=1
wait "$pid_b" || status=1
if test "$status" -ne 0
then
    echo 'not ok e33-competing-publish: contender command failed' >&2
    exit 1
fi

sqlite3 -batch -noheader -tabs "$db" "
SELECT 'attempt-count',COUNT(*) FROM publication_event
UNION ALL SELECT 'distinct-actual-root',COUNT(DISTINCT actual_root) FROM publication_event
UNION ALL SELECT 'fact-count-ra',COUNT(*) FROM root_object WHERE root_id='ra'
UNION ALL SELECT 'fact-count-rb',COUNT(*) FROM root_object WHERE root_id='rb'
UNION ALL SELECT 'published-count',COUNT(*) FROM publication_event WHERE result='published'
UNION ALL SELECT 'root-count',COUNT(*) FROM root
UNION ALL SELECT 'stale-count',COUNT(*) FROM publication_event WHERE result='stale-expected'
ORDER BY 1;" >"$actual"
diff -u "$root/tdd/e33-competing-publish/expected-invariants.tsv" "$actual"

echo 'ok e33-two-process-competing-publish'
