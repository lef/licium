#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: evaluate finite positive closure with SQLite recursive relations
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/closure.db
sqlite3 "$db" 'CREATE TABLE edge(case_id TEXT,edge_id TEXT,src TEXT,dst TEXT); CREATE TABLE lim(case_id TEXT,max_edges INTEGER);'
awk -F '\t' '{printf "INSERT INTO edge VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,$4}' "$root/fixtures/closure-edges.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO lim VALUES(\047%s\047,%d);\n",$1,$2}' "$root/fixtures/closure-limits.tsv" | sqlite3 "$db"
sqlite3 -batch -noheader -tabs "$db" "
WITH RECURSIVE
eligible(case_id) AS (
  SELECT e.case_id FROM edge e JOIN lim l USING(case_id) GROUP BY e.case_id,l.max_edges HAVING count(*)<=l.max_edges
),
walk(case_id,src,dst,path,used) AS (
  SELECT e.case_id,e.src,e.dst,e.edge_id,'|'||e.edge_id||'|' FROM edge e JOIN eligible x USING(case_id)
  UNION ALL
  SELECT w.case_id,w.src,e.dst,w.path||','||e.edge_id,w.used||e.edge_id||'|'
  FROM walk w JOIN edge e ON e.case_id=w.case_id AND e.src=w.dst
  WHERE instr(w.used,'|'||e.edge_id||'|')=0
),
best AS (SELECT case_id,src,dst,min(path) path FROM walk GROUP BY case_id,src,dst),
rows AS (
 SELECT case_id,'relation' kind,src,dst,path detail FROM best
 UNION ALL SELECT e.case_id,'status','-','-','complete' FROM eligible e
 UNION ALL SELECT l.case_id,'status','-','-','resource-limit' FROM lim l WHERE l.case_id NOT IN (SELECT case_id FROM eligible)
)
SELECT case_id,kind,src,dst,detail FROM rows ORDER BY case_id,kind,src,dst,detail;"
