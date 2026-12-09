#!/bin/sh
# shellcheck shell=sh
set -eu
cases=${1:?cases required}; edges=${2:?edges required}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/n.db
sqlite3 "$db" 'CREATE TABLE cases(id TEXT);CREATE TABLE dep(id TEXT,rule TEXT,dep TEXT,pol TEXT);'
awk '{printf "INSERT INTO cases VALUES(\047%s\047);\n",$1}' "$cases" | sqlite3 "$db"
awk -F '\t' -v mutant="${MUTANT:-}" '{p=$4;if(mutant=="EV6"&&$1=="n-0220")p="positive";if(mutant=="EV8"&&$1=="c-NPP")p="positive";printf "INSERT INTO dep VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,p}' "$edges" | sqlite3 "$db"
sqlite3 -batch -noheader -tabs "$db" "WITH RECURSIVE walk(id,src,dst,neg) AS (SELECT id,rule,dep,pol='negative' FROM dep UNION SELECT w.id,w.src,d.dep,(w.neg OR d.pol='negative') FROM walk w JOIN dep d ON d.id=w.id AND d.rule=w.dst),bad AS(SELECT DISTINCT id FROM walk WHERE src=dst AND neg=1) SELECT c.id,CASE WHEN b.id IS NULL THEN 'accepted' ELSE 'rejected' END,CASE WHEN b.id IS NULL THEN 'ACCEPTED' ELSE 'NEGATIVE_CYCLE' END FROM cases c LEFT JOIN bad b USING(id) ORDER BY c.id;"
