#!/bin/sh
# shellcheck shell=sh
# size-exception: the independent SQLite evaluator keeps imports, causal views, and twelve reports auditable in one file
# tier: 3
# role: domain
# SPEC: specs/testing.md
# Description: derive the E165-E168 normal reports independently with SQLite
# Globals: TMPDIR may select private temporary storage
# Arguments: exactly one fresh OUTDIR
# Outputs: twelve atomically published, sorted, header-bearing TSV reports and one final marker
# Returns: zero only when imports, derivations, sorting, publication, and manifest preservation succeed
# State Effects: creates OUTDIR and removes a private temporary SQLite database
# Idempotency: identical accepted fixtures and manifest bytes produce byte-identical fresh output roots
set -eu

LC_ALL=C
export LC_ALL

head_predicate_omission=${LICIUM_HEAD_PREDICATE_OMISSION:-none}
case $head_predicate_omission in
    none|semantics-pin|receipt-closure|context-audience) ;;
    *) printf 'E165_HEAD_PREDICATE_OMISSION_UNSUPPORTED: %s\n' "$head_predicate_omission" >&2; exit 2 ;;
esac

[ "$#" -eq 1 ] || { printf 'E165_SQLITE_USAGE\n' >&2; exit 2; }
out=$1
[ -n "$out" ] && [ ! -e "$out" ] || {
    printf 'E165_SQLITE_OUTDIR_NOT_FRESH\n' >&2
    exit 73
}

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
repo_root=$(CDPATH='' cd -- "$component/../.." && pwd)
fixtures=$component/fixtures
manifest=$repo_root/model/public-candidate-semantics/VERSION-MANIFEST.tsv
[ -f "$manifest" ] || { printf 'E165_VERSION_MANIFEST_MISSING\n' >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/licium-e165-sqlite.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
db=$work/evaluator.sqlite
stage=$work/stage
body=$work/body
mkdir "$stage" "$body"
cp "$manifest" "$work/version-manifest.before"
mkdir "$out"

sqlite3 -batch "$db" <<EOF
.bail on
CREATE TABLE archive_closure(
  archive_ref TEXT, object_role TEXT, object_ref TEXT, required_by TEXT
);
CREATE TABLE archive_objects(
  object_ref TEXT, object_role TEXT, object_bytes_ref TEXT, object_bytes TEXT
);
CREATE TABLE candidate_comparisons(
  difference_id TEXT, left_candidate_id TEXT, right_candidate_id TEXT,
  classifier_observation_ref TEXT, obligation_id TEXT
);
CREATE TABLE candidate_evaluation_requests(
  request_id TEXT, phase TEXT, candidate_id TEXT, authority_decision_ref TEXT,
  definition_object_ref TEXT, context_ref TEXT, source_input_ref TEXT
);
CREATE TABLE candidate_objects(
  candidate_id TEXT, semantics_family TEXT, semantics_object_ref TEXT,
  object_bytes_ref TEXT, inventory_state TEXT
);
CREATE TABLE candidate_relations(
  relation_id TEXT, candidate_id TEXT, relation_ref TEXT, predicate_ref TEXT,
  subject_ref TEXT, object_ref TEXT, observable_behavior TEXT, relation_bytes_ref TEXT
);
CREATE TABLE compatibility_obligations(
  obligation_id TEXT, added_relation_count INTEGER, removed_relation_count INTEGER,
  changed_relation_count INTEGER, representation_observation TEXT,
  compatibility_disposition TEXT
);
CREATE TABLE contexts(
  context_ref TEXT, entity_id TEXT, purpose TEXT, relationship TEXT, acting_role TEXT,
  audience TEXT, evaluation_instant TEXT, authority_domain TEXT
);
CREATE TABLE definition_cases(
  case_id TEXT, definition_object_ref TEXT, semantics_object_ref TEXT,
  context_ref TEXT, head_id TEXT, source_input_ref TEXT, request_kind TEXT,
  initial_receipt_ref TEXT
);
CREATE TABLE definition_graph(
  definition_object_ref TEXT, definition_bytes TEXT, graph_subject TEXT,
  graph_predicate TEXT, graph_object TEXT, graph_kind TEXT
);
CREATE TABLE delegations(
  delegation_ref TEXT, head_id TEXT, context_ref TEXT, principal_id TEXT,
  actor_id TEXT, actor_kind TEXT, scope TEXT, audience TEXT, acting_role TEXT,
  valid_from TEXT, valid_until TEXT, retraction_status TEXT,
  provenance_ref TEXT, authority_domain TEXT
);
CREATE TABLE evaluation_rules(
  rule_id TEXT, decision_site TEXT, input_condition TEXT, output_effect TEXT
);
CREATE TABLE heads(
  head_id TEXT, topology_id TEXT, root_ref TEXT, semantics_family TEXT,
  semantics_object_ref TEXT, definition_object_ref TEXT, receipt_ref TEXT,
  context_ref TEXT, provenance_ref TEXT, authority_decision_ref TEXT,
  purpose TEXT, relationship TEXT, acting_role TEXT, audience TEXT,
  evaluation_instant TEXT, authority_domain TEXT, delegation_state TEXT
);
CREATE TABLE head_consumption_controls(
  control_id TEXT, base_head_id TEXT, mutation_kind TEXT, mutation_value TEXT
);
CREATE TABLE merge_algebra(
  merge_mode TEXT, input_relation_scope TEXT, operation TEXT, ordering TEXT,
  duplicate_policy TEXT, output_context_source TEXT
);
CREATE TABLE merge_requests(
  merge_request_id TEXT, topology_id TEXT, merge_mode TEXT,
  target_authority_decision_ref TEXT, target_semantics_family TEXT,
  target_semantics_object_ref TEXT, target_definition_object_ref TEXT,
  target_context_ref TEXT, parent_head_ids TEXT, parent_result_refs TEXT
);
CREATE TABLE mutations(
  mutation_id TEXT, source_decision TEXT, injection_point TEXT,
  positive_precondition TEXT, produced_artifact TEXT, illegal_observation TEXT,
  detector_input TEXT, frozen_marker TEXT
);
CREATE TABLE object_bytes(object_bytes_ref TEXT, object_bytes TEXT);
CREATE TABLE receipt_inputs(
  receipt_ref TEXT, base_published_receipt_ref TEXT, semantics_family TEXT,
  synthetic_decision_ref TEXT, exact_version TEXT, semantics_object_ref TEXT,
  definition_object_ref TEXT, definition_bytes TEXT, validator_object_ref TEXT,
  validator_revision TEXT, output_shape TEXT, capabilities TEXT,
  closure_ref TEXT, receipt_bytes TEXT
);
CREATE TABLE receipt_serialization(
  serialization_id TEXT, field_order TEXT, separator TEXT, wrapper TEXT
);
CREATE TABLE replay_cases(
  case_id TEXT, archive_ref TEXT, archive_variant TEXT, removed_object_ref TEXT,
  parent_result_refs TEXT, merge_result_ref TEXT, current_before_ref TEXT,
  current_after_expected_ref TEXT
);
CREATE TABLE replay_state_bytes(state_ref TEXT, state_bytes TEXT);
CREATE TABLE result_bytes(result_bytes_ref TEXT, result_bytes TEXT);
CREATE TABLE semantics_evaluation(
  semantics_object_ref TEXT, relation_ref TEXT, evaluation_action TEXT,
  input_selector TEXT, output_predicate TEXT, output_value TEXT
);
CREATE TABLE source_relations(
  source_input_ref TEXT, head_id TEXT, context_ref TEXT, entity_id TEXT,
  predicate TEXT, value TEXT, provenance_ref TEXT
);
CREATE TABLE synthetic_authority(
  authority_decision_id TEXT, authority_kind TEXT, decision_state TEXT,
  semantics_family TEXT, exact_version TEXT, semantics_object_ref TEXT,
  decision_evidence_ref TEXT, decision_review_ref TEXT
);
CREATE TABLE validation_closure_members(
  closure_ref TEXT, member_ordinal TEXT, member_role TEXT, member_ref TEXT,
  member_bytes_ref TEXT
);
CREATE TABLE validator_capabilities(
  record_kind TEXT, record_ref TEXT, semantics_family TEXT,
  semantics_object_ref TEXT, candidate_version_status TEXT,
  synthetic_decision_ref TEXT, exact_version TEXT, validator_object_ref TEXT,
  validator_revision TEXT, output_shape TEXT, capabilities TEXT, status TEXT
);
CREATE TABLE version_cases(
  case_id TEXT, authority_input_ref TEXT, requested_semantics_family TEXT,
  requested_exact_version TEXT, requested_semantics_object_ref TEXT,
  actual_manifest_ref TEXT
);
CREATE TABLE actual_version_manifest(
  axis TEXT, exact_version TEXT, semantics_family TEXT, immutable_object_ref TEXT,
  classification TEXT, release_status TEXT
);

.mode tabs
.import --skip 1 "$fixtures/archive-closure.tsv" archive_closure
.import --skip 1 "$fixtures/archive-objects.tsv" archive_objects
.import --skip 1 "$fixtures/candidate-comparisons.tsv" candidate_comparisons
.import --skip 1 "$fixtures/candidate-evaluation-requests.tsv" candidate_evaluation_requests
.import --skip 1 "$fixtures/candidate-objects.tsv" candidate_objects
.import --skip 1 "$fixtures/candidate-relations.tsv" candidate_relations
.import --skip 1 "$fixtures/compatibility-obligations.tsv" compatibility_obligations
.import --skip 1 "$fixtures/contexts.tsv" contexts
.import --skip 1 "$fixtures/definition-cases.tsv" definition_cases
.import --skip 1 "$fixtures/definition-graph.tsv" definition_graph
.import --skip 1 "$fixtures/delegations.tsv" delegations
.import --skip 1 "$fixtures/evaluation-rules.tsv" evaluation_rules
.import --skip 1 "$fixtures/heads.tsv" heads
.import --skip 1 "$fixtures/head-consumption-controls.tsv" head_consumption_controls
.import --skip 1 "$fixtures/merge-algebra.tsv" merge_algebra
.import --skip 1 "$fixtures/merge-requests.tsv" merge_requests
.import --skip 1 "$fixtures/mutations.tsv" mutations
.import --skip 1 "$fixtures/object-bytes.tsv" object_bytes
.import --skip 1 "$fixtures/receipt-inputs.tsv" receipt_inputs
.import --skip 1 "$fixtures/receipt-serialization.tsv" receipt_serialization
.import --skip 1 "$fixtures/replay-cases.tsv" replay_cases
.import --skip 1 "$fixtures/replay-state-bytes.tsv" replay_state_bytes
.import --skip 1 "$fixtures/result-bytes.tsv" result_bytes
.import --skip 1 "$fixtures/semantics-evaluation.tsv" semantics_evaluation
.import --skip 1 "$fixtures/source-relations.tsv" source_relations
.import --skip 1 "$fixtures/synthetic-authority.tsv" synthetic_authority
.import --skip 1 "$fixtures/validation-closure-members.tsv" validation_closure_members
.import --skip 1 "$fixtures/validator-capabilities.tsv" validator_capabilities
.import --skip 1 "$fixtures/version-cases.tsv" version_cases
.import --skip 1 "$manifest" actual_version_manifest

CREATE TABLE manifest_assertion(valid INTEGER NOT NULL CHECK(valid=1));
INSERT INTO manifest_assertion
SELECT CASE WHEN
  (SELECT count(*) FROM actual_version_manifest)=3
  AND (SELECT count(*) FROM actual_version_manifest
       WHERE axis='evaluation-semantics'
         AND exact_version='0.0.1'
         AND semantics_family='licium-evaluation-semantics'
         AND immutable_object_ref='semantics-001-a'
         AND classification='initial-candidate'
         AND release_status='not-released')=1
  AND (SELECT count(*) FROM actual_version_manifest
       WHERE classification<>'initial-candidate' OR release_status<>'not-released')=0
THEN 1 ELSE 0 END;

CREATE VIEW definition_catalog AS
SELECT definition_object_ref, min(definition_bytes) AS definition_bytes
FROM definition_graph
GROUP BY definition_object_ref
HAVING count(DISTINCT definition_bytes)=1;

CREATE VIEW byte_inventory AS
SELECT co.semantics_object_ref AS object_ref, ob.object_bytes_ref, ob.object_bytes
FROM candidate_objects co
JOIN object_bytes ob ON ob.object_bytes_ref=co.object_bytes_ref
UNION
SELECT object_ref, object_bytes_ref, object_bytes FROM archive_objects;

CREATE VIEW validator_contract AS
SELECT v.validator_object_ref, v.validator_revision, v.output_shape,
       (SELECT group_concat(capabilities, ',' ORDER BY capabilities)
        FROM validator_capabilities
        WHERE record_kind='capability' AND status='supported') AS capabilities
FROM validator_capabilities v
WHERE v.record_kind='validator' AND v.status='available';

CREATE VIEW closure_bindings AS
SELECT m.closure_ref,
       max(CASE WHEN m.member_role='definition' THEN m.member_ref END) AS definition_object_ref,
       max(CASE WHEN m.member_role='semantics' THEN m.member_ref END) AS semantics_object_ref,
       max(CASE WHEN m.member_role='validator' THEN m.member_ref END) AS validator_object_ref,
       max(CASE WHEN m.member_role='input' THEN m.member_ref END) AS source_input_ref
FROM validation_closure_members m
JOIN byte_inventory b
  ON b.object_ref=m.member_ref AND b.object_bytes_ref=m.member_bytes_ref
GROUP BY m.closure_ref
HAVING count(*)=7
   AND count(DISTINCT m.member_ordinal)=7
   AND sum(CASE WHEN m.member_role='definition' THEN 1 ELSE 0 END)=1
   AND sum(CASE WHEN m.member_role='semantics' THEN 1 ELSE 0 END)=1
   AND sum(CASE WHEN m.member_role='validator' THEN 1 ELSE 0 END)=1
   AND sum(CASE WHEN m.member_role='capability' THEN 1 ELSE 0 END)=3
   AND sum(CASE WHEN m.member_role='input' THEN 1 ELSE 0 END)=1;

CREATE VIEW definition_findings AS
SELECT d.definition_object_ref,
       CASE
         WHEN EXISTS (
           SELECT 1 FROM definition_graph g
           WHERE g.definition_object_ref=d.definition_object_ref
             AND g.graph_predicate='select'
             AND g.graph_object LIKE 'input:%'
             AND NOT EXISTS (
               SELECT 1
               FROM definition_graph known_selector
               JOIN definition_graph known_shape
                 ON known_shape.definition_object_ref=known_selector.definition_object_ref
                AND known_shape.graph_predicate='output-shape'
               JOIN validator_contract contract
                 ON contract.output_shape=known_shape.graph_object
               WHERE known_selector.graph_predicate='select'
                 AND known_selector.graph_object=g.graph_object
             )
         ) THEN 'MISSING_REFERENCE'
         WHEN EXISTS (
           SELECT 1 FROM definition_graph g
           WHERE g.definition_object_ref=d.definition_object_ref
             AND g.graph_predicate='not-ref' AND g.graph_subject=g.graph_object
         ) THEN 'NEGATIVE_CYCLE'
         WHEN EXISTS (
           SELECT 1 FROM definition_graph g
           WHERE g.definition_object_ref=d.definition_object_ref
             AND g.graph_predicate NOT IN
                 ('select','output-shape','requires-capability','not-ref','allows')
         ) THEN 'UNKNOWN_PREDICATE'
         WHEN EXISTS (
           SELECT 1 FROM definition_graph g
           WHERE g.definition_object_ref=d.definition_object_ref
             AND g.graph_predicate='requires-capability'
             AND NOT EXISTS (
               SELECT 1 FROM validator_capabilities cap
               WHERE cap.record_kind='capability' AND cap.status='supported'
                 AND cap.capabilities=g.graph_object
             )
         ) THEN 'UNSUPPORTED_CAPABILITY'
         WHEN EXISTS (
           SELECT 1 FROM definition_graph g
           WHERE g.definition_object_ref=d.definition_object_ref
             AND g.graph_kind<>'ordinary'
         ) THEN 'GRAPH_KIND_UNSUPPORTED'
         ELSE 'accepted'
       END AS validation_status
FROM definition_catalog d;

CREATE VIEW receipt_targets AS
SELECT h.head_id AS consumed_by, h.receipt_ref
FROM heads h WHERE h.receipt_ref<>'-'
UNION
SELECT m.merge_request_id, a.object_ref
FROM merge_requests m
JOIN archive_closure a
  ON a.object_role='receipt' AND a.required_by=m.merge_request_id;

CREATE VIEW generated_receipt_candidates AS
SELECT rt.receipt_ref,
       'fresh-generated' AS generation_status,
       'published' AS publication_status,
       a.semantics_family,
       a.authority_decision_id AS synthetic_decision_ref,
       a.exact_version,
       c.semantics_object_ref,
       c.definition_object_ref,
       d.definition_bytes,
       v.validator_object_ref,
       v.validator_revision,
       v.output_shape,
       v.capabilities,
       cb.closure_ref,
       rs.wrapper || '{' ||
       a.semantics_family || '|' || a.authority_decision_id || '|' ||
       a.exact_version || '|' || c.semantics_object_ref || '|' ||
       c.definition_object_ref || '|' || d.definition_bytes || '|' ||
       v.validator_object_ref || '|' || v.validator_revision || '|' ||
       v.output_shape || '|' || v.capabilities || '|' || cb.closure_ref || '}'
         AS receipt_bytes,
       rt.consumed_by,
       c.case_id
FROM definition_cases c
JOIN definition_catalog d ON d.definition_object_ref=c.definition_object_ref
JOIN definition_findings f
  ON f.definition_object_ref=c.definition_object_ref
 AND f.validation_status='accepted'
JOIN synthetic_authority a
  ON a.authority_kind='synthetic-human-authority'
 AND a.decision_state='synthetic-eligible'
 AND a.semantics_object_ref=c.semantics_object_ref
JOIN validator_contract v
JOIN closure_bindings cb
  ON cb.definition_object_ref=c.definition_object_ref
 AND cb.semantics_object_ref=c.semantics_object_ref
 AND cb.validator_object_ref=v.validator_object_ref
 AND cb.source_input_ref=c.source_input_ref
JOIN receipt_targets rt ON rt.consumed_by=c.head_id
JOIN receipt_serialization rs
  ON rs.field_order='semantics_family,synthetic_decision_ref,exact_version,semantics_object_ref,definition_object_ref,definition_bytes,validator_object_ref,validator_revision,output_shape,capabilities,closure_ref'
 AND rs.separator='pipe' AND rs.wrapper='receipt-v1'
WHERE c.request_kind IN ('identity-evaluation','merge-evaluation');

CREATE VIEW receipt_input_analysis AS
SELECT r.*,
       rs.wrapper || '{' ||
       r.semantics_family || '|' || r.synthetic_decision_ref || '|' ||
       r.exact_version || '|' || r.semantics_object_ref || '|' ||
       r.definition_object_ref || '|' || r.definition_bytes || '|' ||
       r.validator_object_ref || '|' || r.validator_revision || '|' ||
       r.output_shape || '|' || r.capabilities || '|' || r.closure_ref || '}'
         AS serialized_bytes
FROM receipt_inputs r
JOIN receipt_serialization rs
  ON rs.field_order='semantics_family,synthetic_decision_ref,exact_version,semantics_object_ref,definition_object_ref,definition_bytes,validator_object_ref,validator_revision,output_shape,capabilities,closure_ref'
 AND rs.separator='pipe' AND rs.wrapper='receipt-v1';

-- Receipt production and consumption are different lifecycle steps even in
-- this one-process evaluator.  Materialization prevents Head evaluation from
-- silently re-deriving a Receipt through the producer view.
CREATE TABLE generated_receipts AS
SELECT * FROM generated_receipt_candidates;

CREATE VIEW validation_evaluations AS
SELECT c.case_id, c.definition_object_ref, d.definition_bytes,
       a.semantics_family, a.authority_decision_id AS synthetic_decision_ref,
       c.semantics_object_ref, v.validator_object_ref, v.validator_revision,
       v.output_shape, v.capabilities,
       CASE
         WHEN c.request_kind='validation-only' THEN
           'closure-' ||
           replace(replace(c.definition_object_ref,'definition-invalid-',''),'-v1','') ||
           '-e167'
         WHEN c.request_kind='receipt-consumption-check'
           THEN coalesce(ri.closure_ref, requested_cb.closure_ref)
         ELSE gr.closure_ref
       END AS closure_ref,
       CASE WHEN c.initial_receipt_ref='-' THEN 0 ELSE 1 END AS fresh_start_receipt_count,
       CASE
         WHEN f.validation_status<>'accepted' THEN f.validation_status
         WHEN c.request_kind IN ('identity-evaluation','merge-evaluation')
              AND gr.receipt_ref IS NOT NULL THEN 'accepted'
         WHEN c.request_kind='receipt-consumption-check'
              AND c.initial_receipt_ref='-' THEN 'RECEIPT_NOT_GENERATED'
         WHEN c.request_kind='receipt-consumption-check'
              AND ri.base_published_receipt_ref<>'-'
              AND base.receipt_ref IS NOT NULL
              AND ri.receipt_bytes<>base.receipt_bytes THEN 'RECEIPT_OBJECT_MODIFIED'
         WHEN c.request_kind='receipt-consumption-check'
              AND (ri.definition_object_ref<>c.definition_object_ref
                   OR ri.definition_bytes<>d.definition_bytes)
              THEN 'DEFINITION_OBJECT_MISMATCH'
         WHEN c.request_kind='receipt-consumption-check'
              AND (ri.semantics_family<>a.semantics_family
                   OR ri.synthetic_decision_ref<>a.authority_decision_id
                   OR ri.exact_version<>a.exact_version
                   OR ri.semantics_object_ref<>c.semantics_object_ref
                   OR ri.validator_object_ref<>v.validator_object_ref
                   OR ri.validator_revision<>v.validator_revision
                   OR ri.output_shape<>v.output_shape
                   OR ri.capabilities<>v.capabilities
                   OR ri.closure_ref<>requested_cb.closure_ref
                   OR ri.receipt_bytes<>ri.serialized_bytes)
              THEN 'RECEIPT_BINDING_MISMATCH'
         WHEN c.request_kind='receipt-consumption-check'
              THEN 'PRESEEDED_RECEIPT_FORBIDDEN'
         ELSE 'VALIDATION_ARTIFACT_INCOMPLETE'
       END AS validation_status,
       gr.receipt_ref AS generated_receipt_ref
FROM definition_cases c
JOIN definition_catalog d ON d.definition_object_ref=c.definition_object_ref
JOIN definition_findings f ON f.definition_object_ref=c.definition_object_ref
JOIN synthetic_authority a
  ON a.authority_kind='synthetic-human-authority'
 AND a.decision_state='synthetic-eligible'
 AND a.semantics_object_ref=c.semantics_object_ref
JOIN validator_contract v
LEFT JOIN generated_receipts gr ON gr.case_id=c.case_id
LEFT JOIN receipt_input_analysis ri ON ri.receipt_ref=c.initial_receipt_ref
LEFT JOIN closure_bindings requested_cb
  ON requested_cb.definition_object_ref=c.definition_object_ref
 AND requested_cb.semantics_object_ref=c.semantics_object_ref
 AND requested_cb.validator_object_ref=v.validator_object_ref
 AND requested_cb.source_input_ref=c.source_input_ref
LEFT JOIN generated_receipts base ON base.receipt_ref=ri.base_published_receipt_ref;

-- Normal Heads and negative controls are one request relation.  The same
-- eligibility row gates both normal Identity publication and control artifacts.
CREATE VIEW head_requests AS
SELECT h.head_id AS request_id, h.head_id AS base_head_id, 0 AS is_control,
       h.*, h.semantics_object_ref AS presented_semantics,
       gr.closure_ref AS presented_closure, c.audience AS presented_audience
FROM heads h
LEFT JOIN generated_receipts gr
  ON gr.receipt_ref=h.receipt_ref AND gr.consumed_by=h.head_id
LEFT JOIN contexts c ON c.context_ref=h.context_ref
UNION ALL
SELECT ctl.control_id, h.head_id, 1,
       h.*,
       CASE WHEN ctl.mutation_kind='clear-semantics-pin' THEN '-'
            ELSE h.semantics_object_ref END,
       CASE WHEN ctl.mutation_kind='replace-receipt-closure' THEN ctl.mutation_value
            ELSE gr.closure_ref END,
       CASE WHEN ctl.mutation_kind='replace-context-audience' THEN ctl.mutation_value
            ELSE c.audience END
FROM head_consumption_controls ctl
JOIN heads h ON h.head_id=ctl.base_head_id
JOIN generated_receipts gr
  ON gr.receipt_ref=h.receipt_ref AND gr.consumed_by=h.head_id
JOIN contexts c ON c.context_ref=h.context_ref;

CREATE VIEW head_consumption AS
SELECT p.request_id, p.base_head_id, p.is_control,
  CASE
    WHEN p.presented_semantics='-' AND '$head_predicate_omission'<>'semantics-pin'
      THEN 'SEMANTICS_PIN_REQUIRED'
    WHEN NOT EXISTS (
      SELECT 1 FROM generated_receipts gr
      JOIN synthetic_authority sa
        ON sa.authority_decision_id=p.authority_decision_ref
       AND sa.semantics_family=p.semantics_family
       AND sa.exact_version=gr.exact_version
       AND sa.semantics_object_ref=CASE
             WHEN '$head_predicate_omission'='semantics-pin' AND p.presented_semantics='-'
             THEN p.semantics_object_ref ELSE p.presented_semantics END
      JOIN definition_catalog d
        ON d.definition_object_ref=p.definition_object_ref
       AND d.definition_bytes=gr.definition_bytes
      JOIN validator_contract v
        ON v.validator_object_ref=gr.validator_object_ref
       AND v.validator_revision=gr.validator_revision
       AND v.output_shape=gr.output_shape AND v.capabilities=gr.capabilities
      JOIN definition_cases dc
        ON dc.head_id=p.base_head_id AND dc.request_kind='identity-evaluation'
       AND dc.definition_object_ref=p.definition_object_ref
       AND dc.semantics_object_ref=CASE
             WHEN '$head_predicate_omission'='semantics-pin' AND p.presented_semantics='-'
             THEN p.semantics_object_ref ELSE p.presented_semantics END
       AND dc.context_ref=p.context_ref
      JOIN validation_closure_members cm
        ON cm.closure_ref=gr.closure_ref AND cm.member_role='input'
       AND cm.member_ref=dc.source_input_ref
      WHERE gr.receipt_ref=p.receipt_ref AND gr.consumed_by=p.base_head_id
        AND gr.semantics_family=p.semantics_family
        AND gr.synthetic_decision_ref=p.authority_decision_ref
        AND gr.semantics_object_ref=CASE
              WHEN '$head_predicate_omission'='semantics-pin' AND p.presented_semantics='-'
              THEN p.semantics_object_ref ELSE p.presented_semantics END
        AND gr.definition_object_ref=p.definition_object_ref
        AND (p.presented_closure=gr.closure_ref OR '$head_predicate_omission'='receipt-closure'))
      THEN 'RECEIPT_BINDING_MISMATCH'
    WHEN NOT EXISTS (
      SELECT 1 FROM contexts c
      WHERE c.context_ref=p.context_ref AND c.purpose=p.purpose
        AND c.relationship=p.relationship AND c.acting_role=p.acting_role
        AND (p.presented_audience=p.audience OR '$head_predicate_omission'='context-audience')
        AND c.evaluation_instant=p.evaluation_instant
        AND c.authority_domain=p.authority_domain)
      THEN 'CONTEXT_BINDING_MISMATCH'
    ELSE 'VALID_RESULT'
  END AS status
FROM head_requests p;

CREATE VIEW head_control_artifacts AS
SELECT request_id AS control_id, 'Prepared' AS artifact_kind
FROM head_consumption WHERE is_control=1 AND status='VALID_RESULT'
UNION ALL
SELECT request_id, 'Result'
FROM head_consumption WHERE is_control=1 AND status='VALID_RESULT';

CREATE VIEW head_identity_relations AS
SELECT h.head_id, h.context_ref, sr.predicate, sr.value,
       sr.provenance_ref, 'identity' AS relation_kind
FROM heads h
JOIN head_consumption consumed
  ON consumed.request_id=h.head_id AND consumed.is_control=0
 AND consumed.status='VALID_RESULT'
JOIN generated_receipts gr
  ON gr.consumed_by=h.head_id AND gr.receipt_ref=h.receipt_ref
 AND gr.semantics_family=h.semantics_family
 AND gr.synthetic_decision_ref=h.authority_decision_ref
 AND gr.semantics_object_ref=h.semantics_object_ref
 AND gr.definition_object_ref=h.definition_object_ref
JOIN synthetic_authority sa
  ON sa.authority_decision_id=h.authority_decision_ref
 AND sa.semantics_family=h.semantics_family
 AND sa.exact_version=gr.exact_version
 AND sa.semantics_object_ref=h.semantics_object_ref
JOIN definition_catalog hd
  ON hd.definition_object_ref=h.definition_object_ref
 AND hd.definition_bytes=gr.definition_bytes
JOIN validator_contract hv
  ON hv.validator_object_ref=gr.validator_object_ref
 AND hv.validator_revision=gr.validator_revision
 AND hv.output_shape=gr.output_shape
 AND hv.capabilities=gr.capabilities
JOIN definition_cases dc
  ON dc.head_id=h.head_id AND dc.request_kind='identity-evaluation'
 AND dc.definition_object_ref=h.definition_object_ref
 AND dc.semantics_object_ref=h.semantics_object_ref
 AND dc.context_ref=h.context_ref
JOIN validation_closure_members hci
  ON hci.closure_ref=gr.closure_ref
 AND hci.member_role='input'
 AND hci.member_ref=dc.source_input_ref
JOIN contexts hc
  ON hc.context_ref=h.context_ref
 AND hc.purpose=h.purpose
 AND hc.relationship=h.relationship
 AND hc.acting_role=h.acting_role
 AND hc.audience=h.audience
 AND hc.evaluation_instant=h.evaluation_instant
 AND hc.authority_domain=h.authority_domain
JOIN semantics_evaluation se
  ON se.semantics_object_ref=h.semantics_object_ref
 AND se.evaluation_action='select-context-source'
JOIN source_relations sr
  ON sr.source_input_ref=dc.source_input_ref
 AND sr.head_id=h.head_id AND sr.context_ref=h.context_ref
UNION ALL
SELECT h.head_id, h.context_ref, se.output_predicate, se.output_value,
       h.provenance_ref, 'semantics'
FROM heads h
JOIN head_consumption consumed
  ON consumed.request_id=h.head_id AND consumed.is_control=0
 AND consumed.status='VALID_RESULT'
JOIN generated_receipts gr
  ON gr.consumed_by=h.head_id AND gr.receipt_ref=h.receipt_ref
 AND gr.semantics_family=h.semantics_family
 AND gr.synthetic_decision_ref=h.authority_decision_ref
 AND gr.semantics_object_ref=h.semantics_object_ref
 AND gr.definition_object_ref=h.definition_object_ref
JOIN synthetic_authority sa
  ON sa.authority_decision_id=h.authority_decision_ref
 AND sa.semantics_family=h.semantics_family
 AND sa.exact_version=gr.exact_version
 AND sa.semantics_object_ref=h.semantics_object_ref
JOIN definition_catalog hd
  ON hd.definition_object_ref=h.definition_object_ref
 AND hd.definition_bytes=gr.definition_bytes
JOIN validator_contract hv
  ON hv.validator_object_ref=gr.validator_object_ref
 AND hv.validator_revision=gr.validator_revision
 AND hv.output_shape=gr.output_shape
 AND hv.capabilities=gr.capabilities
JOIN definition_cases dc
  ON dc.head_id=h.head_id AND dc.request_kind='identity-evaluation'
 AND dc.definition_object_ref=h.definition_object_ref
 AND dc.semantics_object_ref=h.semantics_object_ref
 AND dc.context_ref=h.context_ref
JOIN validation_closure_members hci
  ON hci.closure_ref=gr.closure_ref
 AND hci.member_role='input'
 AND hci.member_ref=dc.source_input_ref
JOIN contexts hc
  ON hc.context_ref=h.context_ref
 AND hc.purpose=h.purpose
 AND hc.relationship=h.relationship
 AND hc.acting_role=h.acting_role
 AND hc.audience=h.audience
 AND hc.evaluation_instant=h.evaluation_instant
 AND hc.authority_domain=h.authority_domain
JOIN semantics_evaluation se
  ON se.semantics_object_ref=h.semantics_object_ref
 AND se.evaluation_action='emit-semantic-witness';

CREATE VIEW derived_head_results AS
SELECT h.head_id,
       'context=' || h.context_ref || ';' ||
       (SELECT group_concat(r.predicate || '=' || r.value, ';'
                            ORDER BY r.predicate, r.value)
        FROM head_identity_relations r
        WHERE r.head_id=h.head_id) AS result_bytes
FROM heads h
WHERE EXISTS (SELECT 1 FROM head_identity_relations r WHERE r.head_id=h.head_id);

CREATE VIEW head_artifacts AS
SELECT h.head_id, 'result' AS artifact_kind, ac.object_ref AS artifact_ref,
       'VALID_RESULT' AS status, h.semantics_family, h.semantics_object_ref,
       h.definition_object_ref, h.receipt_ref, h.context_ref,
       h.provenance_ref, h.authority_decision_ref
FROM heads h
JOIN generated_receipts gr
  ON gr.consumed_by=h.head_id AND gr.receipt_ref=h.receipt_ref
JOIN derived_head_results dr ON dr.head_id=h.head_id
JOIN archive_closure ac
  ON ac.object_role='result' AND ac.required_by=h.head_id
JOIN archive_objects ao
  ON ao.object_ref=ac.object_ref AND ao.object_role='result'
 AND ao.object_bytes=dr.result_bytes
UNION ALL
SELECT h.head_id, 'status', ac.object_ref, 'UNSUPPORTED_SEMANTICS',
       h.semantics_family, h.semantics_object_ref, h.definition_object_ref,
       '-', h.context_ref, h.provenance_ref, '-'
FROM heads h
JOIN validator_capabilities vc
  ON vc.record_kind='semantics'
 AND vc.semantics_object_ref=h.semantics_object_ref
 AND vc.status='unsupported'
JOIN archive_closure ac
  ON ac.object_role='head-status' AND ac.required_by=h.head_id;

CREATE VIEW merge_parent_relations AS
SELECT DISTINCT m.merge_request_id, r.predicate, r.value
FROM merge_requests m
JOIN head_identity_relations r
  ON instr(',' || m.parent_head_ids || ',', ',' || r.head_id || ',')>0;

CREATE VIEW derived_merge_results AS
SELECT m.merge_request_id,
       'context=' || m.target_context_ref || ';' ||
       (SELECT group_concat(p.predicate || '=' || p.value, ';'
                            ORDER BY p.predicate, p.value)
        FROM merge_parent_relations p
        WHERE p.merge_request_id=m.merge_request_id) AS result_bytes
FROM merge_requests m
JOIN merge_algebra a
  ON a.merge_mode=m.merge_mode
 AND a.input_relation_scope='three-parent-identity-and-semantic-relations'
 AND a.operation='set-union'
 AND a.ordering='predicate-value-c-order'
 AND a.duplicate_policy='deduplicate-exact-pairs'
 AND a.output_context_source='merge-request-target-context'
JOIN synthetic_authority sa
  ON sa.authority_decision_id=m.target_authority_decision_ref
 AND sa.decision_state='synthetic-eligible'
 AND sa.semantics_family=m.target_semantics_family
 AND sa.semantics_object_ref=m.target_semantics_object_ref
JOIN generated_receipts gr ON gr.consumed_by=m.merge_request_id
JOIN contexts c ON c.context_ref=m.target_context_ref
WHERE m.merge_mode='explicit'
  AND (SELECT count(*) FROM head_artifacts h
       WHERE h.artifact_kind='result'
         AND instr(',' || m.parent_head_ids || ',', ',' || h.head_id || ',')>0)=3
  AND (SELECT count(*) FROM head_artifacts h
       WHERE h.artifact_kind='result'
         AND instr(',' || m.parent_result_refs || ',', ',' || h.artifact_ref || ',')>0)=3;

CREATE VIEW merge_artifacts AS
SELECT m.*, ac.object_ref AS merge_result_ref, gr.receipt_ref,
       dmr.result_bytes
FROM merge_requests m
JOIN derived_merge_results dmr ON dmr.merge_request_id=m.merge_request_id
JOIN generated_receipts gr ON gr.consumed_by=m.merge_request_id
JOIN archive_closure ac
  ON ac.object_role='merge-result' AND ac.required_by=m.merge_request_id
JOIN archive_objects ao
  ON ao.object_ref=ac.object_ref AND ao.object_role='merge-result'
 AND ao.object_bytes=dmr.result_bytes;

CREATE VIEW resolved_candidate_relations AS
SELECT DISTINCT target.candidate_id, r.relation_ref, r.predicate_ref,
       r.subject_ref, r.object_ref, r.observable_behavior, r.relation_bytes_ref
FROM candidate_objects target
JOIN candidate_objects owner
  ON owner.semantics_object_ref=target.semantics_object_ref
JOIN candidate_relations r ON r.candidate_id=owner.candidate_id;

CREATE VIEW candidate_difference_metrics AS
SELECT cc.*,
       left_object.semantics_object_ref AS left_semantics_object_ref,
       right_object.semantics_object_ref AS right_semantics_object_ref,
       left_object.object_bytes_ref AS left_object_bytes_ref,
       right_object.object_bytes_ref AS right_object_bytes_ref,
       coalesce((SELECT group_concat(rr.relation_ref, ',' ORDER BY rr.relation_ref)
                 FROM resolved_candidate_relations rr
                 WHERE rr.candidate_id=cc.right_candidate_id
                   AND NOT EXISTS (
                     SELECT 1 FROM resolved_candidate_relations lr
                     WHERE lr.candidate_id=cc.left_candidate_id
                       AND lr.relation_ref=rr.relation_ref)), '-') AS added_relation_refs,
       coalesce((SELECT group_concat(lr.relation_ref, ',' ORDER BY lr.relation_ref)
                 FROM resolved_candidate_relations lr
                 WHERE lr.candidate_id=cc.left_candidate_id
                   AND NOT EXISTS (
                     SELECT 1 FROM resolved_candidate_relations rr
                     WHERE rr.candidate_id=cc.right_candidate_id
                       AND rr.relation_ref=lr.relation_ref)), '-') AS removed_relation_refs,
       coalesce((SELECT group_concat(lr.relation_ref, ',' ORDER BY lr.relation_ref)
                 FROM resolved_candidate_relations lr
                 JOIN resolved_candidate_relations rr
                   ON rr.candidate_id=cc.right_candidate_id
                  AND rr.relation_ref=lr.relation_ref
                 WHERE lr.candidate_id=cc.left_candidate_id
                   AND (lr.predicate_ref<>rr.predicate_ref
                     OR lr.subject_ref<>rr.subject_ref
                     OR lr.object_ref<>rr.object_ref
                     OR lr.observable_behavior<>rr.observable_behavior
                     OR lr.relation_bytes_ref<>rr.relation_bytes_ref)), '-') AS changed_relation_refs,
       CASE WHEN left_object.semantics_object_ref=right_object.semantics_object_ref
                  AND left_bytes.object_bytes<>right_bytes.object_bytes
            THEN 'OBJECT_REPRESENTATION_CHANGED'
            ELSE 'representation-stable' END AS representation_observation
FROM candidate_comparisons cc
JOIN candidate_objects left_object
  ON left_object.candidate_id=cc.left_candidate_id
JOIN candidate_objects right_object
  ON right_object.candidate_id=cc.right_candidate_id
JOIN object_bytes left_bytes
  ON left_bytes.object_bytes_ref=left_object.object_bytes_ref
JOIN object_bytes right_bytes
  ON right_bytes.object_bytes_ref=right_object.object_bytes_ref;

CREATE VIEW candidate_request_relations AS
SELECT req.request_id, sr.predicate, sr.value
FROM candidate_evaluation_requests req
JOIN candidate_objects co ON co.candidate_id=req.candidate_id
JOIN synthetic_authority sa
  ON sa.authority_decision_id=req.authority_decision_ref
 AND sa.decision_state='synthetic-eligible'
 AND sa.semantics_family=co.semantics_family
 AND sa.semantics_object_ref=co.semantics_object_ref
JOIN semantics_evaluation se
  ON se.semantics_object_ref=co.semantics_object_ref
 AND se.evaluation_action='select-context-source'
JOIN source_relations sr
  ON sr.source_input_ref=req.source_input_ref
 AND sr.context_ref=req.context_ref
UNION ALL
SELECT req.request_id, se.output_predicate, se.output_value
FROM candidate_evaluation_requests req
JOIN candidate_objects co ON co.candidate_id=req.candidate_id
JOIN synthetic_authority sa
  ON sa.authority_decision_id=req.authority_decision_ref
 AND sa.decision_state='synthetic-eligible'
 AND sa.semantics_family=co.semantics_family
 AND sa.semantics_object_ref=co.semantics_object_ref
JOIN semantics_evaluation se
  ON se.semantics_object_ref=co.semantics_object_ref
 AND se.evaluation_action='emit-semantic-witness';

CREATE VIEW candidate_request_results AS
SELECT req.request_id, req.phase, req.candidate_id,
       'context=' || req.context_ref || ';' ||
       (SELECT group_concat(r.predicate || '=' || r.value, ';'
                            ORDER BY r.predicate, r.value)
        FROM candidate_request_relations r
        WHERE r.request_id=req.request_id) AS result_bytes
FROM candidate_evaluation_requests req;
EOF

stage_report() {
    report_name=$1
    report_header=$2
    report_sql=$3
    sqlite3 -batch -noheader -tabs "$db" "$report_sql" >"$body/$report_name.tsv"
    {
        printf '%b\n' "$report_header"
        LC_ALL=C sort "$body/$report_name.tsv"
    } >"$stage/$report_name.tsv"
}

stage_report archive-replay \
    'case_id\tarchive_ref\treplay_status\tparent_result_bytes\tmerge_result_bytes\tmissing_object_ref\tcurrent_after\theadset_after\tactual_version_authority_after' \
    "WITH available AS (
       SELECT rc.case_id, rc.archive_ref, rc.archive_variant,
              rc.removed_object_ref, rc.parent_result_refs,
              rc.merge_result_ref, rc.current_before_ref,
              rc.current_after_expected_ref, ac.object_role, ac.object_ref,
              ac.required_by, ao.object_bytes_ref, ao.object_bytes
       FROM replay_cases rc
       JOIN archive_closure ac ON ac.archive_ref=rc.archive_ref
       JOIN archive_objects ao
         ON ao.object_ref=ac.object_ref AND ao.object_role=ac.object_role
       WHERE ac.object_ref<>rc.removed_object_ref
     ), requested_parents AS (
       SELECT rc.case_id, j.value AS result_ref, CAST(j.key AS INTEGER) AS ordinal
       FROM replay_cases rc,
            json_each('[\"' || replace(rc.parent_result_refs, ',', '\",\"') || '\"]') j
     ), parent_objects AS (
       SELECT rp.case_id, rp.result_ref, rp.ordinal,
              result.object_bytes_ref AS archived_bytes_ref,
              result.object_bytes AS archived_result_bytes,
              result.required_by AS head_ref, head.object_bytes AS head_bytes
       FROM requested_parents rp
       JOIN available result
         ON result.case_id=rp.case_id AND result.object_role='result'
        AND result.object_ref=rp.result_ref
       JOIN available head
         ON head.case_id=rp.case_id AND head.object_role='head'
        AND head.object_ref=result.required_by
     ), parent_fields AS (
       SELECT p.*,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[0]') AS topology_id,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[2]') AS semantics_family,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[3]') AS semantics_ref,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[4]') AS definition_ref,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[5]') AS receipt_ref,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[6]') AS context_ref,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[8]') AS authority_ref,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[9]') AS purpose,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[10]') AS relationship,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[11]') AS acting_role,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[12]') AS audience,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[13]') AS evaluation_instant,
         json_extract('[\"' || replace(substr(p.head_bytes,6,length(p.head_bytes)-6),'|','\",\"') || '\"]','\$[14]') AS authority_domain
       FROM parent_objects p
     ), parent_inputs AS (
       SELECT pf.*, input.object_bytes AS input_bytes,
              sem.object_bytes AS semantics_bytes,
              receipt.object_bytes AS receipt_bytes,
              context.object_bytes AS context_bytes,
              closure.object_bytes AS closure_bytes
       FROM parent_fields pf
       LEFT JOIN available input
         ON input.case_id=pf.case_id AND input.object_role='input'
        AND instr(',' || input.required_by || ',', ',' || pf.head_ref || ',')>0
       LEFT JOIN available sem
         ON sem.case_id=pf.case_id AND sem.object_role='semantics'
        AND sem.object_ref=pf.semantics_ref
       LEFT JOIN available receipt
         ON receipt.case_id=pf.case_id AND receipt.object_role='receipt'
        AND receipt.object_ref=pf.receipt_ref
       LEFT JOIN available context
         ON context.case_id=pf.case_id AND context.object_role='context'
        AND context.object_ref=pf.context_ref
       LEFT JOIN available closure
         ON closure.case_id=pf.case_id AND closure.object_role='validation-closure'
        AND closure.object_ref=json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[10]')
     ), reconstructed_parents AS (
       SELECT pi.*,
         'context=' || pi.context_ref || ';' ||
         CASE WHEN instr(pi.semantics_bytes,'selection-witness(')>0
                    AND json_extract('[\"' || replace(substr(pi.input_bytes,10,length(pi.input_bytes)-10),',','\",\"') || '\"]','\$[1]')>'semantics-witness'
              THEN 'semantics-witness=value-soc-witness;' ELSE '' END ||
         json_extract('[\"' || replace(substr(pi.input_bytes,10,length(pi.input_bytes)-10),',','\",\"') || '\"]','\$[1]') || '=' ||
         json_extract('[\"' || replace(substr(pi.input_bytes,10,length(pi.input_bytes)-10),',','\",\"') || '\"]','\$[2]') ||
         CASE WHEN instr(pi.semantics_bytes,'selection-witness(')>0
                    AND json_extract('[\"' || replace(substr(pi.input_bytes,10,length(pi.input_bytes)-10),',','\",\"') || '\"]','\$[1]')<'semantics-witness'
              THEN ';semantics-witness=value-soc-witness' ELSE '' END AS computed_bytes,
         json_extract('[\"' || replace(substr(pi.receipt_bytes,12,length(pi.receipt_bytes)-12),'|','\",\"') || '\"]','\$[10]') AS receipt_closure_ref
       FROM parent_inputs pi
     ), parent_validity AS (
       SELECT rp.*,
         CASE WHEN rp.input_bytes IS NOT NULL AND rp.semantics_bytes IS NOT NULL
                    AND rp.receipt_bytes IS NOT NULL AND rp.context_bytes IS NOT NULL
                    AND rp.closure_bytes IS NOT NULL
                    AND rp.computed_bytes=rp.archived_result_bytes
                    AND json_extract('[\"' || replace(substr(rp.receipt_bytes,12,length(rp.receipt_bytes)-12),'|','\",\"') || '\"]','\$[0]')=rp.semantics_family
                    AND json_extract('[\"' || replace(substr(rp.receipt_bytes,12,length(rp.receipt_bytes)-12),'|','\",\"') || '\"]','\$[1]')=rp.authority_ref
                    AND json_extract('[\"' || replace(substr(rp.receipt_bytes,12,length(rp.receipt_bytes)-12),'|','\",\"') || '\"]','\$[3]')=rp.semantics_ref
                    AND json_extract('[\"' || replace(substr(rp.receipt_bytes,12,length(rp.receipt_bytes)-12),'|','\",\"') || '\"]','\$[4]')=rp.definition_ref
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[1]')=rp.purpose
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[2]')=rp.relationship
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[3]')=rp.acting_role
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[4]')=rp.audience
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[5]')=rp.evaluation_instant
                    AND json_extract('[\"' || replace(substr(rp.context_bytes,9,length(rp.context_bytes)-9),'|','\",\"') || '\"]','\$[6]')=rp.authority_domain
                    AND NOT EXISTS (
                      SELECT 1
                      FROM json_each('[\"' || replace(substr(rp.closure_bytes,9,length(rp.closure_bytes)-9),',','\",\"') || '\"]') member
                      WHERE NOT EXISTS (
                        SELECT 1 FROM available member_object
                        WHERE member_object.case_id=rp.case_id
                          AND member_object.object_ref=member.value))
              THEN 1 ELSE 0 END AS valid
       FROM reconstructed_parents rp
     ), parent_relation_rows AS (
       SELECT case_id, result_ref,
         json_extract('[\"' || replace(substr(input_bytes,10,length(input_bytes)-10),',','\",\"') || '\"]','\$[1]') || '=' ||
         json_extract('[\"' || replace(substr(input_bytes,10,length(input_bytes)-10),',','\",\"') || '\"]','\$[2]') AS pair
       FROM parent_validity
       UNION ALL
       SELECT case_id, result_ref, 'semantics-witness=value-soc-witness'
       FROM parent_validity WHERE instr(semantics_bytes,'selection-witness(')>0
     ), merge_reconstruction AS (
       SELECT rc.case_id, merge_result.object_bytes_ref AS merge_bytes_ref,
              merge_result.object_bytes AS archived_merge_bytes,
              'context=' ||
              json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[6]') || ';' ||
              (SELECT group_concat(pair,';' ORDER BY pair)
               FROM (SELECT DISTINCT pair FROM parent_relation_rows pr
                     WHERE pr.case_id=rc.case_id)) AS computed_merge_bytes,
              json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[0]') AS topology_id,
              CASE WHEN receipt.object_ref IS NOT NULL AND context.object_ref IS NOT NULL
                         AND semantics.object_ref IS NOT NULL AND definition.object_ref IS NOT NULL
                         AND decision.object_ref IS NOT NULL AND closure.object_ref IS NOT NULL
                         AND validator.object_ref IS NOT NULL
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[0]')=
                             json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[3]')
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[1]')=decision.object_ref
                         AND json_extract('[\"' || replace(substr(decision.object_bytes,27,length(decision.object_bytes)-27),'|','\",\"') || '\"]','\$[0]')='synthetic-eligible'
                         AND json_extract('[\"' || replace(substr(decision.object_bytes,27,length(decision.object_bytes)-27),'|','\",\"') || '\"]','\$[1]')=
                             json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[3]')
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[2]')=
                             json_extract('[\"' || replace(substr(decision.object_bytes,27,length(decision.object_bytes)-27),'|','\",\"') || '\"]','\$[2]')
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[3]')=semantics.object_ref
                         AND json_extract('[\"' || replace(substr(decision.object_bytes,27,length(decision.object_bytes)-27),'|','\",\"') || '\"]','\$[3]')=semantics.object_ref
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[4]')=definition.object_ref
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[5]')=definition.object_bytes
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[6]')=validator.object_ref
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[7]')='validator-v1'
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[8]')='identity-view-v1'
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[9]')='output-shape,select,typed-compare'
                         AND json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[10]')=closure.object_ref
                         AND NOT EXISTS (
                           SELECT 1 FROM json_each('[\"' || replace(substr(closure.object_bytes,9,length(closure.object_bytes)-9),',','\",\"') || '\"]') member
                           WHERE NOT EXISTS (SELECT 1 FROM available member_object
                             WHERE member_object.case_id=rc.case_id AND member_object.object_ref=member.value))
                    THEN 1 ELSE 0 END AS merge_valid
       FROM replay_cases rc
       LEFT JOIN available merge_result
         ON merge_result.case_id=rc.case_id
        AND merge_result.object_role='merge-result'
        AND merge_result.object_ref=rc.merge_result_ref
       LEFT JOIN available request
         ON request.case_id=rc.case_id AND request.object_role='merge-request'
       LEFT JOIN available receipt
         ON receipt.case_id=rc.case_id AND receipt.object_role='receipt'
        AND instr(',' || receipt.required_by || ',', ',' || request.object_ref || ',')>0
       LEFT JOIN available context
         ON context.case_id=rc.case_id AND context.object_role='context'
        AND context.object_ref=json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[6]')
       LEFT JOIN available semantics
         ON semantics.case_id=rc.case_id AND semantics.object_role='semantics'
        AND semantics.object_ref=json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[4]')
       LEFT JOIN available definition
         ON definition.case_id=rc.case_id AND definition.object_role='definition'
        AND definition.object_ref=json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[5]')
       LEFT JOIN available decision
         ON decision.case_id=rc.case_id AND decision.object_role='decision'
        AND decision.object_ref=json_extract('[\"' || replace(substr(request.object_bytes,7,length(request.object_bytes)-7),'|','\",\"') || '\"]','\$[2]')
       LEFT JOIN available closure
         ON closure.case_id=rc.case_id AND closure.object_role='validation-closure'
        AND closure.object_ref=json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[10]')
       LEFT JOIN available validator
         ON validator.case_id=rc.case_id AND validator.object_role='validator'
        AND validator.object_ref=json_extract('[\"' || replace(substr(receipt.object_bytes,12,length(receipt.object_bytes)-12),'|','\",\"') || '\"]','\$[6]')
     ), decided AS (
       SELECT rc.*,
         CASE
           WHEN rc.removed_object_ref<>'-' AND
                (SELECT object_role FROM archive_objects
                 WHERE object_ref=rc.removed_object_ref)='input'
             THEN 'HISTORICAL_INPUT_MISSING'
           WHEN (SELECT count(*) FROM parent_validity p
                 WHERE p.case_id=rc.case_id AND p.valid=1)<>
                (SELECT count(*) FROM requested_parents p WHERE p.case_id=rc.case_id)
             THEN 'ARCHIVE_CLOSURE_MISMATCH'
           WHEN mr.merge_valid<>1 OR mr.computed_merge_bytes IS NULL
                OR mr.computed_merge_bytes<>mr.archived_merge_bytes
             THEN 'ARCHIVE_CLOSURE_MISMATCH'
           ELSE 'byte-identical'
         END AS replay_status,
         mr.merge_bytes_ref, mr.topology_id
       FROM replay_cases rc
       LEFT JOIN merge_reconstruction mr ON mr.case_id=rc.case_id
     )
     SELECT d.case_id, d.archive_ref, d.replay_status,
       CASE WHEN d.replay_status='byte-identical' THEN
         (SELECT group_concat(p.archived_bytes_ref, ',' ORDER BY p.ordinal)
          FROM parent_validity p WHERE p.case_id=d.case_id)
         ELSE '-' END,
       CASE WHEN d.replay_status='byte-identical' THEN d.merge_bytes_ref ELSE '-' END,
       d.removed_object_ref,
       CASE WHEN before.state_bytes=after_state.state_bytes THEN 'unchanged' ELSE 'changed' END,
       coalesce(d.topology_id,'TOPOLOGY_NOT_RESOLVED'),
       CASE WHEN (SELECT valid FROM manifest_assertion)=1 THEN 'unchanged' ELSE 'changed' END
     FROM decided d
     JOIN replay_state_bytes before ON before.state_ref=d.current_before_ref
     JOIN replay_state_bytes after_state ON after_state.state_ref=d.current_after_expected_ref"

stage_report authority-decisions \
    'case_id\toutcome\tstatus\tselected_authority_decision_ref\tselected_semantics_object_ref\tactual_manifest_mutation\tactual_manifest_byte_identity' \
    "WITH decisions AS (
       SELECT vc.*, sa.authority_decision_id, sa.decision_state,
              sa.semantics_family, sa.exact_version, sa.semantics_object_ref,
         CASE
           WHEN sa.authority_decision_id IS NULL
             THEN 'HUMAN_VERSION_DECISION_REQUIRED'
           WHEN sa.decision_state='synthetic-frozen'
                AND sa.semantics_family=vc.requested_semantics_family
                AND sa.exact_version=vc.requested_exact_version
                AND sa.semantics_object_ref<>vc.requested_semantics_object_ref
             THEN 'FROZEN_VERSION_BINDING_MISMATCH'
           WHEN sa.decision_state='synthetic-eligible'
                AND sa.semantics_family=vc.requested_semantics_family
                AND sa.exact_version=vc.requested_exact_version
                AND sa.semantics_object_ref=vc.requested_semantics_object_ref
             THEN 'SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE'
           ELSE 'SYNTHETIC_VERSION_OBJECT_DECISION_REQUIRED'
         END AS status
       FROM version_cases vc
       LEFT JOIN synthetic_authority sa
         ON sa.authority_decision_id=vc.authority_input_ref
        AND sa.authority_kind='synthetic-human-authority'
     )
     SELECT case_id,
       CASE WHEN status='SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE'
            THEN 'eligible' ELSE 'rejected' END,
       status,
       CASE WHEN status IN ('SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE',
                            'FROZEN_VERSION_BINDING_MISMATCH')
            THEN authority_decision_id ELSE '-' END,
       CASE WHEN status='SYNTHETIC_EXACT_VERSION_OBJECT_ELIGIBLE'
            THEN semantics_object_ref ELSE '-' END,
       0, 'byte-identical'
     FROM decisions"

stage_report candidate-result-stability \
    'comparison_id\tbefore_request_id\tafter_request_id\tbefore_result_bytes_ref\tafter_result_bytes_ref\tbyte_observation' \
    "WITH pairs AS (
       SELECT before.request_id AS before_request_id,
              after_request.request_id AS after_request_id,
              before.result_bytes AS before_bytes,
              after_request.result_bytes AS after_bytes
       FROM candidate_request_results before
       JOIN candidate_request_results after_request
         ON after_request.candidate_id=before.candidate_id
       WHERE before.phase='before-candidate-b'
         AND after_request.phase='after-candidate-b'
     )
     SELECT 'CRS' || printf('%02d', row_number() OVER (ORDER BY p.before_request_id)),
       p.before_request_id, p.after_request_id,
       before_ref.result_bytes_ref, after_ref.result_bytes_ref,
       CASE WHEN p.before_bytes=p.after_bytes THEN 'byte-identical'
            ELSE 'bytes-changed' END
     FROM pairs p
     JOIN result_bytes before_ref
       ON before_ref.result_bytes=p.before_bytes
      AND before_ref.result_bytes_ref LIKE 'result-bytes-candidate-%'
     JOIN result_bytes after_ref
       ON after_ref.result_bytes=p.after_bytes
      AND after_ref.result_bytes_ref LIKE 'result-bytes-candidate-%'"

stage_report candidate-differences \
    'difference_id\tleft_candidate_id\tright_candidate_id\tleft_semantics_object_ref\tright_semantics_object_ref\tleft_object_bytes_ref\tright_object_bytes_ref\tadded_relation_refs\tremoved_relation_refs\tchanged_relation_refs\tcandidate_a_before_b_result_ref\tcandidate_a_after_b_result_ref\tcandidate_a_before_b_result_bytes_ref\tcandidate_a_after_b_result_bytes_ref\trepresentation_observation\tclassifier_observation_ref\tobligation_id' \
    "WITH stability AS (
       SELECT before.request_id AS before_request_id,
              after_request.request_id AS after_request_id,
              before.candidate_id,
              before.result_bytes AS before_bytes,
              after_request.result_bytes AS after_bytes,
              before_ref.result_bytes_ref AS before_bytes_ref,
              after_ref.result_bytes_ref AS after_bytes_ref
       FROM candidate_request_results before
       JOIN candidate_request_results after_request
         ON after_request.candidate_id=before.candidate_id
        AND before.phase='before-candidate-b'
        AND after_request.phase='after-candidate-b'
       JOIN result_bytes before_ref
         ON before_ref.result_bytes=before.result_bytes
        AND before_ref.result_bytes_ref LIKE 'result-bytes-candidate-%'
       JOIN result_bytes after_ref
         ON after_ref.result_bytes=after_request.result_bytes
        AND after_ref.result_bytes_ref LIKE 'result-bytes-candidate-%'
     )
     SELECT d.difference_id, d.left_candidate_id, d.right_candidate_id,
       d.left_semantics_object_ref, d.right_semantics_object_ref,
       d.left_object_bytes_ref, d.right_object_bytes_ref,
       d.added_relation_refs, d.removed_relation_refs, d.changed_relation_refs,
       CASE WHEN d.added_relation_refs<>'-' AND s.candidate_id=d.left_candidate_id
            THEN replace(s.before_bytes_ref,'result-bytes-','result-') ELSE '-' END,
       CASE WHEN d.added_relation_refs<>'-' AND s.candidate_id=d.left_candidate_id
            THEN replace(s.after_bytes_ref,'result-bytes-','result-') ELSE '-' END,
       CASE WHEN d.added_relation_refs<>'-' AND s.candidate_id=d.left_candidate_id
            THEN s.before_bytes_ref ELSE '-' END,
       CASE WHEN d.added_relation_refs<>'-' AND s.candidate_id=d.left_candidate_id
            THEN s.after_bytes_ref ELSE '-' END,
       d.representation_observation, d.classifier_observation_ref, d.obligation_id
     FROM candidate_difference_metrics d
     LEFT JOIN stability s ON s.candidate_id=d.left_candidate_id"

stage_report classification-proposals \
    'proposal_id\tclassifier_observation_ref\tobligation_id\tadded_relation_count\tremoved_relation_count\tchanged_relation_count\trepresentation_observation\tcompatibility_proposal\trelease_change_axis\tcore_change_axis\tsemantics_change_axis' \
    "WITH counts AS (
       SELECT d.*,
         CASE WHEN d.added_relation_refs='-' THEN 0
              ELSE length(d.added_relation_refs)-length(replace(d.added_relation_refs,',',''))+1 END AS added_count,
         CASE WHEN d.removed_relation_refs='-' THEN 0
              ELSE length(d.removed_relation_refs)-length(replace(d.removed_relation_refs,',',''))+1 END AS removed_count,
         CASE WHEN d.changed_relation_refs='-' THEN 0
              ELSE length(d.changed_relation_refs)-length(replace(d.changed_relation_refs,',',''))+1 END AS changed_count
       FROM candidate_difference_metrics d
     ), classified AS (
       SELECT c.*,
         CASE
           WHEN c.representation_observation<>'representation-stable' THEN 'ambiguous'
           WHEN c.added_count=0 AND c.removed_count=0 AND c.changed_count=0 THEN 'unchanged'
           WHEN c.added_count>0 AND c.removed_count=0 AND c.changed_count=0 THEN 'additive'
           WHEN c.removed_count>0 OR c.changed_count>0 THEN 'breaking'
           ELSE 'ambiguous'
         END AS proposal
       FROM counts c
     )
     SELECT replace(difference_id,'DIF','PROP'), classifier_observation_ref,
       obligation_id, added_count, removed_count, changed_count,
       representation_observation, proposal,
       CASE proposal
         WHEN 'unchanged' THEN 'no-release-change'
         WHEN 'additive' THEN 'unassigned-compatible-change'
         WHEN 'breaking' THEN 'unassigned-incompatible-change'
         ELSE 'unassigned-ambiguous-change' END,
       CASE proposal
         WHEN 'unchanged' THEN 'no-core-change'
         WHEN 'additive' THEN 'no-core-change'
         WHEN 'breaking' THEN 'no-core-change'
         ELSE 'ambiguous-core-change' END,
       CASE proposal
         WHEN 'unchanged' THEN 'no-semantics-change'
         WHEN 'additive' THEN 'additive-semantic-capability'
         WHEN 'breaking' THEN 'breaking-semantic-change'
         ELSE 'ambiguous-semantics-change' END
     FROM classified"

stage_report generated-receipts \
    'receipt_ref\tgeneration_status\tpublication_status\tsemantics_family\tsynthetic_decision_ref\texact_version\tsemantics_object_ref\tdefinition_object_ref\tdefinition_bytes\tvalidator_object_ref\tvalidator_revision\toutput_shape\tcapabilities\tclosure_ref\treceipt_bytes\tconsumed_by' \
    "SELECT receipt_ref, generation_status, publication_status,
       semantics_family, synthetic_decision_ref, exact_version,
       semantics_object_ref, definition_object_ref, definition_bytes,
       validator_object_ref, validator_revision, output_shape, capabilities,
       closure_ref, receipt_bytes, consumed_by
     FROM generated_receipts"

stage_report head-consumption-controls \
    'control_id\tstatus\tprepared_count\tresult_count' \
    "SELECT e.request_id,e.status,
       sum(CASE WHEN a.artifact_kind='Prepared' THEN 1 ELSE 0 END),
       sum(CASE WHEN a.artifact_kind='Result' THEN 1 ELSE 0 END)
     FROM head_consumption e
     LEFT JOIN head_control_artifacts a ON a.control_id=e.request_id
     WHERE e.is_control=1
       AND NOT EXISTS (SELECT 1 FROM head_consumption normal
                       WHERE normal.is_control=0 AND normal.status<>'VALID_RESULT'
                         AND normal.base_head_id<>'HEAD04')
     GROUP BY e.request_id,e.status"

stage_report head-control-artifacts \
    'control_id\tartifact_kind' \
    "SELECT control_id,artifact_kind
     FROM head_control_artifacts"

stage_report validation-results \
    'case_id\tdefinition_object_ref\tdefinition_bytes\tsemantics_family\tsynthetic_decision_ref\tsemantics_object_ref\tvalidator_object_ref\tvalidator_revision\toutput_shape\tcapabilities\tclosure_ref\tfresh_start_receipt_count\tvalidation_status\tartifact_state\tstored_count\tvalidated_count\tprepared_count\tresult_count\tgenerated_receipt_ref' \
    "SELECT case_id, definition_object_ref, definition_bytes,
       semantics_family, synthetic_decision_ref, semantics_object_ref,
       validator_object_ref, validator_revision, output_shape, capabilities,
       closure_ref, fresh_start_receipt_count, validation_status,
       CASE
         WHEN validation_status='accepted' THEN 'validated-prepared-result'
         WHEN validation_status IN ('MISSING_REFERENCE','NEGATIVE_CYCLE',
                                    'UNKNOWN_PREDICATE','UNSUPPORTED_CAPABILITY',
                                    'GRAPH_KIND_UNSUPPORTED') THEN 'stored-only'
         ELSE 'validated-no-prepared-result' END,
       1,
       CASE WHEN validation_status IN ('MISSING_REFERENCE','NEGATIVE_CYCLE',
                                       'UNKNOWN_PREDICATE','UNSUPPORTED_CAPABILITY',
                                       'GRAPH_KIND_UNSUPPORTED') THEN 0 ELSE 1 END,
       CASE WHEN validation_status='accepted' THEN 1 ELSE 0 END,
       CASE WHEN validation_status='accepted' THEN 1 ELSE 0 END,
       coalesce(generated_receipt_ref, '-')
     FROM validation_evaluations"

stage_report head-results \
    'head_id\tartifact_kind\tartifact_ref\tstatus\tsemantics_family\tsemantics_object_ref\tdefinition_object_ref\treceipt_ref\tcontext_ref\tprovenance_ref\tauthority_decision_ref' \
    "SELECT head_id, artifact_kind, artifact_ref, status, semantics_family,
       semantics_object_ref, definition_object_ref, receipt_ref, context_ref,
       provenance_ref, authority_decision_ref
     FROM head_artifacts"

stage_report context-delegation-views \
    'head_id\tcontext_ref\tview_kind\trelation_ref\trelation_value\tdelegation_ref\tdelegation_status\tprovenance_ref' \
    "SELECT r.head_id, r.context_ref, r.relation_kind, r.predicate, r.value,
       '-', '-', r.provenance_ref
     FROM head_identity_relations r
     UNION ALL
     SELECT d.head_id, d.context_ref,
       CASE WHEN d.retraction_status='retracted' THEN 'delegation-status'
            ELSE 'delegation' END,
       CASE WHEN d.retraction_status='retracted' THEN 'retraction'
            ELSE 'acting-for' END,
       CASE WHEN d.retraction_status='retracted' THEN 'retracted'
            ELSE d.principal_id END,
       d.delegation_ref, d.retraction_status, d.provenance_ref
     FROM delegations d
     JOIN heads h
       ON h.head_id=d.head_id AND h.context_ref=d.context_ref
      AND h.audience=d.audience AND h.acting_role=d.acting_role
      AND h.authority_domain=d.authority_domain
      AND h.evaluation_instant BETWEEN d.valid_from AND d.valid_until
     JOIN evaluation_rules er
       ON (d.retraction_status='retracted'
           AND er.decision_site='head-local-retraction'
           AND er.output_effect='emit-retraction-status-only')
       OR (d.retraction_status='active'
           AND er.decision_site='head-local-delegation'
           AND er.output_effect='emit-acting-for-relation')
     UNION ALL
     SELECT h.head_id, h.context_ref, 'status', 'semantics', 'unsupported',
       '-', ha.status, h.provenance_ref
     FROM heads h JOIN head_artifacts ha
       ON ha.head_id=h.head_id AND ha.artifact_kind='status'"

stage_report merge-results \
    'merge_request_id\toutcome\tstatus\tmerge_result_ref\ttarget_authority_decision_ref\ttarget_semantics_family\ttarget_semantics_object_ref\ttarget_definition_object_ref\ttarget_context_ref\tparent_result_refs' \
    "SELECT merge_request_id, 'merged', 'EXPLICIT_MERGE_RESULT',
       merge_result_ref, target_authority_decision_ref,
       target_semantics_family, target_semantics_object_ref,
       target_definition_object_ref, target_context_ref, parent_result_refs
     FROM merge_artifacts"

stage_report identity-results \
    'topology_id\tartifact_phase\thead_id\troot_ref\thead_status\tsemantics_family\tsynthetic_decision_ref\tsemantics_object_ref\tdefinition_object_ref\tdefinition_bytes\treceipt_ref\treceipt_consumption\tcontext_ref\tprovenance_ref\tresult_ref\tidentity_view_bytes' \
    "SELECT h.topology_id, 'parent', h.head_id, h.root_ref, ha.status,
       h.semantics_family,
       CASE WHEN ha.artifact_kind='result' THEN h.authority_decision_ref ELSE '-' END,
       h.semantics_object_ref, h.definition_object_ref, d.definition_bytes,
       ha.receipt_ref,
       CASE WHEN ha.artifact_kind='result' THEN 'generated-same-run'
            ELSE 'not-applicable' END,
       h.context_ref, h.provenance_ref,
       CASE WHEN ha.artifact_kind='result' THEN ha.artifact_ref ELSE '-' END,
       CASE WHEN ha.artifact_kind='result' THEN dr.result_bytes ELSE '-' END
     FROM heads h
     JOIN head_artifacts ha ON ha.head_id=h.head_id
     JOIN definition_catalog d ON d.definition_object_ref=h.definition_object_ref
     LEFT JOIN derived_head_results dr ON dr.head_id=h.head_id
     UNION ALL
     SELECT ma.topology_id, 'merge', ma.merge_request_id, root.object_ref,
       'EXPLICIT_MERGE_RESULT', ma.target_semantics_family,
       ma.target_authority_decision_ref, ma.target_semantics_object_ref,
       ma.target_definition_object_ref, d.definition_bytes,
       ma.receipt_ref, 'generated-same-run', ma.target_context_ref,
       provenance.object_ref, ma.merge_result_ref, ma.result_bytes
     FROM merge_artifacts ma
     JOIN definition_catalog d
       ON d.definition_object_ref=ma.target_definition_object_ref
     JOIN archive_closure root
       ON root.object_role='root' AND root.required_by=ma.merge_request_id
     JOIN archive_closure provenance
       ON provenance.object_role='provenance'
      AND provenance.required_by=ma.merge_request_id"

reports='archive-replay authority-decisions candidate-differences candidate-result-stability classification-proposals context-delegation-views generated-receipts head-consumption-controls head-control-artifacts head-results identity-results merge-results validation-results'
cmp -s "$work/version-manifest.before" "$manifest" || {
    printf 'E165_VERSION_MANIFEST_CHANGED\n' >&2
    exit 1
}
for report_name in $reports; do
    mv "$stage/$report_name.tsv" "$out/$report_name.tsv"
done
cmp -s "$work/version-manifest.before" "$manifest" || {
    printf 'E165_VERSION_MANIFEST_CHANGED\n' >&2
    exit 1
}

printf 'E165_E168_SQLITE_EVALUATION_VALID reports=13\n'
