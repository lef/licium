#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e64-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e64-source-$1"; }
eq occurrence-a-three-deliveries "SELECT count(*) FROM edge WHERE graph_id='deliveries' AND predicate='occurrence-ref' AND object_value='occ-a';" 3
eq occurrence-a-two-payloads "SELECT count(DISTINCT p.object_value) FROM edge o JOIN edge p ON p.graph_id=o.graph_id AND p.subject_id=o.subject_id AND p.predicate='payload-ref' WHERE o.graph_id='deliveries' AND o.predicate='occurrence-ref' AND o.object_value='occ-a';" 2
eq same-pin-requests "SELECT count(*) FROM (SELECT object_value FROM edge WHERE graph_id='request-pins' AND subject_id='request-a' EXCEPT SELECT object_value FROM edge WHERE graph_id='request-pins' AND subject_id='request-b');" 0
eq different-pin-requests "SELECT count(*) FROM (SELECT object_value FROM edge WHERE graph_id='request-pins' AND subject_id='request-a' EXCEPT SELECT object_value FROM edge WHERE graph_id='request-pins' AND subject_id='request-c');" 1
eq two-required-operations "SELECT count(*) FROM edge WHERE graph_id='required-operations' AND predicate='requires-role';" 2
eq candidate-role-count-range "SELECT min(n)||':'||max(n) FROM (SELECT subject_id,count(*) n FROM edge WHERE graph_id='candidates' GROUP BY subject_id);" '1:4'
eq nonsemantic-observations-differ "SELECT count(DISTINCT object_value) FROM edge WHERE graph_id='executor-observations' AND predicate='instance';" 2
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','disposition','equivalent');" 0
