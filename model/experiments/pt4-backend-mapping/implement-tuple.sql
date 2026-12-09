CREATE TABLE tuple_assertion_state (
    subject_id    TEXT NOT NULL,
    semantic_id   TEXT NOT NULL,
    type_id       TEXT NOT NULL,
    object_value  TEXT NOT NULL,
    source_id     TEXT NOT NULL,
    added         INTEGER NOT NULL CHECK (added IN (0, 1)),
    PRIMARY KEY (
        subject_id,
        semantic_id,
        type_id,
        object_value,
        source_id,
        added
    )
) WITHOUT ROWID;

INSERT OR IGNORE INTO tuple_assertion_state (
    subject_id,
    semantic_id,
    type_id,
    object_value,
    source_id,
    added
)
SELECT
    subject,
    attribute_or_relation,
    value_type,
    object_or_literal,
    source,
    1
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F7', 'F8')
  AND record_kind IN ('fact', 'relation')
  AND operation IN ('assert', 'replay');

INSERT OR IGNORE INTO tuple_assertion_state (
    subject_id,
    semantic_id,
    type_id,
    object_value,
    source_id,
    added
)
SELECT
    subject,
    attribute_or_relation,
    value_type,
    object_or_literal,
    source,
    0
FROM logical_record
WHERE fixture_id = 'F6'
  AND operation = 'retract-attestation';

CREATE TABLE tuple_context_selector (
    context_id           TEXT NOT NULL,
    selector_id          TEXT NOT NULL,
    selector_revision_id TEXT NOT NULL,
    anchor               TEXT NOT NULL,
    required_relation    TEXT NOT NULL,
    selector_source      TEXT NOT NULL,
    requirement          TEXT NOT NULL,
    PRIMARY KEY (context_id, selector_id, selector_revision_id, required_relation)
) WITHOUT ROWID;

INSERT INTO tuple_context_selector (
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

CREATE TABLE tuple_grant_field (
    grant_id           TEXT NOT NULL,
    actor_id           TEXT NOT NULL,
    field_id           TEXT NOT NULL,
    field_value        TEXT NOT NULL,
    type_id            TEXT NOT NULL,
    field_source       TEXT NOT NULL,
    effective_interval TEXT NOT NULL,
    PRIMARY KEY (grant_id, field_id, field_value)
) WITHOUT ROWID;

INSERT INTO tuple_grant_field (
    grant_id,
    actor_id,
    field_id,
    field_value,
    type_id,
    field_source,
    effective_interval
)
SELECT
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

CREATE TABLE tuple_root_ref (
    ref_name TEXT PRIMARY KEY,
    root_id  TEXT NOT NULL
) WITHOUT ROWID;

INSERT INTO tuple_root_ref VALUES ('current', 'R-pt4');

CREATE INDEX idx_assertion_subject
    ON tuple_assertion_state (subject_id, semantic_id, object_value);
CREATE INDEX idx_assertion_predicate
    ON tuple_assertion_state (semantic_id, subject_id, object_value);
CREATE INDEX idx_assertion_object
    ON tuple_assertion_state (object_value, semantic_id, subject_id);
CREATE INDEX idx_assertion_source
    ON tuple_assertion_state (source_id, semantic_id, object_value);
CREATE INDEX idx_grant_id
    ON tuple_grant_field (grant_id, field_id);

CREATE VIEW tuple_source_state AS
SELECT
    subject_id,
    semantic_id,
    type_id,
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
GROUP BY subject_id, semantic_id, type_id, object_value, source_id;

CREATE VIEW tuple_current_claim AS
SELECT DISTINCT
    subject_id,
    semantic_id,
    type_id,
    object_value
FROM tuple_source_state
WHERE source_state = 'active';

CREATE VIEW pt4_subject_current AS
SELECT semantic_id, type_id, object_value
FROM tuple_current_claim
WHERE subject_id = 'alice';

CREATE VIEW pt4_predicate_subjects AS
SELECT subject_id, object_value
FROM tuple_current_claim
WHERE semantic_id = 'employed-by';

CREATE VIEW pt4_reverse_relations AS
SELECT subject_id, semantic_id, object_value
FROM tuple_current_claim
WHERE object_value = 'company-a'
  AND type_id = 'entity-ref';

CREATE VIEW pt4_root_identity AS
SELECT
    root.root_id,
    selector.context_id,
    claim.subject_id,
    claim.semantic_id,
    claim.object_value
FROM tuple_root_ref AS root
CROSS JOIN tuple_context_selector AS selector
JOIN tuple_current_claim AS claim
  ON claim.subject_id = selector.anchor
 AND claim.semantic_id = selector.required_relation
WHERE root.ref_name = 'current'
  AND selector.context_id = 'company';

CREATE VIEW pt4_source_attestations AS
SELECT
    subject_id,
    semantic_id,
    object_value,
    source_id,
    source_state,
    assert_count,
    retract_count
FROM tuple_source_state
WHERE semantic_id = 'employed-by'
  AND object_value = 'company-a'
  AND source_id IN ('source-a', 'source-b');

CREATE VIEW pt4_targeted_retraction AS
SELECT
    subject_id,
    semantic_id,
    object_value,
    CASE WHEN count(*) > 0 THEN 'active' ELSE 'inactive' END AS current_state,
    count(*) AS support_count
FROM tuple_source_state
WHERE semantic_id = 'employed-by'
  AND object_value = 'company-a'
  AND source_id IN ('source-a', 'source-b')
  AND source_state = 'active'
GROUP BY subject_id, semantic_id, object_value;

CREATE VIEW pt4_contradiction_diagnostics AS
SELECT
    subject_id,
    semantic_id,
    'single-valued' AS constraint_kind,
    count(DISTINCT object_value) AS candidate_count,
    min(object_value) || '|' || max(object_value) AS candidate_set
FROM tuple_current_claim
WHERE semantic_id = 'operational-status'
GROUP BY subject_id, semantic_id
HAVING count(DISTINCT object_value) > 1;

CREATE VIEW pt4_grant_envelope AS
WITH assembled AS (
    SELECT
        grant_id,
        min(actor_id) AS actor_id,
        max(CASE WHEN field_id = 'principal' THEN field_value END) AS principal_id,
        max(CASE WHEN field_id = 'action' THEN field_value END) AS action_id,
        max(CASE WHEN field_id = 'resource' THEN field_value END) AS resource_id,
        max(CASE WHEN field_id = 'scope' THEN field_value END) AS scope_id,
        max(CASE WHEN field_id = 'redelegation' THEN field_value END) AS redelegation,
        min(effective_interval) AS effective_interval
    FROM tuple_grant_field
    GROUP BY grant_id
)
SELECT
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
