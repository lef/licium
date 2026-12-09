SELECT k.subject_id,d.object_value,t.object_value,c.object_value,q.object_value
FROM edge k
JOIN edge d ON d.graph_id=k.graph_id AND d.subject_id=k.subject_id AND d.predicate='definition-ref'
JOIN edge t ON t.graph_id=k.graph_id AND t.subject_id=k.subject_id AND t.predicate='time-binding-ref'
JOIN edge c ON c.graph_id=k.graph_id AND c.subject_id=k.subject_id AND c.predicate='cut-ref'
JOIN edge q ON q.graph_id=k.graph_id AND q.subject_id=k.subject_id AND q.predicate='query-kind'
WHERE k.graph_id='evaluation-requests' AND k.predicate='kind' AND k.object_value='trust-evaluation'
ORDER BY k.subject_id;
