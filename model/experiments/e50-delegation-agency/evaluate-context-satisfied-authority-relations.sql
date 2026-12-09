WITH d AS (SELECT object_id,
 max(CASE WHEN field_name='delegatee' THEN value_ref END) delegatee,
 max(CASE WHEN field_name='delegator' THEN value_ref END) delegator,
 max(CASE WHEN field_name='authority' THEN value_ref END) authority,
 max(CASE WHEN field_name='constraint' THEN value_ref END) constraint_value,
 max(CASE WHEN field_name='scope' THEN value_ref END) required_scope,
 max(CASE WHEN field_name='required-audience' THEN value_ref END) required_audience,
 max(CASE WHEN field_name='valid-until' THEN value_ref END) valid_until
 FROM object_field GROUP BY object_id)
SELECT c.case_id,d.delegatee,'acts-for',d.delegator,d.authority,d.constraint_value
FROM evaluation_case c JOIN d ON d.object_id=c.delegation_id
JOIN delegation_observation o ON o.delegation_id=d.object_id
JOIN attestation a ON a.delegation_id=d.object_id
LEFT JOIN retraction r ON r.target_delegation_id=d.object_id
WHERE o.scope=d.required_scope AND o.audience=d.required_audience AND o.evaluation_time<=d.valid_until AND r.target_delegation_id IS NULL
ORDER BY c.case_id;
