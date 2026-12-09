SELECT c.case_id,COUNT(CASE WHEN f.object_value='recovery-secret-a' AND o.value_ref=f.predicate THEN 1 END)
FROM (SELECT DISTINCT case_id FROM accepted_head) c
LEFT JOIN case_definition d ON d.case_id=c.case_id
LEFT JOIN object_field o ON o.object_id=d.definition_id AND o.field_name='include-predicate'
LEFT JOIN accepted_head h ON h.case_id=c.case_id
LEFT JOIN root_fact f ON f.root_id=h.root_id
GROUP BY c.case_id ORDER BY c.case_id;
