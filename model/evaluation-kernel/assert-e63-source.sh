#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e63-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e63-source-$1"; }
eq diamond-two-parents "SELECT count(*) FROM edge WHERE graph_id='definitions' AND subject_id='definition-diamond' AND predicate='depends-on';" 2
eq diamond-one-shared-target "SELECT count(DISTINCT s.object_value) FROM edge p JOIN edge s ON s.graph_id=p.graph_id AND s.subject_id=p.object_value WHERE p.graph_id='definitions' AND p.subject_id='definition-diamond';" 1
eq reciprocal-cycle "SELECT count(*) FROM edge a JOIN edge b ON b.graph_id=a.graph_id AND b.subject_id=a.object_value AND b.object_value=a.subject_id WHERE a.graph_id='definitions' AND a.subject_id='definition-cycle';" 1
eq missing-dependency-absent "SELECT count(*) FROM edge WHERE graph_id='known-definitions' AND subject_id='definition-absent';" 0
eq semantic-limit-exhausted "SELECT count(*) FROM edge m JOIN edge r ON r.graph_id=m.graph_id AND r.subject_id=m.subject_id AND r.predicate='required-depth' WHERE m.graph_id='semantic-limits' AND m.predicate='max-depth' AND CAST(r.object_value AS INTEGER)>CAST(m.object_value AS INTEGER);" 1
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','finding','application-count');" 0
