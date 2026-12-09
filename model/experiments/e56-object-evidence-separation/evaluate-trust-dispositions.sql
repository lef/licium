WITH binding AS (
 SELECT o.subject_id binding_ref,CASE WHEN t.object_value IS NULL THEN 'rejected' ELSE 'accepted' END disposition FROM edge o LEFT JOIN edge t ON t.graph_id='trust-definition' AND t.subject_id='trust-a' AND t.predicate='accepted-binding' AND t.object_value=o.subject_id WHERE o.graph_id='objects' AND o.predicate='kind' AND o.object_value='key-binding'
)
SELECT v.subject_id,v.object_value,b.disposition,CASE WHEN v.object_value='verified' AND b.disposition='accepted' THEN 'accepted' ELSE 'rejected' END
FROM edge v JOIN edge a ON a.graph_id='attestations' AND a.subject_id=v.subject_id AND a.predicate='binding-ref' JOIN binding b ON b.binding_ref=a.object_value
WHERE v.graph_id='verification' AND v.predicate='outcome' ORDER BY v.subject_id;
