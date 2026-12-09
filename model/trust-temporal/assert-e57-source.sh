#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e57-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e57-source-$1"; }
eq overlap-two-bindings "SELECT count(*) FROM edge b JOIN edge vf ON vf.graph_id=b.graph_id AND vf.subject_id=b.subject_id AND vf.predicate='valid-from' JOIN edge vt ON vt.graph_id=b.graph_id AND vt.subject_id=b.subject_id AND vt.predicate='valid-to' WHERE b.graph_id='bindings' AND b.predicate='valid-from' AND 15 BETWEEN CAST(vf.object_value AS INTEGER) AND CAST(vt.object_value AS INTEGER);" 2
eq reverse-delivery-same-set "WITH a AS(SELECT object_value FROM edge WHERE graph_id='delivery-a'),b AS(SELECT object_value FROM edge WHERE graph_id='delivery-b'),d AS(SELECT object_value FROM a EXCEPT SELECT object_value FROM b UNION ALL SELECT object_value FROM b EXCEPT SELECT object_value FROM a) SELECT count(*) FROM d;" 0
eq reverse-delivery-different-first "SELECT (SELECT object_value FROM edge WHERE graph_id='delivery-a' AND predicate='1')=(SELECT object_value FROM edge WHERE graph_id='delivery-b' AND predicate='1');" 0
eq accepted-and-rejected-issuers "SELECT count(DISTINCT CASE WHEN t.object_value IS NULL THEN 'rejected' ELSE 'accepted' END) FROM edge i LEFT JOIN edge t ON t.graph_id='trust-definition' AND t.predicate='accepted-binding' AND t.object_value=i.object_value WHERE i.graph_id='rotation-evidence' AND i.predicate='issuer-binding-ref';" 2
eq retained-old-binding-requests "SELECT count(*) FROM edge WHERE graph_id='historical-requests' AND predicate='binding-ref' AND object_value='binding-old';" 3
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','continuity-status','reason');" 0
