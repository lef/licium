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
        'added', 0
    )
FROM logical_record
WHERE fixture_id = 'F6'
  AND operation = 'retract-attestation';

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
    0
FROM logical_record
WHERE fixture_id = 'F6'
  AND operation = 'retract-attestation';

CREATE VIEW pair_f6_provenance AS
WITH attestations AS (
    SELECT
        json_extract(object_value, '$.source') AS source_id,
        json_extract(object_value, '$.fact_key') AS fact_key,
        json_extract(object_value, '$.added') AS added
    FROM pair_store
    WHERE json_extract(object_value, '$.kind') = 'attestation'
      AND json_extract(object_value, '$.fixture') IN ('F5', 'F6')
), facts AS (
    SELECT
        object_key AS fact_key,
        json_extract(object_value, '$.subject') AS subject_id,
        json_extract(object_value, '$.semantic') AS semantic_id,
        json_extract(object_value, '$.object') AS object_value
    FROM pair_store
    WHERE json_extract(object_value, '$.kind') = 'fact'
      AND json_extract(object_value, '$.fixture') = 'F5'
)
SELECT
    'pair' AS model,
    'F6' AS fixture_id,
    facts.subject_id,
    facts.semantic_id,
    facts.object_value,
    attestations.source_id,
    CASE
        WHEN sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) > 0
         AND sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) = 0
        THEN 'active'
        ELSE 'inactive'
    END AS source_state,
    sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) AS assert_count,
    sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) AS retract_count
FROM attestations
JOIN facts USING (fact_key)
GROUP BY facts.subject_id, facts.semantic_id, facts.object_value,
         attestations.source_id;

CREATE VIEW tuple_f6_provenance AS
SELECT
    'tuple' AS model,
    'F6' AS fixture_id,
    entity_id AS subject_id,
    semantic_id,
    object_value,
    source_id,
    CASE
        WHEN sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) > 0
         AND sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) = 0
        THEN 'active'
        ELSE 'inactive'
    END AS source_state,
    sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) AS assert_count,
    sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) AS retract_count
FROM tuple_assertion_state
WHERE fixture_id IN ('F5', 'F6')
GROUP BY entity_id, semantic_id, object_value, source_id;

CREATE VIEW pt2_f6_provenance AS
SELECT * FROM pair_f6_provenance
UNION ALL
SELECT * FROM tuple_f6_provenance;

CREATE VIEW pt2_f6_current AS
SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    'entity-ref' AS type_id,
    object_value,
    CASE WHEN sum(CASE WHEN source_state = 'active' THEN 1 ELSE 0 END) > 0
         THEN 'active' ELSE 'inactive' END AS current_state,
    sum(CASE WHEN source_state = 'active' THEN 1 ELSE 0 END) AS support_count
FROM pt2_f6_provenance
GROUP BY model, fixture_id, subject_id, semantic_id, object_value;
