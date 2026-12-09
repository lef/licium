#!/bin/sh
# shellcheck shell=sh
# size-exception: one independent evaluator keeps fixture imports and eleven SQL derivations auditable together
# tier: 3
# role: domain
# SPEC: specs/contract.md
# Description: independently derive E156/E158-E162 portable relations with SQLite predicates over frozen fixtures
# Globals: TMPDIR may select temporary storage; LICIUM_SQLITE_FAIL_REPORT is a bounded atomic-publication control
# Arguments: exactly one fresh OUTDIR
# Outputs: eleven sorted, header-bearing TSV relations below OUTDIR
# Returns: zero only when fixture import and every SQL derivation complete
# State Effects: creates OUTDIR and removes one private temporary SQLite database
# Idempotency: repeated runs against the same fixtures and separate fresh output roots are byte-identical
set -eu

LC_ALL=C
export LC_ALL

[ "$#" -eq 1 ] || { printf 'E156_E164_SQLITE_USAGE\n' >&2; exit 2; }
out=$1
[ -n "$out" ] && [ ! -e "$out" ] || { printf 'E156_E164_SQLITE_OUTPUT_NOT_FRESH\n' >&2; exit 73; }

bin_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
project=$(CDPATH='' cd -- "$bin_dir/.." && pwd)
fixtures=${LICIUM_FIXTURE_DIR:-$project/fixtures}
fail_report=${LICIUM_SQLITE_FAIL_REPORT:-none}
case $fail_report in none|e156-version-binding) ;; *) printf 'E156_SQLITE_FAIL_REPORT_INVALID: %s\n' "$fail_report" >&2; exit 2;; esac
work=$(mktemp -d "${TMPDIR:-/tmp}/licium-public-semantics-sqlite.XXXXXX")
trap 'chmod -R u+w "$work" 2>/dev/null || :; rm -rf "$work"' EXIT HUP INT TERM
db=$work/evaluator.sqlite
mkdir -p "$out"

sqlite3 -batch "$db" <<EOF
CREATE TABLE semantics_objects(
  semantics_object_ref TEXT, semantics_family TEXT, exact_version TEXT,
  object_bytes_ref TEXT, registry_status TEXT
);
CREATE TABLE version_cases(
  case_id TEXT, resolution_mode TEXT, request_family TEXT, request_version TEXT,
  request_semantics_ref TEXT, presented_semantics_ref TEXT, request_definition_ref TEXT,
  expected_validator_revision TEXT, expected_output_shape TEXT, required_capabilities TEXT,
  pinned_receipt_ref TEXT, presented_receipt_ref TEXT, receipt_family TEXT,
  receipt_version TEXT, receipt_semantics_ref TEXT, receipt_definition_ref TEXT,
  receipt_validator_revision TEXT, receipt_output_shape TEXT, receipt_capabilities TEXT,
  receipt_closure_ref TEXT
);
CREATE TABLE operations(
  operation_id TEXT, candidate_role TEXT, positive_case TEXT, deletion_mutation TEXT,
  deletion_observation TEXT
);
CREATE TABLE resource_cases(case_id TEXT, relation_count INTEGER, resource_limit INTEGER);
CREATE TABLE context_cases(
  case_id TEXT, context_id TEXT, purpose TEXT, relationship TEXT, acting_role TEXT,
  audience TEXT, evaluation_instant TEXT
);
CREATE TABLE contexts(
  context_id TEXT, entity_id TEXT, purpose TEXT, relationship TEXT, acting_role TEXT,
  audience TEXT, evaluation_instant TEXT, authority_domain TEXT
);
CREATE TABLE context_values(
  entity_id TEXT, predicate TEXT, value TEXT, selection_role TEXT,
  authority_domain TEXT, provenance_id TEXT
);
CREATE TABLE context_selection(context_id TEXT, selection_role TEXT);
CREATE TABLE delegation_cases(
  case_id TEXT, delegation_id TEXT, scope TEXT, audience TEXT, acting_role TEXT,
  evaluation_instant TEXT, authority_domain TEXT
);
CREATE TABLE delegations(
  delegation_id TEXT, principal_id TEXT, actor_id TEXT, actor_kind TEXT, scope TEXT,
  audience TEXT, acting_role TEXT, valid_from TEXT, valid_until TEXT, retracted INTEGER,
  provenance_id TEXT, authority_domain TEXT, parent_delegation TEXT
);
CREATE TABLE domain_values(
  authority_domain TEXT, entity_id TEXT, predicate TEXT, value TEXT, provenance_id TEXT
);
CREATE TABLE domain_requests(request_id TEXT, selected_domain TEXT);
CREATE TABLE definitions(
  definition_ref TEXT, schema_revision TEXT, semantics_ref TEXT, validator_revision TEXT,
  understood INTEGER, output_shape TEXT, required_capabilities TEXT
);
CREATE TABLE receipts(
  receipt_ref TEXT, definition_ref TEXT, semantics_ref TEXT, validator_revision TEXT,
  output_shape TEXT, finding_set TEXT
);
CREATE TABLE evolution_cases(
  case_id TEXT, receipt_ref TEXT, definition_ref TEXT, required_prior_receipt TEXT
);
CREATE TABLE heads(
  phase TEXT, publisher_id TEXT, head_ref TEXT, parent_refs TEXT, accepted_publication INTEGER
);
CREATE TABLE evidence_mappings(
  evidence_id TEXT, producer_family TEXT, occurrence_id TEXT, external_subject TEXT,
  mapping_ref TEXT, entity_id TEXT, predicate TEXT, value TEXT, provenance_id TEXT
);
.mode tabs
.import --skip 1 "$fixtures/e156-semantics-objects.tsv" semantics_objects
.import --skip 1 "$fixtures/e156-version-cases.tsv" version_cases
.import --skip 1 "$fixtures/e158-operations.tsv" operations
.import --skip 1 "$fixtures/e158-resource-cases.tsv" resource_cases
.import --skip 1 "$fixtures/e159-context-cases.tsv" context_cases
.import --skip 1 "$fixtures/e159-contexts.tsv" contexts
.import --skip 1 "$fixtures/e159-values.tsv" context_values
.import --skip 1 "$fixtures/e159-context-selection.tsv" context_selection
.import --skip 1 "$fixtures/e160-delegation-cases.tsv" delegation_cases
.import --skip 1 "$fixtures/e160-delegations.tsv" delegations
.import --skip 1 "$fixtures/e160-domain-values.tsv" domain_values
.import --skip 1 "$fixtures/e160-domain-requests.tsv" domain_requests
.import --skip 1 "$fixtures/e161-definitions.tsv" definitions
.import --skip 1 "$fixtures/e161-receipts.tsv" receipts
.import --skip 1 "$fixtures/e161-evolution-cases.tsv" evolution_cases
.import --skip 1 "$fixtures/e162-heads.tsv" heads
.import --skip 1 "$fixtures/e162-evidence-mappings.tsv" evidence_mappings
EOF

report() {
    report_file=$1
    report_header=$2
    report_sql=$3
    if [ "$fail_report" = "$report_file" ]; then
        report_sql='SELECT * FROM licium_injected_missing_table'
    fi
    report_tmp=$work/$report_file.complete
    {
        printf '%s\n' "$report_header"
        sqlite3 -batch -noheader -tabs "$db" "$report_sql" >"$work/report.body"
        LC_ALL=C sort "$work/report.body"
    } >"$report_tmp"
    mv "$report_tmp" "$out/$report_file.tsv"
}

report e156-version-binding \
    'case_id	outcome	status	selected_semantics_ref	selected_definition_ref	selected_receipt_ref	canonical_semantics_ref	canonical_bytes_ref' \
    "WITH canonical AS (
       SELECT semantics_object_ref, object_bytes_ref
       FROM semantics_objects
       WHERE semantics_family='licium-evaluation-semantics'
         AND exact_version='0.0.1' AND registry_status='bound'
     ), decisions AS (
       SELECT v.*,
         CASE
           WHEN v.resolution_mode='ambient-latest' THEN 'AMBIENT_LATEST_FORBIDDEN'
           WHEN v.resolution_mode='version-only' THEN 'SEMANTICS_OBJECT_REQUIRED'
           WHEN v.resolution_mode='object-only' THEN 'SEMANTICS_FAMILY_VERSION_REQUIRED'
           WHEN v.pinned_receipt_ref<>v.presented_receipt_ref THEN 'RECEIPT_REFERENCE_MISMATCH'
           WHEN v.request_semantics_ref<>v.presented_semantics_ref
             AND EXISTS (
               SELECT 1 FROM semantics_objects requested, semantics_objects presented
               WHERE requested.semantics_object_ref=v.request_semantics_ref
                 AND presented.semantics_object_ref=v.presented_semantics_ref
                 AND requested.semantics_family=presented.semantics_family
                 AND requested.exact_version=presented.exact_version
                 AND requested.object_bytes_ref<>presented.object_bytes_ref
             ) THEN 'SEMANTICS_OBJECT_COLLISION'
           WHEN v.receipt_definition_ref<>v.request_definition_ref THEN 'RECEIPT_DEFINITION_MISMATCH'
           WHEN v.receipt_family<>v.request_family
             OR v.receipt_version<>v.request_version
             OR v.receipt_semantics_ref<>v.request_semantics_ref THEN 'RECEIPT_SEMANTICS_MISMATCH'
           WHEN v.receipt_validator_revision<>v.expected_validator_revision THEN 'VALIDATOR_BINDING_MISMATCH'
           WHEN v.receipt_output_shape<>v.expected_output_shape THEN 'OUTPUT_SHAPE_MISMATCH'
           WHEN v.receipt_capabilities<>v.required_capabilities THEN 'RECEIPT_CAPABILITY_MISMATCH'
           ELSE 'ELIGIBLE'
         END AS decision_status
       FROM version_cases v
     )
     SELECT d.case_id,
       CASE WHEN d.decision_status='ELIGIBLE' THEN 'eligible' ELSE 'rejected' END,
       d.decision_status,
       CASE WHEN d.decision_status='ELIGIBLE' THEN d.presented_semantics_ref ELSE '-' END,
       CASE WHEN d.decision_status='ELIGIBLE' THEN d.request_definition_ref ELSE '-' END,
       CASE WHEN d.decision_status='ELIGIBLE' THEN d.presented_receipt_ref ELSE '-' END,
       c.semantics_object_ref, c.object_bytes_ref
     FROM decisions d CROSS JOIN canonical c"

report e158-operation-retention \
    'operation_id	classification	positive_case	deletion_observation	decision' \
    "SELECT operation_id,
       CASE WHEN candidate_role='primitive' THEN 'primitive' ELSE 'result-envelope' END,
       positive_case,
       deletion_observation,
       CASE WHEN candidate_role='primitive' THEN 'retain' ELSE 'do-not-retain-as-primitive' END
     FROM operations
     WHERE deletion_mutation LIKE 'DELETE_%'"

resource_stage=$out/.resource-stage
resource_published=$out/resource-publication
mkdir -p "$resource_stage" "$resource_published"
sqlite3 -batch -noheader -tabs "$db" \
    "SELECT case_id, relation_count,
       CASE WHEN relation_count<=resource_limit THEN 'complete' ELSE 'RESOURCE_LIMIT' END
     FROM resource_cases ORDER BY case_id" >"$work/resource-decisions.tsv"
while IFS="$(printf '\t')" read -r case_id relation_count status; do
    case_stage=$resource_stage/$case_id
    mkdir -p "$case_stage"
    if [ "$status" = complete ]; then
        {
            printf 'relation_id\n'
            awk -v count="$relation_count" 'BEGIN { for (i=1; i<=count; i++) print "relation-" i }'
        } >"$case_stage/result.tsv"
        printf 'prepared_id\nprepared-%s\n' "$case_id" >"$case_stage/prepared.tsv"
        printf 'receipt_id\tstatus\nreceipt-%s\taccepted\n' "$case_id" >"$case_stage/receipt.tsv"
    fi
    printf 'status\n%s\n' "$status" >"$case_stage/status.tsv"
    mv "$case_stage" "$resource_published/$case_id"
done <"$work/resource-decisions.tsv"

: >"$work/resource-summary.tsv"
for case_dir in "$resource_published"/*; do
    case_id=$(basename "$case_dir")
    status=$(sed -n '2p' "$case_dir/status.tsv")
    relations=0 prepared=0 receipts=0
    [ -f "$case_dir/result.tsv" ] && relations=$(awk 'END { print NR - 1 }' "$case_dir/result.tsv")
    [ -f "$case_dir/prepared.tsv" ] && prepared=1
    [ -f "$case_dir/receipt.tsv" ] && receipts=1
    partial=0
    [ "$status" = RESOURCE_LIMIT ] && [ "$relations$prepared$receipts" != 000 ] && partial=1
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$case_id" "$status" "$relations" "$prepared" "$receipts" "$partial" >>"$work/resource-summary.tsv"
done
resource_report=$work/e158-resource-boundary.complete
{
    printf 'case_id\tstatus\tsemantic_relations\tprepared_artifacts\treceipts_published\tpartial_publication\n'
    LC_ALL=C sort "$work/resource-summary.tsv"
} >"$resource_report"
mv "$resource_report" "$out/e158-resource-boundary.tsv"

report e158-diagnostic-envelope \
    'case_id	reason	witness_refs	provenance_refs	portable_result_relations	envelope_equal_without_operator' \
    "SELECT cc.case_id,
       CASE WHEN c.context_id IS NULL THEN 'CONTEXT_NOT_AVAILABLE' ELSE '-' END,
       cc.context_id,
       'request:' || cc.case_id,
       CASE WHEN c.context_id IS NULL THEN 0 ELSE 1 END,
       CASE WHEN c.context_id IS NULL THEN 1 ELSE 0 END
     FROM context_cases cc
     LEFT JOIN contexts c ON c.context_id=cc.context_id
     WHERE cc.case_id=(SELECT positive_case FROM operations WHERE operation_id='emit_diagnostic')
       AND c.context_id IS NULL"

report e159-identities \
    'context_id	entity_id	predicate	value	provenance_id' \
    "SELECT c.context_id, v.entity_id, v.predicate, v.value, v.provenance_id
     FROM contexts c
     JOIN context_selection cs ON cs.context_id=c.context_id
     JOIN context_values v
       ON v.entity_id=c.entity_id AND v.authority_domain=c.authority_domain
      AND v.selection_role=cs.selection_role
     WHERE v.selection_role<>'none'"

report e159-context-controls \
    'case_id	status	reason	result_relations	secret_occurrences' \
    "WITH bound AS (
       SELECT cc.*,
         c.entity_id, c.authority_domain,
         CASE WHEN c.context_id IS NOT NULL
                   AND c.purpose=cc.purpose
                   AND c.relationship=cc.relationship
                   AND c.acting_role=cc.acting_role
                   AND c.audience=cc.audience
                   AND c.evaluation_instant=cc.evaluation_instant
              THEN 1 ELSE 0 END AS exact_binding
       FROM context_cases cc
       LEFT JOIN contexts c ON c.context_id=cc.context_id
     ), selected AS (
       SELECT b.case_id, v.value
       FROM bound b
       JOIN context_selection cs ON cs.context_id=b.context_id
       JOIN context_values v
         ON b.exact_binding=1 AND v.entity_id=b.entity_id
        AND v.authority_domain=b.authority_domain
        AND v.selection_role=cs.selection_role
       WHERE v.selection_role<>'none'
     )
     SELECT b.case_id,
       CASE WHEN b.exact_binding=1 THEN 'accepted' ELSE 'rejected' END,
       CASE WHEN b.exact_binding=1 THEN '-'
            WHEN b.entity_id IS NULL THEN 'CONTEXT_NOT_AVAILABLE'
            ELSE 'CONTEXT_BINDING_MISMATCH' END,
       (SELECT count(*) FROM selected s WHERE s.case_id=b.case_id),
       (SELECT count(*) FROM selected s WHERE s.case_id=b.case_id AND s.value='SECRET-E159')
     FROM bound b"

report e160-delegation-results \
    'case_id	status	reason	delegation_id	actor_id	principal_id	provenance_id' \
    "WITH RECURSIVE ancestry(case_id, delegation_id, parent_delegation, valid, depth) AS (
       SELECT dc.case_id, d.delegation_id, d.parent_delegation,
         CASE WHEN d.retracted=0
                   AND dc.evaluation_instant>=d.valid_from
                   AND dc.evaluation_instant<=d.valid_until
              THEN 1 ELSE 0 END,
         0
       FROM delegation_cases dc JOIN delegations d ON d.delegation_id=dc.delegation_id
       UNION ALL
       SELECT a.case_id, p.delegation_id, p.parent_delegation,
         CASE WHEN p.retracted=0
                   AND dc.evaluation_instant>=p.valid_from
                   AND dc.evaluation_instant<=p.valid_until
              THEN 1 ELSE 0 END,
         a.depth+1
       FROM ancestry a
       JOIN delegations p ON p.delegation_id=a.parent_delegation
       JOIN delegation_cases dc ON dc.case_id=a.case_id
       WHERE a.parent_delegation<>'-' AND a.depth<16
     ), decisions AS (
       SELECT dc.*, d.principal_id, d.actor_id, d.provenance_id,
         CASE
           WHEN d.retracted<>0 THEN 'DELEGATION_RETRACTED'
           WHEN dc.scope<>d.scope THEN 'DELEGATION_SCOPE_MISMATCH'
           WHEN dc.audience<>d.audience THEN 'DELEGATION_AUDIENCE_MISMATCH'
           WHEN dc.acting_role<>d.acting_role THEN 'DELEGATION_ROLE_MISMATCH'
           WHEN dc.evaluation_instant<d.valid_from OR dc.evaluation_instant>d.valid_until
             THEN 'DELEGATION_NOT_VALID_AT_INSTANT'
           WHEN dc.authority_domain<>d.authority_domain THEN 'DELEGATION_DOMAIN_MISMATCH'
           WHEN EXISTS (SELECT 1 FROM ancestry a WHERE a.case_id=dc.case_id AND a.valid=0)
             THEN 'DELEGATION_NOT_VALID_AT_INSTANT'
           ELSE '-'
         END AS reason
       FROM delegation_cases dc JOIN delegations d ON d.delegation_id=dc.delegation_id
     )
     SELECT case_id,
       CASE WHEN reason='-' THEN 'accepted' ELSE 'rejected' END,
       reason, delegation_id,
       CASE WHEN reason='-' THEN actor_id ELSE '-' END,
       CASE WHEN reason='-' THEN principal_id ELSE '-' END,
       CASE WHEN reason='-' THEN provenance_id ELSE '-' END
     FROM decisions"

report e160-domain-selection \
    'selected_domain	entity_id	predicate	value	provenance_id' \
    "WITH accepted_domains AS (
       SELECT selected_domain FROM domain_requests
     )
     SELECT dv.authority_domain, dv.entity_id, dv.predicate, dv.value, dv.provenance_id
     FROM domain_values dv JOIN accepted_domains a ON a.selected_domain=dv.authority_domain"

report e161-evolution \
    'case_id	stored	validated	prepared	result	receipt_ref	prior_receipt_preserved' \
    "WITH receipt_decisions AS (
       SELECT r.*,
         CASE WHEN r.finding_set='accepted'
                   AND EXISTS (
                     SELECT 1 FROM definitions d
                     WHERE d.definition_ref=r.definition_ref
                       AND d.semantics_ref=r.semantics_ref
                       AND d.validator_revision=r.validator_revision
                       AND d.output_shape=r.output_shape
                       AND d.understood=1
                   )
              THEN 1 ELSE 0 END AS validated
       FROM receipts r
     )
     SELECT ec.case_id,
       1, rd.validated, rd.validated, rd.validated, rd.receipt_ref,
       CASE WHEN EXISTS (
         SELECT 1 FROM receipts prior WHERE prior.receipt_ref=ec.required_prior_receipt
       ) THEN 1 ELSE 0 END
     FROM evolution_cases ec
     JOIN receipt_decisions rd
       ON rd.receipt_ref=ec.receipt_ref AND rd.definition_ref=ec.definition_ref"

report e162-headsets \
    'phase	head_count	head_refs	ambient_winner	explicit_merge' \
    "SELECT h.phase,
       count(*),
       (SELECT group_concat(head_ref, ',') FROM (
          SELECT h2.head_ref FROM heads h2 WHERE h2.phase=h.phase ORDER BY h2.head_ref
        )),
       CASE WHEN count(*)=1 AND max(instr(h.parent_refs, ','))=0
                 AND max(h.accepted_publication)=0 THEN 1 ELSE 0 END,
       max(CASE WHEN instr(h.parent_refs, ',')>0 AND h.accepted_publication=1 THEN 1 ELSE 0 END)
     FROM heads h
     WHERE h.accepted_publication=1
     GROUP BY h.phase"

report e162-evidence \
    'entity_id	predicate	value	semantic_associations	evidence_occurrences	provenance_links	protocol_vocabulary_in_core' \
    "SELECT entity_id, predicate, value,
       count(DISTINCT entity_id || char(31) || predicate || char(31) || value),
       count(DISTINCT occurrence_id),
       count(DISTINCT provenance_id),
       max(CASE WHEN lower(entity_id || ' ' || predicate || ' ' || value)
                        GLOB '*oidc*'
                     OR lower(entity_id || ' ' || predicate || ' ' || value)
                        GLOB '*m2m*'
                     OR lower(entity_id || ' ' || predicate || ' ' || value)
                        GLOB '*token*'
                THEN 1 ELSE 0 END)
     FROM evidence_mappings
     GROUP BY entity_id, predicate, value"

printf 'E156_E164_SQLITE_EVALUATION_VALID\n'
