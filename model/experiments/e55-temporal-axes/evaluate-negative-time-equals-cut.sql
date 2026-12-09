SELECT 'time-12-trusted',q.object_value,c.object_value,'accepted'
FROM edge k
JOIN edge q ON q.graph_id=k.graph_id AND q.subject_id=k.subject_id AND q.predicate='query-kind'
JOIN edge c ON c.graph_id=k.graph_id AND c.subject_id=k.subject_id AND c.predicate='cut-ref'
WHERE k.graph_id='evaluation-requests' AND k.subject_id IN ('as-known-then','retrospective') AND k.predicate='kind'
ORDER BY q.object_value,c.object_value;
