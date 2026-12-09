SELECT p.object_value,r.object_value,count(DISTINCT p.subject_id),count(DISTINCT r.object_value),count(DISTINCT p.object_value)
FROM edge p JOIN edge pub ON pub.graph_id='objects' AND pub.subject_id=p.object_value AND pub.predicate='kind' AND pub.object_value='publication' JOIN edge r ON r.graph_id='objects' AND r.subject_id=p.object_value AND r.predicate='refers-to'
WHERE p.graph_id='attestations' AND p.predicate='publication-ref' GROUP BY p.object_value,r.object_value ORDER BY p.object_value;
