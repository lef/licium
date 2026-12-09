WITH binding AS (SELECT subject_id,object_value FROM edge WHERE graph_id='attestations' AND predicate='binding-ref')
SELECT v.subject_id,v.object_value,CASE WHEN t.object_value IS NULL THEN 'rejected' ELSE 'accepted' END,CASE WHEN v.object_value='verified' THEN 'accepted' ELSE 'rejected' END
FROM edge v JOIN binding b ON b.subject_id=v.subject_id LEFT JOIN edge t ON t.graph_id='trust-definition' AND t.subject_id='trust-a' AND t.predicate='accepted-binding' AND t.object_value=b.object_value
WHERE v.graph_id='verification' AND v.predicate='outcome' ORDER BY v.subject_id;
