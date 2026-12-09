#!/bin/sh
# shellcheck shell=sh
# tier: 1
# role: domain-logic
# SPEC: specs/contract.md
# Description: validate frozen dynamic Definition cases with SQLite
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/validator.db
sqlite3 "$db" 'CREATE TABLE cases(case_id TEXT,decode_state TEXT,structural TEXT,semantics TEXT,capability TEXT,negative_cycle TEXT,size INTEGER,refs_complete TEXT);'
awk -F '\t' '{printf "INSERT INTO cases VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,%d,\047%s\047);\n",$1,$2,$3,$4,$5,$6,$7,$8}' "$root/fixtures/validation-cases.tsv" | sqlite3 "$db"
sqlite3 -batch -noheader -tabs "$db" "SELECT case_id,
 CASE WHEN decode_state IN ('malformed','unknown') THEN 'Stored' WHEN structural='invalid' OR refs_complete='no' OR negative_cycle='yes' OR size>8 OR semantics<>'sem-v1' THEN CASE WHEN structural='invalid' OR refs_complete='no' THEN 'Decoded' ELSE 'WellFormed' END ELSE 'Validated' END,
 CASE WHEN decode_state='unknown' THEN 'retained' WHEN decode_state='ok' AND structural='ok' AND semantics='sem-v1' AND capability='select' AND negative_cycle='no' AND size<=8 AND refs_complete='yes' THEN 'accepted' ELSE 'rejected' END,
 CASE WHEN decode_state='malformed' THEN 'DECODE_FAILED' WHEN decode_state='unknown' THEN 'UNKNOWN_SCHEMA' WHEN structural='invalid' OR refs_complete='no' THEN 'MISSING_REQUIRED_REF' WHEN semantics<>'sem-v1' THEN 'UNSUPPORTED_SEMANTICS' WHEN negative_cycle='yes' THEN 'NEGATIVE_CYCLE' WHEN size>8 THEN 'RESOURCE_LIMIT' WHEN capability<>'select' THEN 'UNSUPPORTED_CAPABILITY' ELSE 'ACCEPTED' END,
 CASE WHEN decode_state='ok' AND structural='ok' AND semantics='sem-v1' AND capability='select' AND negative_cycle='no' AND size<=8 AND refs_complete='yes' THEN 1 ELSE 0 END
 FROM cases ORDER BY case_id;"
