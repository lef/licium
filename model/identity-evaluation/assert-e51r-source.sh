#!/bin/sh

set -eu

if test "$#" -ne 1; then
    echo 'usage: assert-e51r-source.sh SOURCE' >&2
    exit 2
fi

source_sql=$1

check_count() {
    label=$1
    sql=$2
    minimum=$3
    count=$({ cat "$source_sql"; printf '%s\n' "$sql"; } | sqlite3 -batch -noheader :memory:)
    case $count in
        ''|*[!0-9]*) echo "invalid e51r assertion count for $label: $count" >&2; exit 1 ;;
    esac
    if test "$count" -lt "$minimum"; then
        echo "not ok e51r-source-$label count=$count minimum=$minimum" >&2
        exit 1
    fi
    echo "ok e51r-source-$label"
}

check_exact_zero() {
    label=$1
    sql=$2
    count=$({ cat "$source_sql"; printf '%s\n' "$sql"; } | sqlite3 -batch -noheader :memory:)
    if test "$count" != 0; then
        echo "not ok e51r-source-$label count=$count expected=0" >&2
        exit 1
    fi
    echo "ok e51r-source-$label"
}

tables=$({ cat "$source_sql"; printf '%s\n' "SELECT group_concat(name,',') FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name;"; } | sqlite3 -batch -noheader :memory:)
if test "$tables" != edge; then
    echo "not ok e51r-source-uniform-edge-table tables=$tables" >&2
    exit 1
fi
echo 'ok e51r-source-uniform-edge-table'

check_count same-source-distinct-definitions "SELECT count(DISTINCT d.object_value) FROM edge g JOIN edge d ON d.graph_id=g.graph_id AND d.subject_id=g.subject_id AND d.predicate='definition-ref' WHERE g.graph_id='evaluations-e51r' AND g.predicate='source-graph-ref' AND g.object_value='heads-grant-retract';" 2
check_count same-lineage-witness "SELECT count(*) FROM edge l JOIN edge r ON r.graph_id=l.graph_id AND r.predicate='lineage' AND r.object_value=l.object_value WHERE l.graph_id='heads-grant-retract' AND l.predicate='lineage' AND EXISTS(SELECT 1 FROM edge e WHERE e.graph_id=l.graph_id AND e.subject_id=l.subject_id AND e.predicate='effect' AND e.object_value='grant') AND EXISTS(SELECT 1 FROM edge e WHERE e.graph_id=r.graph_id AND e.subject_id=r.subject_id AND e.predicate='effect' AND e.object_value='retract');" 1
check_count definition-source-target "SELECT count(*) FROM edge t JOIN edge k ON k.graph_id=t.graph_id AND k.subject_id=t.object_value AND k.predicate='kind' AND k.object_value='definition' WHERE t.graph_id='definitions-e51r' AND t.subject_id='definitions-e51r' AND t.predicate='evaluation-target';" 1
check_exact_zero privileged-meta-classification "SELECT count(*) FROM edge WHERE lower(predicate) IN ('meta','meta-level','level-0','level-1','level-2') OR lower(object_value) IN ('meta-level','level-0','level-1','level-2');"
check_exact_zero unresolved-evaluation-pins "SELECT count(*) FROM edge p WHERE p.graph_id='evaluations-e51r' AND p.predicate IN ('semantics-ref','definition-ref','source-graph-ref','binding-graph-ref') AND NOT EXISTS(SELECT 1 FROM edge x WHERE x.subject_id=p.object_value OR x.graph_id=p.object_value);"
