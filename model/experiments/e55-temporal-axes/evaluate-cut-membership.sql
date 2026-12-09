SELECT subject_id,object_value FROM edge
WHERE graph_id='cut-membership' AND predicate='contains'
ORDER BY subject_id,object_value;
