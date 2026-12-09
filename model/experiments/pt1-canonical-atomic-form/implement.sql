CREATE TABLE pair_atom (
    fixture_id     TEXT NOT NULL,
    subject_id     TEXT NOT NULL,
    canonical_value TEXT NOT NULL
);

INSERT INTO pair_atom (fixture_id, subject_id, canonical_value)
SELECT
    fixture_id,
    subject,
    CASE record_kind
        WHEN 'fact' THEN
            'S' ||
            printf('%08d', length(CAST(attribute_or_relation AS BLOB))) ||
            attribute_or_relation ||
            printf('%08d', length(CAST(value_type AS BLOB))) ||
            value_type ||
            hex(CAST(object_or_literal AS BLOB))
        WHEN 'relation' THEN
            'R' ||
            printf('%08d', length(CAST(attribute_or_relation AS BLOB))) ||
            attribute_or_relation ||
            hex(CAST(object_or_literal AS BLOB))
    END
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4')
  AND record_kind IN ('fact', 'relation')
  AND operation = 'assert';

CREATE VIEW pair_projection AS
WITH prefix AS (
    SELECT
        fixture_id,
        subject_id,
        canonical_value,
        substr(canonical_value, 1, 1) AS value_tag,
        CAST(substr(canonical_value, 2, 8) AS INTEGER) AS semantic_length
    FROM pair_atom
), semantic AS (
    SELECT
        fixture_id,
        subject_id,
        canonical_value,
        value_tag,
        semantic_length,
        substr(canonical_value, 10, semantic_length) AS semantic_id,
        10 + semantic_length AS after_semantic
    FROM prefix
), typed AS (
    SELECT
        fixture_id,
        subject_id,
        canonical_value,
        value_tag,
        semantic_id,
        after_semantic,
        CASE value_tag
            WHEN 'S' THEN CAST(substr(canonical_value, after_semantic, 8) AS INTEGER)
            ELSE 0
        END AS type_length
    FROM semantic
)
SELECT
    fixture_id,
    subject_id,
    canonical_value,
    semantic_id,
    value_tag,
    CASE value_tag
        WHEN 'S' THEN substr(canonical_value, after_semantic + 8, type_length)
        WHEN 'R' THEN 'entity-ref'
    END AS type_id,
    CASE value_tag
        WHEN 'S' THEN substr(canonical_value, after_semantic + 8 + type_length)
        WHEN 'R' THEN substr(canonical_value, after_semantic)
    END AS payload_hex
FROM typed;

CREATE VIEW pair_encoding AS
SELECT
    a.fixture_id,
    a.subject_id,
    a.canonical_value,
    p.semantic_id,
    p.payload_hex
FROM pair_atom AS a
JOIN pair_projection AS p
  ON p.fixture_id = a.fixture_id
 AND p.subject_id = a.subject_id
 AND p.canonical_value = a.canonical_value;

CREATE TABLE tuple_encoding (
    fixture_id              TEXT NOT NULL,
    entity_id               TEXT NOT NULL,
    attribute_or_relation_id TEXT NOT NULL,
    value_tag               TEXT NOT NULL,
    type_id                 TEXT NOT NULL,
    payload_hex             TEXT NOT NULL
);

INSERT INTO tuple_encoding (
    fixture_id,
    entity_id,
    attribute_or_relation_id,
    value_tag,
    type_id,
    payload_hex
)
SELECT
    fixture_id,
    subject,
    attribute_or_relation,
    CASE record_kind WHEN 'fact' THEN 'S' WHEN 'relation' THEN 'R' END,
    value_type,
    hex(CAST(object_or_literal AS BLOB))
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4')
  AND record_kind IN ('fact', 'relation')
  AND operation = 'assert';

CREATE VIEW tuple_projection AS
SELECT
    fixture_id,
    entity_id AS subject_id,
    attribute_or_relation_id AS semantic_id,
    value_tag,
    type_id,
    payload_hex
FROM tuple_encoding;

CREATE TABLE entity_registry (
    entity_id TEXT PRIMARY KEY
);

INSERT OR IGNORE INTO entity_registry (entity_id)
SELECT subject
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4')
  AND record_kind = 'entity';

INSERT OR IGNORE INTO entity_registry (entity_id)
SELECT object_or_literal
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4')
  AND record_kind = 'relation';

CREATE VIEW pair_relations AS
SELECT
    fixture_id,
    subject_id,
    semantic_id,
    CAST(unhex(payload_hex) AS TEXT) AS target_id
FROM pair_projection
WHERE value_tag = 'R';

CREATE VIEW tuple_relations AS
SELECT
    fixture_id,
    subject_id,
    semantic_id,
    CAST(unhex(payload_hex) AS TEXT) AS target_id
FROM tuple_projection
WHERE value_tag = 'R';

CREATE VIEW field_matrix AS
SELECT
    'pair' AS model,
    (SELECT count(*) FROM pair_atom) AS association_or_assertion_count,
    (SELECT count(*) FROM pair_projection WHERE semantic_id <> '') AS mandatory_value_semantic_id_count,
    (SELECT count(*) FROM pair_projection) AS projection_value_decode_count,
    1 AS predicate_requires_value_decode_or_index,
    CASE
        WHEN (SELECT count(*) FROM pair_atom) > 0
         AND (SELECT count(*) FROM pair_atom) =
             (SELECT count(*) FROM pair_projection WHERE semantic_id <> '')
        THEN 1
        ELSE 0
    END AS hidden_tuple_candidate
UNION ALL
SELECT
    'tuple',
    (SELECT count(*) FROM tuple_encoding),
    0,
    0,
    0,
    0;
