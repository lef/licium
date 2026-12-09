#!/bin/sh

set -eu

LC_ALL=C
export LC_ALL

root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
case_dir=$root/experiments/pt4-backend-mapping
backend=$case_dir/filesystem-backend.sh
tmp=${TMPDIR:-/tmp}/licium-pt4-filesystem-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15

if ! test -f "$backend"
then
    echo "not ok pt4-filesystem-backend: implementation missing" >&2
    exit 1
fi

if grep -F 'sqlite3' "$backend" >/dev/null
then
    echo "not ok pt4-filesystem-backend: SQLite dependency found" >&2
    exit 1
fi

mkdir -p "$tmp"
store=$tmp/store
actual=$tmp/actual.tsv

sh "$backend" init "$store" R0

record()
{
    case_id=$1
    shift
    result=$(sh "$backend" "$@")
    printf '%s\t%s\n' "$case_id" "$result" >> "$actual"
}

record put-new put "$store" obj-a bytes-a
record put-replay put "$store" obj-a bytes-a
record put-collision put "$store" obj-a bytes-b
record get-existing get "$store" obj-a
record get-missing get "$store" missing
record put-second put "$store" obj-b bytes-b
record scan-prefix scan-prefix "$store" obj-
record cas-publish compare-exchange "$store" current R0 R1
record cas-stale compare-exchange "$store" current R0 R2
record cas-retry compare-exchange "$store" current R1 R1
record restart-get get "$store" obj-a

awk -F '\t' '$1 != "put-second"' "$actual" | sort > "$tmp/observable.tsv"
diff -u "$case_dir/expected-filesystem-contract.tsv" "$tmp/observable.tsv"

test "$(find "$store/objects" -type f | wc -l)" -eq 2
test "$(find "$store/refs" -type f | wc -l)" -eq 1
test "$(sh "$backend" get "$store" obj-a)" = 'found	bytes-a'
test "$(sh "$backend" compare-exchange "$store" current R0 R2)" = 'stale-current	R1'

echo "1 pt4-filesystem-backend check passed"
