INSERT OR IGNORE INTO pt3_pair_store (object_key, object_value)
SELECT
    'grant:' || fixture_group,
    json_object(
        'kind', 'grant-field',
        'fixture', fixture_id,
        'grant_id', fixture_group,
        'actor', subject,
        'field', attribute_or_relation,
        'value', object_or_literal,
        'type', value_type,
        'source', source,
        'interval', effective_interval
    )
FROM logical_record
WHERE fixture_id = 'F9'
  AND record_kind = 'delegation'
  AND operation = 'assert';

CREATE TABLE pt3_tuple_grant_field (
    fixture_id        TEXT NOT NULL,
    grant_id          TEXT NOT NULL,
    actor_id          TEXT NOT NULL,
    field_id          TEXT NOT NULL,
    field_value       TEXT NOT NULL,
    type_id           TEXT NOT NULL,
    field_source      TEXT NOT NULL,
    effective_interval TEXT NOT NULL,
    PRIMARY KEY (fixture_id, grant_id, field_id, field_value)
) WITHOUT ROWID;

INSERT OR IGNORE INTO pt3_tuple_grant_field (
    fixture_id,
    grant_id,
    actor_id,
    field_id,
    field_value,
    type_id,
    field_source,
    effective_interval
)
SELECT
    fixture_id,
    fixture_group,
    subject,
    attribute_or_relation,
    object_or_literal,
    value_type,
    source,
    effective_interval
FROM logical_record
WHERE fixture_id = 'F9'
  AND record_kind = 'delegation'
  AND operation = 'assert';

CREATE VIEW pair_f9_fields AS
SELECT
    json_extract(object_value, '$.fixture') AS fixture_id,
    json_extract(object_value, '$.grant_id') AS grant_id,
    json_extract(object_value, '$.actor') AS actor_id,
    json_extract(object_value, '$.field') AS field_id,
    json_extract(object_value, '$.value') AS field_value,
    json_extract(object_value, '$.interval') AS effective_interval
FROM pt3_pair_store
WHERE json_extract(object_value, '$.kind') = 'grant-field';

CREATE VIEW pair_f9_envelope AS
WITH assembled AS (
    SELECT
        fixture_id,
        grant_id,
        min(actor_id) AS actor_id,
        max(CASE WHEN field_id = 'principal' THEN field_value END) AS principal_id,
        max(CASE WHEN field_id = 'action' THEN field_value END) AS action_id,
        max(CASE WHEN field_id = 'resource' THEN field_value END) AS resource_id,
        max(CASE WHEN field_id = 'scope' THEN field_value END) AS scope_id,
        max(CASE WHEN field_id = 'redelegation' THEN field_value END) AS redelegation,
        min(effective_interval) AS effective_interval
    FROM pair_f9_fields
    GROUP BY fixture_id, grant_id
)
SELECT
    'pair' AS model,
    fixture_id,
    grant_id,
    'rev:action=' || action_id ||
    '|actor=' || actor_id ||
    '|interval=' || effective_interval ||
    '|principal=' || principal_id ||
    '|redelegation=' || redelegation ||
    '|resource=' || resource_id ||
    '|scope=' || scope_id AS revision_storage_id,
    actor_id,
    principal_id,
    action_id,
    resource_id,
    scope_id,
    redelegation,
    effective_interval
FROM assembled;

CREATE VIEW tuple_f9_envelope AS
WITH assembled AS (
    SELECT
        fixture_id,
        grant_id,
        min(actor_id) AS actor_id,
        max(CASE WHEN field_id = 'principal' THEN field_value END) AS principal_id,
        max(CASE WHEN field_id = 'action' THEN field_value END) AS action_id,
        max(CASE WHEN field_id = 'resource' THEN field_value END) AS resource_id,
        max(CASE WHEN field_id = 'scope' THEN field_value END) AS scope_id,
        max(CASE WHEN field_id = 'redelegation' THEN field_value END) AS redelegation,
        min(effective_interval) AS effective_interval
    FROM pt3_tuple_grant_field
    GROUP BY fixture_id, grant_id
)
SELECT
    'tuple' AS model,
    fixture_id,
    grant_id,
    'rev:action=' || action_id ||
    '|actor=' || actor_id ||
    '|interval=' || effective_interval ||
    '|principal=' || principal_id ||
    '|redelegation=' || redelegation ||
    '|resource=' || resource_id ||
    '|scope=' || scope_id AS revision_storage_id,
    actor_id,
    principal_id,
    action_id,
    resource_id,
    scope_id,
    redelegation,
    effective_interval
FROM assembled;

CREATE VIEW pt3_f9_envelope AS
SELECT * FROM pair_f9_envelope
UNION ALL
SELECT * FROM tuple_f9_envelope;

CREATE VIEW pt3_f9_evaluation AS
SELECT
    envelope.model,
    evaluation.case_id,
    evaluation.case_order,
    envelope.grant_id,
    CASE
        WHEN evaluation.evaluation_point = 't0' THEN 'unavailable'
        WHEN evaluation.evaluation_point = 't2' THEN 'unavailable'
        WHEN evaluation.requested_scope <> envelope.scope_id THEN 'unavailable'
        WHEN evaluation.redelegation_requested = 'yes'
         AND envelope.redelegation = 'forbidden' THEN 'unavailable'
        ELSE 'candidate'
    END AS authority_input_status,
    CASE
        WHEN evaluation.evaluation_point = 't0' THEN 'not-yet-effective'
        WHEN evaluation.evaluation_point = 't2' THEN 'expired'
        WHEN evaluation.requested_scope <> envelope.scope_id THEN 'scope-mismatch'
        WHEN evaluation.redelegation_requested = 'yes'
         AND envelope.redelegation = 'forbidden' THEN 'redelegation-forbidden'
        ELSE '-'
    END AS diagnostic
FROM pt3_f9_envelope AS envelope
CROSS JOIN grant_evaluation AS evaluation;
