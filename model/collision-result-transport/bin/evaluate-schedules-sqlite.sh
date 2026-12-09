#!/bin/sh
# Tier: 3
# Role: SQLite exhaustive delivery-order classifier
# SPEC: model/collision-result-transport/specs/contract.md
set -eu
[ "$#" -eq 1 ] || exit 64
out=$1
[ ! -e "$out" ] || exit 73
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$c/fixtures}
db=$out.sqlite.$$
trap 'rm -f "$db" "$out.tmp.$$"' EXIT HUP INT TERM
sqlite3 "$db" <<SQL
.mode tabs
CREATE TABLE raw(delivery_id,occurrence_id,object_id,representation,root_id,authority_domain,accepted INTEGER,trusted INTEGER);
.import --skip 1 '$fixtures/deliveries.tsv' raw
CREATE TABLE d(n INTEGER PRIMARY KEY,id UNIQUE,rep,eligible INTEGER);
INSERT INTO d SELECT row_number() OVER(ORDER BY min(rowid)),delivery_id,representation,object_id='object-x' AND accepted=1 AND trusted=1 FROM raw GROUP BY delivery_id;
SQL
[ "$(sqlite3 "$db" 'SELECT count(*) FROM d')" -eq 6 ]
{
  printf '%b\n' 'permutation_id\tdelivery_order\tfunctional_representation\tmultivalue_status'
  sqlite3 -noheader -tabs "$db" "WITH RECURSIVE p(path,ids,first_rep,depth) AS (SELECT '', '', NULL,0 UNION ALL SELECT path||','||d.n,ids||CASE WHEN depth=0 THEN '' ELSE ';' END||d.id,coalesce(first_rep,CASE WHEN d.eligible THEN d.rep END),depth+1 FROM p JOIN d ON instr(path,','||d.n)=0 WHERE depth<6), f AS (SELECT row_number() OVER(ORDER BY path) rn,ids,first_rep rep FROM p WHERE depth=6), status AS (SELECT CASE WHEN count(DISTINCT rep)>1 THEN 'OBJECT_IDENTITY_COLLISION' ELSE 'RESOLVED' END s FROM d WHERE eligible=1) SELECT printf('P%03d',rn),ids,rep,s FROM f,status ORDER BY rn"
} >"$out.tmp.$$"
mv "$out.tmp.$$" "$out"
rm "$db"
trap - EXIT HUP INT TERM
printf '%s\n' 'E180_SQLITE_SCHEDULES_VALID rows=720'
