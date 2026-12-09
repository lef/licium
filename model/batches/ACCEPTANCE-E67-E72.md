---
Type: SPEC
Updated: 2026-07-18T00:35:00+09:00
Status: active
Tags: licium, model, acceptance, end-to-end, sqlite, tdd, e67, e72
Description: E67–E72 End-to-End Reference Execution Sliceのfixture前Acceptance、30 expected relations、25 negative identities。
---

# E67–E72 End-to-End Reference Execution Slice Acceptance

## 1. Ordering Contract

本書と30 `expected-*.tsv`をschema、source、runnerより先にcommitする。以後の訂正は旧内容、理由、影響をTDD ledgerへ追加し、implementation commitと分離する。

agy Opus initial PLAN reviewはquotaで本文生成前に停止した。外部approvalがあるとは扱わない。fixture前self-review Correctionを本Acceptanceへ反映し、外部reviewはcompletion gateとして再試行する。

## 2. Shared Execution Contract

- 各independent traceはfreshな一個のSQLite fileを使う。
- 一trace内の全lifecycle relationsは同じfileに置き、別DBへexport／copyしない。
- opaque fixture refsを使い、ID生成、hash、canonical bytesを仮定しない。
- positive queriesはexplicit orderingを持ち、`rowid`、ambient wall clock、file pathへ意味依存しない。
- ordinary read前後で全Licium-visible persistent relationsのsorted semantic snapshotがbyte一致する。
- failpoint後は別processでfileをreopenし、semantic stateを検査する。
- failed callsはstderr／statusへdiagnosticを返せるが、このbatchではfailed attemptをRepositoryへwriteしない。
- secret sentinelはsourceに実在し、expected leak count 0を非自明に要求する。

## 3. E67 Durable Lifecycle Schema and Ingest

| Relation | Columns |
|---|---|
| `expected-initial-state.tsv` | `relation_name row_count` |
| `expected-ingest-inventory.tsv` | `object_ref object_kind logical_key logical_value occurrence_ref` |
| `expected-root-members.tsv` | `root_ref ordinal object_ref completeness` |
| `expected-duplicate-outcomes.tsv` | `delivery_ref outcome object_count occurrence_count` |
| `expected-incomplete-recovery.tsv` | `case_id root_count member_count current_ref` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E67-N1 | duplicate deliveryを独立occurrenceにする | `E67_DELIVERY_DUPLICATES` |
| E67-N2 | 同値Pairの異occurrenceをdedupする | `E67_OCCURRENCE_COLLAPSE` |
| E67-N3 | incomplete Rootを残す | `E67_PARTIAL_ROOT` |
| E67-N4 | ingestだけでEvaluation rowを書く | `E67_INGEST_EVALUATES` |

## 4. E68 Root Publication to Pinned Evaluation

| Relation | Columns |
|---|---|
| `expected-publication-decisions.tsv` | `publication_ref root_ref disposition reason` |
| `expected-heads.tsv` | `authority_ref root_ref publication_ref` |
| `expected-evaluation-inputs.tsv` | `request_ref input_role input_ref` |
| `expected-exact-published.tsv` | `request_ref source_mode root_ref result_value` |
| `expected-secret-leaks.tsv` | `surface leak_count` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E68-N1 | stored RootをHeadとする | `E68_STORED_IS_HEAD` |
| E68-N2 | rejected PublicationをHeadへ入れる | `E68_REJECTED_IS_HEAD` |
| E68-N3 | Evaluation Inputをambient currentで補う | `E68_AMBIENT_INPUT` |
| E68-N4 | closure外secretをResultへ出す | `E68_SECRET_LEAK` |

## 5. E69 Pure Read and Current View

| Relation | Columns |
|---|---|
| `expected-evaluation-results.tsv` | `evaluation_ref persistence disposition selected_value` |
| `expected-read-write-diff.tsv` | `read_ref changed_relation_count` |
| `expected-view-provenance.tsv` | `view_ref source_root_ref source_head_ref definition_ref status` |
| `expected-view-rows.tsv` | `view_ref subject_ref attribute_value` |
| `expected-secret-leaks.tsv` | `surface leak_count` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E69-N1 | ordinary readがResultをpersistする | `E69_READ_WRITES_RESULT` |
| E69-N2 | incomplete Viewへpointerを切り替える | `E69_PARTIAL_VIEW` |
| E69-N3 | View provenanceを落とす | `E69_VIEW_PROVENANCE_LOSS` |
| E69-N4 | Viewへsecretを混入する | `E69_VIEW_SECRET_LEAK` |

## 6. E70 Atomic Observed Effect

| Relation | Columns |
|---|---|
| `expected-effect-outcomes.tsv` | `effect_ref status reason transition_count observation_count` |
| `expected-final-state.tsv` | `scope_ref state_ref view_ref` |
| `expected-observation-links.tsv` | `observation_ref result_ref transition_ref source_root_ref` |
| `expected-rollback-summaries.tsv` | `failpoint state_ref transition_count observation_count view_ref` |
| `expected-retry.tsv` | `effect_ref delivery_count transition_count observation_count` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E70-N1 | stale expected stateをapplyする | `E70_STALE_APPLIED` |
| E70-N2 | incomplete Resultをapplyする | `E70_INCOMPLETE_APPLIED` |
| E70-N3 | retryでtransitionを重複する | `E70_RETRY_DUPLICATES` |
| E70-N4 | transitionとObservationをsplit commitする | `E70_SPLIT_OBSERVATION` |
| E70-N5 | failed attemptを別transactionでpersistする | `E70_FAILED_ATTEMPT_WRITE` |

## 7. E71 Process Restart and Pinned Replay

| Relation | Columns |
|---|---|
| `expected-replay-equivalence.tsv` | `original_ref replay_ref symmetric_difference_count` |
| `expected-current-variation.tsv` | `replay_ref current_root_ref replayed_value` |
| `expected-omission-results.tsv` | `omitted_role disposition difference_count` |
| `expected-reopen-summary.tsv` | `process_ref current_root_ref historical_result_ref observation_ref` |
| `expected-executor-leaks.tsv` | `metadata_kind semantic_occurrence_count` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E71-N1 | replayでcurrent Rootへ置換する | `E71_CURRENT_ROOT_SUBSTITUTION` |
| E71-N2 | Definition refをambient currentへ置換する | `E71_CURRENT_DEFINITION_SUBSTITUTION` |
| E71-N3 | incomplete closureをcompleteとする | `E71_OMISSION_COMPLETE` |
| E71-N4 | file path／process metadataをResultへ入れる | `E71_EXECUTOR_METADATA` |

## 8. E72 Failure Recovery and Explanation Closure

| Relation | Columns |
|---|---|
| `expected-explanation-closure.tsv` | `start_ref depth relation_kind reached_ref` |
| `expected-linkage-completeness.tsv` | `artifact_ref required_link_count resolved_link_count disposition` |
| `expected-failure-recovery.tsv` | `failpoint current_root_ref state_ref partial_artifact_count` |
| `expected-integrity-findings.tsv` | `mutation_ref finding_kind offending_ref` |
| `expected-secret-leaks.tsv` | `surface leak_count` |

Negative identities:

| ID | Mutation | Marker |
|---|---|---|
| E72-N1 | dangling Result linkをsilent emptyにする | `E72_DANGLING_SILENT` |
| E72-N2 | cross-linked Rootをambient repairする | `E72_CROSS_LINK_REPAIR` |
| E72-N3 | failpoint後のpartial artifactをcompleteとする | `E72_PARTIAL_COMPLETE` |
| E72-N4 | explanationへsecret payloadを出す | `E72_EXPLANATION_SECRET` |

## 9. Counts

```text
E67: 5 relations / 4 negatives
E68: 5 relations / 4 negatives
E69: 5 relations / 4 negatives
E70: 5 relations / 5 negatives
E71: 5 relations / 4 negatives
E72: 5 relations / 4 negatives
total: 30 relations / 25 negatives
```

## 10. Runtime and Static Gates

- E67–E72 targeted testsと25 negative identitiesがgreen。
- 30 expected filesがnon-empty、column-consistent、`LC_ALL=C sort -c`。
- failureはmissing runnerまたはpositive／mutant output mismatchとして意図どおり観測される。
- all previous suites green。
- shell syntax clean、forbidden runtimeなし、positive semantic SQLに`rowid`／wall clockなし。
- CS-MD MUST 0、Git whitespace clean。
- public repository unchanged、private final push confirmed。

## 11. Claim Boundary

このAcceptanceはfinite SQLite tracesにおけるcross-kernel compositionだけを判定する。production durability、distributed consensus、external side-effect atomicity、performance、cryptographic trust、final schema／APIを判定しない。

Repository内Effect successは、Repository state transition、Decision Observation、View publicationの論理的完結だけを表す。外部API／device／messageの物理的副作用完了を表さない。

## Correction 1 — Expected File Trailing Blank Rows

initial Acceptance commit `8757e1e`の30 filesに意味行はすべて存在したが、五filesだけ末尾にblank rowがあった。initial static gateが`sort -c`とcolumn consistencyでこれを検出した。Correctionはblank rowだけを除き、expected semantic rows、relations、negative identitiesを変更しない。failure evidenceは[TDD ledger L001](TDD-E67-E72.md)へ保存した。

## Correction 2 — Independent Plan Review

[Gemini 3.1 Pro review](reviews/e67-e72-plan-review.md)の三remaining findingsをfixture contractへ追加する。

- E67 failpointはnon-zero status、reopen後partial 0、同じDBへのsubsequent healthy transaction commitをすべて要求する。
- E70 Effect atomicityはRepository内logical artifactsだけを対象にし、external side effectを含めない。
- E72 semantic integrity queryはSQLite physical integrityと独立に、Observation／Result／Viewのrequired refsを検査する。

## Correction 3 — Same Effect Request Retry Ref

initial `expected-effect-outcomes.tsv`はretry rowを`effect-retry`としたが、Acceptance本文はsame Effect Request retryを要求し、`expected-retry.tsv`も`effect-1`を要求していた。E70 first runは別refをnew requestとして扱い、正しく`stale-expected`を返した。

retry outcomeは同じ`effect-1`のsecond deliveryへ訂正する。delivery occurrenceをEffect Request identityへ混ぜず、同じrequestが一transitionだけを持つことを要求する。

## References

- [Plan](PLAN-E67-E72.md)
- [TDD Ledger](TDD-E67-E72.md)
- [Results](RESULTS-E67-E72.md)
- [Independent Plan Review](reviews/e67-e72-plan-review.md)
- [Plan Re-review](reviews/e67-e72-plan-rereview.md)
