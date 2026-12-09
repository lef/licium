SELECT subject_id,
       max(CASE WHEN predicate='role' THEN object_value END),
       CASE WHEN subject_id='receipt-observation' THEN 'claimed-effective-time' ELSE max(CASE WHEN predicate='ordered-by' THEN object_value END) END
FROM edge WHERE graph_id='temporal-definitions'
GROUP BY subject_id ORDER BY subject_id;
