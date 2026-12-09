#!/bin/sh
# shellcheck shell=sh
set -eu
root=${1:?adversarial root required}; mode=${2:?receipts or eligibility required}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/r.db
sqlite3 "$db" 'CREATE TABLE scalar(r TEXT,d TEXT,s TEXT,v TEXT,shape TEXT,result TEXT);CREATE TABLE cap(r TEXT,cap TEXT);CREATE TABLE finding(r TEXT,f TEXT);CREATE TABLE produced(r TEXT,run TEXT);CREATE TABLE binding(b TEXT,v TEXT,s TEXT);CREATE TABLE exec_cap(e TEXT,cap TEXT);CREATE TABLE request(q TEXT,d TEXT,s TEXT,r TEXT,b TEXT,e TEXT,shape TEXT);'
awk -F '\t' '{printf "INSERT INTO scalar VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,$4,$5,$6}' "$root/fixtures/receipt-scalars.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO cap VALUES(\047%s\047,\047%s\047);\n",$1,$2}' "$root/fixtures/receipt-capabilities.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO finding VALUES(\047%s\047,\047%s\047);\n",$1,$2}' "$root/fixtures/receipt-findings.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO produced VALUES(\047%s\047,\047%s\047);\n",$1,$2}' "$root/fixtures/validator-output.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO binding VALUES(\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3}' "$root/fixtures/accepted-bindings.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO exec_cap VALUES(\047%s\047,\047%s\047);\n",$1,$2}' "$root/fixtures/executor-capabilities.tsv" | sqlite3 "$db"
awk -F '\t' '{printf "INSERT INTO request VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047);\n",$1,$2,$3,$4,$5,$6,$7}' "$root/fixtures/evaluation-requests.tsv" | sqlite3 "$db"
mutant=${MUTANT:-}
case $mode in
 receipts) sqlite3 -batch -noheader -tabs "$db" "SELECT s.r,s.result,f.f,CASE WHEN p.r IS NULL THEN 'no' ELSE 'yes' END FROM scalar s JOIN finding f USING(r) LEFT JOIN produced p USING(r) ORDER BY s.r;" ;;
 eligibility) sqlite3 -batch -noheader -tabs "$db" "SELECT q.q,
 CASE WHEN p.r IS NOT NULL AND s.result='accepted' AND (q.d=s.d OR '$mutant'='EV18') AND q.s=s.s AND b.b IS NOT NULL AND b.v=s.v AND b.s=s.s AND (q.shape=s.shape OR '$mutant'='EV20') AND (NOT EXISTS(SELECT 1 FROM cap rc WHERE rc.r=s.r AND NOT EXISTS(SELECT 1 FROM exec_cap ec WHERE ec.e=q.e AND ec.cap=rc.cap)) OR '$mutant'='EV20') THEN 'eligible' ELSE 'ineligible' END,
 CASE WHEN p.r IS NULL THEN 'RECEIPT_NOT_VALIDATED' WHEN s.result<>'accepted' THEN 'RECEIPT_NOT_ACCEPTED' WHEN q.d<>s.d AND '$mutant'<>'EV18' THEN 'RECEIPT_DEFINITION_MISMATCH' WHEN q.s<>s.s THEN 'RECEIPT_SEMANTICS_MISMATCH' WHEN b.b IS NULL THEN 'ACCEPTED_BINDING_MISSING' WHEN b.v<>s.v OR b.s<>s.s THEN 'VALIDATOR_BINDING_MISMATCH' WHEN q.shape<>s.shape AND '$mutant'<>'EV20' THEN 'OUTPUT_SHAPE_MISMATCH' WHEN EXISTS(SELECT 1 FROM cap rc WHERE rc.r=s.r AND NOT EXISTS(SELECT 1 FROM exec_cap ec WHERE ec.e=q.e AND ec.cap=rc.cap)) AND '$mutant'<>'EV20' THEN 'CAPABILITY_MISSING' ELSE 'ACCEPTED' END
 FROM request q JOIN scalar s ON s.r=q.r LEFT JOIN produced p ON p.r=s.r LEFT JOIN binding b ON b.b=q.b ORDER BY q.q;" ;;
 *) exit 64 ;;
esac
