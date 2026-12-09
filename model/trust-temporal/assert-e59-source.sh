#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e59-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e59-source-$1"; }
eq same-cut-time-two-definitions "SELECT count(DISTINCT d.object_value) FROM edge d JOIN edge c ON c.graph_id=d.graph_id AND c.subject_id=d.subject_id AND c.predicate='cut-ref' JOIN edge t ON t.graph_id=d.graph_id AND t.subject_id=d.subject_id AND t.predicate='time-ref' WHERE d.graph_id='requests' AND d.predicate='definition-ref' AND c.object_value='cut-offline' AND t.object_value='time-20';" 2
eq three-bridge-cases "SELECT count(DISTINCT subject_id) FROM edge WHERE graph_id='bridges';" 3
eq bridge-outcome-variety "SELECT count(DISTINCT object_value) FROM edge WHERE graph_id='bridges' AND predicate='verification';" 2
eq offline-personal-objects "SELECT count(*) FROM edge WHERE graph_id='cuts' AND subject_id='cut-offline' AND predicate='contains';" 3
eq writer-not-authority-binding "SELECT count(*) FROM edge w JOIN edge d ON d.graph_id='definitions' AND d.object_value=w.object_value WHERE w.graph_id='objects' AND w.predicate='writer-ref';" 0
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','trust-status','reason');" 0
