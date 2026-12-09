#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
experiment=$root/experiments/e44-offline-multi-head
headset_evaluator=${E44_HEADSET_EVALUATOR:-$experiment/evaluate-headset.sql}
headset_label=${E44_HEADSET_LABEL:-e44-headset-by-observation}
tmp=${TMPDIR:-/tmp}/licium-e44-$$
db_a=$tmp/peer-a.sqlite
db_b=$tmp/peer-b.sqlite
trap 'rm -rf "$tmp"' 0 1 2 3 15
mkdir "$tmp"

cat "$experiment/schema.sql" "$experiment/source-common.sql" "$experiment/source-peer-a.sql" |
    sqlite3 -batch "$db_a"
cat "$experiment/schema.sql" "$experiment/source-common.sql" "$experiment/source-peer-b.sql" |
    sqlite3 -batch "$db_b"

test "$db_a" != "$db_b"
test -f "$db_a"
test -f "$db_b"

assert_actual()
{
    label=$1
    expected=$2
    actual=$3
    if diff -u "$expected" "$actual"
    then
        printf 'ok %s\n' "$label"
    else
        printf 'not ok %s (output mismatch)\n' "$label" >&2
        exit 1
    fi
}

headset_actual=$tmp/headset.actual
manifest_actual=$tmp/manifest.actual
accepted_actual=$tmp/accepted.actual
view_actual=$tmp/view.actual
diagnostics_actual=$tmp/diagnostics.actual
diagnostic_heads_actual=$tmp/diagnostic-heads.actual
touch "$headset_actual" "$manifest_actual" "$accepted_actual" "$view_actual" \
    "$diagnostics_actual" "$diagnostic_heads_actual"

sqlite3 -batch "$db_a" "UPDATE observation_meta SET observation='offline';"
sqlite3 -batch "$db_b" "UPDATE observation_meta SET observation='offline';"
sqlite3 -batch -noheader -tabs "$db_a" < "$headset_evaluator" >> "$headset_actual"
sqlite3 -batch -noheader -tabs "$db_b" < "$headset_evaluator" >> "$headset_actual"

sqlite3 -batch -noheader -tabs "$db_a" < "$experiment/evaluate-exchange-manifest.sql" >> "$manifest_actual"
sqlite3 -batch -noheader -tabs "$db_b" < "$experiment/evaluate-exchange-manifest.sql" >> "$manifest_actual"

sqlite3 -batch -noheader "$db_a" < "$experiment/export-peer-a.sql" > "$tmp/a-to-b.sql"
sqlite3 -batch "$db_b" < "$tmp/a-to-b.sql"
sqlite3 -batch -noheader "$db_b" < "$experiment/export-peer-b.sql" > "$tmp/b-to-a.sql"
sqlite3 -batch "$db_a" < "$tmp/b-to-a.sql"

sqlite3 -batch "$db_a" "UPDATE observation_meta SET observation='post-sync';"
sqlite3 -batch "$db_b" "UPDATE observation_meta SET observation='post-sync';"

for db in "$db_a" "$db_b"
do
    sqlite3 -batch -noheader -tabs "$db" < "$headset_evaluator" >> "$headset_actual"
    sqlite3 -batch -noheader -tabs "$db" < "$experiment/evaluate-accepted-publications.sql" >> "$accepted_actual"
    sqlite3 -batch -noheader -tabs "$db" < "$experiment/evaluate-view-at-root.sql" >> "$view_actual"
    sqlite3 -batch -noheader -tabs "$db" < "$experiment/evaluate-published-diagnostics.sql" >> "$diagnostics_actual"
    sqlite3 -batch -noheader -tabs "$db" < "$experiment/evaluate-diagnostic-heads.sql" >> "$diagnostic_heads_actual"
done

for file in "$headset_actual" "$manifest_actual" "$accepted_actual" "$view_actual" \
    "$diagnostics_actual" "$diagnostic_heads_actual"
do
    sort "$file" > "$file.sorted"
    mv "$file.sorted" "$file"
done

assert_actual "$headset_label" "$experiment/expected-headset-by-observation.tsv" "$headset_actual"
assert_actual e44-exchange-manifest "$experiment/expected-exchange-manifest.tsv" "$manifest_actual"
assert_actual e44-accepted-publications "$experiment/expected-accepted-publications.tsv" "$accepted_actual"
assert_actual e44-view-at-root "$experiment/expected-view-at-root.tsv" "$view_actual"
assert_actual e44-published-diagnostics "$experiment/expected-published-diagnostics.tsv" "$diagnostics_actual"
assert_actual e44-diagnostic-heads "$experiment/expected-diagnostic-heads.tsv" "$diagnostic_heads_actual"

echo '6 e44 peer relations passed'
