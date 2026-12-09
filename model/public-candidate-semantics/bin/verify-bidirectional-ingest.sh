#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-runner
# SPEC: specs/testing.md
# Description: prove portable parity after actual flat-file-to-SQLite and SQLite-to-flat-file logical-cut ingest
# Globals: SQLITE3 may select the SQLite CLI
# Arguments: none
# Outputs: E161_BIDIRECTIONAL_INGEST_VALID with exact direction, fixture, and report counts
# Returns: zero only when complete fixture bytes survive SQLite storage/export and both receiver evaluations match
# State Effects: creates and removes one private SQLite store, fixture export, and evaluator reports
# Idempotency: repeated runs leave tracked state unchanged and produce the same marker
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 0 ] || { printf 'E161_BIDIRECTIONAL_INGEST_USAGE\n' >&2; exit 2; }
bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
fixtures=$project/fixtures
sqlite3_cli=${SQLITE3:-sqlite3}
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e161-ingest.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM

# This is the complete logical cut consumed by both E156/E158-E162 evaluators.
# The SQLite store retains each file as one BLOB so headers, row order, tabs,
# terminal newlines, and otherwise opaque bytes survive the round trip exactly.
fixture_names='e156-semantics-objects.tsv
e156-version-cases.tsv
e158-operations.tsv
e158-resource-cases.tsv
e159-context-cases.tsv
e159-context-selection.tsv
e159-contexts.tsv
e159-values.tsv
e160-delegation-cases.tsv
e160-delegations.tsv
e160-domain-requests.tsv
e160-domain-values.tsv
e161-definitions.tsv
e161-evolution-cases.tsv
e161-receipts.tsv
e162-evidence-mappings.tsv
e162-heads.tsv'
portable_reports='e159-identities
e159-context-controls
e160-delegation-results
e160-domain-selection
e161-evolution'

# Shared source cut evaluated independently before either directional assertion.
sh "$bin_dir/evaluate-posix.sh" "$work/source-posix"

# flat-file -> SQLite: evaluate-sqlite imports the frozen TSV cut into its fresh
# relational store before producing receiver reports.
LICIUM_FIXTURE_DIR=$fixtures "$bin_dir/evaluate-sqlite.sh" "$work/flat-to-sqlite"

for report in $portable_reports; do
    cmp "$project/expected/$report.tsv" "$work/flat-to-sqlite/$report.tsv"
    cmp "$work/source-posix/$report.tsv" "$work/flat-to-sqlite/$report.tsv"
done

# SQLite -> flat-file: ingest every complete source file into a separate SQLite
# BLOB store, export a fresh fixture tree from that store, prove exact byte
# survival, then make the POSIX evaluator consume only the exported tree.
store=$work/logical-cut.sqlite
exported=$work/sqlite-exported-fixtures
mkdir -p "$exported"
"$sqlite3_cli" -batch "$store" \
    "CREATE TABLE fixture_bytes(path TEXT PRIMARY KEY, bytes BLOB NOT NULL CHECK(typeof(bytes)='blob'));"

fixture_count=0
for name in $fixture_names; do
    source=$fixtures/$name
    [ -f "$source" ] || { printf 'E161_INGEST_FIXTURE_MISSING: %s\n' "$name" >&2; exit 1; }
    "$sqlite3_cli" -batch "$store" \
        "INSERT INTO fixture_bytes(path, bytes) VALUES('$name', readfile('$source'));"
    fixture_count=$((fixture_count + 1))
done

stored_count=$("$sqlite3_cli" -batch -noheader "$store" 'SELECT count(*) FROM fixture_bytes;')
[ "$stored_count" -eq "$fixture_count" ] || { printf 'E161_INGEST_STORE_INCOMPLETE\n' >&2; exit 1; }

for name in $fixture_names; do
    "$sqlite3_cli" -batch -noheader "$store" \
        "SELECT writefile('$exported/$name', bytes) FROM fixture_bytes WHERE path='$name';" >/dev/null
    cmp "$fixtures/$name" "$exported/$name"
done

LICIUM_FIXTURE_DIR=$exported "$bin_dir/evaluate-posix.sh" "$work/sqlite-to-flat"

report_count=0
for report in $portable_reports; do
    cmp "$project/expected/$report.tsv" "$work/sqlite-to-flat/$report.tsv"
    cmp "$work/flat-to-sqlite/$report.tsv" "$work/sqlite-to-flat/$report.tsv"
    report_count=$((report_count + 1))
done

printf 'E161_BIDIRECTIONAL_INGEST_VALID directions=2 fixtures=%s reports=%s\n' \
    "$fixture_count" "$report_count"
