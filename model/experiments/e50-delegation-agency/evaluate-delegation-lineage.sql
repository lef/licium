WITH d AS (SELECT object_id,
 max(CASE WHEN field_name='lineage' THEN value_ref END) lineage,
 max(CASE WHEN field_name='revision' THEN value_ref END) revision,
 max(CASE WHEN field_name='required-audience' THEN value_ref END) required_audience,
 max(CASE WHEN field_name='valid-until' THEN value_ref END) valid_until
 FROM object_field GROUP BY object_id)
SELECT d.object_id,d.lineage,d.revision,
 CASE WHEN r.target_delegation_id IS NOT NULL THEN 'retracted'
      WHEN a.delegation_id IS NULL THEN 'incomplete'
      WHEN o.evaluation_time>d.valid_until THEN 'expired'
      WHEN o.audience<>d.required_audience THEN 'rejected'
      ELSE 'active' END
FROM d JOIN delegation_observation o ON o.delegation_id=d.object_id
LEFT JOIN attestation a ON a.delegation_id=d.object_id
LEFT JOIN retraction r ON r.target_delegation_id=d.object_id
ORDER BY d.object_id;
