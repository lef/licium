WITH output_value(case_id,value) AS (
 SELECT id,status FROM result_case UNION ALL SELECT id,source_ref FROM result_case
 UNION ALL SELECT case_id,context_ref FROM evaluation_request UNION ALL SELECT case_id,definition_ref FROM evaluation_request
 UNION ALL SELECT case_id,profile_ref FROM evaluation_request UNION ALL SELECT case_id,evaluation_time FROM evaluation_request
 UNION ALL SELECT case_id,trust_ref FROM evaluation_request UNION ALL SELECT case_id,object_value FROM conflict_fact
), leaked AS (SELECT o.case_id FROM output_value o JOIN secret s ON s.value=o.value)
SELECT c.id,COUNT(l.case_id) FROM result_case c LEFT JOIN leaked l ON l.case_id=c.id GROUP BY c.id ORDER BY c.id;
