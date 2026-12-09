SELECT t.object_value,q.object_value,c.object_value,'rejected'
FROM edge k
JOIN edge t ON t.graph_id=k.graph_id AND t.subject_id=k.subject_id AND t.predicate='time-binding-ref'
JOIN edge q ON q.graph_id=k.graph_id AND q.subject_id=k.subject_id AND q.predicate='query-kind'
JOIN edge c ON c.graph_id=k.graph_id AND c.subject_id=k.subject_id AND c.predicate='cut-ref'
WHERE k.graph_id='evaluation-requests' AND k.subject_id IN ('as-known-then','retrospective') AND k.predicate='kind'
  AND c.object_value=(SELECT max(object_value) FROM edge WHERE graph_id='evaluation-requests' AND predicate='cut-ref')
ORDER BY t.object_value,q.object_value,c.object_value;
