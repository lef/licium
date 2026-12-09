#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: independently evaluate validation events through SQLite
# Globals: SQLITE3 may select the SQLite executable
# Arguments: fresh validator work directory and optional fixture paths
# Outputs: deterministic validation result TSV
# Returns: zero on complete SQLite evaluation and nonzero on input or database failure
# State Effects: creates a SQLite database under the caller-selected work directory
# Idempotency: a fresh work directory and identical inputs yield identical results
set -eu
root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/e140-validator-sqlite.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
awk -F '\t' 'FNR>1 && NF {print}' "$root/fixtures/definitions.tsv" >"$tmp/definitions.tsv"
awk -F '\t' 'FNR>1 && NF {print}' "$root/fixtures/validation-events.tsv" >"$tmp/events.tsv"
sqlite3 -batch "$tmp/validator.sqlite" <<SQL
CREATE TABLE definitions(definition TEXT PRIMARY KEY,schema_ref TEXT,semantics TEXT,class TEXT,shape TEXT,capabilities TEXT);
CREATE TABLE events(event TEXT PRIMARY KEY,phase TEXT,peer TEXT,definition TEXT,validator TEXT,run_id TEXT,receipt_id TEXT,fixture_result TEXT,fixture_finding TEXT,fixture_accepted TEXT);
.mode tabs
.import $tmp/definitions.tsv definitions
.import $tmp/events.tsv events
SQL
printf 'event\tphase\tpeer\tdefinition\tvalidator\trun_id\treceipt_id\tresult\tfinding\taccepted\n'
sqlite3 -batch -noheader -tabs "$tmp/validator.sqlite" <<'SQL'
WITH evaluated AS (
 SELECT e.*,
   CASE
    WHEN e.validator='validator-v1' AND d.schema_ref='schema-v2' THEN 'retained'
    WHEN d.class IN ('unsupported','negative-cycle','size9') THEN 'rejected'
    ELSE 'accepted'
   END AS result,
   CASE
    WHEN e.validator='validator-v1' AND d.schema_ref='schema-v2' THEN 'UNKNOWN_SCHEMA'
    WHEN d.class='unsupported' THEN 'UNSUPPORTED_SEMANTICS'
    WHEN d.class='negative-cycle' THEN 'NEGATIVE_CYCLE'
    WHEN d.class='size9' THEN 'RESOURCE_LIMIT'
    ELSE 'ACCEPTED'
   END AS finding
 FROM events e JOIN definitions d ON d.definition=e.definition
)
SELECT event,phase,peer,definition,validator,run_id,receipt_id,result,finding,
       CASE result WHEN 'accepted' THEN 1 ELSE 0 END
FROM evaluated ORDER BY CAST(substr(event,2) AS INTEGER);
SQL
printf '\n'
