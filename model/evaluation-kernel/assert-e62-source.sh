#!/bin/sh
set -eu
source_sql=$1; harness_sql=$2; local_sql=$3; peer_sql=$4
q(){ { cat "$source_sql"; cat "$harness_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e62-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e62-source-$1"; }
eq two-fixed-handlers "SELECT count(*) FROM implemented_handler;" 2
eq fake-claim-exists "SELECT count(*) FROM edge WHERE graph_id='claims' AND subject_id='claim-fake-handler' AND predicate='primitive-ref';" 1
eq fake-handler-absent "SELECT count(*) FROM implemented_handler WHERE primitive_ref='trusted-clock';" 0
eq semantics-mismatch-case "SELECT count(*) FROM edge WHERE graph_id='requirements' AND subject_id='definition-wrong-semantics' AND object_value='semantics-core-v2';" 1
eq no-result-source "SELECT count(*) FROM edge WHERE predicate IN ('status','resolution','finding');" 0
tmp=${TMPDIR:-/tmp}/licium-e62-source-$$; trap 'rm -rf "$tmp"' 0 1 2 3 15; mkdir "$tmp"
sqlite3 "$tmp/local.db" < "$local_sql"; sqlite3 "$tmp/peer.db" < "$peer_sql"
lf=$(sqlite3 -batch -noheader "$tmp/local.db" 'SELECT primitive_ref FROM delivered ORDER BY step LIMIT 1;'); pf=$(sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT primitive_ref FROM delivered ORDER BY step LIMIT 1;'); test "$lf" != "$pf"; echo 'ok e62-source-reverse-delivery-first'
sqlite3 -batch -noheader "$tmp/local.db" 'SELECT primitive_ref FROM delivered ORDER BY primitive_ref;' > "$tmp/local.tsv"; sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT primitive_ref FROM delivered ORDER BY primitive_ref;' > "$tmp/peer.tsv"; diff -u "$tmp/local.tsv" "$tmp/peer.tsv" >/dev/null; echo 'ok e62-source-same-delivered-set'
