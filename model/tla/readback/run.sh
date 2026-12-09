#!/bin/sh
set -eu
export LC_ALL=C
here=$(CDPATH='' cd "$(dirname "$0")" && pwd)
test "$#" -eq 1 || { echo 'usage: sh readback/run.sh OUTPUT_DIR' >&2; exit 2; }
out=$1
mkdir "$out" || { echo 'output path already exists or cannot be created' >&2; exit 2; }
check_bytes() {
    actual=$(cksum < "$here/$1")
    test "$actual" = "$2" || { echo "saved input changed: $1" >&2; exit 1; }
}
check_bytes healthy-d.attempt '2938438010 30248'
check_bytes healthy-e.attempt '785822864 30212'
check_bytes borrowed-u-e.attempt '2718660993 31485'
check_bytes oracle.tsv '633610400 89'
test "$(wc -c < "$here/oracle.tsv" | tr -d ' ')" -eq 89
: > "$out/results.tsv"
for case in healthy-d healthy-e borrowed-u-e; do
    awk -v kind="$case" -v outfile="$out/$case.stdout" -f "$here/check.awk" "$here/$case.attempt" >> "$out/results.tsv"
    cmp "$here/oracle.tsv" "$out/$case.stdout"
done
cmp "$out/healthy-d.stdout" "$out/borrowed-u-e.stdout"
# Controlled output-only counterexample: identical bytes, invalid borrowing record.
sed 's/borrowedIds |-> {"u-e"}/borrowedIds |-> NoRecord/' "$here/borrowed-u-e.attempt" > "$out/malformed.attempt"
if awk -v kind=borrowed-u-e -v outfile="$out/malformed.stdout" -f "$here/check.awk" "$out/malformed.attempt" > "$out/malformed.report" 2> "$out/malformed.stderr"; then
    echo 'malformed attempt was accepted' >&2; exit 1
fi
test ! -e "$out/malformed.stdout"
printf '%s\n' 'PASS saved healthy D/E and borrowed-u-e readback; equal 89 bytes alone rejected'
