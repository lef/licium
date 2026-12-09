#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: independently derive truth statuses and negative dependency cycles with SQLite
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/negation.db
sqlite3 "$db" 'CREATE TABLE truth(case_id TEXT,completeness TEXT,value_state TEXT); CREATE TABLE dep(case_id TEXT,rule TEXT,dependency TEXT,polarity TEXT);'
awk -F '\t' '{printf "INSERT INTO truth VALUES(\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3}' "$root/fixtures/truth-cases.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO dep VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,$4}' "$root/fixtures/dependencies.tsv" | sqlite3 "$db"
sqlite3 -batch -noheader -tabs "$db" "
WITH RECURSIVE walk(case_id,src,dst,negative) AS (
 SELECT case_id,rule,dependency,polarity='negative' FROM dep
 UNION
 SELECT w.case_id,w.src,d.dependency,(w.negative OR d.polarity='negative')
 FROM walk w JOIN dep d ON d.case_id=w.case_id AND d.rule=w.dst
), bad AS (SELECT DISTINCT case_id FROM walk WHERE src=dst AND negative=1), cases AS (SELECT DISTINCT case_id FROM dep), rows AS (
 SELECT case_id,'truth' kind,
  CASE WHEN completeness='incomplete' THEN 'Unavailable' WHEN value_state='false' THEN 'FalseExplicit' ELSE 'FalseByAbsence' END verdict,
  CASE WHEN completeness='incomplete' THEN 'INCOMPLETE_INPUT' WHEN value_state='false' THEN 'EXPLICIT_FALSE' ELSE 'COMPLETE_ABSENCE' END reason FROM truth
 UNION ALL
 SELECT c.case_id,'definition',CASE WHEN b.case_id IS NULL THEN 'accepted' ELSE 'rejected' END,
  CASE WHEN b.case_id IS NULL THEN 'ACCEPTED' ELSE 'NEGATIVE_CYCLE' END FROM cases c LEFT JOIN bad b USING(case_id)
)
SELECT case_id,kind,verdict,reason FROM rows ORDER BY case_id,kind;"
