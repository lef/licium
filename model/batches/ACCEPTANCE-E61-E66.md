---
Type: SPEC
Updated: 2026-07-17T21:30:00+09:00
Status: active
Tags: licium, model, e61, e66, acceptance, evaluation-kernel, tdd
Description: E61–E66 Evaluation Kernel Contractのfixture実装前Acceptance、35 expected relations、28 negative identities。
---

# E61–E66 Evaluation Kernel Contract Acceptance

## 1. Ordering Contract

本書と35 `expected-*.tsv`をsource fixture、evaluator、runnerより先にcommitする。critical reviewとCorrectionもfixture前に行う。六missing-runner RED、GREEN、negative、REFACTORを分離し、squashしない。

旧expectedを訂正する場合は、旧内容、理由、影響範囲をTDD ledgerへ追記し、implementation commitと分離する。

## 2. Shared Boundaries

Repository Source候補はordinary edge relationを使う。

```text
edge(graph_id, subject_id, predicate, object_value)
```

E62のfixed handler inventoryだけはRepository Sourceではなく、runnerが読み込むphysical harness factとして別relationへ置く。これはCore schema、RDF、wire format、stable Definition languageの採用ではない。

positive evaluatorsはambient latest、wall clock、`rowid`、insertion orderを意味入力にしない。logical equivalenceはfixture内の明示comparison Definitionでだけ判定する。

## 3. E61 Pinned Input Closure

### Source Requirements

- same direct pins、different cuts／transitive dependencies。
- explicit empty Binding graphとmissing Binding graph。
- closure外に実在するsecret sentinel。
- complete-empty、unavailable、complete non-empty cases。

### Relations

| File | Columns |
|---|---|
| `expected-direct-pins.tsv` | `request_id subject_ref semantics_ref definition_ref source_ref binding_ref cut_ref` |
| `expected-resolved-closure.tsv` | `request_id dependency_ref dependency_kind` |
| `expected-closure-completeness.tsv` | `request_id status missing_count` |
| `expected-cut-results.tsv` | `request_id cut_ref selected_value status` |
| `expected-empty-missing-results.tsv` | `case_id binding_state result_status selected_count` |
| `expected-secret-leak-counts.tsv` | `secret_kind leak_count` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E61-N1 | direct pinsだけをreplay keyにする | `E61_DIRECT_PINS_ONLY` |
| E61-N2 | ambient dependency fallback | `E61_AMBIENT_DEPENDENCY` |
| E61-N3 | missing graphをempty graphにする | `E61_MISSING_EQUALS_EMPTY` |
| E61-N4 | dependency cutをlatestへ置換 | `E61_LATEST_DEPENDENCY_CUT` |
| E61-N5 | closure外secretをResultへ混入 | `E61_CLOSURE_SECRET_LEAK` |

### Claim Boundary

finite closureのinformation lossとnon-leakage sentinelを示す。arbitrary Definitionに十分なinput setを証明しない。

## 4. E62 Executor Capability Boundary

### Source Requirements

- supported Definition Aとunsupported `trusted-clock`を要求するDefinition B。
- same primitive name、different Semantics refs。
- Repository capability claimにだけ存在するfake handler。
- Local／Peer capability descriptionsはreverse delivery order。
- physical harness inventoryは`select-edge`と`set-union`だけを実装済みとする。

### Relations

| File | Columns |
|---|---|
| `expected-definition-requirements.tsv` | `definition_ref primitive_ref semantics_ref` |
| `expected-fixed-handler-inventory.tsv` | `handler_ref primitive_ref semantics_ref implemented` |
| `expected-capability-observations.tsv` | `executor_ref primitive_ref semantics_ref observed` |
| `expected-requirement-resolution.tsv` | `definition_ref primitive_ref resolution reason` |
| `expected-definition-results.tsv` | `definition_ref status finding_count` |
| `expected-physical-description-separation.tsv` | `claim_ref described implemented disposition` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E62-N1 | unsupported primitiveをno-opにする | `E62_UNSUPPORTED_NOOP` |
| E62-N2 | name equalityをSemantics compatibilityにする | `E62_NAME_EQUALS_SEMANTICS` |
| E62-N3 | data claimをphysical implementationとする | `E62_DATA_CLAIM_IMPLEMENTED` |
| E62-N4 | ambient executor versionで能力を補う | `E62_AMBIENT_EXECUTOR_VERSION` |
| E62-N5 | graph declarationだけでhandlerを追加 | `E62_DECLARATION_ADDS_HANDLER` |

### Claim Boundary

SQL evaluatorのfixed allow-listをphysical boundaryとして露出する。bootstrap code、plugin ABI、generic interpreterを除去しない。

## 5. E63 Dependency Composition and Finite Failure

### Source Requirements

- acyclic chain、diamond shared dependency、direct cycle、missing dependency。
- Definition-relative bounded traversal limit。
- invalid Definitionもdomain evaluationと同じResult graph shape。

### Relations

| File | Columns |
|---|---|
| `expected-dependency-walk.tsv` | `definition_ref dependency_ref depth via_ref path_status` |
| `expected-dependency-dispositions.tsv` | `definition_ref status finding` |
| `expected-shared-application-counts.tsv` | `definition_ref dependency_ref application_count` |
| `expected-validation-result-edges.tsv` | `result_ref subject_ref predicate object_value` |
| `expected-bounded-findings.tsv` | `definition_ref finding_kind evidence_ref` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E63-N1 | cycleをsilent emptyにする | `E63_CYCLE_SILENT_EMPTY` |
| E63-N2 | diamond dependencyを二重適用 | `E63_DIAMOND_DOUBLE_APPLY` |
| E63-N3 | missing dependencyをvalidにする | `E63_MISSING_VALID` |
| E63-N4 | Definition validationをspecial envelopeへ分離 | `E63_SPECIAL_VALIDATION_ENVELOPE` |

### Claim Boundary

finite graphとsemantic traversal limitだけを扱う。physical resource exhaustion、general termination、complexity safetyを扱わない。

## 6. E64 Occurrence、Equivalence、Result Identity

### Source Requirements

- different occurrences／same pins。
- same occurrence／same pins duplicate。
- same occurrence／different pins collision。
- ephemeral／persisted same logical Result。
- same inputs、different non-semantic executor observations。

### Relations

| File | Columns |
|---|---|
| `expected-occurrence-ledger.tsv` | `delivery_id occurrence_ref payload_ref disposition` |
| `expected-input-equivalence.tsv` | `left_request right_request equivalent_by_definition` |
| `expected-duplicate-collision.tsv` | `case_id occurrence_ref status reason` |
| `expected-result-persistence-comparison.tsv` | `case_id logical_equivalent persisted result_ref_required` |
| `expected-identity-role-matrix.tsv` | `role required_operation persistence_required` |
| `expected-role-candidate-comparison.tsv` | `candidate_id covered_operation_count uncovered_operation_count unjustified_role_count` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E64-N1 | occurrence IDをResult identityにする | `E64_OCCURRENCE_EQUALS_RESULT` |
| E64-N2 | same occurrence／different pinsをLWW | `E64_COLLISION_LWW` |
| E64-N3 | same inputsならhistorical observationsも同一 | `E64_OBSERVATIONS_COLLAPSED` |
| E64-N4 | executor metadataをsemantic Resultへ混入 | `E64_EXECUTOR_METADATA_SEMANTIC` |
| E64-N5 | Change-ID型継続identityを必須化 | `E64_UNNEEDED_CHANGE_ID` |

### Claim Boundary

one／two／three role候補を比較し、operationを持たないroleを採用しない。canonical key、global Result ID、Change-ID相当を決めない。

## 7. E65 Full、Cached、Peer Equivalence

### Source Requirements

- full、valid cache、stale dependency cache、stale cut cache。
- Local／Peer別SQLite databases、reverse delivery order。
- cache内部のunselected secret sentinel。

### Relations

| File | Columns |
|---|---|
| `expected-executor-inputs.tsv` | `execution_id mode request_ref closure_ref cut_ref` |
| `expected-result-differences.tsv` | `left_execution right_execution semantic_difference_count` |
| `expected-cache-dispositions.tsv` | `execution_id cache_status reason` |
| `expected-stale-key-counterexamples.tsv` | `omitted_key false_hit_count` |
| `expected-secret-leak-counts.tsv` | `secret_kind leak_count` |
| `expected-peer-equivalence.tsv` | `relation_name symmetric_difference_count` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E65-N1 | top-level requestだけをcache keyにする | `E65_TOP_LEVEL_CACHE_KEY` |
| E65-N2 | knowledge cutをcache keyから落とす | `E65_CUT_OMITTED_CACHE_KEY` |
| E65-N3 | delivery orderをResultへ混入 | `E65_DELIVERY_ORDER_RESULT` |
| E65-N4 | cached secretをdiagnosticへ複製 | `E65_CACHE_SECRET_LEAK` |

### Claim Boundary

cacheはconditional moduleである。SQLite内のfull／cache／peer comparisonからbackend independence、Spanner equivalence、network convergenceを証明しない。

## 8. E66 Pure Evaluation and Observed Effect

### Source Requirements

- ordinary read、Head acceptance、Publication rejection。
- stale expected-state、same Effect Request retry。
- unavailable／incomplete Result effect attempt。
- Result、Decision Observation、state transitionを別Objectsとしてlink。

### Relations

| File | Columns |
|---|---|
| `expected-evaluation-side-effects.tsv` | `evaluation_id state_change_count result_write_count observation_count` |
| `expected-effect-attempts.tsv` | `effect_id result_ref expected_state status reason` |
| `expected-final-state.tsv` | `scope state_ref transition_count` |
| `expected-decision-observation-edges.tsv` | `observation_ref predicate object_value` |
| `expected-retry-diagnostics.tsv` | `effect_id delivery_count transition_count diagnostic` |
| `expected-linkage-completeness.tsv` | `transition_or_effect_ref result_link_count observation_link_count disposition` |

### Negative Identities

| ID | Mutation | Marker |
|---|---|---|
| E66-N1 | every readがResult write | `E66_READ_WRITES_RESULT` |
| E66-N2 | transitionとObservationを別commit | `E66_SPLIT_TRANSITION_OBSERVATION` |
| E66-N3 | stale expected stateでもapply | `E66_STALE_EFFECT_APPLIED` |
| E66-N4 | retryでtransition重複 | `E66_RETRY_DUPLICATES_TRANSITION` |
| E66-N5 | incomplete Resultをambient defaultでaccept | `E66_INCOMPLETE_AMBIENT_ACCEPT` |

### Claim Boundary

E18／E29のatomic state transitionをpreconditionとし、Result evidence linkageだけを追加検証する。authorization correctness、legal audit、process topologyを決めない。

## 9. Counts

```text
E61: 6 relations / 5 negatives
E62: 6 relations / 5 negatives
E63: 5 relations / 4 negatives
E64: 6 relations / 5 negatives
E65: 6 relations / 4 negatives
E66: 6 relations / 5 negatives
total: 35 relations / 28 negatives
```

## 10. Static and Runtime Gates

- all expected files non-empty、column-consistent、`LC_ALL=C sort -c`。
- source／harness assertionsは各required distinctionをnon-vacuousにする。
- all evaluatorsはexplicit total orderingを持つ。
- positive evaluatorsに`rowid`、wall-clock、ambient current／latest依存なし。
- POSIX shell syntax clean、forbidden runtimeなし。
- CS-MD MUST 0、range whitespace clean。
- all previous regressions GREEN。
- public repository unchanged。
- private `main/@git/@origin`一致。

## 11. Correction 1 — Acceptance Critical Review

[Acceptance critical review](reviews/e61-e66-acceptance-review.md)はinitial commit `c028fa0e`にfixture前Correctionsを要求した。旧expectedを履歴に残し、次をsupersedeする。

### 11.1 E66 Non-transition Linkage

initial linkage relationは成功した二transitionsだけを含み、stale、incomplete、retryが新しいtransition／Observationを作らないことを直接固定しなかった。Correction後は三effect rowsを`not-applicable`として追加し、link counts 0を要求する。

### 11.2 E63 Diamond Paths

initial dependency walkはdiamond shared dependencyへの二経路を同じ最初の三columnsで表し、`path_status`だけを変えていた。Correction後は`via_ref`を追加し、left／right parentsから二回到達することと、別relationでapplication count 1を要求することを分離する。

### 11.3 E64 Candidate Evidence

initial candidate comparisonはone／two／three／four rolesへ`yes`／`no`を直接格納し、設計winnerを先取りした。Correction後はcandidate IDごとのcovered operations、uncovered operations、operationを持たないunjustified rolesだけを観測する。採用role setはexpectedへ格納しない。

`result-reference` persistenceは常時必須ではなく、Decision Observationを残すobserved effectで必要になる。matrix valueを`when-observed-effect`へ具体化する。

### 11.4 E61 Missing Closure

missing Binding graphはresolved closure rowsを生成しない。absenceだけではcomplete-emptyと区別できないため、`closure-completeness`の`unavailable`と`missing_count=1`を必ず併用して判定する。

### 11.5 E66 Evaluation Coverage

initial side-effect relationはordinary readとgeneric persisted-for-effectだけだった。Correction後はHead、Publication rejection、stale、incomplete、retryを別evaluation rowsとして固定する。evaluation段階はstateとObservationを変更せず、retryは既存Resultを再利用して新Resultも書かない。

### 11.6 Secret Non-vacuity

E61／E65は各一sentinelで十分とする代わりに、source assertionがsentinelの実在を数え、E61ではclosure外、E65ではcache内部に到達可能であることを検査する。zero leakだけのvacuous passを許さない。

Correction後のrelation file count 35、negative identity count 28は不変である。E63、E64、E66の三column schemasを上記のとおり訂正する。

## References

- [Plan](PLAN-E61-E66.md)
- [Plan Review](reviews/e61-e66-plan-review.md)
- [Plan Re-review](reviews/e61-e66-plan-rereview.md)
- [Acceptance Critical Review](reviews/e61-e66-acceptance-review.md)
