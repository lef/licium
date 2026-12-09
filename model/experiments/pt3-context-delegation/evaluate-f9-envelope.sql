SELECT
    model,
    fixture_id,
    grant_id,
    revision_storage_id,
    actor_id,
    principal_id,
    action_id,
    resource_id,
    scope_id,
    redelegation,
    effective_interval
FROM pt3_f9_envelope
ORDER BY model, fixture_id, grant_id;
