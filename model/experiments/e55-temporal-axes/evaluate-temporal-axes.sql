SELECT subject_id,
       max(CASE WHEN predicate='role' THEN object_value END),
       max(CASE WHEN predicate='ordered-by' THEN object_value END)
FROM edge WHERE graph_id='temporal-definitions'
GROUP BY subject_id ORDER BY subject_id;
