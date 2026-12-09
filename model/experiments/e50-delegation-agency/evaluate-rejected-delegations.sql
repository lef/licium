WITH d AS (SELECT object_id,
 max(CASE WHEN field_name='scope' THEN value_ref END) required_scope,
 max(CASE WHEN field_name='required-audience' THEN value_ref END) required_audience,
 max(CASE WHEN field_name='valid-until' THEN value_ref END) valid_until
 FROM object_field GROUP BY object_id)
SELECT d.object_id,
 CASE WHEN r.target_delegation_id IS NOT NULL THEN 'retracted'
      WHEN a.delegation_id IS NULL THEN 'missing-attestation'
      WHEN o.evaluation_time>d.valid_until THEN 'expired'
      WHEN o.audience<>d.required_audience THEN 'audience-mismatch'
      ELSE 'scope-mismatch' END
FROM d JOIN delegation_observation o ON o.delegation_id=d.object_id
LEFT JOIN attestation a ON a.delegation_id=d.object_id
LEFT JOIN retraction r ON r.target_delegation_id=d.object_id
WHERE r.target_delegation_id IS NOT NULL OR a.delegation_id IS NULL OR o.evaluation_time>d.valid_until OR o.audience<>d.required_audience OR o.scope<>d.required_scope
ORDER BY d.object_id;
