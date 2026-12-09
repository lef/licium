#!/bin/sh
set -eu
source_sql=$1
q() { { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
assert_eq() { v=$(q "$2"); test "$v" = "$3" || { echo "not ok e56-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e56-source-$1"; }
assert_eq five-attestations-one-publication "SELECT count(DISTINCT subject_id)||':'||count(DISTINCT object_value) FROM edge WHERE graph_id='attestations' AND predicate='publication-ref';" '5:1'
assert_eq failed-with-accepted-binding "SELECT count(*) FROM edge v JOIN edge a ON a.graph_id='attestations' AND a.subject_id=v.subject_id AND a.predicate='binding-ref' JOIN edge t ON t.graph_id='trust-definition' AND t.predicate='accepted-binding' AND t.object_value=a.object_value WHERE v.graph_id='verification' AND v.predicate='outcome' AND v.object_value='failed';" 1
assert_eq verified-with-rejected-binding "SELECT count(*) FROM edge v JOIN edge a ON a.graph_id='attestations' AND a.subject_id=v.subject_id AND a.predicate='binding-ref' LEFT JOIN edge t ON t.graph_id='trust-definition' AND t.predicate='accepted-binding' AND t.object_value=a.object_value WHERE v.graph_id='verification' AND v.predicate='outcome' AND v.object_value='verified' AND t.object_value IS NULL;" 1
assert_eq no-result-status-in-source "SELECT count(*) FROM edge WHERE predicate IN ('status','trust-status','disposition');" 0
