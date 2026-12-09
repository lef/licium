#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?cases required}; edges=${2:?edges required}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/c.db
sqlite3 "$db" 'CREATE TABLE cases(id TEXT,lim INTEGER);CREATE TABLE edge(id TEXT,eid TEXT,src TEXT,dst TEXT);'
awk -F '\t' '{printf "INSERT INTO cases VALUES(\047%s\047,%d);\n",$1,$2}' "$cases" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO edge VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,$4}' "$edges" | sqlite3 "$db"
mutant=${MUTANT:-}
test "$mutant" = EV12 && sqlite3 "$db" "DELETE FROM edge WHERE id='g-13-pbca' AND src='b' AND dst='c';" || :
sqlite3 -batch -noheader -tabs "$db" "WITH RECURSIVE
eligible(id) AS (SELECT c.id FROM cases c LEFT JOIN edge e ON e.id=c.id GROUP BY c.id,c.lim HAVING count(e.eid)<=c.lim OR '$mutant'='EV10'),
walk(id,src,dst) AS (SELECT e.id,e.src,e.dst FROM edge e JOIN eligible x USING(id) UNION SELECT w.id,w.src,e.dst FROM walk w JOIN edge e ON e.id=w.id AND e.src=w.dst),
rows AS (SELECT id,'relation' kind,src,dst FROM walk UNION ALL SELECT c.id,'status','-',CASE WHEN count(e.eid)>c.lim THEN 'resource-limit' ELSE 'complete' END FROM cases c LEFT JOIN edge e ON e.id=c.id GROUP BY c.id,c.lim)
SELECT id,kind,src,dst FROM rows ORDER BY id,kind,src,dst;"
