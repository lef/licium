INSERT OR IGNORE INTO pair_store (object_key, object_value)
SELECT
    'fact:' || lower(hex(
        subject || char(31) || attribute_or_relation || char(31) ||
        value_type || char(31) || object_or_literal
    )),
    json_object(
        'kind', 'fact',
        'fixture', fixture_id,
        'subject', subject,
        'semantic', attribute_or_relation,
        'type', value_type,
        'object', object_or_literal
    )
FROM logical_record
WHERE fixture_id = 'F7'
  AND operation = 'assert';

INSERT OR IGNORE INTO pair_store (object_key, object_value)
SELECT
    'att:' || lower(hex(
        source || char(31) ||
        'fact:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        ))
    )),
    json_object(
        'kind', 'attestation',
        'fixture', fixture_id,
        'source', source,
        'fact_key', 'fact:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        )),
        'added', 1
    )
FROM logical_record
WHERE fixture_id = 'F7'
  AND operation = 'assert';

INSERT OR IGNORE INTO tuple_assertion_state (
    fixture_id,
    entity_id,
    semantic_id,
    type_id,
    object_value,
    source_id,
    added
)
SELECT
    fixture_id,
    subject,
    attribute_or_relation,
    value_type,
    object_or_literal,
    source,
    1
FROM logical_record
WHERE fixture_id = 'F7'
  AND operation = 'assert';

CREATE VIEW pair_f7_current AS
WITH attestations AS (
    SELECT
        json_extract(object_value, '$.source') AS source_id,
        json_extract(object_value, '$.fact_key') AS fact_key
    FROM pair_store
    WHERE json_extract(object_value, '$.kind') = 'attestation'
      AND json_extract(object_value, '$.fixture') = 'F7'
      AND json_extract(object_value, '$.added') = 1
), facts AS (
    SELECT
        object_key AS fact_key,
        json_extract(object_value, '$.subject') AS subject_id,
        json_extract(object_value, '$.semantic') AS semantic_id,
        json_extract(object_value, '$.type') AS type_id,
        json_extract(object_value, '$.object') AS object_value
    FROM pair_store
    WHERE json_extract(object_value, '$.kind') = 'fact'
      AND json_extract(object_value, '$.fixture') = 'F7'
)
SELECT
    'pair' AS model,
    'F7' AS fixture_id,
    facts.subject_id,
    facts.semantic_id,
    facts.type_id,
    facts.object_value,
    attestations.source_id
FROM attestations
JOIN facts USING (fact_key);

CREATE VIEW tuple_f7_current AS
SELECT
    'tuple' AS model,
    'F7' AS fixture_id,
    entity_id AS subject_id,
    semantic_id,
    type_id,
    object_value,
    source_id
FROM tuple_assertion_state
WHERE fixture_id = 'F7'
  AND added = 1;

CREATE VIEW pt2_f7_current AS
SELECT * FROM pair_f7_current
UNION ALL
SELECT * FROM tuple_f7_current;

CREATE VIEW pt2_f7_diagnostics AS
SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    'single-valued' AS constraint_kind,
    count(DISTINCT object_value) AS candidate_count,
    min(object_value) || '|' || max(object_value) AS candidate_set
FROM pt2_f7_current
WHERE semantic_id = 'operational-status'
GROUP BY model, fixture_id, subject_id, semantic_id
HAVING count(DISTINCT object_value) > 1;
