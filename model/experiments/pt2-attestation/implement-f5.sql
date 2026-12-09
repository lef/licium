CREATE TABLE pair_store (
    object_key   TEXT NOT NULL,
    object_value TEXT NOT NULL,
    PRIMARY KEY (object_key, object_value)
) WITHOUT ROWID;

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
WHERE fixture_id = 'F5'
  AND operation IN ('assert', 'replay')
GROUP BY fixture_id, subject, attribute_or_relation, value_type, object_or_literal;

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
WHERE fixture_id = 'F5'
  AND operation IN ('assert', 'replay');

CREATE TABLE tuple_assertion_state (
    fixture_id            TEXT NOT NULL,
    entity_id             TEXT NOT NULL,
    semantic_id           TEXT NOT NULL,
    type_id               TEXT NOT NULL,
    object_value          TEXT NOT NULL,
    source_id             TEXT NOT NULL,
    added                 INTEGER NOT NULL CHECK (added IN (0, 1)),
    PRIMARY KEY (
        fixture_id,
        entity_id,
        semantic_id,
        type_id,
        object_value,
        source_id,
        added
    )
) WITHOUT ROWID;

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
WHERE fixture_id = 'F5'
  AND operation IN ('assert', 'replay');

CREATE VIEW pair_f5_provenance AS
WITH attestations AS (
    SELECT
        json_extract(object_value, '$.fixture') AS fixture_id,
        json_extract(object_value, '$.source') AS source_id,
        json_extract(object_value, '$.fact_key') AS fact_key,
        json_extract(object_value, '$.added') AS added
    FROM pair_store
    WHERE json_extract(object_value, '$.kind') = 'attestation'
      AND json_extract(object_value, '$.fixture') = 'F5'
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
    attestations.fixture_id,
    facts.subject_id,
    facts.semantic_id,
    facts.object_value,
    attestations.source_id,
    CASE WHEN sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) = 0
         THEN 'active' ELSE 'inactive' END AS source_state,
    sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) AS assert_count,
    sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) AS retract_count
FROM attestations
JOIN facts USING (fact_key)
GROUP BY attestations.fixture_id, facts.subject_id, facts.semantic_id,
         facts.object_value, attestations.source_id;

CREATE VIEW tuple_f5_provenance AS
SELECT
    'tuple' AS model,
    fixture_id,
    entity_id AS subject_id,
    semantic_id,
    object_value,
    source_id,
    CASE WHEN sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) = 0
         THEN 'active' ELSE 'inactive' END AS source_state,
    sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) AS assert_count,
    sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) AS retract_count
FROM tuple_assertion_state
WHERE fixture_id = 'F5'
GROUP BY fixture_id, entity_id, semantic_id, object_value, source_id;

CREATE VIEW pt2_f5_provenance AS
SELECT * FROM pair_f5_provenance
UNION ALL
SELECT * FROM tuple_f5_provenance;

CREATE VIEW pt2_f5_current AS
SELECT
    model,
    fixture_id,
    subject_id,
    semantic_id,
    'entity-ref' AS type_id,
    object_value,
    'active' AS current_state,
    count(*) AS support_count
FROM pt2_f5_provenance
WHERE source_state = 'active'
GROUP BY model, fixture_id, subject_id, semantic_id, object_value;

CREATE VIEW pt2_f5_idempotency AS
SELECT
    model,
    (SELECT count(*) FROM logical_record
     WHERE fixture_id = 'F5' AND operation IN ('assert', 'replay')) AS logical_input_count,
    count(*) AS unique_applied_assertion_count,
    (SELECT count(*) FROM logical_record
     WHERE fixture_id = 'F5' AND operation IN ('assert', 'replay')) - count(*) AS duplicate_count,
    (SELECT count(*) FROM pt2_f5_current AS current
     WHERE current.model = provenance.model) AS current_fact_count,
    sum(CASE WHEN source_state = 'active' THEN 1 ELSE 0 END) AS active_source_count
FROM pt2_f5_provenance AS provenance
GROUP BY model;
