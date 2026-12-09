#!/bin/sh
# Tier: 3
# Role: exact per-permutation parity and distribution verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/licium-e180-schedules.$$
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"
"$c/bin/evaluate-schedules-posix.sh" "$work/posix.tsv"
"$c/bin/evaluate-schedules-sqlite.sh" "$work/sqlite.tsv"
"$c/bin/assert.sh" "$work/posix.tsv" "$work/sqlite.tsv"
awk -F '\t' 'BEGIN{OFS="\t"} NR>1{n++;if($3=="bytes-a")a++;if($3=="bytes-b")b++;if($4=="OBJECT_IDENTITY_COLLISION")m++}END{print "permutations","functional_bytes_a","functional_bytes_b","multivalue_collision";print n,a,b,m}' "$work/posix.tsv" >"$work/summary.tsv"
"$c/bin/assert.sh" "$c/expected/schedule-summary.tsv" "$work/summary.tsv"
cp -R "$c/fixtures" "$work/fixtures"
sed -i 's/delivery-b\tocc-b\tobject-x\tbytes-b\troot-b\tdomain-main\t1\t1/delivery-b\tocc-b\tobject-x\tbytes-b\troot-b\tdomain-main\t0\t1/' "$work/fixtures/deliveries.tsv"
LICIUM_FIXTURE_DIR=$work/fixtures "$c/bin/evaluate-schedules-posix.sh" "$work/sensitive-posix.tsv" >/dev/null
LICIUM_FIXTURE_DIR=$work/fixtures "$c/bin/evaluate-schedules-sqlite.sh" "$work/sensitive-sqlite.tsv" >/dev/null
cmp "$work/sensitive-posix.tsv" "$work/sensitive-sqlite.tsv"
awk -F '\t' 'NR>1&&($3!="bytes-a"||$4!="RESOLVED"){exit 1}END{if(NR!=721)exit 1}' "$work/sensitive-posix.tsv"
printf '%s\n' 'E180_SCHEDULE_PARITY_VALID rows=720'
