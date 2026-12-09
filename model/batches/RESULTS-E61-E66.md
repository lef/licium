---
Type: RESULT
Updated: 2026-07-17T23:30:00+09:00
Status: confirmed
Tags: licium, model, e61, e66, evaluation-kernel, result, effect
Description: E61–E66の35 relations、28 negativesから得たEvaluation Kernel最小論理contractと非結論。
---

# E61–E66 Evaluation Kernel Contract Results

## Verdict

固定済みAcceptanceに対し、35 relationsと28 negative identitiesがGREENとなった。finite fixtureが支持するCore候補は、pinされたSource closureを読むpure Evaluationと、ResultをRepository stateへ作用させるoptional Effectを分離する。

```text
Evaluate(PinnedInputClosure, PhysicalCapabilityObservation)
    -> ResultGraph

Apply(ResultGraph, EffectRequest, ExpectedState)
    -> StateTransition + DecisionObservation
```

これはRust API、storage schema、service topology、generic interpreterではない。

## Per-experiment Results

### E61 Pinned Input Closure

同じdirect Definition refでもknowledge cutが異なるとtransitive Constraint closureとselected valueが変わった。missing Binding graphはunavailable、実在するempty graphはcomplete-emptyとなった。closure外secret sentinelはResultへ漏れなかった。

### E62 Physical Capability Boundary

Repository graph上のcapability descriptionはphysical handlerを生成しなかった。primitive nameとSemantics refがfixed handler inventoryに一致する場合だけresolvedとなり、unsupportedまたはSemantics mismatchはunavailable Findingになった。hard-coded bootstrapを消さず、その所在をharness factとして露出した。

### E63 Dependency Composition

acyclic chain、diamond、cycle、missing、Definition-relative semantic limitを同じDefinition graphで比較した。diamondは二pathsを保持してshared dependencyを一度だけ適用した。cycle、missing、semantic limitは別Findingsとなり、Definition validationも通常のResult graph shapeを使った。

### E64 Evaluation Identity Roles

same occurrence／same payloadはduplicate、same occurrence／different pinsはcollisionとなった。different occurrences／same pinsはlogical equivalentでも別historical observationsである。fixture operationsを満たす永続rolesはdelivery occurrenceとobserved effect用Result refであり、logical equivalenceは永続IDなしに導出できた。Change-ID型の第四identityを要求するoperationはなかった。

### E65 Optional Executor Modules

full evaluation、full-key cache、Local／Peerのsemantic Resultsは一致した。dependency closureまたはknowledge cutをcache keyから落とすとfalse hitを作った。cache内secretはResult projectionへ漏れなかった。cacheはconditional moduleでありCore primitiveではない。

### E66 Pure Evaluation and Observed Effect

ordinary readはstate、Result store、Observation ledgerを変更しなかった。effect用EvaluationはResultをpersistできるが、それだけではstateを変えない。preconditionを満たす二effectsだけがResult、Decision Observation、transitionを完全にlinkした。stale、incomplete、retryは新transitionとObservationを作らなかった。

## Supported

- Evaluationの意味入力はdirect refsだけでなく、selected cut内で解決したdependency closureを含み得る。
- physical primitive実装とRepository capability descriptionは別であり、data declarationはcode capabilityを自己生成しない。
- Definition failureをsilent emptyやspecial Meta envelopeへせず通常のResult graphへ表せる。
- request occurrence、logical equivalence、persisted Result refは異なる役割を持つが、全てを永続IDにする必要はない。
- cache、incremental execution、peer executorを論理contract外のmoduleとして扱い、同じResultを要求できる。
- pure readとobserved effectを分け、state transitionへ使ったResultだけをDecision Observationへlinkできる。

## Not Supported

- arbitrary Definitionを実行するgeneric interpreter、general recursion、termination、complexity safety。
- physical resource exhaustion contract、plugin ABI、dynamic code loading。
- canonical bytes、global Evaluation ID、Result content hash、Change-ID相当。
- production cache correctness、Spanner equivalence、distributed convergence、performance。
- authorization correctness、legal audit、queue／process／microservice topology。
- general privacy proof、real Trust、cryptography、secure clock、retention／GC。
- Rust types、ORM mapping、wire format。

## Core Consequence

Licium Coreの骨格候補はSource graphとEvaluation Kernelである。Kernel内部でも、pure logical evaluationとRepository effect state machineは分ける。Definition、Context、Trust、Detector等はSource dataとしてpinできるが、physical primitive handlersまでdataへ還元しない。

KISS上、logical equivalenceへ専用identityを付けず、必要なoperationがある場合だけoccurrence refまたはpersisted Result refを持つ。Resultの常時保存、cache、queue、distributed executorはdeployment moduleに残る。

## References

- [Plan](PLAN-E61-E66.md)
- [Acceptance](ACCEPTANCE-E61-E66.md)
- [TDD Ledger](TDD-E61-E66.md)
- [Exit Audit](EXIT-AUDIT-E61-E66.md)

## Correction — 2026-07-24 — Evaluation identityとEffect観測のscope

repository-wide consistency reviewを受け、E64とE66のclaim boundaryを明確化する。
initial textとfinite evidenceは保持し、本Correctionをcurrent readingとする。

### Evaluation identity

E64で`Not Supported`としたChange-ID相当のidentityは、fixture operationが
Evaluation logical equivalence専用の永続IDを要求しなかったという意味である。
Licium全域のstable logical lineage IDを棄却、禁止、または反証したのではない。
request occurrence ref、persisted Result ref、他domainのlogical object lineageは
別のroleであり、必要性はoperationごとに評価する。

### Computation、recording、state effect

E66の観測値は次の通りである。

- ordinary read: state／Result／Observation writes = `0/0/0`。
- Head、Publication rejection、stale、incompleteを対象にしたEvaluation:
  `0/1/0`。Resultはpersistできるが、その時点ではstate transitionもDecision
  Observationもない。
- retry: `0/0/0`。既存Resultを再利用し、新しいResultを作らない。
- E69の二ordinary reads: persistent diffは各回`0`。

Decision Observationとは、accepted Repository state transitionを、その判断に
用いたpersisted Resultへ結ぶRepository recordである。この最小定義はfinal Rust
type、storage schema、legal audit semanticsを採用しない。

`Evaluate／Record／Apply`は観測境界を説明するcandidate vocabularyであり、
三component architectureまたはpublic APIとして確定していない。
