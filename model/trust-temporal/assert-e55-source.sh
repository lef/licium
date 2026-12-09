#!/bin/sh
set -eu
if test "$#" -ne 1; then echo 'usage: assert-e55-source.sh SOURCE' >&2; exit 2; fi
source_sql=$1
query() { { cat "$source_sql"; printf '%s\n' "$1"; } | sqlite3 -batch -noheader :memory:; }
assert_at_least() { value=$(query "$2"); if test "$value" -lt "$3"; then echo "not ok e55-source-$1 count=$value minimum=$3" >&2; exit 1; fi; echo "ok e55-source-$1"; }
assert_zero() { value=$(query "$2"); if test "$value" != 0; then echo "not ok e55-source-$1 count=$value expected=0" >&2; exit 1; fi; echo "ok e55-source-$1"; }
tables=$(query "SELECT group_concat(name,',') FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';")
test "$tables" = edge || { echo "not ok e55-source-uniform-edge-table tables=$tables" >&2; exit 1; }
echo 'ok e55-source-uniform-edge-table'
assert_at_least same-time-different-cuts "SELECT count(DISTINCT c.object_value) FROM edge c JOIN edge t ON t.graph_id=c.graph_id AND t.subject_id=c.subject_id AND t.predicate='time-binding-ref' JOIN edge d ON d.graph_id=c.graph_id AND d.subject_id=c.subject_id AND d.predicate='definition-ref' WHERE c.graph_id='evaluation-requests' AND c.predicate='cut-ref' AND t.object_value='time-12-trusted' AND d.object_value='trust-compromise';" 2
assert_at_least same-cut-different-times "SELECT count(DISTINCT t.object_value) FROM edge c JOIN edge t ON t.graph_id=c.graph_id AND t.subject_id=c.subject_id AND t.predicate='time-binding-ref' JOIN edge d ON d.graph_id=c.graph_id AND d.subject_id=c.subject_id AND d.predicate='definition-ref' WHERE c.graph_id='evaluation-requests' AND c.predicate='cut-ref' AND c.object_value='cut-after' AND d.object_value='trust-prospective';" 2
assert_at_least receipt-and-revocation-distinct "SELECT count(DISTINCT object_value) FROM edge WHERE graph_id='cut-membership' AND subject_id='cut-after' AND predicate='contains' AND object_value IN ('receipt-revocation-1','revocation-1');" 2
assert_at_least untrusted-time-authority "SELECT count(*) FROM edge WHERE graph_id='time-authorities' AND predicate='disposition' AND object_value='untrusted';" 1
assert_zero expected-result-not-in-source "SELECT count(*) FROM edge WHERE predicate IN ('status','reason','trust-status');"
