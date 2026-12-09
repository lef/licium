CREATE TABLE pt3_pair_store (
    object_key   TEXT NOT NULL,
    object_value TEXT NOT NULL,
    PRIMARY KEY (object_key, object_value)
) WITHOUT ROWID;

INSERT OR IGNORE INTO pt3_pair_store (object_key, object_value)
SELECT
    'entity:' || subject,
    json_object(
        'kind', 'relation',
        'fixture', fixture_id,
        'subject', subject,
        'relation', attribute_or_relation,
        'target', object_or_literal,
        'source', source
    )
FROM logical_record
WHERE fixture_id = 'F8'
  AND record_kind = 'relation'
  AND operation = 'assert';

INSERT OR IGNORE INTO pt3_pair_store (object_key, object_value)
SELECT
    'context:' || context_id,
    json_object(
        'kind', 'context-selector',
        'context', context_id,
        'selector_id', selector_id,
        'revision_id', selector_revision_id,
        'anchor', anchor,
        'relation', required_relation,
        'source', selector_source,
        'requirement', requirement
    )
FROM context_definition;

CREATE TABLE pt3_tuple_relation (
    fixture_id     TEXT NOT NULL,
    subject_id     TEXT NOT NULL,
    relation_id    TEXT NOT NULL,
    target_id      TEXT NOT NULL,
    relation_source TEXT NOT NULL,
    PRIMARY KEY (fixture_id, subject_id, relation_id, target_id, relation_source)
) WITHOUT ROWID;

INSERT OR IGNORE INTO pt3_tuple_relation (
    fixture_id,
    subject_id,
    relation_id,
    target_id,
    relation_source
)
SELECT
    fixture_id,
    subject,
    attribute_or_relation,
    object_or_literal,
    source
FROM logical_record
WHERE fixture_id = 'F8'
  AND record_kind = 'relation'
  AND operation = 'assert';

CREATE TABLE pt3_tuple_selector (
    context_id           TEXT NOT NULL,
    selector_id          TEXT NOT NULL,
    selector_revision_id TEXT NOT NULL,
    anchor               TEXT NOT NULL,
    required_relation    TEXT NOT NULL,
    selector_source      TEXT NOT NULL,
    requirement          TEXT NOT NULL,
    PRIMARY KEY (context_id, selector_id, selector_revision_id, required_relation)
) WITHOUT ROWID;

INSERT OR IGNORE INTO pt3_tuple_selector (
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
)
SELECT
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
FROM context_definition;

CREATE VIEW pair_f8_selectors AS
SELECT
    'pair' AS model,
    json_extract(object_value, '$.context') AS context_id,
    json_extract(object_value, '$.selector_id') AS selector_id,
    json_extract(object_value, '$.revision_id') AS selector_revision_id,
    json_extract(object_value, '$.anchor') AS anchor,
    json_extract(object_value, '$.relation') AS required_relation,
    json_extract(object_value, '$.source') AS selector_source,
    json_extract(object_value, '$.requirement') AS requirement
FROM pt3_pair_store
WHERE json_extract(object_value, '$.kind') = 'context-selector';

CREATE VIEW tuple_f8_selectors AS
SELECT
    'tuple' AS model,
    context_id,
    selector_id,
    selector_revision_id,
    anchor,
    required_relation,
    selector_source,
    requirement
FROM pt3_tuple_selector;

CREATE VIEW pt3_f8_selectors AS
SELECT * FROM pair_f8_selectors
UNION ALL
SELECT * FROM tuple_f8_selectors;

CREATE VIEW pair_f8_relations AS
SELECT
    json_extract(object_value, '$.subject') AS subject_id,
    json_extract(object_value, '$.relation') AS relation_id,
    json_extract(object_value, '$.target') AS target_id,
    json_extract(object_value, '$.source') AS relation_source
FROM pt3_pair_store
WHERE json_extract(object_value, '$.kind') = 'relation'
  AND json_extract(object_value, '$.fixture') = 'F8';

CREATE VIEW pair_f8_projection AS
SELECT
    'pair' AS model,
    selector.context_id,
    selector.anchor,
    relation.relation_id,
    relation.target_id,
    relation.relation_source
FROM pair_f8_selectors AS selector
JOIN pair_f8_relations AS relation
  ON relation.subject_id = selector.anchor
 AND relation.relation_id = selector.required_relation;

CREATE VIEW tuple_f8_projection AS
SELECT
    'tuple' AS model,
    selector.context_id,
    selector.anchor,
    relation.relation_id,
    relation.target_id,
    relation.relation_source
FROM pt3_tuple_selector AS selector
JOIN pt3_tuple_relation AS relation
  ON relation.subject_id = selector.anchor
 AND relation.relation_id = selector.required_relation
WHERE relation.fixture_id = 'F8';

CREATE VIEW pt3_f8_projection AS
SELECT * FROM pair_f8_projection
UNION ALL
SELECT * FROM tuple_f8_projection;
