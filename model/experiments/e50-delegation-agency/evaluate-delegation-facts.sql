WITH d AS (SELECT object_id,
 max(CASE WHEN field_name='delegatee' THEN value_ref END) delegatee,
 max(CASE WHEN field_name='delegator' THEN value_ref END) delegator,
 max(CASE WHEN field_name='authority' THEN value_ref END) authority
 FROM object_field GROUP BY object_id)
SELECT object_id,delegatee,delegator,authority FROM d ORDER BY object_id;
