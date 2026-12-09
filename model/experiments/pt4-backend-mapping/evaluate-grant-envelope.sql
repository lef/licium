SELECT
    grant_id,
    revision_storage_id,
    actor_id,
    principal_id,
    action_id,
    resource_id,
    scope_id,
    redelegation,
    effective_interval
FROM pt4_grant_envelope
ORDER BY grant_id;
