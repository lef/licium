---
Type: REVIEW
Updated: 2026-07-24T23:00:00+09:00
Status: completed
Tags: licium, documentation, consistency, cold-reader, opus
Description: DESIGN.mdだけを入口にしたfresh cold readerによるD1–D5のauthority-path検証。
---

# Document Consistency Cold-Reader Review

## Review Contract

- Reviewer: fresh Claude Opus 4.6 Thinking session。
- Start node: `docs/DESIGN.md`のみ。
- Allowed navigation: start nodeから到達可能なlinkのみ。
- Excluded: `model/PLAN-DOCUMENT-CONSISTENCY.md`、
  `model/ACCEPTANCE-DOCUMENT-CONSISTENCY.md`、Git history、
  repository-wide search。
- Mode: read-only。reviewerはfileを変更していない。
- Required answer fields: Current answer、Authority、Evidence、
  Historical／scope boundary、Open items。

reviewerは次のlinkを辿った。

1. `docs/evaluation-kernel-experiments-e61-e66.en.md`
2. `docs/repository-kernel-and-backend-contract.en.md`
3. `docs/spanner-backend-capability-mapping.en.md`
4. `docs/licium-minimal-data-model.md`
5. `docs/pair-tuple-gc-free-epoch-conclusion.en.md`
6. `docs/repository-kernel-prototype-e31-e35.en.md`
7. `docs/committed-state-retention-and-runtime-boundaries.en.md`
8. `docs/end-to-end-reference-execution-slice-e67-e72.en.md`
9. `model/RESULTS-E61-E66.md`
10. `model/reviews/README.md`
11. `model/reviews/e73-spark-implementation-audit.md`
12. `docs/gc-free-policy-transition-for-review.en.md`

Git logもrepository-wide searchも必要なかった。

## D1 — Evaluation Identity and Logical Lineage

### Current answer

No。E64は全てのChange-ID-like stable identifierを棄却していない。finite
fixture内でEvaluation logical equivalence専用のdurable IDを必要とするoperationが
なかった。request-occurrence refとpersisted Result refは別のoperationを担う。

### Authority

- `docs/evaluation-kernel-experiments-e61-e66.en.md`の2026-07-24
  Correction。
- `model/RESULTS-E61-E66.md`の同Correction。

### Evidence

E64はsame occurrence／same payloadをduplicate、same occurrence／different pinsを
collision、different occurrences／same pinsをlogical equivalentだが別historical
observationsとして比較した。第四のpersistent identityを要求するfixture operationは
なかった。

### Historical／scope boundary

`Not Supported`はexperiment内でunestablishedという意味であり、
repository-wide rejectionではない。Correctionはinitial textをEvaluation logical
equivalenceへ限定する。

### Open items

stable lineageを必要とするlogical object、lineage／revision／source／operation IDの
関係、encoding、merge semantics。

## D2 — Computation、Persistence、State Effect

### Current answer

Resultの計算はRepository state transitionを意味しない。

1. ordinary readはstate／Result／Observation writes `0/0/0`。
2. effect-targeting Evaluationは`0/1/0`となり、stateまたはObservationより先に
   Resultをpersistできる。
3. accepted EffectだけがResult、State Transition、Decision Observationを結ぶ。
4. Decision Observationはaccepted state transitionを、その判断に用いたpersisted
   Resultへ結ぶRepository recordである。

### Authority

- `docs/evaluation-kernel-experiments-e61-e66.en.md`の2026-07-24
  Correction。
- `model/RESULTS-E61-E66.md`の同Correction。
- `docs/end-to-end-reference-execution-slice-e67-e72.en.md`。

### Evidence

E66はordinary read `0/0/0`、effect-targeting rows `0/1/0`、retry `0/0/0`を
観測した。E69の二ordinary readsはpersistent diff `0`だった。E67–E72はread前後の
complete persistent-content dump一致を確認した。

### Historical／scope boundary

`Evaluate／Record／Apply`はcandidate explanatory namesであり、adopted
three-component architectureまたはpublic APIではない。SQLite tablesもdisposable
reference realizationである。

### Open items

Rust boundary、recording policy、external-effect atomicity、performance、
retention。

## D3 — Spanner Evidence Level

### Current answer

No。real Spanner conformanceは実行されていない。存在するのはofficial vendor
documentationからRepository requirementsへのunverified design-time mappingである。

### Authority

- `docs/spanner-backend-capability-mapping.en.md`のStatusと
  `Claims explicitly not made`。
- `docs/repository-kernel-and-backend-contract.en.md`。

### Evidence

mapping自身がexperimentまたはadapter conformance runではなく、fixture output、
evaluation count、negative count、Exit Gateを持たないと明記する。E25–E35はSQLiteと
disposable layoutsを実行し、Spanner adapterを実行していない。

### Historical／scope boundary

vendor capabilitiesが`appears sufficient; unverified`であることと、actual adapter
conformanceを区別する。Spanner固有capability differenceは想定されるが未検証である。

### Open items

adapter schema、retry／abort behavior、knowledge-cut mapping、conformance fixture、
cost、multi-region behavior。

## D4 — Authoritative Source and Derived Identity

### Current answer

authoritative inputはcomplete Repository state／Rootのpinned knowledge cut内の
Source dataにある。

```text
authoritative Source data at a pinned knowledge cut
    -> complete Repository state / Root
    -> pinned Definition / Profile / Context evaluation
    -> derived Identity values and relations
    -> optional materialized projection
```

Directory、LDAP、GraphQL、search indexはrebuildable projectionsである。
`authoritative`は一つのeternal canonical versionを意味しない。

### Authority

- `docs/DESIGN.md`のCurrent Terminology。
- `docs/licium-minimal-data-model.md`の2026-07-24 Correction。
- `docs/committed-state-retention-and-runtime-boundaries.en.md`。

### Evidence

E61はknowledge cut内のtransitive Source closureをpinした。E67–E72はPair ingest、
complete Root、Publication、Evaluation、View、replayを接続した。Minimal Data
ModelとCommitted State文書はDirectory等をrebuildable projectionとして区別する。

### Historical／scope boundary

historicalな`canonical identity data`は曖昧だった。current term chainはその語を
限定するdocumentation vocabularyであり、fixture-proven unique ontologyまたは
final Rust APIではない。

### Open items

Source taxonomy、Definition／Profile／Context semantics、Root trust／encoding、
derived Identity persistent ID requirements。

## D5 — GC、Retention、Reclaim

### Current answer

current normal canonical operationはGC-freeであり、canonical archive delete、
prune、reachability sweepを要求しない。verified `ArchiveReceipt`後のactive-replica
releaseはplacement transitionであってcanonical-history deletionではない。

E31–E35はforget、backup recovery、reachability mark、physical sweepのmechanism
feasibility evidenceであり、current mandatory policyではない。後続workがpolicyを
意図的に狭めた。

```text
E31–E35 mechanism feasibility
    -> Pair/Tuple + Epoch intentional policy narrowing
    -> canonical GC-free normal operation
    -> E73 exploratory witness-first reclaim work, incomplete
```

E73にはpositive prototypeがあるが、`RESULTS-E73.md`と`EXIT-AUDIT-E73.md`は存在せず、
Acceptance completionは確立していない。

### Authority

- `docs/repository-kernel-and-backend-contract.en.md`のCorrection 2。
- `docs/pair-tuple-gc-free-epoch-conclusion.en.md`。
- `docs/repository-kernel-prototype-e31-e35.en.md`の2026-07-24 Correction。
- E73 statusのcorroborating reviewとして
  `model/reviews/e73-spark-implementation-audit.md`。

### Evidence

Epoch lifecycleはSeal、archive verification、Continuation、active replica release、
Restoreを分ける。Pair/Tuple＋Epoch conclusionはcanonical archiveにdelete／prune／
reachability sweepを要求しない。E73 auditはpositive evaluationsとregressionを
確認した一方、negative controls、Source Requirements、non-circular derivation、
Results、Exit Auditを未達とした。

### Historical／scope boundary

E31–E35のmechanism evidenceは削除または反証されていない。current policyへの
scope narrowingと区別する。`docs/gc-free-policy-transition-for-review.en.md`は
historical explanationでありnormative authorityではない。

### Open items

archive capacity／durability、legal erase／destructive protocol、witness derivation、
reader safety、distributed reclaim、E73 Acceptance completion。

## Narrow Citation Correction

initial reviewer responseはE73 auditのterminal markerを
`FINAL_AUDIT_CHANGES_REQUESTED`と転記した。確認依頼に対しreviewerは、正確なmarkerが
次であると訂正した。

```text
FINAL_AUDIT_CHANGES_REQUIRED_E73_SPARK_IMPLEMENTATION
```

reviewerは、これはcitation precision errorでありD5 conclusionおよび最終verdictを
変更しないと明記した。

## Verdict

- D1–D5の全てを`docs/DESIGN.md`から到達可能なauthorityとevidenceで回答できた。
- Git logとrepository-wide searchは不要だった。
- excluded PLAN／Acceptanceは読まなかった。
- reviewはE73 auditをcorroborating evidenceとして扱い、current authorityには
  昇格させなかった。

COLD_READER_ACCEPTED
