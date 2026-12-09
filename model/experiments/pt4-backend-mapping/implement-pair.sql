CREATE TABLE pair_primary (
    object_key   TEXT NOT NULL,
    object_value TEXT NOT NULL,
    PRIMARY KEY (object_key, object_value)
) WITHOUT ROWID;

INSERT OR IGNORE INTO pair_primary (object_key, object_value)
SELECT
    'claim:' || lower(hex(
        subject || char(31) || attribute_or_relation || char(31) ||
        value_type || char(31) || object_or_literal
    )),
    json_object(
        'kind', 'claim',
        'subject', subject,
        'semantic', attribute_or_relation,
        'type', value_type,
        'object', object_or_literal
    )
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F7', 'F8')
  AND record_kind IN ('fact', 'relation')
  AND operation IN ('assert', 'replay');

INSERT OR IGNORE INTO pair_primary (object_key, object_value)
SELECT
    'att:' || lower(hex(
        source || char(31) ||
        'claim:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        ))
    )),
    json_object(
        'kind', 'attestation-state',
        'source', source,
        'claim_key', 'claim:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        )),
        'added', 1
    )
FROM logical_record
WHERE fixture_id IN ('F1', 'F2', 'F3', 'F4', 'F5', 'F7', 'F8')
  AND record_kind IN ('fact', 'relation')
  AND operation IN ('assert', 'replay');

INSERT OR IGNORE INTO pair_primary (object_key, object_value)
SELECT
    'att:' || lower(hex(
        source || char(31) ||
        'claim:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        ))
    )),
    json_object(
        'kind', 'attestation-state',
        'source', source,
        'claim_key', 'claim:' || lower(hex(
            subject || char(31) || attribute_or_relation || char(31) ||
            value_type || char(31) || object_or_literal
        )),
        'added', 0
    )
FROM logical_record
WHERE fixture_id = 'F6'
  AND operation = 'retract-attestation';

INSERT OR IGNORE INTO pair_primary (object_key, object_value)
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

INSERT OR IGNORE INTO pair_primary (object_key, object_value)
SELECT
    'grant:' || fixture_group,
    json_object(
        'kind', 'grant-field',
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

INSERT INTO pair_primary (object_key, object_value)
VALUES ('ref:current', json_object('kind', 'root-ref', 'root', 'R-pt4'));

CREATE VIEW pair_claim AS
SELECT
    object_key AS claim_key,
    json_extract(object_value, '$.subject') AS subject_id,
    json_extract(object_value, '$.semantic') AS semantic_id,
    json_extract(object_value, '$.type') AS type_id,
    json_extract(object_value, '$.object') AS object_value
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'claim';

CREATE VIEW pair_attestation_state AS
SELECT
    object_key AS attestation_key,
    json_extract(object_value, '$.source') AS source_id,
    json_extract(object_value, '$.claim_key') AS claim_key,
    json_extract(object_value, '$.added') AS added
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'attestation-state';

CREATE VIEW pair_source_state AS
SELECT
    claim_key,
    source_id,
    CASE
        WHEN sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) > 0
         AND sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) = 0
        THEN 'active'
        ELSE 'inactive'
    END AS source_state,
    sum(CASE WHEN added = 1 THEN 1 ELSE 0 END) AS assert_count,
    sum(CASE WHEN added = 0 THEN 1 ELSE 0 END) AS retract_count
FROM pair_attestation_state
GROUP BY claim_key, source_id;

CREATE VIEW pair_current_claim AS
SELECT claim.*
FROM pair_claim AS claim
WHERE EXISTS (
    SELECT 1
    FROM pair_source_state AS source
    WHERE source.claim_key = claim.claim_key
      AND source.source_state = 'active'
);

CREATE TABLE pair_subject_index (
    subject_id TEXT NOT NULL,
    claim_key  TEXT NOT NULL,
    PRIMARY KEY (subject_id, claim_key)
) WITHOUT ROWID;

INSERT INTO pair_subject_index
SELECT subject_id, claim_key FROM pair_current_claim;

CREATE TABLE pair_predicate_index (
    semantic_id TEXT NOT NULL,
    claim_key   TEXT NOT NULL,
    PRIMARY KEY (semantic_id, claim_key)
) WITHOUT ROWID;

INSERT INTO pair_predicate_index
SELECT semantic_id, claim_key FROM pair_current_claim;

CREATE TABLE pair_object_index (
    object_value TEXT NOT NULL,
    claim_key    TEXT NOT NULL,
    PRIMARY KEY (object_value, claim_key)
) WITHOUT ROWID;

INSERT INTO pair_object_index
SELECT object_value, claim_key
FROM pair_current_claim
WHERE type_id = 'entity-ref';

CREATE TABLE pair_source_index (
    source_id       TEXT NOT NULL,
    attestation_key TEXT NOT NULL,
    PRIMARY KEY (source_id, attestation_key)
) WITHOUT ROWID;

INSERT INTO pair_source_index
SELECT DISTINCT source_id, attestation_key
FROM pair_attestation_state;

CREATE VIEW pair_context_selector AS
SELECT
    json_extract(object_value, '$.context') AS context_id,
    json_extract(object_value, '$.anchor') AS anchor,
    json_extract(object_value, '$.relation') AS required_relation
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'context-selector';

CREATE VIEW pair_grant_field AS
SELECT
    json_extract(object_value, '$.grant_id') AS grant_id,
    json_extract(object_value, '$.actor') AS actor_id,
    json_extract(object_value, '$.field') AS field_id,
    json_extract(object_value, '$.value') AS field_value,
    json_extract(object_value, '$.interval') AS effective_interval
FROM pair_primary
WHERE json_extract(object_value, '$.kind') = 'grant-field';

CREATE TABLE pair_grant_index (
    grant_id   TEXT NOT NULL,
    field_id   TEXT NOT NULL,
    field_value TEXT NOT NULL,
    PRIMARY KEY (grant_id, field_id, field_value)
) WITHOUT ROWID;

INSERT INTO pair_grant_index
SELECT grant_id, field_id, field_value FROM pair_grant_field;

CREATE VIEW pt4_subject_current AS
SELECT claim.semantic_id, claim.type_id, claim.object_value
FROM pair_subject_index AS subject_index
JOIN pair_current_claim AS claim USING (claim_key)
WHERE subject_index.subject_id = 'alice';

CREATE VIEW pt4_predicate_subjects AS
SELECT claim.subject_id, claim.object_value
FROM pair_predicate_index AS predicate_index
JOIN pair_current_claim AS claim USING (claim_key)
WHERE predicate_index.semantic_id = 'employed-by';

CREATE VIEW pt4_reverse_relations AS
SELECT claim.subject_id, claim.semantic_id, claim.object_value
FROM pair_object_index AS object_index
JOIN pair_current_claim AS claim USING (claim_key)
WHERE object_index.object_value = 'company-a'
  AND claim.type_id = 'entity-ref';

CREATE VIEW pt4_root_identity AS
SELECT
    'R-pt4' AS root_id,
    selector.context_id,
    claim.subject_id,
    claim.semantic_id,
    claim.object_value
FROM pair_context_selector AS selector
JOIN pair_current_claim AS claim
  ON claim.subject_id = selector.anchor
 AND claim.semantic_id = selector.required_relation
WHERE selector.context_id = 'company';

CREATE VIEW pt4_source_attestations AS
SELECT
    claim.subject_id,
    claim.semantic_id,
    claim.object_value,
    source.source_id,
    source.source_state,
    source.assert_count,
    source.retract_count
FROM pair_source_state AS source
JOIN pair_claim AS claim USING (claim_key)
WHERE claim.semantic_id = 'employed-by'
  AND claim.object_value = 'company-a'
  AND source.source_id IN ('source-a', 'source-b');

CREATE VIEW pt4_targeted_retraction AS
SELECT
    claim.subject_id,
    claim.semantic_id,
    claim.object_value,
    CASE WHEN count(*) > 0 THEN 'active' ELSE 'inactive' END AS current_state,
    count(*) AS support_count
FROM pair_source_state AS source
JOIN pair_claim AS claim USING (claim_key)
WHERE claim.semantic_id = 'employed-by'
  AND claim.object_value = 'company-a'
  AND source.source_id IN ('source-a', 'source-b')
  AND source.source_state = 'active'
GROUP BY claim.subject_id, claim.semantic_id, claim.object_value;

CREATE VIEW pt4_contradiction_diagnostics AS
SELECT
    subject_id,
    semantic_id,
    'single-valued' AS constraint_kind,
    count(DISTINCT object_value) AS candidate_count,
    min(object_value) || '|' || max(object_value) AS candidate_set
FROM pair_current_claim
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
    FROM pair_grant_field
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
