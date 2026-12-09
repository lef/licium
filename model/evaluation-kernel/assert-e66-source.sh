#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e66-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e66-source-$1"; }
eq six-evaluations "SELECT count(*) FROM edge WHERE graph_id='evaluations' AND predicate='result-ref';" 6
eq five-effect-attempts "SELECT count(*) FROM edge WHERE graph_id='effects' AND predicate='result-ref';" 5
eq two-transition-proposals "SELECT count(*) FROM edge WHERE graph_id='effects' AND predicate='transition-ref';" 2
eq two-observation-proposals "SELECT count(*) FROM edge WHERE graph_id='effects' AND predicate='observation-ref';" 2
eq stale-precondition-differs "SELECT count(*) FROM edge x JOIN edge o ON o.graph_id=x.graph_id AND o.subject_id=x.subject_id AND o.predicate='observed-state' WHERE x.graph_id='effects' AND x.subject_id='effect-stale' AND x.predicate='expected-state' AND x.object_value<>o.object_value;" 1
eq incomplete-result-exists "SELECT count(*) FROM edge WHERE graph_id='results' AND subject_id='result-incomplete' AND predicate='completeness' AND object_value='incomplete';" 1
eq retry-prior-effect "SELECT count(*) FROM edge WHERE graph_id='effects' AND subject_id='effect-retry' AND predicate='prior-effect-ref';" 1
eq duplicate-effect-delivery "SELECT count(*) FROM edge WHERE graph_id='effect-deliveries' AND predicate='effect-ref' AND object_value='effect-head-accept';" 2
eq no-effect-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','reason','transition-count','observation-count');" 0
