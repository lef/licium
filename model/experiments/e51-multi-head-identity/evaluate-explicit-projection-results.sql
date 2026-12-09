SELECT 'grant-retract',d.definition_id,'conflict','grant-retract-conflict' FROM case_definition d WHERE d.case_id='grant-retract'
UNION ALL
SELECT 'private-role',d.definition_id,'complete',f.predicate||':'||f.object_value FROM case_definition d JOIN accepted_head h ON h.case_id=d.case_id JOIN root_fact f ON f.root_id=h.root_id JOIN object_field o ON o.object_id=d.definition_id AND o.field_name='include-predicate' AND o.value_ref=f.predicate WHERE d.case_id='private-role'
ORDER BY 1;
