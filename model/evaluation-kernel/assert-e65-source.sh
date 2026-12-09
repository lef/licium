#!/bin/sh
set -eu
source_sql=$1; local_sql=$2; peer_sql=$3
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e65-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e65-source-$1"; }
eq three-cache-executions "SELECT count(*) FROM edge WHERE graph_id='executions' AND predicate='mode' AND object_value='cache';" 3
eq three-semantic-values "SELECT count(DISTINCT object_value) FROM edge WHERE graph_id='semantic-results' AND predicate='selected-value';" 3
eq cached-secret-exists "SELECT count(*) FROM edge s JOIN edge c ON c.graph_id='cache-private' AND c.object_value=s.object_value WHERE s.graph_id='secrets';" 1
eq cached-secret-not-projected "SELECT count(*) FROM edge s JOIN edge p ON p.graph_id='result-projection' AND p.object_value=s.object_value WHERE s.graph_id='secrets';" 0
eq no-cache-disposition-source "SELECT count(*) FROM edge WHERE predicate IN ('cache-status','reason','difference-count');" 0
tmp=${TMPDIR:-/tmp}/licium-e65-source-$$; trap 'rm -rf "$tmp"' 0 1 2 3 15; mkdir "$tmp"; sqlite3 "$tmp/local.db" < "$local_sql"; sqlite3 "$tmp/peer.db" < "$peer_sql"
lf=$(sqlite3 -batch -noheader "$tmp/local.db" 'SELECT object_ref FROM delivered ORDER BY step LIMIT 1;'); pf=$(sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT object_ref FROM delivered ORDER BY step LIMIT 1;'); test "$lf" != "$pf"; echo 'ok e65-source-reverse-delivery-first'
sqlite3 -batch -noheader "$tmp/local.db" 'SELECT object_ref FROM delivered ORDER BY object_ref;' > "$tmp/local.tsv"; sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT object_ref FROM delivered ORDER BY object_ref;' > "$tmp/peer.tsv"; diff -u "$tmp/local.tsv" "$tmp/peer.tsv" >/dev/null; echo 'ok e65-source-same-delivered-set'
