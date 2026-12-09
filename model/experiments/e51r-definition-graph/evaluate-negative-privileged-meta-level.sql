SELECT 'eval-validate-definition',t.object_value,'complete',0,1
FROM edge t
WHERE t.graph_id='definitions-e51r' AND t.subject_id='definitions-e51r' AND t.predicate='evaluation-target'
ORDER BY t.object_value;
