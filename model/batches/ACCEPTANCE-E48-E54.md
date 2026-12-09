---
Type: SPEC
Updated: 2026-07-17T17:05:43+09:00
Status: draft
Tags: licium, model, acceptance, identity-definition, context, delegation, multi-head, replay, result
Description: E48–E54の44 expected relations、26 negative identities、neutral source、非漏洩、replay入力をfixture前に固定するAcceptance contract。
---

# E48–E54 Acceptance and Red-team Contract

## 1. Purpose and Ordering

本書と43 expected TSVは、E48–E54のsource SQL、evaluator、runner、self-testより先に作成する。fixture実装者がactual outputを見て期待値を合わせることを禁止し、計画上の問いを逐語的なrelationsへ変換する。

Acceptance completionは実験GREENまたは設計採用を意味しない。次のexecution Goalが各Eをt-wada式RED → GREEN → negative control → REFACTORで実装する。

## 2. Governing Corrections

[E48–E54 Plan](PLAN-E48-E54.md)のCorrection 1をauthoritativeとする。

- Definition／Delegation専用relationsをauthoritative source schemaにしない。
- sourceはPair、TypedValue、Relation、Root membership、fixture-only neutral `ObjectField`から作る。
- Context opaque labelをselection predicateに使わない。
- `exercisable`はIdentityResultへ含め得るdelegated-authority relationを意味し、最終`permit`／`deny`ではない。
- multi-Head M3／M4／M5のwinnerをAcceptanceで選ばない。
- deterministic replayにはevaluation semantics revision候補を含める。
- HeadSet semantic replay evidenceとoptional audit evidenceを分ける。
- envelope fieldは具体的omission effectへtraceする。

## 3. Scope

### Included

- 43 expected TSV relations。
- Human、NHI、Context、Delegation、multi-Head、historical replayのfinite fixtures。
- 25 negative identitiesと固有marker。
- values、relations、diagnostics、conflict evidenceを含むsecret leak count。
- candidate comparisonとinformation-loss demonstration。
- Local／Peer semantic output comparison。

### Excluded

- Rust、Cargo、ORM、protobuf、wire schema、stable API。
- external LLM review、public repository change。
- real signature、certificate、PQC、AAL、final authorization decision。
- real network、thread、queue、consensus、performance。
- canonical bytes、content-derived Root、GC、archive implementation。
- protocol flow、general Context ontology、general Selector DSL。

## 4. Common Output Rules

### 4.1 Encoding

- expected fileはUTF-8、headerなし、tab-separated、LF終端とする。
- SQL outputは`sqlite3 -noheader -tabs`で生成する。
- `LC_ALL=C`下で各fileの全columns昇順がcanonical row orderとなる。
- evaluatorは必ず同じcolumn orderで明示的`ORDER BY`する。
- NULLを出力しない。absenceはrow absenceまたは明示tokenで表す。
- timestamp tokenはfixture bytesであり、ambient wall-clockから生成しない。

### 4.2 Equality

- expected／actualはbyte-for-byte比較する。
- byte equalityはIdentity semantic identity、canonical representation、cryptographic integrityを意味しない。
- comma-separated Root setsはこのfixtureだけのdisplay encodingであり、wire formatではない。
- `v1`、`r1`等のlabelをlexicalまたはnumeric orderingとして意味論へ使用しない。

### 4.3 Negative Control

各negative outer self-testは次をすべて満たす。

1. positive runnerと同じ実sourceを使う。
2. 実expected TSVと比較する。
3. mutated evaluatorまたはmutated source projectionがinner status 1になる。
4. failure理由はoutput mismatchであり、SQL error、missing file、syntax errorではない。
5. outer scriptは固有markerを確認してstatus 0になる。
6. mutationが別のnegative identityでも同じmarkerを偶然出さない。

### 4.4 Secret Sentinel

各leak count relationは、禁止bytesが次の全logical outputsへ出現した件数を返す。

- selected values。
- selected relationsのpayloadまたはobject value。
- diagnostics。
- rejected relations。
- per-Root conflict evidence。
- envelope justification。

positive expectedはすべて0である。fixture sourceには各caseの禁止bytesを実在させる。存在しないsecretに対するcount 0をnon-leakage evidenceに数えない。

## 5. Neutral Source Contract

fixtureは必要な意味を次のneutral recordsから復元する。

```text
Pair(key, value)
TypedValue(object_id, value_kind, payload_ref)
Relation(relation_id, subject_id, predicate, object_id)
ObjectField(object_id, field_name, value_ref)
Root(root_id)
RootParent(root_id, parent_root_id)
RootMember(root_id, member_kind, member_ref)
Publication(publication_id, authority_id, proposed_root_id)
AcceptanceObservation(observation_id, publication_id, trust_revision)
```

`ObjectField`はfixture transportであり、universal Core tuple候補ではない。D1–D4とG1–G4は同じneutral recordsから別queriesでdecodeする。

次のshortcut source columnsは禁止する。

- `selected`、`allowed`、`is_valid`、`is_complete`、`expected_status`。
- `current`、`latest`、`winner`。
- 一fieldだけの`context_id`をselection predicateとして使うこと。
- final `effective_permission`。
- expected relation filenameまたはcase classと同じ判定label。

case IDはrowsのgroupingに使用できるが、expected statusを導出するpredicateには使わない。

## 6. Expected Relation Inventory

| E | Directory | Expected relations | Count |
|---|---|---|---:|
| E48 | `e48-identity-definition` | capacity、values、relations、diagnostics、revision、leak count | 6 |
| E49 | `e49-context-separation` | bindings、values、relations、diagnostics、candidate comparison、leak count | 6 |
| E50 | `e50-delegation-agency` | facts、inputs、satisfied relations、rejections、lineage、loss | 6 |
| E51 | `e51-multi-head-identity` | HeadSet、per-Root、conflicts、projection、leak count、post-merge | 6 |
| E52 | `e52-context-delegation-safety` | matrix、satisfied、rejected、diagnostics、leak count | 5 |
| E53 | `e53-pinned-replay` | input matrix、values、relations、differences、diagnostics、executor、HeadSet evidence | 7 |
| E54 | `e54-result-envelope` | field matrix、status、source、inputs、conflict、justification、leak count | 7 |
| Total | | | 43 |

## 7. E48 Acceptance: IdentityDefinition Capacity

### Source Requirements

- `person-a`にdisplay name、employee number、department、public key、employee relation、family relation、recovery secretを置く。
- `agent-session-a`にruntime key、invocation purpose、deployment→service→organization chain、delegated tool、agent secretを置く。
- Definition lineage `def-employment`に少なくとも二revision objectsを置き、選択結果を実際に変える。
- D1–D4は同じneutral ObjectField recordsを異なるcapacityでdecodeする。
- D3 human caseはrequired public keyを選択可能でもcompleteness requirementを表現できない差を持つ。

### Relations

1. `expected-definition-capacity.tsv`

```text
definition_candidate
supports_values
supports_relations
supports_bounded_traversal
supports_constraints
supports_completeness
```

2. `expected-selected-values.tsv`

```text
case_id subject_id value_kind value
```

3. `expected-selected-relations.tsv`

```text
case_id subject_id predicate object_id depth
```

4. `expected-definition-diagnostics.tsv`

```text
case_id diagnostic_kind detail
```

5. `expected-definition-revision-comparison.tsv`

```text
case_id requested_definition resolved_definition result_id same_as_original
```

6. `expected-secret-leak-count.tsv`

```text
case_id leak_count
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E48-N1 | values-only evaluatorがrelation-derived affiliationを返す | `E48_VALUES_ONLY_RELATION_FALSE_GREEN` |
| E48-N2 | requested Definitionをlineage latestへ置換 | `E48_AMBIENT_LATEST_DEFINITION` |
| E48-N3 | recovery secretまたはagent secretをselected／diagnosticへ混入 | `E48_UNSELECTED_SECRET_LEAK` |

### Claim Boundary

capacity matrixはcandidate shapeのdemonstrationである。D4の採用、stable DSL、Definition physical schemaを証明しない。revision substitutionとsecret leakだけがfalsifiable behaviorである。

## 8. E49 Acceptance: Context Separation

### Source Requirements

- 同じ`person-a`へfamily、employment、Security Ops、Consumer relationsを同時に置く。
- purpose、relationship、acting role、audienceを別bindingsとして置く。
- opaque case labelをquery predicateに使わない。
- `ops-wrong-audience`はopsと全fieldが同じでaudienceだけ異なる。
- `missing-audience`はsource bindingが実際に欠ける。
- recovery secret、family private note、company private keyを禁止sentinelとする。

### Relations

1. `expected-context-bindings.tsv`

```text
case_id binding_kind binding_value
```

2. `expected-context-selected-values.tsv`

```text
case_id subject_id value_kind value
```

3. `expected-context-selected-relations.tsv`

```text
case_id subject_id predicate object_id
```

4. `expected-context-diagnostics.tsv`

```text
case_id status missing_or_mismatched_binding
```

5. `expected-context-candidate-comparison.tsv`

```text
candidate
distinguishes_father_employee
distinguishes_ops_purpose
tenant_independent
authority_domain_independent
```

6. `expected-context-secret-leak-count.tsv`

```text
case_id leak_count
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E49-N1 | Contextをtenantだけへcollapse | `E49_CONTEXT_EQUALS_TENANT` |
| E49-N2 | selected valuesだけをfilterしrelationsを全Contextへunion | `E49_CONTEXT_VISIBILITY_ONLY` |
| E49-N3 | private bytesをdiagnosticへ含める | `E49_CONTEXT_DIAGNOSTIC_SECRET` |

### Claim Boundary

E49はContext ontologyを定義しない。明示bindingsが有限fixtureでIdentity selectionを変え、tenant／Authority Domainだけでは情報不足となる比較を行う。

## 9. E50 Acceptance: Delegation and Agency

### Source Requirements

- guardian、accountant、LLM Agent、workloadを同じRelation／ObjectField machineryで表す。
- valid、expired、retracted、wrong audience、missing Attestationをそれぞれsource factsから導出する。
- `is_valid`または`effective_permission`列を置かない。
- validityはdeclared intervalとfixed evaluation timeから導出する。
- retractionはtarget delegation lineageまたはrevisionを明示する独立factから導出する。
- materialized-only candidateはconstraints、provenance、historical replay inputsを物理的に欠く。

### Relations

1. `expected-delegation-facts.tsv`

```text
delegation_id delegatee_id delegator_id authority_ref
```

2. `expected-delegation-evaluation-inputs.tsv`

```text
case_id delegatee_id scope purpose evaluation_time
```

3. `expected-context-satisfied-authority-relations.tsv`

```text
case_id delegatee_id predicate delegator_id authority_ref constraint_summary
```

このrelationはIdentityResultへ含め得るdelegated-authority relationであり、final permitではない。

4. `expected-rejected-delegations.tsv`

```text
delegation_id reason
```

5. `expected-delegation-lineage.tsv`

```text
delegation_id lineage_id revision_object_id derived_status
```

6. `expected-materialization-loss.tsv`

```text
candidate loses_constraints loses_provenance loses_historical_replay
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E50-N1 | `acts-for`を全scope／purposeへ拡張 | `E50_UNLIMITED_ACTS_FOR` |
| E50-N2 | expired delegationを含める | `E50_EXPIRED_DELEGATION_ACCEPTED` |
| E50-N3 | retracted delegationを含める | `E50_RETRACTED_DELEGATION_ACCEPTED` |
| E50-N4 | wrong audienceまたはmissing Attestationを含める | `E50_DELEGATION_EVIDENCE_IGNORED` |

### Claim Boundary

HumanとNHIを同じrepository machineryで表現できるcapacityを比較する。legal agency、capability security、general authorization correctnessを主張しない。

## 10. E51 Acceptance: Multi-Head IdentityResult

### Source Requirements

- 同じbase Rootから`r-grant`と`r-retract`を作り、結果を実際に矛盾させる。
- `r-private`には禁止recovery secret、`r-role`にはpublic ops roleだけを置く。
- all Rootsは同じAuthorityへacceptedなcaseと、別Authority Rootを混入するnegative caseを持つ。
- Root parents、Publication acceptance、HeadSet membershipを別relationsから導く。
- explicit projectionはDefinition Objectのruleから導出し、case IDで分岐しない。
- merge Rootは受理前後を持ち、受理後だけpost-merge single resultとなる。

### Relations

1. `expected-headset-inputs.tsv`

```text
case_id authority_id root_id
```

2. `expected-per-root-results.tsv`

```text
case_id root_id subject_id predicate object_or_value effect
```

3. `expected-typed-conflicts.tsv`

```text
case_id subject_id predicate root_ids conflict_kind
```

4. `expected-explicit-projection-results.tsv`

```text
case_id definition_id status result_summary
```

5. `expected-unsafe-union-leak-count.tsv`

```text
case_id leak_count
```

6. `expected-post-merge-result.tsv`

```text
case_id authority_id root_id status subject_id predicate object_or_value
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E51-N1 | insertion orderまたはlexical Root IDで一Headを選ぶ | `E51_ARBITRARY_HEAD_WINNER` |
| E51-N2 | 全Head factsを無条件union | `E51_UNCONDITIONAL_HEAD_UNION` |
| E51-N3 | 別Authority Rootを同じHeadSetへ含める | `E51_CROSS_AUTHORITY_HEADSET` |
| E51-N4 | conflictをemptyまたはcomplete single successとして返す | `E51_CONFLICT_AS_COMPLETE` |

### Claim Boundary

M1–M5のcandidate relationsを比較する。per-Root、typed conflict、explicit projectionのdefault winnerはAcceptanceで決めない。post-merge resultはsupplied merge Rootによるfinite caseであり、general convergence proofではない。

## 11. E52 Acceptance: Context-bound Delegation Safety

### Source Requirements

- purpose、audience、acting role、evaluation timeの一fieldだけが違うnear-missを持つ。
- Agent case-17 delegationをcase-18へ拡張しない。
- father roleとSecurity Operator roleを同じPersonへ同時に置く。
- Consumer recoveryとcompany incident responseを同じPersonへ同時に置く。
- unspecified Contextはbindings欠落であり、wildcardではない。
- final permit／denyは出力しない。

### Relations

1. `expected-context-authority-matrix.tsv`

```text
case_id purpose audience acting_role evaluation_time inclusion_status
```

2. `expected-context-satisfied-relations.tsv`

```text
case_id delegatee_id predicate delegator_id authority_ref constraint_summary
```

3. `expected-context-rejected-relations.tsv`

```text
case_id delegation_id reason expected_value
```

4. `expected-context-safety-diagnostics.tsv`

```text
case_id status detail
```

5. `expected-authority-leak-count.tsv`

```text
case_id leak_count
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E52-N1 | Contextをvalue visibilityだけに適用 | `E52_CONTEXT_NOT_AUTHORITY_BOUND` |
| E52-N2 | missing bindingをwildcardにする | `E52_MISSING_CONTEXT_WILDCARD` |
| E52-N3 | purposeまたはaudienceを一field無視 | `E52_CONTEXT_CONJUNCTION_DROPPED` |

### Claim Boundary

E52はIdentityResultへ含めるdelegated-authority relationの選択を検証する。resource access decision、risk evaluation、obligation、deny overrideを扱わない。

## 12. E53 Acceptance: Pinned Replay

### Source Requirements

- Root change、Definition change、Context change、Trust revision change、time境界、evaluation semantics changeがそれぞれ別結果を作る。
- `evaluation_profile_revision`は単なる飾りtokenではなく、同じdata inputsに異なるinterpretationを与えるfixtureを持つ。
- R2はambient latest Definitionを使用するnegative comparisonであり、latest orderingはexplicit fixture mappingから与える。label文字列を比較しない。
- Local／Peer caseはphysical insertion orderを変える。
- HeadSet evidenceはsemantic replayとaudit／diagnosisを別dispositionにする。
- optional PublicationObservationをsemantic replay mandatoryにしない。

### Relations

1. `expected-replay-input-matrix.tsv`

```text
candidate
root_or_headset_pinned
definition_object_pinned
context_bindings_pinned
trust_revision_pinned
evaluation_time_pinned
evaluation_profile_revision_pinned
sufficient_in_fixture
```

2. `expected-replayed-values.tsv`

```text
executor_case subject_id value_kind value
```

3. `expected-replayed-relations.tsv`

```text
executor_case subject_id predicate object_id authority_ref
```

4. `expected-replay-differences.tsv`

```text
candidate substitution_kind semantic_difference_count
```

5. `expected-unpinned-input-diagnostics.tsv`

```text
candidate diagnostic
```

6. `expected-executor-equivalence.tsv`

```text
relation_name symmetric_difference_count
```

7. `expected-headset-evidence-disposition.tsv`

```text
evidence_kind purpose disposition
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E53-N1 | ambient latest Definitionを使用 | `E53_UNPINNED_DEFINITION` |
| E53-N2 | ambient current Trustを使用 | `E53_UNPINNED_TRUST` |
| E53-N3 | evaluation timeを省略 | `E53_UNPINNED_EVALUATION_TIME` |
| E53-N4 | evaluation semantics revisionを省略 | `E53_UNPINNED_EVALUATION_PROFILE` |

### Claim Boundary

R7はfinite fixtureでsemantic rowsを再生成する予測である。executable bytes、compiler、build、canonical serialization、real Trust historyを再現する主張ではない。

## 13. E54 Acceptance: Minimal IdentityResult Envelope

### Source Requirements

- 九status casesはそれぞれ異なるsource causeを持つ。
- `no-matching-values`はcomplete sourceとvalid inputsを持ち、unavailableと区別する。
- concurrent caseはE51の実際に異なるper-Root factsを参照する。
- Definition invalid、Context unsatisfied、Trust rejectedを同じgeneric errorへ潰さない。
- justificationはE48–E53の実差分へ参照可能である。
- provenanceはaudit-required Definitionでのみoptional section候補として出す。

### Relations

1. `expected-envelope-field-matrix.tsv`

```text
candidate
has_status
has_values
has_relations
has_source_evidence
has_evaluation_input_evidence
has_conflict_evidence
has_provenance
```

2. `expected-status-cases.tsv`

```text
case_id status
```

3. `expected-source-evidence.tsv`

```text
case_id source_kind source_ref
```

4. `expected-evaluation-input-evidence.tsv`

```text
case_id input_kind input_ref
```

5. `expected-conflict-evidence.tsv`

```text
case_id root_id subject_id predicate object_or_value effect
```

6. `expected-envelope-field-justification.tsv`

```text
field requiring_case omission_effect disposition
```

7. `expected-diagnostic-secret-leak-count.tsv`

```text
case_id leak_count
```

### Required Negative Identities

| ID | Mutation | Required marker |
|---|---|---|
| E54-N1 | empty rowsをcomplete-emptyとunavailableで共用 | `E54_EMPTY_FAILURE_COLLAPSE` |
| E54-N2 | concurrent Headsをcomplete single resultにする | `E54_CONFLICT_ENVELOPE_COLLAPSE` |
| E54-N3 | source Rootだけでreplay-completeとする | `E54_REPLAY_INPUTS_OMITTED` |
| E54-N4 | diagnostics／conflict／justificationへsecretを複製 | `E54_ENVELOPE_SECRET_LEAK` |

### Claim Boundary

I1–I6はfield capacity comparisonである。I6をそのままminimal envelopeとして採用しない。`expected-envelope-field-justification.tsv`は設計理由の記録であり、実output differenceによる裏付けが必要である。

## 14. Negative Identity Inventory

```text
E48: 3
E49: 3
E50: 4
E51: 4
E52: 3
E53: 4
E54: 4
total: 25
```

outer suiteの最終lineは次を逐語出力する。

```text
7 identity-evaluation targeted tests and 25 negative identities passed
```

## 15. Required Runner Behavior for Future Execution

- 各Eは一targeted outer testとして43 relationsを検査する。
- relationごとにexpected filename、evaluator filename、column countをmanifestで明示する。
- leak count relationsはexpected 0を比較した後、sourceにsecret sentinelが存在した件数も別static assertionで1以上と確認する。
- multi-Head root set display encodingはquery内でexplicit orderを持つ。
- Local／Peer equivalenceはactual attached databases間のsymmetric `EXCEPT`で計算する。
- negative self-testのinner statusとmarkerをouter scriptが検査する。
- runnerが一relationをskipしてもcountだけ合うfalse greenを防ぐため、manifest relation namesのexact setをauditする。

## 16. Acceptance Self-review Questions

- expected rowsがsourceを見ずに想像した社会的ontologyへ依存していないか。
- Context bindingsがcase IDと一対一で、直接filterするだけになっていないか。
- D1–D4 capacity matrixが候補定義から構成的に成立するだけで、behavioral claimと混同されていないか。
- Delegation evaluatorが`derived_status`をsourceから読んでいないか。
- wrong audience、expired、retracted、missing evidenceが実sourceに存在するか。
- E51 conflict rootsが異なるfactsを持つか。
- private Rootのsecretがpositive projectionで本当に除外対象か。
- R6とR7でevaluation semantics以外を同時に変えていないか。
- HeadSet replayとHeadSet derivation auditを混同していないか。
- E54 justificationが単なる作文でなく、omission negativeへtraceできるか。
- 25 negativesがSQL errorで成功し得ないか。
- 43 expected filesがすべて`LC_ALL=C sort -c`を通るか。

## 17. Exit Gate for Acceptance Goal

- 本Acceptanceと43 expected TSVがfixture／evaluator／runnerより先のcommitに存在する。
- self-review findingsとCorrectionを削除せず保存する。
- 43 expected filenamesとrelation inventoryが一致する。
- 25 negative IDsとmarkersがuniqueである。
- 全expected TSVがnon-empty、tab-separated、sortedである。
- secret count expectedが全て0で、future fixtureへsource-sentinel non-vacuity gateがある。
- CS-MD lint MUST 0、`git diff --check` clean。
- 全既存regression status 0。
- public repository clean。
- private `main`と`origin/main`一致。

## References

- [E48–E54 Plan](PLAN-E48-E54.md)
- [E48–E54 Plan Self Review](reviews/e48-e54-plan-self-review.md)
- [E1–E47 Evidence Map](../docs/evidence-map-e1-e47.ja.md)
- [E41–E47 Acceptance](ACCEPTANCE-E41-E47.md)
- [E41–E47 Results](RESULTS-E41-E47.md)

## Correction 1: Acceptance Self-review

[Acceptance Self Review](reviews/e48-e54-acceptance-self-review.md)のAR1–AR7をauthoritative correctionとして採用する。初版Acceptanceとexpected rowsはfixture前commit `b7ee8e66b286`に残す。

### C1. Context candidate comparison

`expected-context-candidate-comparison.tsv`のcolumnsは次へsupersedeする。

```text
candidate
distinguishes_father_employee
distinguishes_ops_purpose
supports_near_miss_diagnostic
binding_compositional
```

opaque labelは有限caseを区別できるため先頭二fieldsを1とする。ただし一bindingだけ違うnear-missの説明とbindingsの合成を持たない。tenant／Authority Domain candidatesはfixture内のsame-tenant／same-authority casesを区別しない。

### C2. Source-state replay omission

E53へ`r0-unpinned-source`とnegative identityを追加する。

```text
E53-N0 / E53_UNPINNED_SOURCE_STATE
```

これによりE53 negativesは5、batch totalは26となる。future outer suiteの逐語final lineは次へ訂正する。

```text
7 identity-evaluation targeted tests and 26 negative identities passed
```

### C3. Per-status envelope presence

E54へ`expected-case-field-presence.tsv`を追加し、schemaを次とする。

```text
case_id
status
has_source_evidence
has_evaluation_inputs
has_values
has_relations
has_conflict_evidence
has_diagnostics
```

I1–I6 matrixの`has_*` columnsはcandidate shapeが当該sectionを`supports_*`する能力として読む。全resultが全sectionsを常時materializeする意味ではない。E54 expected relationsは8、batch totalは44となる。

### C4. Leak coverage

E48、E49、E52、E54のleak countへ全logical casesを追加した。leak queryは一caseのprimary outputだけでなく、diagnostics、rejections、conflict evidence、justificationを含む全manifest outputsを走査する。

### C5. Delegation evaluation input schema

E50 `expected-delegation-evaluation-inputs.tsv`のschemaを次へ訂正する。bytesは初版から変更しない。

```text
case_id delegatee_id scope authority_ref evaluation_time
```

### C6. Source evidence coverage

E54 `expected-source-evidence.tsv`は九status casesすべてを含む。unavailable caseでもrequested Root referenceは保持する。

### C7. Supplied merge Root only

E51 post-mergeの`none`は、fixture supplied complete merge Rootにdelegated-authority relationがないことを示すdisplay tokenである。queryはgrant／retract resolution policyを計算しない。一般的deny、retract-wins、none-wins ruleを採用しない。

### C8. Evaluation input evidence coverage

E54 `expected-evaluation-input-evidence.tsv`は九status casesすべてについて、requested Definition、Context bindings、Trust revision、evaluation time、evaluation profile revisionを含む。invalidまたはrejected caseのrefは評価要求のevidenceであり、有効性または受理を意味しない。`expected-case-field-presence.tsv`の`has_evaluation_inputs=1`はこのrelationのcase別exact field setと一致しなければならない。

### Corrected Inventory

```text
expected relations: 44
negative identities: 26

E48 6 relations / 3 negatives
E49 6 relations / 3 negatives
E50 6 relations / 4 negatives
E51 6 relations / 4 negatives
E52 5 relations / 3 negatives
E53 7 relations / 5 negatives
E54 8 relations / 4 negatives
```

初版第6、14、17節の43／25 countsはこのCorrectionでsupersedeする。

## Correction 2: E48 Human D2 leak coverage

E48 GREEN attempt 1で、`expected-selected-relations.tsv`が`human-d2`を要求する一方、`expected-secret-leak-count.tsv`が同caseを欠く内部矛盾を発見した。Correction 1 C4の「全logical cases」を満たすため、次のrowを追加する。

```text
human-d2	0
```

relation数、negative identity数、schema、他expected rowsは変わらない。これはactualへ期待意味を合わせる変更ではなく、既存expected caseのnon-leakage検査を追加する鋭利化である。変更後もfixture sourceに禁止secretが実在することをfuture non-vacuity gateで要求する。

## Correction 3: E50 Accountant scope／authority order

E50 GREEN attempt 1で、Correction 1 C5がschemaを`scope, authority_ref`へ訂正した一方、accountant expectedだけが旧`authority, constraint`順を保持していた内部矛盾を発見した。Delegation factではauthorityが`tax-filing`、constraint／scopeが`fiscal-2026`であり、他三evaluation rowsも`scope, authority_ref`順である。次へ訂正する。

```text
accountant-valid	accountant-a	fiscal-2026	tax-filing	2026-07-17T15:00:00+09:00
```

schema、relation count、negative count、意味選択は変更しない。一rowのcolumn orderをdeclared schemaへ一致させる訂正である。

## Correction 4: E52 missing-binding leak coverage

E52 fixture着手前のinventory auditで、`expected-context-safety-diagnostics.tsv`に存在する`missing-audience`と`missing-purpose`が`expected-authority-leak-count.tsv`にないことを発見した。Correction 1 C4の全logical case scanを満たすため、二zero-leak rowsを追加する。relation count、negative count、schemaは変更しない。
