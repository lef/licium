---
Type: SPEC
Updated: 2026-07-17T22:00:00+09:00
Status: active
Tags: licium, model, e55, e60, acceptance, trust, temporal, tdd
Description: E55–E60 Trust temporal semanticsのfixture実装前Acceptance contract、39 expected relations、28 negative identities。
---

# E55–E60 Trust Temporal Semantics Acceptance

## 1. Ordering Contract

本書と39 `expected-*.tsv`をsource fixture、evaluate SQL、runnerより先にcommitする。critical reviewとCorrectionもfixture前に行う。RED、GREEN、negative、REFACTORを分離し、squashしない。

旧expectedを訂正する場合は、旧内容、理由、影響範囲をTDD ledgerへ追記し、implementation commitと分離する。

## 2. Shared Source Boundary

各Eのauthoritative source transportは、E51Rと同じordinary edge relation候補を使う。

```text
edge(graph_id, subject_id, predicate, object_value)
```

これはCore Tuple、RDF、wire schema、stable Definition languageの採用ではない。Trust専用table、`meta` class、`latest` pointer、global trusted flagをsourceへ置かない。

time valuesはfixture内の比較可能なopaque tokensであり、secure clockを意味しない。cut membershipは明示edgeで与え、cut ID、insert order、receipt sequenceをtimeとして比較しない。

## 3. E55 Temporal Axes and Knowledge Cut

### Source Requirements

- same historical evaluation time、different knowledge cutsの`as-known-then`／`retrospective` requests。
- same cut、different evaluation timesのprospective requests。
- trusted／untrusted evaluation-time bindings。
- late RevocationEvidenceは`cut-after`だけに含む。
- `claimed-effective-time`とreceipt observationは別edges。

### Relations

| File | Columns |
|---|---|
| `expected-temporal-axes.tsv` | `axis role ordered_by` |
| `expected-cut-membership.tsv` | `cut_ref evidence_ref` |
| `expected-evaluation-inputs.tsv` | `request_id definition_ref evaluation_time_binding cut_ref query_kind` |
| `expected-temporal-trust-results.tsv` | `request_id status reason` |
| `expected-historical-query-comparison.tsv` | `evaluation_time query_kind cut_ref status` |
| `expected-missing-axis-diagnostics.tsv` | `case_id missing_axis status` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E55-N1 | evaluation timeとknowledge cutを同一視 | `E55_TIME_EQUALS_CUT` |
| E55-N2 | ambient latest evidenceを使用 | `E55_AMBIENT_LATEST_EVIDENCE` |
| E55-N3 | asserted timeをreceipt evidenceとして使用 | `E55_ASSERTED_TIME_EQUALS_RECEIPT` |
| E55-N4 | lexical cut IDを時間順として使用 | `E55_LEXICAL_CUT_ORDER` |

### Claim Boundary

finite fixtureでaxis omissionによる情報差を示す。trusted clock、total ordering、必要十分なtemporal ontologyは証明しない。

## 4. E56 Object and Evidence Separation

### Source Requirements

- one Root and one Publicationにold／new／alternate-suite／failed Attestationsが結び付く。
- stored、verified、binding accepted、Trust acceptedを別edgesから導く。
- verifiedだがAuthority binding rejectedのcaseを持つ。
- one failed Attestationと別accepted Attestationsを同時に持つ。

### Relations

| File | Columns |
|---|---|
| `expected-object-separation.tsv` | `object_ref object_kind refers_to` |
| `expected-publication-attestations.tsv` | `publication_ref attestation_ref binding_ref suite_ref` |
| `expected-verification-observations.tsv` | `attestation_ref cut_ref outcome` |
| `expected-binding-dispositions.tsv` | `binding_ref authority_ref disposition` |
| `expected-trust-dispositions.tsv` | `attestation_ref verification binding trust_status` |
| `expected-resigning-identity.tsv` | `publication_ref root_ref attestation_count distinct_root_count distinct_publication_count` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E56-N1 | signatureをRootへ埋めre-signでRootを変更 | `E56_RESIGN_REWRITES_ROOT` |
| E56-N2 | stored Attestationをverifiedとする | `E56_STORED_EQUALS_VERIFIED` |
| E56-N3 | verifiedをAuthority trustとする | `E56_VERIFIED_EQUALS_TRUSTED` |
| E56-N4 | one failureでPublication全体をreject | `E56_ONE_FAILURE_REJECTS_ALL` |

### Claim Boundary

opaque verification outcomesを比較する。real signature、algorithm security、key custodyを扱わない。

## 5. E57 Rotation Continuity

### Source Requirements

- K1–K5 rotation candidatesを同じold／new Bindingsで比較する。
- malicious Bindingはlabelまたはclaimed timeではnewestに見えるがcontinuity evidenceを持たない。
- old-only、overlap、new-only evaluation times。
- offline／synced cutsとreverse delivery source。
- storedだがissuer Binding不受理のRotationEvidence。

### Relations

| File | Columns |
|---|---|
| `expected-rotation-candidates.tsv` | `candidate evidence_kind continuity_status reason` |
| `expected-binding-applicability.tsv` | `evaluation_time binding_ref applicable` |
| `expected-cut-attestations.tsv` | `cut_ref evaluation_time attestation_ref status` |
| `expected-rotation-evaluations.tsv` | `rotation_ref issuer_binding_ref cut_ref status reason` |
| `expected-delivery-order-equivalence.tsv` | `relation_name symmetric_difference_count` |
| `expected-historical-rotation-results.tsv` | `request_id cut_ref evaluation_time binding_ref status` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E57-N1 | latest Binding winner | `E57_LATEST_BINDING_WINS` |
| E57-N2 | new Binding受信でoldを削除 | `E57_ROTATION_DELETES_OLD` |
| E57-N3 | RotationEvidence到着順をauthorityにする | `E57_DELIVERY_ORDER_IS_AUTHORITY` |
| E57-N4 | overlapをLWW collapse | `E57_OVERLAP_LWW` |
| E57-N5 | stored rotation statementをaccepted continuityとする | `E57_STORED_ROTATION_ACCEPTED` |

### Claim Boundary

K3–K5のdefaultを選ばない。key ceremony、compromise recovery、production rotation protocolを決めない。

## 6. E58 Revocation Interpretation

### Source Requirements

- same RevocationEvidenceをprospective／compromise Definitionsで評価する。
- as-known-then／retrospective requestsはsame past time、different cuts。
- verification successとTrust rejectionが同時に存在する。
- scope mismatch、untrusted effective time、late receiptを持つ。
- prior accepted Resultをsourceに実在させ、後Resultが上書きしない。

### Relations

| File | Columns |
|---|---|
| `expected-revocation-evidence.tsv` | `revocation_ref target_kind target_ref claimed_effective_time receipt_cut` |
| `expected-definition-relative-results.tsv` | `request_id definition_ref evaluation_time cut_ref status` |
| `expected-verification-trust-separation.tsv` | `attestation_ref verification_outcome binding_applicability trust_disposition` |
| `expected-historical-current-results.tsv` | `subject_time query_kind cut_ref result_ref status` |
| `expected-preserved-prior-results.tsv` | `evaluation_subject result_ref retained` |
| `expected-revocation-diagnostics.tsv` | `case_id status diagnostic` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E58-N1 | any revocationをall-time invalidにする | `E58_REVOCATION_ALL_TIME` |
| E58-N2 | receiptをeffective timeにする | `E58_RECEIPT_EQUALS_EFFECTIVE` |
| E58-N3 | scopeを無視してAuthority全体をrevoke | `E58_REVOCATION_SCOPE_DROPPED` |
| E58-N4 | prior Resultを更新／削除 | `E58_REWRITES_PRIOR_RESULT` |
| E58-N5 | missing time authorityをbooleanへcollapse | `E58_UNKNOWN_TIME_COLLAPSED` |

### Claim Boundary

prospective／compromiseはcomparison Definitionsでありuniversal revocation policyではない。legal validityを判断しない。

## 7. E59 Plural Trust Perspectives

### Source Requirements

- personal Authorityのoffline Publication／Attestation。
- same evidence、cut、timeをpersonal／Enterprise Definitionsで評価する。
- explicit bridge Evidenceの前後。
- raw bridge edgeだけ、valid evaluated bridge、unrelated Authorityの三cases。
- Repository writerとIdentity Authorityを別refsで表す。

### Relations

| File | Columns |
|---|---|
| `expected-perspective-inputs.tsv` | `request_id definition_ref evidence_cut evaluation_time` |
| `expected-perspective-results.tsv` | `request_id perspective status reason` |
| `expected-bridge-evidence.tsv` | `bridge_ref issuer_binding_ref subject_binding_ref verification trust_status` |
| `expected-offline-synced-results.tsv` | `site cut_ref definition_ref status` |
| `expected-global-flag-loss.tsv` | `publication_ref perspective_count distinct_status_count` |
| `expected-authority-diagnostics.tsv` | `case_id status diagnostic` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E59-N1 | one resultをglobal trusted flagにする | `E59_GLOBAL_TRUSTED_FLAG` |
| E59-N2 | personal self acceptanceをEnterpriseへ伝播 | `E59_SELF_TRUST_PROPAGATES` |
| E59-N3 | Repository writeをIdentity authorityにする | `E59_WRITER_EQUALS_AUTHORITY` |
| E59-N4 | raw bridge edgeだけで受理 | `E59_RAW_BRIDGE_ACCEPTED` |

### Claim Boundary

traditional protocol Federation、DID、global consensusを実装しない。plural Trust evaluation capacityだけを比較する。

## 8. E60 Pinned TrustResult

### Source Requirements

- E55–E59の具体的differenceを各pin omissionへtraceする。
- ordinary readとstate-transition-used Resultを並置する。
- Trust DefinitionをSourceにするvalidation request。
- unknown dependencyとvalid Definitionを両方持つ。
- Local／Peerは別SQLite source files、逆delivery order。
- key、signature、private Identityの三secret sentinels。

### Relations

| File | Columns |
|---|---|
| `expected-record-field-matrix.tsv` | `field requiring_case omission_effect disposition` |
| `expected-result-statuses.tsv` | `case_id verification binding trust completeness` |
| `expected-result-graph-edges.tsv` | `result_ref subject_ref predicate object_value` |
| `expected-result-evidence.tsv` | `result_ref evidence_kind evidence_ref` |
| `expected-replay-omission-differences.tsv` | `omitted_input semantic_difference_count` |
| `expected-recording-disposition.tsv` | `use_case evaluation_result_disposition observation_required` |
| `expected-definition-validation.tsv` | `definition_ref status diagnostic_count` |
| `expected-executor-equivalence.tsv` | `relation_name symmetric_difference_count` |
| `expected-secret-leak-counts.tsv` | `secret_kind leak_count` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E60-N1 | ambient current Trust Definition | `E60_AMBIENT_TRUST_DEFINITION` |
| E60-N2 | ambient latest evidence cut | `E60_AMBIENT_EVIDENCE_CUT` |
| E60-N3 | evaluation timeとknowledge cutをcollapse | `E60_TIME_CUT_COLLAPSE` |
| E60-N4 | Resultをboolean trustedへcollapse | `E60_BOOLEAN_TRUST_RESULT` |
| E60-N5 | Definition validationをspecial Meta envelopeへ分離 | `E60_SPECIAL_META_ENVELOPE` |
| E60-N6 | diagnosticsへsecret bytesを複製 | `E60_DIAGNOSTIC_SECRET_LEAK` |

### Claim Boundary

status columnsはcomparison projectionでありstable enumではない。Result graphのpermanent identity、mandatory write-on-read、wire schemaを決めない。

## 9. Counts

```text
E55: 6 relations / 4 negatives
E56: 6 relations / 4 negatives
E57: 6 relations / 5 negatives
E58: 6 relations / 5 negatives
E59: 6 relations / 4 negatives
E60: 9 relations / 6 negatives
total: 39 relations / 28 negatives
```

## 10. Static and Runtime Gates

- all expected files non-empty、column-consistent、`LC_ALL=C sort -c`。
- source non-vacuity assertionsはAcceptanceの各required distinctionを数える。
- all evaluatorsはexplicit total orderingを持つ。
- `rowid`、wall-clock、lexical latest、ambient currentを使わない。
- POSIX shell syntax clean、forbidden runtimeなし。
- CS-MD MUST 0、range whitespace clean。
- all previous regressions GREEN。
- public repository unchanged。
- private `main/@git/@origin`一致。

## 11. Correction 1 — Acceptance Critical Review

[Acceptance critical self-review](reviews/e55-e60-acceptance-self-review.md)はinitial commit `02c47f57`に五件のfixture前Correctionを要求した。旧expectedを履歴に残し、次をsupersedeする。

### 11.1 E56 Orthogonal Axes

initial `attestation-failed`はverification failureとBinding rejectionを同時に持ち、原因を分離できなかった。Correction後は次の二casesに分ける。

```text
attestation-failed:
    verification failed
    binding-failed accepted for Authority A

attestation-untrusted:
    verification verified
    binding-untrusted rejected for Authority A
```

PublicationのAttestation countは4から5へ変わる。RootとPublicationのdistinct countは1のままである。

### 11.2 E60 Definition Finding Graph

initial expectedはinvalid dependency countだけを専用validation relationへ置いた。Correction後は`result-definition-invalid`へevaluated Definition、result kind、invalid status、unknown dependency diagnostic edgesを追加する。

### 11.3 E60 Recorded Decision Evidence

initial recording disposition matrixだけではResultとstate transitionのlinkageが固定されなかった。Correction後はHead acceptanceとPublication rejectionについて、Decision ObservationからResult refとstate transition refへのedgesを追加する。ordinary readはObservationを持たない。

### 11.4 E55 Receipt Observation

`cut-after` membershipへ`receipt-revocation-1`を追加し、RevocationEvidence本体とreceipt observationを別Objectsとして固定する。

### 11.5 E60 Failed Verification Binding Axis

`verification-failed`のBinding axisを`unknown`から`applicable`へ変更し、verification outcomeとBinding applicabilityをorthogonalに保持する。

Correction後もrelation file count 39、negative identity count 28、column schemasは不変である。

## References

- [Plan](PLAN-E55-E60.md)
- [Plan Critical Self Review](reviews/e55-e60-plan-self-review.md)
- [Acceptance Critical Self Review](reviews/e55-e60-acceptance-self-review.md)
- [E51R Acceptance](ACCEPTANCE-E51R.md)
- [E48–E54 Acceptance](ACCEPTANCE-E48-E54.md)
