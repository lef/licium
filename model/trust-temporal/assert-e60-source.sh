#!/bin/sh
set -eu
source_sql=$1
local_sql=$2
peer_sql=$3
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e60-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e60-source-$1"; }
eq single-edge-table "SELECT count(*) FROM sqlite_master WHERE type='table' AND name='edge';" 1
eq three-secret-sentinels "SELECT count(DISTINCT subject_id) FROM edge WHERE graph_id='secrets' AND predicate='value';" 3
eq valid-and-invalid-definitions "SELECT count(DISTINCT CASE WHEN k.subject_id IS NULL THEN 'invalid' ELSE 'valid' END) FROM edge d LEFT JOIN edge k ON k.graph_id='supported-dependencies' AND k.subject_id=d.object_value AND k.predicate='kind' WHERE d.graph_id='definitions' AND d.predicate='dependency-ref';" 2
eq ordinary-read-no-transition "SELECT count(*) FROM edge WHERE graph_id='decision-uses' AND subject_id='ordinary-read' AND predicate='transition-ref';" 0
eq three-state-transition-uses "SELECT count(*) FROM edge WHERE graph_id='decision-uses' AND predicate='kind' AND object_value='state-transition';" 3
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','result-status','trust-disposition');" 0
eq six-replay-axes "SELECT count(DISTINCT subject_id) FROM edge WHERE graph_id='replay-axes' AND predicate='base';" 6
tmp=${TMPDIR:-/tmp}/licium-e60-source-$$
trap 'rm -rf "$tmp"' 0 1 2 3 15
mkdir "$tmp"
sqlite3 "$tmp/local.db" < "$local_sql"
sqlite3 "$tmp/peer.db" < "$peer_sql"
local_first=$(sqlite3 -batch -noheader "$tmp/local.db" 'SELECT object_ref FROM delivered ORDER BY step LIMIT 1;')
peer_first=$(sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT object_ref FROM delivered ORDER BY step LIMIT 1;')
test "$local_first" != "$peer_first" || { echo 'not ok e60-source-different-delivery-first' >&2; exit 1; }
echo 'ok e60-source-different-delivery-first'
sqlite3 -batch -noheader "$tmp/local.db" 'SELECT object_ref FROM delivered ORDER BY object_ref;' > "$tmp/local.tsv"
sqlite3 -batch -noheader "$tmp/peer.db" 'SELECT object_ref FROM delivered ORDER BY object_ref;' > "$tmp/peer.tsv"
diff -u "$tmp/local.tsv" "$tmp/peer.tsv" >/dev/null
echo 'ok e60-source-same-delivered-set'
