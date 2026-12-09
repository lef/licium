---
Type: PLAN
Updated: 2026-07-17T20:55:00+09:00
Status: active
Tags: licium, model, e61, e66, evaluation, kernel, result, effect
Description: Source graphと対になるEvaluation Kernelの最小論理contractをSQLiteとPOSIX toolsで比較するfixture-free E61–E66計画。
---

# E61–E66 Evaluation Kernel Contract Experiment Plan

## 1. Goal

E51RはDefinition、Constraint、Semantics、Source、Bindings、Resultをordinary graph refsとしてpinする同形Evaluation Record候補を得た。E55–E60はTrustをObject属性ではなく、Definition、Evidence、Bindings、evaluation time、knowledge cut、Semanticsに相対的なDerived Resultとして表した。

次に検証するのは、個別Identity／Trust queryではなく、それらが共有するEvaluation Kernelの論理境界である。

```text
Evaluate(PinnedInputClosure) -> ResultGraph

Apply(ResultGraph, EffectRequest, ExpectedState) ->
    StateTransition + DecisionObservation
```

第一行はpure logical evaluation候補、第二行はoptional effect boundary候補である。これはRust API、thread model、service boundary、storage schema、汎用言語の採用ではない。

## 2. Questions

1. Evaluationを再現するために、requestが直接参照するrefsと、その依存closureのどちらを固定する必要があるか。
2. physical executorが実装するprimitive能力を、Definitionの特権classやambient code versionへ隠さず表せるか。
3. Definition dependencyの欠落、循環、unsupported primitiveをsilent emptyまたはhangへせずResult graphへ出せるか。
4. request occurrence、同じ入力に対する再評価、Result objectを一つのIDへ潰すと何が失われるか。
5. cacheまたはincremental executionは論理contract外のmoduleでありながら、full evaluationと同じResultを返せるか。
6. ordinary readをwriteにせず、state transitionに使用したResultだけをDecision Observationへatomicに結び付けられるか。

## 3. Candidate Logical Shape

```text
EvaluationRequest {
    request_occurrence_ref
    evaluation_subject_ref
    semantics_ref
    definition_ref
    source_graph_refs
    binding_graph_refs
    temporal_binding_refs
    knowledge_cut_ref
}

EvaluationResult {
    result_graph_ref?       # persistence時だけ必要な候補
    evaluated_subject_ref
    input_evidence_refs
    disposition
    findings
}
```

`request_occurrence_ref`、logical input equivalence、`result_graph_ref`は異なる役割である。`?`はoptional fieldの採用を意味せず、E64で比較する未決事項を示す。

## 4. Hard Boundaries

### 4.1 Allowed Tools

- SQLite。
- POSIX shとstandard tools。
- sed、awk、sort、diff。
- TSV、CS-MD。

Python、Perl、Ruby、Node、Rust、外部libraryは使用しない。

### 4.2 No Generic Interpreter Claim

Definition graphをSource dataとして扱っても、任意programを実行する汎用interpreterは作らない。各fixture evaluatorは有限primitive集合をSQLで模倣するだけである。Turing completeness、general recursion、termination、complexity safetyを主張しない。

### 4.3 No Privileged Meta Object

Definition、Constraint、Semantics、capability description、Evaluation Request、Finding、Resultをordinary graph dataで表現するcandidateを使う。physical executorに実装codeが必要な事実は隠さないが、そのためにRepository論理モデルへ固定`Meta` classを追加しない。

### 4.4 No Canonicalization Assumption

`canonical`、`normalize`、content hash、byte encodingを前提にしない。E64／E65の比較はfixtureが明示するlogical equality relationに限定する。結果一致からcanonical bytesまたはglobal identityを導かない。

### 4.5 No Ambient Inputs

executor code revision、current Definition、latest Head、wall clock、process locale、insertion orderを暗黙入力にしない。fixtureで意味へ影響するものはrequestまたはpinned dependency closureから到達可能にする。

### 4.6 Evaluation and Effect Separation

`Evaluate`はRepository current stateを変更しない。state mutationは別のEffect Request、expected-state precondition、Decision Observationを通す。実装を別process、queue、microserviceに分けることは要求しない。

### 4.7 Ordinary Edge Transport Remains Provisional

authoritative source候補はE51R／E55–E60と同じ四列relationを使う。

```text
edge(graph_id, subject_id, predicate, object_value)
```

これはCore Tuple、RDF、wire schema、stable Definition languageの採用ではない。

## 5. Dependency Graph

```text
E61 pinned input closure
 ├─> E62 executor capability boundary
 │    └─> E63 dependency composition and finite failure
 └─> E64 occurrence, equivalence, and Result identity

E61 + E62 + E63 + E64
 └─> E65 full, cached, and peer executor equivalence
      └─> E66 pure evaluation and observed effect
```

## 6. E61 — Pinned Input Closure

### Method Class

Information-loss demonstration、replay comparison。

### Question

top-level request refsだけでEvaluationを再現できるか。それともDefinition、Semantics、Bindingsが参照する依存closureも、選択したSource／cut内で解決できる必要があるか。

### Fixture Shape

- 同じtop-level request refから、異なるDefinition dependency graphへ到達する二cuts。
- direct Source refは同じだが、transitive Constraint dependencyだけが異なるcase。
- explicit empty Binding graphとmissing Binding graph。
- pinされたSemanticsは同じlabelだが、二cutsで異なるdependency refを持つcase。
- Source graphには存在するが選択したDefinition／dependency closureから到達しないsecret sentinel。

### Predictions

- direct refsだけのrecordはtransitive dependency substitutionを区別できない。
- missingとexplicit emptyを同一視するとunavailableとcomplete-emptyを区別できない。
- pinned closureから到達不能なdependencyをambient Repositoryから補うとreplayが変わる。
- Definition／dependency closureから到達しないSource factはResultを変えず、secret sentinelを出力しない。この予測はevaluatorがambient Sourceを走査すれば外れる。
- fixture上のsufficient input setを得ても、全Definitionに対する必要十分性は証明しない。

### Candidate Output Families

- direct pins。
- resolved dependency closure。
- closure completeness。
- same-request／different-cut results。
- missing versus explicit-empty diagnostics。

### Negative Identities

- direct pinsだけをreplay keyにする。
- ambient dependency fallback。
- missing graphをempty graphとする。
- dependency cutをlatestへ置換する。
- closure外Source factをResultへ混入する。

## 7. E62 — Executor Capability Boundary

### Method Class

Capability comparison、non-collapse counterexample。

### Question

Definitionが要求するprimitiveと、executorが提供できるprimitiveの対応をResultへ明示できるか。physical bootstrapを特権Meta hierarchyへ変えず、未対応能力を安全に失敗させられるか。

### Fixture Shape

- Definition Aは`select-edge`と`set-union`を要求する。
- Definition BはAに加えてunsupported `trusted-clock`を要求する。
- executor-localとexecutor-peerは同じ二能力を異なるdelivery orderで提示する。
- nameが同じだがSemantics refが異なるprimitive。
- capability descriptionはordinary Source graphにあるが、実装能力そのものを偽装できないcase。
- Repository Sourceとは別のharness factとして、SQL evaluatorが実装する固定primitive handler集合を列挙する。

### Predictions

- supported Definitionはcomplete Resultを返せる。
- unsupported primitiveはsilent emptyやpartial successではなくunavailable Findingとなる。
- data上のcapability claimだけでphysical implementationの存在を証明しない。
- capability graphへprimitiveを追加しても、対応するfixed handlerがなければunsupportedのままである。
- primitive name一致だけではSemantics compatibilityを証明しない。

### Candidate Output Families

- Definition requirements。
- executor capability observations。
- requirement resolution。
- unsupported findings。
- physical／described capability separation。
- fixed handler inventoryとcapability observation evidence。

### Negative Identities

- unsupported primitiveをno-opにする。
- name equalityをSemantics compatibilityとする。
- Definition dataが能力を宣言すれば実装済みとする。
- executor ambient versionから能力を補う。
- capability graphの宣言だけでfixed handlerを追加する。

### Physical Boundary Evidence

fixed primitive handlersはRepository Source graphではなく、fixture evaluatorのSQLに実装された物理事実である。Acceptanceはその有限allow-listを明記し、source assertionとは別のharness assertionで検査する。capability descriptionはその物理事実を参照または観測可能にするが、新しいhandlerを生成しない。

この境界はhard-coded bootstrapを除去しない。むしろ、どこにhard-coded behaviorが残るかを観測可能にする。

## 8. E63 — Dependency Composition and Finite Failure

### Method Class

Bounded behavior、failure-shape comparison。

### Question

Definition-about-Definitionとcomposed Definitionsを同じEvaluation shapeへ置きつつ、欠落、循環、unsupported dependencyをhangまたはspecial Meta resultにせず表せるか。

### Fixture Shape

- acyclic `identity-view -> relation-selection -> bounded-traversal` dependency chain。
- shared dependencyを持つdiamond graph。
- direct cycle A→B→A。
- missing dependency。
- Definitionが意味論として明示するbounded traversal limit内に収まらないcomparison case。

### Predictions

- diamondのshared dependencyは意味上二重適用を要求しない。
- cycle、missing、semantic traversal limit exhaustedは別Findingsである。
- invalid Definition evaluationもdomain evaluationと同じResult graph shapeを使える。
- finite fixtureのcycle detectionからgeneral terminationは証明しない。

### Candidate Output Families

- dependency walk。
- dependency disposition。
- shared-dependency application count。
- Definition validation Result edges。
- bounded semantic evaluation findings。

### Negative Identities

- cycleを無限またはsilent emptyにする。
- diamond dependencyを二重適用する。
- missing dependencyをvalidとする。
- Definition validationをspecial envelopeへ分離する。

### Resource Guard Boundary

Definitionが指定するsemantic traversal limitだけを本experimentのinputとして扱う。wall time、CPU、memory、executor step count等のphysical resource guardは同じFindingへ混ぜず、本batchの未決事項とする。resource exhaustionが起きた実装はsemantic invalidityを捏造してはならないが、そのproduction error contractは検証しない。

## 9. E64 — Request Occurrence、Logical Equivalence、Result Identity

### Method Class

Identity-role comparison、idempotency counterexample。

### Question

request deliveryの冪等性、同じlogical inputsの再評価、persisted Result参照に必要なidentity roleの最小集合は何か。一つのIDへ潰す案、二role案、三role案を比較し、全roleの採用を前提にしない。

### Fixture Shape

- 異なるrequest occurrence refsだが同じpinned input closureを持つ二requests。
- 同じoccurrence refを同じpayloadで再受信するcase。
- 同じoccurrence refで異なるpinsを受信するcollision case。
- 同じlogical Resultをephemeralとpersistedで生成するcase。
- 同じinputsだがexecutor instance identifierとevaluation durationというnon-semantic observation metadataだけが異なるcase。

### Predictions

- duplicate deliveryはoccurrence identityにより冪等化できる。
- same occurrence／different pinsは上書きでなくcollision diagnosticを要する。
- different occurrences／same inputsはlogical Result equivalenceを持ち得るが、同じhistorical observationではない。
- persisted Result refはrequest occurrence refまたはlogical input keyのaliasではない。
- jj Change-IDに相当する第四の継続identityはfixtureが要求しない限り棄却する。

### Candidate Output Families

- occurrence ledger。
- input-equivalence classes。
- duplicate／collision dispositions。
- ephemeral／persisted Result comparison。
- identity-role matrix。
- one／two／three-role candidate comparison。

### Negative Identities

- request occurrence IDをResult identityとする。
- same occurrence／different pinsをLWWする。
- same inputsならhistorical observationsも同一とする。
- executor observation metadataをsemantic Resultへ混入する。
- 検証されない継続identityを必須fieldとして追加する。

### KISS Decision Rule

三roleの区別を観測できても、三つの永続IDを必須にする結論にはしない。Acceptanceは各roleが必要になる具体的operationを対応付け、operationを持たないroleを採用候補から外す。logical equivalenceはfixtureが明示するcomparison Definitionで判定し、canonical keyを導入しない。

## 10. E65 — Full、Cached、Peer Executor Equivalence

### Method Class

Metamorphic comparison、cache invalidation counterexample。

### Question

cache、incremental execution、別backendは論理modelの外に置きながら、pinされた同じinput closureに対してfull evaluationと同じResult graphを返せるか。

### Fixture Shape

- fresh full evaluator。
- same inputsへのcache hit。
- Definition dependencyだけが変わるcase。
- knowledge cutだけが変わるcase。
- Local／Peer別SQLite databases、reverse object delivery。
- cached executionがunselected private valueを保持しているcase。

### Predictions

- full、valid cache、Local、Peerのsemantic Result relationsは一致する。
- top-level requestだけをcache keyにするとdependency／cut substitutionを誤ってhitする。
- cache内部にsecretがあってもResult projectionへ非選択Valueを出してはならない。
- SQLite一致からSpannerその他backend equivalenceは証明しない。

### Candidate Output Families

- executor input matrix。
- full／cache／peer result differences。
- cache hit dispositions。
- stale-key counterexamples。
- secret leak counts。

### Negative Identities

- top-level requestだけをcache keyにする。
- knowledge cutをcache keyから落とす。
- delivery orderをResultへ混入する。
- cached secretをResult diagnosticへ複製する。

## 11. E66 — Pure Evaluation and Observed Effect

### Method Class

State-transition behavioral test、atomicity counterexample。

### Question

ordinary readをwriteにせず、ResultをRepository state transitionに使うときだけEffect RequestとDecision Observationをatomicに残せるか。

E18はcomplete state publicationのatomicity、E29はexpected-stateを使うconditional publicationを検証済みである。E66はそれらをpreconditionとし、新たにEvaluation Result、Decision Observation、state transitionのevidence linkageだけを追加判定する。

### Fixture Shape

- ephemeral ordinary read。
- accepted Resultを使うHead publication。
- rejected Resultを使うPublication rejection observation。
- stale expected-state precondition。
- same Effect Requestのretry。
- unavailable／incomplete Resultからstate transitionを要求するcase。

### Predictions

- ordinary readはRepository state、Result store、Observation ledgerを変更しない。
- successful effectはstate transitionとDecision Observationの両方を残す。
- stale preconditionはstateもObservationも変更しない。
- same Effect Request retryは二重transitionを作らない。
- unavailable／incomplete Resultをeffectへ使うdefaultを本PLANでは決めず、Definition／effect policyの明示入力なしにsuccessさせない。

### Candidate Output Families

- evaluation side-effect counts。
- effect attempts and dispositions。
- final state。
- Decision Observation edges。
- retry／atomicity diagnostics。

### Negative Identities

- every read writes a Result。
- transitionとObservationを別々にcommitする。
- stale expected stateでもeffectを適用する。
- Effect Request retryでtransitionを重複する。
- incomplete Resultをambient defaultでacceptする。

## 12. Shared Acceptance Strategy

PLAN review後、fixture実装前に次をAcceptanceとして固定する。

1. 各relation schemaとsorted expected TSV。
2. 各negative identityのexact marker。
3. source non-vacuity assertions。
4. Local／Peerは別SQLite filesとし、別databaseでevaluateする。
5. missing、explicit empty、complete-empty、unavailable、invalid、incompleteを潰さないcase。complete-emptyの基本shapeはE54から継承し、E61のexplicit-empty Binding graphで再確認する。
6. secret sentinelを持つ実験ではoutput全relationを対象にleakを数える。
7. RED、GREEN、negative、REFACTORを別commitsにし、squashしない。

## 13. Completion Evidence

- fixture前PLAN critical reviewとAcceptance critical review。
- six missing-runner REDs。
- accepted relationsとnegative identitiesの実行結果。
- expected outputsのnon-empty、column consistency、`LC_ALL=C sort -c`。
- positive evaluatorsにambient latest、wall clock、`rowid`依存がないこと。
- all new shell `sh -n`、forbidden runtimeなし。
- previous regression suites GREEN。
- CS-MD MUST 0、Git whitespace clean。
- public repository unchanged。
- private `main`／remote一致。

## 14. Rejectable Overclaims

次を結論にした場合、このbatchは失敗である。

- arbitrary Definitionを安全に実行するgeneric interpreterが完成した。
- bootstrap codeを完全にdataへ置換した。
- Evaluation RequestまたはResultのcanonical bytes／global IDを決めた。
- cache、queue、process、microservice topologyがCore contractになった。
- finite cycle fixtureでgeneral terminationを証明した。
- SQLite comparisonでbackend independenceまたはdistributed convergenceを証明した。
- Decision Observationがauthorization correctnessまたはlegal auditを保証した。

## 15. Reviewer Questions

1. E61のclosureは定義から当然に導かれる実演だけになっていないか。予測が外れ得るcaseはあるか。
2. E62はphysical implementationのhard-coded boundaryを隠していないか。
3. E63のbudgetは意味論とresource limitを不必要に混ぜていないか。
4. E64はChange-ID analogyに引っ張られ、不要なidentityを増やしていないか。
5. E65のcache experimentはcache実装をCoreへ持ち込んでいないか。
6. E66のatomicityは既存E18／E29の焼き直しではなく、Result evidence linkageを新たに判定できるか。
7. negative identitiesはAccepted outputsと同じschemaでmeaningful mismatchを作れるか。
8. Definition、Semantics、capability descriptionの循環的自己正当化を見逃していないか。
9. 「何も選ばれなかったcomplete result」と評価不能を区別できるか。
10. このbatchを通しても決めない設計判断が明示されているか。

## 16. Independent Review Disposition

[independent critical review](reviews/e61-e66-plan-review.md)は`修正後妥当`と判定した。指摘を次のように反映した。

1. E61へclosure外secret sentinelとnon-leakage behavioral predictionを追加した。
2. E62はRepository capability descriptionとSQL evaluatorのfixed handler inventoryを分離し、data宣言だけでは能力が増えないnegativeを追加した。
3. E63はDefinition-relative semantic traversal limitだけを扱い、physical resource guardをscope外へ分離した。
4. E64は三role採用を前提にせず最小集合を比較し、未検証のChange-ID型第四identityを棄却するruleを追加した。
5. E66はE18／E29をpreconditionとし、Result／Observation／transition linkageを新規deltaとして明示した。
6. Acceptance strategyへcomplete-emptyを追加し、E54から継承する基本shapeとE61再確認を明示した。
7. executor observation metadataをinstance identifierとdurationへ限定した。

reviewのE65 cache guardrail、Definition／Semantics／capability循環防止、non-conclusion boundariesへのlow findingsは変更不要との判定を保持する。

[independent re-review](reviews/e61-e66-plan-rereview.md)は全high／medium findingsの反映と本文の整合を確認し、総合判定を`妥当`とした。残存low observationはExpected Conclusions専用sectionの不在だけであり、各experimentのPredictionsとRejectable Overclaimsで境界を固定できるため変更不要とされた。

## References

- [E51R Results](RESULTS-E51R.md)
- [E55–E60 Results](RESULTS-E55-E60.md)
- [E48–E54 Results](RESULTS-E48-E54.md)
- [State Contract Results](RESULTS-E16-E18.md)
- [Repository Kernel Results](RESULTS-E25-E30.md)
- [Independent Critical Review](reviews/e61-e66-plan-review.md)
- [Review Request](reviews/e61-e66-plan-review-request.md)
- [Independent Re-review](reviews/e61-e66-plan-rereview.md)
- [Re-review Request](reviews/e61-e66-plan-rereview-request.md)
