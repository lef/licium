---
Type: REVIEW
Updated: 2026-07-18T00:00:00+09:00
Status: completed
Tags: licium, architecture, review, consistency, adjudication, gpt-5.6
Description: repository-wide Gemini consistency findingsをchronology、scope、Correctionと照合したfollow-up adjudication。
---

# Repository-wide Design Consistency Adjudication

[Original Gemini review](repository-wide-design-consistency-review.md)に対するfollow-up adjudicationである。

## Follow-up Adjudication — 2026-07-18 — GPT-5.6

### Adjudication Scope

この節は上記Gemini reviewを削除、訂正、またはcurrent specificationへ昇格させるものではない。原findingをhistorical review evidenceとして保持したまま、Git chronology、各experimentのscope、append-only Correctionを照合して裁定する。

Review findingは設計上の矛盾そのものではない。以下のdispositionを経て初めて、current designへ反映すべき問題、用語上の問題、false positiveを区別する。

| Finding | Disposition | Current judgment | Follow-up |
| --- | --- | --- | --- |
| 1. Change-ID型継続ID | `scope-qualification-defect` | globalな方針逆転ではない | Evaluation identityとlogical lineage identityのscopeを明記する |
| 2. pure EvaluationとResult write | `boundary-defect` | phase名と副作用境界に実質的な不整合がある | `Evaluate`、optional Result recording、`Apply`を分離して再裁定する |
| 3. Spanner対応 | `false-positive-with-reading-risk` | 実証済みというclaimは既に棄却されている | 本文よりCorrection／unverified noteが優先することを読みやすくする |
| 4. canonical Identity Data | `terminology-defect` | 正本の所在は消失していない | canonical Source／Repository stateとderived Identityを呼び分ける |
| 5. GC lifecycle | `supersession-gap` | 方針転換は実在するが、後続Correctionがcurrent policyを定める | 旧prototype evidenceとcurrent normative policyの関係を索引化する |

### 1. Change-ID型継続ID

Gemini findingのchronologyは逆である。Pair／Tuple PT3 implementation commit `cc28f2e`は2026-07-17T10:59:27+09:00、E61–E66 results commit `e732cdd`は同日20:29:06+09:00である。

対象identity roleも異なる。

- E64が棄却したのは、同じpinsから得られるlogical Evaluation equivalenceへ与える専用の第四永続identityである。
- PT3がcandidateとしたのは、Grant、Selector、Attestation、Profile等についてrevisionを越えてrewrite／supersede／retract／auditを作用させるstable logical lineage IDである。
- PT3は全Pair／Tuple entryへstable IDを要求しておらず、single-revision fixtureのためlineage behavior自体も未証明としている。

したがってglobalな採用方針の逆転ではない。ただし`RESULTS-E61-E66.md`の`Change-ID相当`という非結論はEvaluation identity domainへの限定が弱く、repository全域のstable lineageを棄却したように読める。このreading riskは実在する。

### 2. pure EvaluationとResult write

このfindingは実質的である。

`Evaluate(...) -> ResultGraph`がResult valueを生成することはpure Evaluationと両立する。しかしResult Storeへの永続writeはRepository state transitionとは別種であっても副作用である。現文書は`pure Evaluation`と呼ぶphaseの内部で`result_write_count=1`を認め、`evaluation段階でResultをpersistする`と説明しているため、pureという用語とobserved phase boundaryが一致していない。

候補となる分離は次である。

```text
Evaluate(PinnedInputs, Capabilities) -> ResultGraph
Record(ResultGraph)                  -> optional persisted Result ref
Apply(ResultGraph, EffectRequest)    -> Transition + Decision Observation
```

この裁定は上記三phaseをcurrent contractとして採用するものではない。後続PLANでfixture、既存E66 evidence、ordinary readのno-write requirementを保ったまま最小境界を決める必要がある。

### 3. Spanner対応

current evidenceとの論理矛盾ではない。

`PLAN-E25-E30.md` Correctionは、contractが実際にSpannerへmapできたこと、contention／commit ordering／abort-retry、SQLiteとのbehavioral interchangeability、read-write transactionの必要十分性を明示的に非結論としている。`RESULTS-E25-E30.md`もSQLite、Spanner、pack storageをcandidate physical implementationsとするに留まる。

一方、`repository-kernel-and-backend-contract.*`のinitial本文はSpanner capabilityを利用できると現在形で書き、後段Correctionとunverified capability noteを読まなければ強く見える。問題は未検証claimを実証済みにしたことではなく、append-only Correctionの優先順位が文書横断で見えにくいことである。

### 4. canonical Identity Data

正本の所在は消失していない。`licium-minimal-data-model.md`は`Canonical ID:Value Store`を置き、Directory／LDAP／GraphQL／search indexをそこから再構築するprojectionとしている。

CoreがIdentityをprivileged ontologyとして持たないことと、Identityを構成するauthoritative SourceをRepositoryが保持しないことは同義ではない。Identityはpinned SourceとDefinition／Profile／Contextから得られるselected values and relationsであり得る。

ただし`canonical Identity Data`という語は、生のauthoritative Sourceとderived Identityを混同させる。`canonical Source data`、`authoritative Repository state`、`derived Identity`を区別する用語修正が必要である。

### 5. GC lifecycle

方針転換自体は実在する。

- E31–E35はforgetとphysical GCを分離し、unreachable objectのexplicit sweepをSQLite prototypeで実演した。
- Pair／Tuple＋Epochは、通常operationでcanonical archiveをdelete／prune／reachability sweepせず、verified archiveへのplacement transition後にactive replicaをreleaseする方針へ移った。
- E73はphysical DELETEを要求せず、retention witnessとreclaim eligibilityを扱う。

ただしGemini findingの`loser Rootの物理削除をRepository Kernelの要件として組み込んだ`という要約は強すぎる。E31–E35の中心は`Current ∪ Pins`から到達不能なobjectのGCであり、unresolved conflict loserを積極削除するcurrent policyを確定したわけではない。

current policyは`repository-kernel-and-backend-contract.*` Correction 2および`gc-free-policy-transition-for-review.en.md`に記録されている。残る問題は、旧prototype evidenceとcurrent normative policyを同一文書グラフ上で追跡するsupersession mechanismが不足していることである。

## Follow-up Boundary

このreviewから直接design filesを変更しない。次のdocumentation consistency workは少なくとも以下を分離する。

1. historical experiment evidence。
2. provisional design hypothesis。
3. current normative claim。
4. superseded claimとCorrection。
5. unresolved review findingとadjudicated disposition。

Claim registry、current contract index、構造lintの具体形は別PLANで決める。意味的矛盾を自動判定する仕組みをこのreviewだけから採用しない。
