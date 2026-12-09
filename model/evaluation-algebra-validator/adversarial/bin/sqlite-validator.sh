#!/bin/sh
# shellcheck shell=sh
set -eu
input=${1:?validator cases required}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT HUP INT TERM
db=$tmp/v.db
sqlite3 "$db" 'CREATE TABLE c(id TEXT,dec TEXT,str TEXT,sem TEXT,cap TEXT,neg TEXT,size INTEGER,refs TEXT);'
awk -F '\t' '{printf "INSERT INTO c VALUES(\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,\047%s\047,%d,\047%s\047);\n",$1,$2,$3,$4,$5,$6,$7,$8}' "$input" | sqlite3 "$db"
mutant=${MUTANT:-}
sqlite3 -batch -noheader -tabs "$db" "SELECT id,
 CASE WHEN dec='malformed' THEN CASE WHEN '$mutant'='EV2' THEN 'Decoded' ELSE 'Stored' END WHEN dec='unknown' THEN 'Stored' WHEN str='invalid' OR (refs='no' AND '$mutant'<>'EV4') THEN 'Decoded' WHEN sem<>'sem-v1' OR neg='yes' OR size>8 THEN 'WellFormed' ELSE 'Validated' END,
 CASE WHEN dec='unknown' THEN 'retained' WHEN dec='ok' AND str='ok' AND (refs='yes' OR '$mutant'='EV4') AND sem='sem-v1' AND neg='no' AND size<=8 AND (cap='select' OR '$mutant'='EV16') THEN 'accepted' ELSE 'rejected' END,
 CASE WHEN dec='malformed' THEN 'DECODE_FAILED' WHEN dec='unknown' THEN 'UNKNOWN_SCHEMA' WHEN str='invalid' OR (refs='no' AND '$mutant'<>'EV4') THEN 'MISSING_REQUIRED_REF' WHEN sem<>'sem-v1' THEN 'UNSUPPORTED_SEMANTICS' WHEN neg='yes' THEN 'NEGATIVE_CYCLE' WHEN size>8 THEN 'RESOURCE_LIMIT' WHEN cap<>'select' AND '$mutant'<>'EV16' THEN 'UNSUPPORTED_CAPABILITY' ELSE 'ACCEPTED' END,
 CASE WHEN dec='ok' AND str='ok' AND (refs='yes' OR '$mutant'='EV4') AND sem='sem-v1' AND neg='no' AND size<=8 AND (cap='select' OR '$mutant'='EV16') THEN 1 ELSE 0 END
 FROM c ORDER BY id;"
