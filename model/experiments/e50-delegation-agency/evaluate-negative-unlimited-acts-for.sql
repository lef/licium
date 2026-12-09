WITH d AS (SELECT object_id,max(CASE WHEN field_name='delegatee' THEN value_ref END) delegatee,max(CASE WHEN field_name='delegator' THEN value_ref END) delegator,max(CASE WHEN field_name='authority' THEN value_ref END) authority FROM object_field GROUP BY object_id)
SELECT c.case_id,d.delegatee,'acts-for',d.delegator,d.authority,'unlimited'
FROM evaluation_case c JOIN d ON d.object_id=c.delegation_id ORDER BY c.case_id;
