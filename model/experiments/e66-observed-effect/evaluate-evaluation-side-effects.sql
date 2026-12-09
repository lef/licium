SELECT e.subject_id,0,CASE WHEN e.object_value='yes' THEN 1 ELSE 0 END,0 FROM edge e WHERE e.graph_id='evaluations' AND e.predicate='persist-result' ORDER BY e.subject_id;
