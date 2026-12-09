---
Type: PLAN
Updated: 2026-07-17T15:30:00+09:00
Status: draft
Tags: licium, model, rust, type-safety, backend, tdd, e36, e37, e38, e39, e40
Description: Rust crate作成前に、Repository Kernelの型境界とruntime validationを独立review可能にするE36–E40計画。
---

# E36–E40 Rust Type Boundary Plan

## Goal

E31–E35で得た状態遷移をRustの型へどう写すかを、ORM／physical schema／canonical bytesへ先回りせず固定する。現段階ではRust source、Cargo workspace、ORM schemaを作らない。まずcompile-time、runtime validation、backend responsibilityの境界をrejectableなcontractにする。

## Questions

### E36 — Identity-domain separation

`ObjectId`、`RootId`、`ScopeId`、`AttemptId`、`OccurrenceId`、`PinName`のどれが交換不能なnewtypeを必要とするか。storage keyやUUID representationをsemantic domainへ昇格させないか。

### E37 — Decoded versus validated values

backend rows／bytesをdecodeしただけの値と、semantic invariantsを満たす値をどこで分けるか。untrusted storage failureをpanicではなくtyped errorにできるか。

### E38 — Root completion capability

`RootDraft`から`CompleteRoot`への唯一の遷移に、inventory completenessとdependency availabilityを置けるか。compile-timeで守れる「publish method不在」とruntimeでしか守れない「snapshot内に全memberが存在」を混同しないか。

### E39 — Audited publication

complete proposal、unpublished state、conditional publication resultをどの型で分けるか。同一`AttemptId` replayの意味を決めない限りAPI shapeを固定しないか。

### E40 — Audited collection and backend adapters

`GcCandidates`から`AuditedSweepPlan`を経ないphysical deletionをAPI上困難にできるか。normalized SQLite、packed SQLite、KVS、SpannerをORM entity共通化せずconformance contractへ載せられるか。

## Method

1. 各Eについてcandidate types、forbidden constructions、runtime preconditions、typed errorsを表にする。
2. compile-time guaranteeとruntime guaranteeを必ず別欄にする。
3. jjの型利用をpositive comparison、runtime assertionsをboundary comparisonとして使う。
4. ORM-generated entity、protobuf message、SQL rowをdomain typeとして提案した案はrejectする。
5. Fresh independent reviewが型の過剰設計、false proof、backend leakage、巨大traitを指摘する。
6. Review accepted後に初めてRust compile-fail／runtime testsのAcceptanceを作る。

## Required artifact before Rust

各Eは少なくとも次のmatrixを持つ。

| Item | Required content |
|---|---|
| Domain value | Coreが扱う意味 |
| Invalid construction | API上禁止したい組合せ |
| Compile-time boundary | newtype、enum、ownership、visibilityで守るもの |
| Runtime boundary | backend lookup／transaction／validationで守るもの |
| Storage representation | Core contractに含めないphysical detail |
| Failure result | panicでなくcallerへ返すtyped failure |
| Counterexample | 誤った型設計が通してしまう最小case |

## Candidate counterexamples

- `RootId`を`ObjectId`引数へ渡せる。
- `Bare`に`OccurrenceId`が存在する、または`Retraction`がValueを持つ。
- decode済みだがmissing memberを持つRootをpublishできる。
- stale expectedをboolean falseだけで返しactual Rootを失う。
- provenance edgeをdependency closureへ渡せる。
- audit insert前にbackend deleteを呼べる。
- normalized row entityをpacked／KVSにも共通domain objectとして強制する。
- backend transaction外でvalidated snapshot tokenを再利用できる。

## Exit gate for planning phase

- E36–E40 matrixが全て埋まる。
- jj comparisonとLicium固有差分が明示される。
- compile-time／runtime claimsにfalse proofがない。
- ORM／protobuf／SQL schemaがCore modelを支配しない。
- canonical bytes、hash、UUID choiceを未決のまま進められる。
- Fresh independent reviewがacceptedになる。
- ここまでRust／Cargo filesは0のまま。

## After acceptance

次batchで初めて最小Rust workspaceを作る。その最初のtestsはruntime happy pathではなく、誤ったID domain、RootDraft publication、unaudited sweepがcompileしないことを確かめるcompile-fail testsと、untrusted decoded inputがtyped errorになるruntime testsを候補とする。

## Execution-order correction — 2026-07-17T07:18:25+09:00

本plan作成後の議論により、Rust boundaryを確定する前に二つの最大論点を検証する必要が生じた。

1. canonical coreを`(ID, Value)` Pairに保つか、`(Entity, Attribute, Value)` Tupleをfirst-classにするか。
2. physical collectionをCoreへ導入せず、sealed Epoch、complete checkpoint、immutable archiveにより通常運用をGC-freeにできるか。

したがって、本planの実行は[Pair／Tuple and GC-Free Epoch Experiment Plan](PLAN-PAIR-TUPLE-EPOCH.md)のPT5およびER4完了までdeferする。E36–E40というidentifierは履歴上維持するが、実行順を意味しない。

特にE40の`GcCandidates`、`AuditedSweepPlan`、physical deletionは現在のprimary hypothesisではない。削除せず、当時のcandidateとして保持する。新しいprimary hypothesisはcanonical delete APIを持たず、active storageをEpoch rotationで切り替え、古いcanonical dataをimmutable archiveへ保持することである。

Pair／TupleのdecisionはE36のnewtype境界、E37のdecoded value、E38のRoot completenessを変える。GC-free Epoch decisionはE40の存在そのものを変える。よって先にRust typeを固定してはならない。

## Execution-order Correction 2 — 2026-07-17T15:18:00+09:00

前Correctionが待機条件としたPT5とER4は完了した。旧記述を削除せず、次をauthoritative inputとしてE36–E40 planningを再開できる。

```text
PT5: C1 provisional
     opaque Pair Repository Kernel
     typed Tuple-like Identity assertion contract

ER1–ER4: GC-free normal operation supported by cheap fixtures
         complete checkpoint + immutable archive + Continuation
         verified active-replica release
         late operation rebase/conflict
         manifest-verified restore
```

### E36 correction

`ObjectId`だけでなく、少なくとも次のdomainsを交換不能candidateとして比較する。

```text
EntityId
StorageObjectId
StableLineageId
RevisionObjectId
OperationId
SourceSupportId
RootId
EpochId
ScopeId
PublicationAttemptId
```

全entryへ`StableLineageId`を要求しない。Selector、Grant、Attestation、Profile等、rewrite／supersede／retract／auditがlogical lineageへ作用する境界だけを対象にする。

### E37 correction

`OpaqueBytes -> DecodedObject -> ValidatedObject`を分離する。validated semantic objectはScalar、EntityRef、Assertion、Attestation、ContextSelector、Grant等のsum type candidateであり、universal SQL rowまたはORM entityではない。

### E38 correction

`RootDraft -> CompleteRoot`に加え、Epoch boundaryへ次のcapabilitiesを比較する。

```text
CompleteCheckpoint
VerifiedArchive
Continuation
ArchivedRootAvailability
RestoredRoot
```

`RestoredRoot`は`PublishedRoot`ではない。restoreからCurrent publicationへの暗黙conversionを禁止する。

### E39 correction

publication resultとlate-operation resultを別enumsにする。late operationは少なくとも`Rebased`、`Conflict`、`AlreadyApplied`、typed failureを区別し、source Epochとbase Root provenanceを失わない。

### E40 correction

旧`GcCandidates -> AuditedSweepPlan`はhistorical candidateとして残すが、primary designではない。新しいprimary boundaryは次である。

```text
SealEpoch(CompleteRoot) -> EpochSeal
VerifyArchive(EpochSeal, ArchiveCandidate) -> VerifiedArchive
Continue(VerifiedArchive, CompleteCheckpoint) -> Continuation
ReleaseActiveReplica(VerifiedArchive, ActiveEpochReplica) -> EpochReplicaRelease
Restore(VerifiedArchive, RootId) -> RestoredRoot
```

canonical delete API、archive prune、reachability sweepをinitial Core traitへ置かない。active replica releaseは`VerifiedArchive` capabilityなしに構築できない候補とする。legal erasureまたは有限archive容量が将来canonical deletionを要求する場合は、通常operationと別のexplicit destructive protocolとして新Acceptanceを必要とする。

E36–E40 planning phaseはunblockedになったが、Rust source作成はまだ許可しない。まず本correctionを入力にrequired matrices、counterexamples、compile-time／runtime boundariesを完成させる。

## References

- [Rust type-safety design](../docs/rust-type-safety-and-backend-boundary.ja.md)
- [Pair／Tuple and GC-Free Epoch Plan](PLAN-PAIR-TUPLE-EPOCH.md)
- [E31–E35 Results](RESULTS-E31-E35.md)
- [E31–E35 Exit Audit](EXIT-AUDIT-E31-E35.md)
- [Repository Kernel and Backend Contract](../docs/repository-kernel-and-backend-contract.ja.md)
