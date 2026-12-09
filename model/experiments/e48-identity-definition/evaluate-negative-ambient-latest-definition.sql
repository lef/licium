SELECT
    r.case_id,
    r.requested_definition,
    a.definition_object_id,
    d.result_id,
    CASE WHEN r.requested_definition = a.definition_object_id THEN 1 ELSE 0 END
FROM definition_request r
JOIN active_definition a
  ON a.observation_id = r.observation_id
 AND a.definition_lineage_id = 'def-employment'
JOIN definition_result d ON d.definition_object_id = a.definition_object_id
ORDER BY r.case_id;
