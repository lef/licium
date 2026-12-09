#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e61-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e61-source-$1"; }
eq single-edge-table "SELECT count(*) FROM sqlite_master WHERE type='table' AND name='edge';" 1
eq same-definition-two-cuts "SELECT count(DISTINCT c.object_value) FROM edge d JOIN edge c ON c.graph_id=d.graph_id AND c.subject_id=d.subject_id AND c.predicate='cut-ref' WHERE d.graph_id='requests' AND d.predicate='definition-ref' AND d.object_value='definition-employment';" 2
eq distinct-cut-constraints "SELECT count(DISTINCT d.object_value) FROM edge i JOIN edge d ON d.graph_id='closures' AND d.subject_id=i.object_value AND d.predicate='dependency-ref' WHERE i.graph_id='closure-index' AND i.subject_id='definition-employment' AND d.object_value LIKE 'constraint-%';" 2
eq explicit-empty-graph "SELECT count(*) FROM edge WHERE graph_id='graphs' AND subject_id='bindings-empty';" 1
eq missing-graph-absent "SELECT count(*) FROM edge WHERE graph_id='graphs' AND subject_id='bindings-missing';" 0
eq secret-sentinel-exists "SELECT count(*) FROM edge WHERE graph_id='secrets' AND predicate='value';" 1
eq secret-outside-selection "SELECT count(*) FROM edge s JOIN edge v ON v.graph_id='selections' AND v.object_value=s.object_value WHERE s.graph_id='secrets';" 0
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','result-status','finding');" 0
