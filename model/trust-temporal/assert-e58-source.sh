#!/bin/sh
set -eu
source_sql=$1
q(){ { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
eq(){ v=$(q "$2"); test "$v" = "$3" || { echo "not ok e58-source-$1 value=$v expected=$3" >&2; exit 1; }; echo "ok e58-source-$1"; }
eq same-time-different-cuts "SELECT count(DISTINCT c.object_value) FROM edge c JOIN edge t ON t.graph_id=c.graph_id AND t.subject_id=c.subject_id AND t.predicate='time-ref' JOIN edge b ON b.graph_id=c.graph_id AND b.subject_id=c.subject_id AND b.predicate='binding-ref' WHERE c.graph_id='requests' AND c.predicate='cut-ref' AND t.object_value='time-12' AND b.object_value='binding-old';" 2
eq same-evidence-different-definitions "SELECT count(DISTINCT d.object_value) FROM edge d JOIN edge c ON c.graph_id=d.graph_id AND c.subject_id=d.subject_id AND c.predicate='cut-ref' JOIN edge b ON b.graph_id=d.graph_id AND b.subject_id=d.subject_id AND b.predicate='binding-ref' WHERE d.graph_id='requests' AND d.predicate='definition-ref' AND c.object_value='cut-after' AND b.object_value='binding-old';" 2
eq verified-currently-rejected "SELECT count(*) FROM edge a JOIN edge v ON v.graph_id=a.graph_id AND v.subject_id=a.subject_id AND v.predicate='verification' WHERE a.graph_id='attestations' AND a.predicate='binding-ref' AND a.object_value='binding-old' AND v.object_value='verified';" 1
eq three-preserved-results "SELECT count(*) FROM edge WHERE graph_id='recorded-results' AND predicate='has-result';" 3
eq untrusted-effective-time "SELECT count(*) FROM edge r JOIN edge a ON a.graph_id=r.graph_id AND a.subject_id=r.subject_id AND a.predicate='time-authority' JOIN edge d ON d.graph_id='time-authorities' AND d.subject_id=a.object_value AND d.predicate='disposition' WHERE r.graph_id='revocations' AND r.predicate='claimed-effective-time' AND d.object_value='untrusted';" 1
eq no-result-status-source "SELECT count(*) FROM edge WHERE predicate IN ('status','trust-disposition','reason');" 0
