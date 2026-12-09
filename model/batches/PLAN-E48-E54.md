---
Type: PLAN
Updated: 2026-07-17T15:06:38+09:00
Status: draft
Tags: licium, model, identity-definition, context, delegation, multi-head, replay, result, tdd
Description: IdentityDefinition、Context、代理／委任、multi-Head IdentityResult、決定論的再評価をSQLiteとPOSIX toolsで比較するE48–E54 cheap experiment計画。
---

# E48–E54 IdentityDefinition、Context、Delegation Experiment Plan

## Goal

[E1–E47証拠地図](../docs/evidence-map-e1-e47.ja.md)から残ったIdentity固有の問いを、SQLiteとPOSIX shellによる破棄可能な模型へ落とす。

中心仮説は次である。

> Digital IdentityはEntityそのものでも、Repository全体でもない。明示されたRepository stateから、IdentityDefinitionとContextに従って導出された値と関係の集合である。

概念式は次とする。API、Rust signature、wire schemaではない。

```text
EvaluateIdentity(
    source_root_or_head_set,
    identity_definition,
    context_bindings,
    trust_revision,
    evaluation_time
) -> identity_result
```

このbatchは式を正しいものとしてfixtureへ埋め込まない。各入力を省略または混同したcandidateが、非漏洩、委任、multi-Head、historical replayでどの情報を失うかを比較する。

## Completion Boundary

このPLAN Goalで行うもの：

- E48–E54の問い、fixture families、prediction、negative identity、output families、非結論を定義する。
- 過去実験との差分と依存順を明示する。
- self-red-teamを行い、findingとCorrectionを別文書へ保存する。

このPLAN Goalで行わないもの：

- Acceptanceまたはexpected TSVの作成。
- fixture、SQL evaluator、runnerの実装。
- GREEN判定または設計採用。

## Scope Boundary

### Included

- Human、Consumer、Employee、Security Operator、parent／guardian、professional代理、workload、LLM Agentの有限fixture。
- IdentityDefinition候補をordinary typed Repository Objectとして表すcomparison。
- Context bindingsを評価入力として明示するcomparison。
- values、relations、delegation、constraints、validity、provenance候補。
- single Root、multi-Head、per-Root View、typed conflict、explicit projection。
- Trust revisionとevaluation timeをopaque fixture tokensとしてpinするhistorical replay。
- complete、unavailable、incomplete、conflict、forbidden等のresult envelope候補。
- SQLite Local evaluationと、既存E46 Peer-generated stateを模した独立SQLite filesによるsemantic comparison候補。

### Excluded

- Rust、Cargo、ORM、protobuf、stable API、Selector DSL。
- public repositoryへのcopy、commit、push。
- 外部LLM reviewer。
- real cryptography、certificate path、PQC algorithm、AAL mapping。
- OIDC、SAML、LDAP、SCIM、VC、DID、mDL、WebAuthn flow。
- real network、thread、queue、consensus、quorum、leader election。
- content-derived Root、hash、canonical bytes、global normalization。
- general policy language、general authorization engine、Zanzibar replacement。
- production privacy proof、performance、availability、unbounded convergence。
- retention、archive、physical GC algorithm。

FixtureのTrust、Attestation、signature、timeはopaque declared factsである。SQL predicateをreal authenticationまたはauthorizationと呼ばない。

## Prior Evidence and Non-Repetition

```text
E2–E3   Literal／Refとbounded traversal
E4–E5   Identity View shapeとfixed-snapshot determinism
E8      Profile referenceによるhistorical substitution防止
E9      complete／partial／invalid result signals
E22     contradictory storageとProfile-specific View
E24     uniqueness violationをstorage LWWで隠さない
E27     Root handle equality != state equivalence
PT3     Selector／Grant等だけにstable lineageを要求する候補
E41–E42 ViewAt(root)とPublishedViewの分離、非漏洩
E43     Trust revisionを明示したPublication acceptance
E44–E45 multi-Head保持とaccepted merge reduction
E46     Local／Peer executorのfinite semantic equivalence
E47     Root parents != Publisher observation
```

E48–E54は次を再証明しない。

- Literal／Ref判定方法。
- relation cycle termination一般。
- Root construction、Publication、HeadSet derivation。
- delivery冪等性またはmerge convergence一般。
- Profile revision tokenを保存できること自体。

新しい問いは、これらを入力にしたIdentity生成contractの情報量とfailure shapeである。

## Terminology

```text
Entity:
    Identityが帰属または参照し得る対象。IdentityResultそのものではない。

IdentityDefinition:
    開始点、選択、許可されたtraversal、constraints、result requirementsを
    宣言する候補typed Repository Object。

Context Binding:
    特定evaluationでpurpose、relationship、role、audience等へ与えた
    明示的binding。tenantまたはAuthority Domainの別名ではない。

Source State:
    exact RootまたはAuthority-scoped HeadSetと、それを評価した
    repository snapshot observation。

IdentityResult:
    selected values／relationsと、source、definition、evaluation inputs、
    completeness、conflict、diagnosticsを結ぶ評価結果候補。

Delegation Fact:
    delegator、delegatee、capability／authority、scope、constraints、validityを
    記述する保存fact候補。現在行使可能であるという決定そのものではない。
```

`Context`は難しい用語であるため、fixture column一つを万能なcontext IDにしない。purpose、relationship、role、audience等を個別relationsとして保持し、どの組をContext Bindingとして評価したかをoutputへ出す。

## Common Logical Fixture

必要なものだけを各Eで使う。これはphysical schemaまたはRust typeではない。

```text
Pair(id, value)
TypedValue(object_id, value_kind, payload_ref)
Relation(relation_id, subject_id, predicate, object_id)
Root(root_id)
RootParent(root_id, parent_root_id)
RootMember(root_id, member_kind, member_id)
Publication(publication_id, authority_id, proposed_root_id)
AcceptedPublication(observation_id, publication_id, trust_revision)
IdentityDefinition(definition_object_id, definition_lineage_id)
DefinitionStart(definition_object_id, subject_binding)
DefinitionSelection(definition_object_id, selection_kind, selector)
DefinitionTraversal(definition_object_id, predicate, max_depth)
DefinitionConstraint(definition_object_id, constraint_kind, operand)
DefinitionRequirement(definition_object_id, requirement_kind, operand)
ContextBinding(evaluation_id, binding_kind, binding_value)
Delegation(delegation_id, delegator_id, delegatee_id, authority_ref)
DelegationConstraint(delegation_id, constraint_kind, operand)
EvaluationObservation(evaluation_id, source_ref, definition_object_id,
                      trust_revision, evaluation_time)
```

`AcceptedPublication`はE41–E47と同様に保存Object採用を意味しない。Acceptanceで必要ならderived input relationへ改名する。

## Tool and Determinism Boundary

- `sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`だけを使う。
- Python、Perl、Ruby、Node、Rustを使わない。
- `LC_ALL=C`、SQLite `-noheader -tabs`、relationごとの明示的`ORDER BY`を使う。
- SQLite `rowid`、挿入順、wall-clock、PID、filesystem listing orderを意味論へ使わない。
- exact bytes equalityをIdentity semantic equalityへ昇格させない。
- fixture labelの`v1`等を自動的にversion orderingとして比較しない。
- `DISTINCT`はなぜ重複を潰せるか証明しない。occurrenceを保持すべき入力では明示的に残す。
- fixed finite snapshot下の結果だけを主張する。

## Method Classification

各outputまたはpredictionを次へ分類する。

```text
Behavioral Test:
    実行結果が予測から外れ得る。negative identityを必要とする。

Information-loss Demonstration:
    候補projectionがどのfieldを失うかを構成的に示す。

Comparison:
    複数shapeを並置し、GREENだけからwinnerを選ばない。

Characterization:
    SQLite／harness挙動を観測するがLicium semanticsへ昇格しない。
```

## TDD and Evidence Workflow for Future Execution

1. PLANをfixtureなしでcommitする。
2. self-reviewのfindingをPLAN Correctionとしてappendする。
3. Acceptance、全expected TSV、sort keys、negative identitiesをfixtureより先にcommitする。
4. Acceptance self-reviewでcircular fixture、secret sentinel、vacuous conflictを検査する。
5. 各EをRED → GREEN → negative control → REFACTORとして別commitsにする。
6. REDは固有`implementation missing` markerまたは意図したoutput mismatchを持つ。
7. negative controlは実sourceと実expectedを使い、SQL error／missing fileを成功扱いしない。
8. command、status、actual、failure、correction、commit IDをappend-only ledgerへ保存する。
9. RESULTS、日英design result、Exit Auditを作る。
10. 全既存regression、CS-MD lint、public clean、private remote一致を確認する。

## Dependency Order

```text
E48 IdentityDefinition capacity
 ├─> E49 Context separation and non-leakage
 │    └─> E50 Delegation and exercisability
 └─> E53 Pinned deterministic replay

E49 + E50
 └─> E51 multi-Head IdentityResult

E48–E53
 └─> E54 minimal IdentityResult envelope
```

E54は全先行Eのfieldsをただunionしない。各fieldを落とすnegative caseまたはreplay requirementがある場合だけenvelope候補へ残す。

## E48: Minimal IdentityDefinition Capacity

### Method Class

Comparison、Information-loss Demonstration、Behavioral non-leakage test。

### Question

値と関係から目的別Identityを構成するため、IdentityDefinitionに最低限どの宣言情報が必要か。Definitionを単なるattribute listへ潰すと何を表現できないか。

### Fixture Families

#### Human

`person-a`はlegal name、display name、employee number、department、email、public key、family relation、Security Ops roleを持つ。

#### NHI

`agent-session-a`はworkload、deployment、service、organization、runtime key、tool delegation、invocation constraintsへ関係する。

#### Definition Candidates

```text
D1 values-only list
D2 values + explicit relation predicates
D3 D2 + bounded traversal
D4 D3 + constraints and completeness requirements
```

Definitionはfixture内でordinary typed Objectとして保存し、`definition_lineage_id`とrevision Object ID候補を分ける。同一lineageの自動latest置換は禁止する。

### Predictions

- D1はrelation-derived organization affiliationまたはdelegated scopeを表現できない。
- D2は一hop relationを表現できるが、workload→deployment→serviceのbounded traversalを表現できない。
- D3は選択できるが、required evidence欠落をcomplete resultとして返し得る。
- D4は少なくともfixtureの選択、有限traversal、欠落diagnosticを表現できる。
- Definition revisionを暗黙latestへ置換するcandidateはhistorical resultを変える。
- D4がGREENでも、一般Selector languageまたはstable DSL採用を意味しない。

### Candidate Output Families

- `definition-capacity`
- `selected-values`
- `selected-relations`
- `definition-diagnostics`
- `definition-revision-comparison`
- `unselected-secret-leaks`

### Required Negative Identities

- values-only Definitionがrelation-derived fieldを返せるとするfalse candidate。
- Definition latest substitutionでhistorical resultが同じとするfalse candidate。
- forbidden private valueをselectionへ混入するcandidate。

### Decision Gate

IdentityDefinitionのlogical fields候補を残す。ただしphysical encoding、DSL、Rust type、stable lineage必須範囲は採用しない。

## E49: Context Separation and Non-leakage

### Method Class

Behavioral Test、Comparison。

### Question

同じEntityから、父親、Employee、Security Operator、Consumerという異なるIdentityを構成するとき、Context Bindingは何を変え、Entity／tenant／Authority Domainとの混同は何を壊すか。

### Fixture

同じ`person-a`へ次を関連付ける。

```text
family: parent-of child-a
employment: employee-of company-a
ops: operates security-system-a
consumer: account-at service-b
private: recovery-secret-a
```

評価bindingsは少なくとも次を別columnsで表す。

```text
purpose
relationship
acting-role
audience
required-assurance
```

比較candidate：

```text
C1 Context = one opaque label
C2 Context = explicit bindings
C3 Context = tenant
C4 Context = Authority Domain
```

### Predictions

- explicit bindingsはfather、employee、ops、consumer resultsを同じEntityから分ける。
- tenant一致だけではfatherとemployeeを正しく区別できないcaseがある。
- Authority Domain一致だけではacting roleとpurposeを表現できない。
- Contextが変わってもsource Entity IDを別Entityへ書き換えない。
- father ContextへSecurity Ops capability、employee number、recovery secretを漏らさない。
- ops Contextへfamily private relationを漏らさない。
- diagnosticにもsecret bytesを出さない。

### Candidate Output Families

- `context-bindings`
- `context-selected-values`
- `context-selected-relations`
- `context-excluded-sentinels`
- `context-diagnostics`
- `context-candidate-comparison`

### Required Negative Identities

- Contextをtenantへcollapseするcandidate。
- visibilityだけ変えてexercisable relationを変えないcandidate。
- diagnosticへprivate bytesを含めるcandidate。

### Decision Gate

ContextをEntity、tenant、Authority Domainのaliasにしない。どのbindingsをCore-requiredにするかはE54まで保留する。

## E50: Delegation, Agency, and Exercisability

### Method Class

Behavioral Test、Comparison、Information-loss Demonstration。

### Question

親子、士業、service workload、LLM Agentの代理／委任を通常Relationとtyped constraintsで保存し、現在行使可能なauthorityをIdentity Viewとして導けるか。特別なCore primitiveまたは保存済みeffective permissionは必要か。

### Fixture Families

```text
guardian-a -> acts-for child-a / healthcare / daytime
accountant-a -> acts-for company-a / tax-filing / fiscal-2026
agent-a -> acts-for operator-a / inspect-alert / case-17
workload-a -> acts-for service-a / read-secret / deployment-9
```

各Delegationはdelegator、delegatee、authority ref、scope、purpose、validity、constraint、source Attestation候補を持つ。少なくとも一件はexpired、一件はwrong audience、一件はmissing evidence、一件はretractedとする。

比較candidate：

```text
G1 ordinary relations + evaluation rules
G2 special Delegation core row
G3 materialized effective permission
G4 unconstrained transitive delegation
```

### Predictions

- G1はfinite fixtureのdelegation factsを保存し、Contextとtimeでexercisabilityを導出できる。
- materialized effective permissionだけではsource constraints、revocation、historical replayを失う。
- unconstrained transitive traversalはscopeまたはpurposeを拡大する反例を持つ。
- `acts-for` relationが存在するだけで全authorityを移譲しない。
- LLM AgentをHumanとは別のKernel primitiveにしなくてもfixtureを表現できる。
- 行使可能resultはsource Delegation factsと同一ではない。

### Candidate Output Families

- `delegation-facts`
- `delegation-evaluation-inputs`
- `exercisable-authorities`
- `rejected-delegations`
- `delegation-lineage`
- `materialization-loss`

### Required Negative Identities

- `acts-for`をunlimited authorityとするcandidate。
- expired／retracted delegationを有効とするcandidate。
- wrong ContextでSecurity capabilityを返すcandidate。
- materialized permissionだけでhistorical provenanceが完全とするcandidate。

### Decision Gate

通常Relation + typed upper interpretationで十分かを判定する。GREENだけからgeneral authorization engineまたはcapability systemを採用しない。

## E51: Multi-Head IdentityResult

### Method Class

Behavioral Test、Comparison。

### Question

Authority-scoped HeadSetが複数Rootsを持ち、Identityに関係するfactsが異なるとき、無条件LWW／unionを行わずに何を返すべきか。

### Fixture

同じbase Rootからofflineで次を作る。

```text
r-grant:  agent-aへinspect-alertをgrant
r-retract: 同じdelegationをretract
r-private: private recovery valueを追加
r-role: person-aへops roleを追加
```

HeadSet cases：

- `{r-grant, r-retract}`
- `{r-private, r-role}`
- 別Authorityのaccepted Rootを含む観測
- merge Root受理後のsingle Head

比較candidate：

```text
M1 storage LWW
M2 unconditional union
M3 one Identity View per Root
M4 typed conflict with per-Root evidence
M5 explicit IdentityDefinition projection rule
```

### Predictions

- M1はload orderまたはarbitrary winnerへ依存する。
- M2はgrantとretract、またはprivateとpublicをunsafeに混合するcaseを持つ。
- M3は情報を保持するがcallerへ複数結果処理を要求する。
- M4はunsafeなsingle resultを返さず、conflicting Rootsとfactsを指示できる。
- M5はDefinitionが明示したpredicate別規則だけでprojectionできるが、暗黙defaultにはならない。
- merge Root受理後は同じDefinitionでsingle resultへ進める。

### Candidate Output Families

- `headset-inputs`
- `per-root-results`
- `typed-conflicts`
- `projection-results`
- `unsafe-union-leaks`
- `post-merge-result`

### Required Negative Identities

- arbitrary LWW。
- unconditional union。
- 別AuthorityのRootを同じAuthority HeadSetへ混入。
- conflictをemptyまたはcomplete successとして返すcandidate。

### Decision Gate

defaultを`per-root`、`typed-conflict`、両方を持つenvelopeのいずれにするか、Acceptance前に理由付きで選ぶ。Profile-defined projectionはexplicit ruleがあるcaseだけに限定する。

## E52: Context-bound Delegation Safety

### Method Class

Falsifiable Behavioral Test。

### Question

E49とE50を組み合わせたとき、Context Bindingが単なる表示filterではなく、委任されたauthorityの行使可能性を制約できるか。

### Fixture

同じ`person-a`／`agent-a`へ次の重複関係を置く。

- family relationship。
- employment relationship。
- Security Ops delegation。
- Consumer account recovery relation。
- Agent tool delegation。

少なくともpurposeだけ違うcase、audienceだけ違うcase、roleだけ違うcase、evaluation timeだけ違うcaseを持つ。

### Predictions

- 同じsource factsでもContext bindingsによりexercisable authorityが変わる。
- attribute visibilityが同じでもauthority resultが異なるcaseを作れる。
- father Contextでcompany Security Ops authorityを返さない。
- SOC investigation ContextでConsumer recovery authorityを返さない。
- Agent delegationは指定tool、case、purposeを越えない。
- unspecified Contextをwildcard full accessとして扱わない。

### Candidate Output Families

- `context-authority-matrix`
- `exercisable-by-context`
- `rejected-by-context`
- `missing-context-diagnostics`
- `authority-leak-sentinels`

### Required Negative Identities

- Contextを表示filterにしか使わないcandidate。
- missing bindingをwildcardにするcandidate。
- purposeまたはaudienceを一つ無視するcandidate。

### Decision Gate

ContextがIdentity compositionとauthority evaluationの双方へ影響し得ることを有限fixtureで確認する。ただし全Context fieldsをCoreへ必須化しない。

## E53: Pinned Deterministic Replay

### Method Class

Behavioral Test、Information-loss Demonstration。

### Question

どのevaluation inputsを固定すれば、後から同じsemantic IdentityResultを再生成できるか。Identity自体を「versioned」と呼ばずにreplayabilityを表現できるか。

### Fixture

同じRepositoryへ次を置く。

- `root-r1`とdescendant `root-r2`。
- Definition lineage `def-login`のrevision objects `def-v1`、`def-v2`。
- Trust revisions `trust-t1`、`trust-t2`。
- delegationのvalid／expired境界を跨ぐevaluation times。
- Context bindings `ctx-employment`、`ctx-ops`。

比較candidate：

```text
R1 Root only
R2 Root + latest Definition
R3 Root + Definition Object
R4 R3 + Context bindings
R5 R4 + Trust revision
R6 R5 + evaluation time
```

HeadSet caseでは、HeadSet member RootsとHeadSet derivation observationを区別する。

### Predictions

- RootだけではDefinition変更後のresultを固定できない。
- Definition Objectまで固定してもContext差を再現できない。
- Contextまで固定してもTrust revisionまたはtime-dependent delegation差を再現できないcaseがある。
- R6はfinite fixtureで同じsemantic rowsを再生成する。
- insertion order、Local／Peer layout orderを変えてもR6 semantic rowsは一致する。
- byte-identical serializationまたはLLM output一致は要求しない。

### Candidate Output Families

- `replay-input-matrix`
- `replayed-values`
- `replayed-relations`
- `replay-differences`
- `unpinned-input-diagnostics`
- `executor-order-equivalence`

### Required Negative Identities

- ambient latest Definition substitution。
- ambient current Trust substitution。
- evaluation time omission。
- HeadSet member集合だけを保存しderivation observationを同じとするcandidate。

### Decision Gate

semantic replayに必要なinput referencesをE54 envelope候補へ渡す。canonical bytesまたはIdentity permanent IDは決めない。

## E54: Minimal IdentityResult Envelope

### Method Class

Comparison、Behavioral completeness test。

### Question

E48–E53の成功、conflict、拒否、欠落、replayをcallerが区別するために、IdentityResultへ最低限何を含める必要があるか。

### Candidate Envelopes

```text
I1 selected values only
I2 values + relations
I3 I2 + status + diagnostics
I4 I3 + source Root／HeadSet evidence
I5 I4 + Definition + Context + Trust + evaluation time refs
I6 I5 + optional provenance and per-Root conflict evidence
```

### Required Status Cases

- complete。
- unavailable source Root。
- incomplete source Root。
- concurrent Heads。
- rejected by trust。
- context unsatisfied。
- Definition unavailable／invalid。
- forbidden selection。
- no matching valuesだがcomplete。

`no matching values`と`unavailable`を同じempty rowsにしない。

### Predictions

- I1／I2はempty successとfailureを区別できない。
- I3はその場のfailureを表せるが、historical replay sourceを特定できない。
- I4はsourceを示すが、Definition／Context／Trust substitutionを検出できない。
- I5はfinite replay inputsを表現できる。
- per-Root conflict evidenceとprovenanceは常に必要とは限らず、statusまたはDefinition requirementに応じたoptional sections候補になる。
- envelopeがsecret source bytesをdiagnosticへ複製してはならない。

### Candidate Output Families

- `envelope-field-matrix`
- `status-cases`
- `source-evidence`
- `evaluation-input-evidence`
- `conflict-evidence`
- `diagnostic-secret-leaks`

### Required Negative Identities

- empty rowsをcomplete no-resultとするcandidate。
- concurrent Headsをcomplete single resultとするcandidate。
- source Rootだけでreplay-completeとするcandidate。
- diagnosticへsecret bytesを含めるcandidate。

### Decision Gate

各fieldをE48–E53の具体的failureまたはreplay requirementへtraceできる場合だけminimal logical envelopeへ残す。Rust enum、JSON、SQL schemaは決めない。

## Cross-experiment Acceptance Requirements

将来のAcceptanceは最低限次を固定する。

1. 各Eのsource relationsと、fixture labelsが意味論fieldとして消費される範囲。
2. 各output relationのcolumn order、sort key、expected TSV。
3. Human、NHI、delegation、multi-Headの非漏洩sentinel bytes。
4. 少なくとも各E一件の固有negative identityとexpected marker。
5. statusとdiagnosticを別relationsにするか、一envelope relationにするか。
6. secret leak checkがstdoutだけでなくdiagnostic outputsを含むこと。
7. multi-Head fixtureが本当に異なる結果を持ち、vacuous conflictでないこと。
8. expired／retracted／wrong-context delegationがsourceに実在すること。
9. Definition、Trust、Context、timeの各omissionが少なくとも一結果差を生むこと。
10. `latest`、lexical version ordering、wall-clock currentをqueryが暗黙利用しないこと。

## Harness Shape Candidate

E41–E47のmulti-relation runnerを再利用または一般化する。

```text
model/experiments/e48-.../
  source-*.sql
  evaluate-*.sql
  expected-*.tsv
  manifest.tsv

model/identity-evaluation/
  run-sqlite-relations.sh
  assert-negative-relation.sh

model/run-identity-evaluation-tests.sh
```

PLAN段階では作らない。Acceptanceが35 relationsのような具体数を固定した後にrunner countを決める。

## Self-red-team Questions

- 「Identityは値と関係の集合」をtrue-by-constructionで実演しているだけではないか。
- Contextをfixture labelとして宣言し、queryが単にlabelでfilterする循環実験になっていないか。
- father／employee等の社会的用語をuniversal ontologyとして採用していないか。
- Delegationの行使可能性をsource fixtureの`allowed`列から直接読んでいないか。
- multi-Head conflictが同じrowsしか持たずvacuousでないか。
- Trust revisionやevaluation timeがoutputを一件も変えない飾り列になっていないか。
- Definition revision tokenの名前`v1`／`v2`を順序として使っていないか。
- `Context = tenantではない`を反例なしの主張にしていないか。
- non-leakageがselected rowsだけを見てdiagnosticsを見落としていないか。
- per-Root Viewを返すだけでcaller safetyを証明したと誇張していないか。
- replay resultのsemantic equalityとbyte equalityを混同していないか。
- E54が全fieldsの無条件bagとなりKISSを失っていないか。

## Decision Sequence after GREEN

実験がGREENでも次の順にしか進めない。

```text
E48–E54 results
    -> logical Identity evaluation contract candidate
    -> E55–E60 Trust temporal semantics
    -> E61–E67 convergence / Root identity
    -> E68–E73 archive boundary
    -> Rust readiness audit
    -> Contextus-dev-rust
    -> Rust vertical slice
```

Trust、Root identity、archiveの未決事項をE48–E54のGREENで解決済みとしない。

## Completion Evidence for This PLAN Goal

- 本PLANとself-reviewがCS-MD lint MUST 0。
- fixture、expected TSV、runnerが新規作成されていない。
- E41–E47未来形へのCorrectionとE1–E47証拠地図が存在する。
- `git diff --check`がclean。
- 全既存regressionがstatus 0。
- public repositoryがclean。
- PLANとreviewをprivate repositoryへcommit／pushし、local／remote `main`が一致する。

## References

- [E1–E47 Evidence Map](../docs/evidence-map-e1-e47.ja.md)
- [Identity Generation Hypothesis](../docs/identity-generation-hypothesis.md)
- [Distributed Identity Authority、Publication、View](../docs/distributed-identity-authority-publication-and-view.ja.md)
- [E41–E47 Plan](PLAN-E41-E47.md)
- [E41–E47 Results](RESULTS-E41-E47.md)
- [Pair／Tuple Results](RESULTS-PAIR-TUPLE.md)
- [GC-free Epoch Conclusion](../docs/pair-tuple-gc-free-epoch-conclusion.ja.md)

## Correction 1: Self-red-team findings

[Plan Self Review](reviews/e48-e54-plan-self-review.md)のSR1–SR7をauthoritative correctionとして採用する。初版記述は計画時の危険を残すため削除しない。

### C1. Neutral source fixture

Common Logical Fixtureの`IdentityDefinition`、`Definition*`、`Delegation*`はauthoritative source schemaではなくcandidate-derived relationsとする。sourceは既存Pair、TypedValue、Relation、Root membershipと、fixture transport専用のneutral `ObjectField(object_id, field_name, value_ref)`で表す。同じsource recordsからD1–D4、G1–G4をdecodeする。`ObjectField`をCore tupleまたはRust typeへ採用しない。

### C2. Authorization boundary

E50／E52の`exercisable-authorities`は、Context、Definition、declared constraintsを満たしIdentityResultへ含め得るdelegated-authority relationだけを意味する。resource requestへの最終`permit`／`deny`ではない。本batchは最終authorization decisionを生成しない。

### C3. Multi-Head decision timing

E51 AcceptanceはM1–M5すべてのcandidate outputsを固定する。M1／M2をunsafe fixturesでnegative controlし、M3／M4／M5のdefault採用はRESULTSまで行わない。初版Decision Gateの「Acceptance前に選ぶ」はsupersededする。

### C4. Evaluation semantics revision

E53へ`evaluation_profile_revision`を追加する。

```text
R6 = Root／HeadSet + Definition Object + Context bindings
     + Trust revision + evaluation time
R7 = R6 + evaluation_profile_revision
```

R6だけではevaluator semantics変更を検出できないcaseを作り、finite fixtureでR7 semantic replayを予測する。executable bytes、compiler、build、canonical serializationの再現は要求しない。

### C5. HeadSet replayとaudit evidence

HeadSet member Roots、accepted Publication evidence、HeadSet derivation observation、optional PublicationObservationを別候補とする。同じIdentityResultのsemantic replayに必要な入力と、「なぜそのHeadSetだったか」のaudit evidenceを分離する。optional PublicationObservationを全replayの必須入力にしない。

### C6. Non-circular Context fixture

opaque context labelをselection predicateへ使わない。purpose、relationship、acting role、audience、required assuranceを別bindingsとして評価し、一fieldだけ違うnear-missとmissing-binding casesを必須にする。

### C7. Envelope justification

E54へ次のcomparison output候補を追加する。

```text
envelope-field-justification(
    field,
    requiring_case,
    omission_effect,
    disposition
)
```

`disposition`はmandatory ref、optional section、diagnostic-only、rejected candidateを区別する。全fieldを無条件にenvelopeへ入れない。justificationを採用根拠そのものと数えず、E48–E53の実output differenceへtraceする。
