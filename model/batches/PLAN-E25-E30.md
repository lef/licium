---
Type: PLAN
Updated: 2026-07-16T15:25:00+09:00
Status: draft
Tags: licium, model, repository, root, publication, backend, sqlite, spanner
Description: canonical bytesを固定せず、Repository Kernelのlogical contractとphysical backend layoutの分離を検証するE25–E30計画。
---

# E25–E30 Repository Kernel and Backend Contract Plan

## Goal

E19–E24が支持した小さいdistributed association repositoryを、Git／jj全体へ膨張させずにobservable contractとして記述する。canonical semanticsをcanonical bytes／canonical Root identityから分離し、SQLite型normalized layoutとpack型layoutが同じlogical resultsを返せる候補を安価に検証する。

本batchはSpannerを実行しない。Spannerのtransaction capabilityを利用できるcontractを設計するが、Cloud環境、latency、schema tuning、actual multi-region behaviorは後続adapter conformanceの対象とする。

## Questions decided before fixtures

```text
Q1  bare associationとoccurrence-bearing associationを同じrepositoryで保持できるか
Q2  Rootのfull manifestとdelta/checkpointをsemantic-equivalentにできるか
Q3  opaque Root handle equalityとresolved state equalityを分離できるか
Q4  retryとimmutable-ID collisionを同じdedup処理にしないで済むか
Q5  competing publicationで一Currentだけを進め、loser Rootを保持できるか
Q6  physical layout差を隠し、missing dependencyでfail closedできるか
```

## Non-goals

- canonical binary format、hash、signatureを選ぶ。
- UUIDv7をfact、occurrence、delivery、Rootのいずれかへ固定する。
- content-derived Rootを採用する。
- actual Spanner instanceまたはnetwork partitionを試験する。
- CRDT、leaderless master-master、unbounded convergenceを証明する。
- pack format、Merkle tree、compression、encryptionを設計する。
- retention、forget、GCを実装する。

## Model vocabulary

fixtureは次のlogical relationsを必要なものだけ使用する。これはRust APIまたはwire schemaの確定ではない。

```text
Bare(id, value)
Occurrence(occurrence_id, id, value)
Retract(target_occurrence_id)

RootParent(root, parent)
RootMember(root, member_kind, member_key)
Current(scope, root)

Object(object_id, opaque_payload_label)
```

`member_key`はfixture tokenでありcanonical bytesではない。storage row／pack identityは別fixture relationへ置き、semantic occurrence identityとして解釈しない。

## Method classes

```text
Demonstration
    schema／queryから必然となる情報保持または損失

Comparison
    二候補を並置し採用を決めない

Finite conformance check
    固定traceが事前contractへ一致するか

Falsifiable behavioral test
    completeness、collision、publication resultがexpectedから外れ得る

Negative control
    意図的corruptionがinner status 1と固有markerを出すか
```

## Tool and publication boundary

`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`のみを使う。Python、Perl、Ruby、Node、Rust、実hash、network、thread、wall-clockを使わない。

- `LC_ALL=C`と全relationの明示的`ORDER BY`。
- SQLite `rowid`、insertion order、dynamic type coercionを意味論にしない。
- packed layoutはSQL tableで物理indirectionをmodel化するだけで、real pack formatとは呼ばない。
- Spanner capability mappingはofficial docsとcontract comparisonであり、Spanner testとは呼ばない。
- public repository operationを行わない。

## Recording and review workflow

1. Design hypothesisと本PLANをfixtureなしでcommitする。
2. Fresh Opus processがPLANをread-only critical reviewし、専用CS-MD reviewへ全文保存する。
3. 全findingの採否と理由をRevision Recordへappendする。
4. Acceptanceと逐語expected TSVをsource／manifest／evaluator前に固定する。
5. Fresh Opusがexpectedをsourceなしでhand-deriveし、circularityと欠落counterexampleを評価する。
6. 各EをRED、GREEN、negative、REFACTORで個別commitする。
7. full regression、fresh final countersign、Exit Audit、private pushを行う。

terminal outputだけを記録にせず、prediction、actual、status、failure、correction、commit IDをTDD LedgerとWORKLOGへappendする。

## Dependency order

```text
E25 conditional semantic identity
 ├─> E26 Root materialization equivalence
 └─> E30 physical layout independence

E26 Root state
 ├─> E27 handle versus state equivalence
 └─> E29 conditional publication

E28 immutable put contract
 └─> E29 retry-safe publication trace

E30 completeness
 └─> later retention / GC plan
```

## E25: Conditional Semantic Identity

### Question

全factへsemantic IDを与えず、bare associationと独立retract可能なoccurrenceを一つのnormalized stateに共存させられるか。physical row／object identityが変わってもsemantic multiplicityを増やさずに済むか。

### Fixture shape

- bare `alice -> locale:ja`を一件。
- `occ-a`と`occ-b`が同じ`alice -> role:operator`を独立に保持。
- `retract(occ-a)`。
- 同じbare associationを二つのstorage row IDsで表すlayout migration case。

### Predictions

- normalized bare relationはlocale一件。
- occurrence relationはrole二件、active occurrenceは`occ-b`一件。
- storage row IDが二つでもbare semantic pairは一件。
- storage identityをoccurrence identityへ昇格するbroken evaluatorはbare pairを二occurrencesとして出す。

### Required evidence

normalized bare、occurrences、active occurrences、storage-to-semantic projection、固有negative mismatch。

### Rejectable overclaims

- occurrence IDは不要である。
- 全associationにoccurrence IDが必要である。
- storage IDとsemantic IDを統一できる。

## E26: Full Manifest Versus Delta／Checkpoint

### Question

同じRoot stateをfull manifestとparent delta／checkpointの二physical representationsから同じnormalized relationsへresolveできるか。

### Fixture shape

```text
r0: bare locale:ja
r1 parent r0: add occ-a role:operator
r2 parent r1: add retract occ-a, add occ-b role:operator
```

full layoutはr2の全factsを列挙する。delta layoutはr0 checkpointとr1／r2 additionsを辿る。retractは物理削除でなくfactとして残す。

### Predictions

- full／deltaのnormalized facts、active View、parent ancestryが一致。
- delta resolverがparentを一段だけ読むbroken evaluatorはr0 factを失う。
- equalityはsemantic relation equalityでありbyte equalityではない。

### Required evidence

layout別resolved facts、symmetric difference count、active View、missing-ancestor negative。

### Rejectable overclaims

- delta layoutを採用した。
- checkpoint intervalを決めた。
- RootはMerkle treeである。

## E27: Root Handle Equality Is Not State Equality

### Question

異なるopaque Roots `ra`と`rb`が同じnormalized factsへresolveする場合、state-equivalentだがhandle-distinctとして表現できるか。handle bytesだけで一方を捨てる、またはstate equalityだけでancestryを同一視する誤りを検出できるか。

### Fixture shape

- `ra`と`rb`は異なるparent／delivery provenanceを持つ。
- resolved semantic factsは同じ。
- `rc`は一fact異なる。
- content-derived IDやstate fingerprintは生成せず、resolved relationの双方向`EXCEPT`だけでstate差を数える。

### Predictions

- `ra == rb` handle comparisonはfalse、state symmetric differenceは0。
- `ra`対`rc`は差1以上。
- state-equivalent Rootsのprovenance／parent rowsは双方残る。
- handle equalityだけでsemantic equivalenceを判定するnegativeは`ra/rb`をdifferent-stateと誤る。

### Rejectable overclaims

- 同一stateは同一Root IDを持つべきである。
- content addressingを採用した。
- state equalityならRoot provenanceを消せる。

## E28: Immutable Put Retry Versus Collision

### Question

同じobject ID／同じopaque payload labelのretryをno-opとして扱い、同じID／異なるpayload labelをcollisionとして拒否できるか。

### Fixture shape

- `object-a/payload-a`を二receipts。
- `object-b/payload-b`を一receipt。
- collision traceは`object-c/payload-c1`後に`object-c/payload-c2`。
- transaction retryは同じreceiptの再実行として表す。

### Predictions

- accepted objectsはa／b各一件。
- retry resultは`already-present-same`でstate不変。
- collision resultは`id-payload-mismatch`で既存objectを上書きしない。
- last-write-wins broken evaluatorはcollisionを隠す。

### Boundary

E19 delivery observationをbackend `PutObject` contractへ鋭利化する。payload labelはhashではなくrepresentation-given tokenである。

## E29: Conditional Publication With Competing Roots

### Question

二writersが同じexpected Rootから異なるcomplete Rootsを提案したとき、一Currentだけを進め、loser proposalとfactsを失わず、retryを冪等に分類できるか。

### Fixture shape

```text
Current(scope-main) = r0
writer-a: Publish(r0 -> ra)
writer-b: Publish(r0 -> rb)
writer-a retry: Publish(r0 -> ra)
```

fixtureはa-firstとb-firstの二serializationsを持つ。DB schedulingや実concurrencyはmodel化しない。

### Predictions

- 各serializationで最初のproposalだけが`Published`、次は`StaleExpected(actual)`。
- first publisherのretryは`AlreadyCurrent`または明示的equivalent resultとなり、二回目の作用を生まない。
- `ra`と`rb`および両factsはproposal repositoryに残る。
- unconditional last-writer-wins negativeはloser／stale diagnosticを失う。

### Spanner／SQLite mapping question

observable contractがSQLiteのshort transactionとSpanner read-write transactionの双方へ写像可能かをtableで比較する。実Spanner executionのevidenceとはしない。

## E30: Layout Independence and Complete-or-Unavailable

### Question

同じRootをnormalized rows layoutとpack-indirection layoutから同じlogical resultへresolveし、依存objectが欠けたlayoutではpartial rowsでなく`Unavailable`を返せるか。

### Fixture shape

- normalized layoutはfactsを直接rootへ関連づける。
- packed layoutは`pack-a`とordinalを経由して同じfactsへ関連づける。
- storage IDsとordinalsは両layoutで異なる。
- corrupt packed caseはRootが要求する一memberを欠く。

### Predictions

- complete layoutsのnormalized relationとresult envelopeは一致。
- physical IDs／row countsは一致する必要がない。
- corrupt layoutは0 semantic rows + `unavailable/missing-member` diagnosticを返す。
- partial-success broken evaluatorは一部rowsを`complete`として返してnegative mismatchになる。

### Rejectable overclaims

- real pack backendを検証した。
- SQLiteとSpannerの性能互換性を示した。
- missing dependencyをnetwork failureと同一視した。

## Cross-batch exit gates

```text
pre-E25 main evaluations: 154
legacy cases: 3
standalone pre-E25 self-test scripts: 20
state-contract checks: 4
E19-E24 distributed suite: 6 targeted + 8 negative identities
CS-MD: 0 MUST errors
git diff --check: clean
```

E25–E30のmanifest rows、negative count、expected totalはAcceptance authoring時にhand-derivedして固定する。PLAN draftでは数を先に約束しない。

## Revision record

### 2026-07-16T15:25:00+09:00 — Draft

E19–E24結果とRepository Kernel design hypothesisから初版を作成した。fixture、manifest、expected、evaluator、self-testは存在しない。次はfresh Opus plan reviewである。

## References

- [Repository Kernel design](../docs/repository-kernel-and-backend-contract.ja.md)
- [E19–E24 Results](RESULTS-E19-E24.md)
- [E19–E24 Exit Audit](EXIT-AUDIT-E19-E24.md)
- [E16–E18 Results](RESULTS-E16-E18.md)

## Revision 1 — 2026-07-16T16:40:00+09:00 — Independent review corrections

Authoritative review: [E25–E30 Independent Plan Review](reviews/e25-e30-plan-review.md)、commit `81b5ae5c`。Verdict `VALID AFTER CHANGES`。以下は元のdraftを削除せずsupersedeするauthoritative correctionである。全blocking、required、optional findingsを採用する。

### R1.1 Layer vocabulary and typed Root inventory

fixture relationは次のlayer tagsを持つ。fixture columnが存在するだけでCore primitiveへ採用しない。

```text
[SC] Semantic Core
    Bare(id, value)
    Occurrence(occurrence_id, id, value)
    Retract(target_occurrence_id)

[RK] Repository Kernel
    RootBare(root, id, value)
    RootOccurrence(root, occurrence_id)
    RootRetraction(root, target_occurrence_id)
    RootParent(root, parent)
    Current(scope, root)
    Object(object_id, exact_representation_label)
    Proposal(trace, step, writer, expected_root, new_root)

[PO] Physical Observation
    StorageBare(layout, storage_row_id, id, value)
    StoredObject(layout, object_id, exact_representation_label)
    PackMember(layout, pack_id, ordinal, member_kind, occurrence_id, id, value)

[RO] Result Observation
    Result(case_id, operation, status, actual_root, detail_kind, detail_key)
    Diagnostic(case_id, code, member_kind, occurrence_id, id, value)
```

元のgeneric `RootMember(root,member_kind,member_key)`はsupersededする。bare factへuniversal scalar identityを導入しない。Root inventoryはtyped relationsであり、bare membershipは`(id,value)` tuple equality、occurrenceは`occurrence_id`、retractは`target_occurrence_id`で表す。tupleをcanonical bytesへencodingする方法はsurfaceされた未決事項であり、回避または決定したとは書かない。

### R1.2 Static harness and evidence boundary

本harnessは一回のin-memory SQLでfixture traceを評価する。parent traversal、proposal order、layout indirection、retry stepは実時間、transaction contention、process schedulingではなくfixture columnsで符号化される。

E26のset-union、E27のhandle inequality／state equality、E29のwinner classification、E30のlayout equalityは主にDemonstration／true-by-constructionである。falsifiable weightは、first-parent loss、provenance collapse、loser deletion、missing inventory、partial-completeなどのnegative controlsと、非空preservation countsに置く。GREENだけからdistributed behaviorを推論しない。

### R1.3 Corrected dependency order

```text
E25 conditional semantic identity
  -> E26 typed Root inventory and merge-DAG resolution
       -> E27 handle versus state equivalence
       -> E29 competing-root result classification
       -> E30 physical indirection and completeness

E19 delivery collision + E14 storage rotation
  -> E28 exact representation versus semantic projection
       -> E29 retry-safe object preconditions
```

E30はE25だけでなくE26のRoot inventory／resolutionへ依存する。

### R1.4 E25 corrected contract

Method class: Demonstration、Finite conformance check、Negative control。

元fixtureへ次を追加する。

- `RootBare(r1, alice, locale:ja)`。
- `RootOccurrence(r1, occ-a)`と`RootOccurrence(r1, occ-b)`。
- `RootRetraction(r1, occ-a)`。
- physical storage rowsはbare tupleを二IDsで保持するが、Root inventoryのbare rowは一tuple。

Required non-vacuity:

```text
normalized bare: 1
occurrences: 2
active occurrences: 1 (occ-b)
storage bare rows: 2
semantic bare pairs: 1
RootBare rows: 1
RootOccurrence rows: 2
RootRetraction rows: 1
```

negativeはstorage row IDsをsemantic occurrencesへ昇格してbare pairを二occurrencesとして出す。E25の新規deltaはbare／occurrence／retract／typed Root inventoryの共存である。storage identityとlogical identityの分離自体はE14、dedup non-collapseはE10で既に支持されている。

Rejectable overclaims:

- bare factはidentityを一切必要としない。正しくはoccurrence identityを必須とせず、Root membershipはtuple equalityを用いる。
- E25がstorage identity分離を初めて示した。
- tuple equalityのcanonical binary encodingを決めた。

### R1.5 E26 corrected merge-DAG fixture

Method class: Demonstration、Finite conformance check、Negative control。

linear fixtureをdiamondへsupersedeする。

```text
r0: bare alice -> locale:ja
ra parent r0: add occ-a alice -> role:operator
rb parent r0: add occ-b alice -> role:operator
rm parents ra, rb: add retract(occ-a)
```

full manifestはactive snapshotではなく、tombstonesを含むmaterialized ancestor-fact closureである。full／delta equalityはset unionから定義的に生じる。Acceptance reviewerはfullとdeltaのexpectedを一方から他方へcopyせず、このfixture textから独立にhand-deriveして記録する。

Required evidence:

- full／deltaごとのtyped inventoryとresolved facts。
- bidirectional symmetric difference 0。
- shared ancestor `r0`のbare factがexactly 1。
- parents of `rm`が`ra`,`rb`の二rows。
- active Viewは`occ-b`だけ。
- first-parent-only resolverが片方のoccurrenceを失うnegative。
- one-level resolverが`r0` bare factを失うnegative。

Rejectable overclaimsへ次を追加する。

- full manifestはactive state snapshotである。
- checkpoint interval／policy／rebuildをmodel化した。
- arbitrary merge DAG resolutionを証明した。

### R1.6 E27 corrected controls

Method class: Demonstration、Comparison、Negative control。

Required evidence:

- handle equality matrix: `ra/rb = false`。
- bidirectional state difference: `ra/rb = 0`、`ra/rc >= 1`。
- Rootごとのparent／provenance rows countをannotationでなくrelationから集計。
- state-equivalent `ra`／`rb`双方がresultへ残る。

negative identitiesは二本とする。

1. handle equalityだけでstate equalityを判定し、`ra/rb`をdifferent-stateと誤る。
2. state difference 0だけでRootsをcollapseし、片方のparent／provenance rowsを失う。

E27 positive equalityはfixture-givenであり、content addressingを決めない。state equivalenceからRoot provenance deletionを導かない。

### R1.7 E28 corrected delta over E19

Method class: Comparison、Finite conformance check、Negative control。

E28はE19のdelivery collisionを再実演するのではなく、exact immutable representation equalityとsemantic projection equalityの交差を扱う。

```text
object-a / encoding-v1 -> semantic facts S
retry object-a / encoding-v1 -> same exact representation
object-a / encoding-v2 -> different exact representation, same semantic facts S
object-a2 / encoding-v2 -> different object ID, same semantic facts S
object-c / encoding-c -> different semantic facts T
```

candidate contract:

- same object ID／same exact representationは`already-present-same`。
- same object ID／different exact representationは、semantic projectionが同じでも`id-representation-mismatch`。既存objectを上書きしない。
- different object IDs／different representationsは双方を保持でき、semantic projection Sは一normalized relationになり得る。

Required evidence:

- receiptごとのresult envelope。
- accepted immutable objects。
- exact representation collision diagnostic。
- object-aとobject-a2のsemantic symmetric difference 0。
- LWWがexisting representationを上書きするnegative。
- semantic equalityだけでobject-a／object-a2を同一storage objectへcollapseするnegative。

Rejectable overclaims:

- E28はE19と同じcollision observationを新規発見した。
- immutable put collision detectionにstable exact-representation comparisonが不要である。
- exact representation labelがhash、canonical bytes、collision-free identityである。
- semantic equalityなら同じimmutable object IDを再利用できる。

### R1.8 E29 exact two-variant trace

Method class: Demonstration、Finite result-classification check、Negative control。

E29はconcurrency／CAS executionではない。fixture-given orderに対し、`Published | StaleExpected(actual)` classificationとloser retentionを表現できるかを扱う。`AlreadyCurrent`を採用せず、publicationはeffect-idempotentだがresult-idempotentではない。

Exact traces:

```text
a-first:
  1 a Publish(r0 -> ra) -> Published(ra)
  2 b Publish(r0 -> rb) -> StaleExpected(ra)
  3 a retry(r0 -> ra)   -> StaleExpected(ra)
  4 b retry(r0 -> rb)   -> StaleExpected(ra)

b-first:
  1 b Publish(r0 -> rb) -> Published(rb)
  2 a Publish(r0 -> ra) -> StaleExpected(rb)
  3 b retry(r0 -> rb)   -> StaleExpected(rb)
  4 a retry(r0 -> ra)   -> StaleExpected(rb)
```

Required evidence:

- exact ordered result rows per trace。
- final Current per trace。
- both proposal Roots and their facts remain retained regardless of winner。
- retry causes no second Current transition。
- unconditional LWW negative loses stale diagnostics。
- winner-only storage negative deletes loser Root／facts。

Rejectable overclaims:

- E29 tested concurrency、contention、transaction atomicity、database CAS。
- E29 extended E18 atomicity to multiple writers。
- retry is result-idempotent。
- a fixture-given winner proves multi-writer safety。

元のSpanner／SQLite mapping subsectionはexperimentから除外し、[unverified Spanner capability note](../docs/spanner-backend-capability-mapping.ja.md)へ移した。manifest、negative、Exit countsへ含めない。

### R1.9 E30 pinned inventory and non-vacuity

Method class: Demonstration、Finite conformance check、Falsifiable behavioral test、Negative control。

E30のRoot inventoryはR1.1のtyped relationsである。complete caseはrequired 3／present 3。corrupt packed caseはrequired 3／present 2／missing 1とする。少なくとも二membersがpresentなのでpartial successがlive counterexampleになる。

missing memberは`RootOccurrence(root, occ-b)`と固定し、diagnosticはgeneric scalar keyでなくtyped columnsを返す。

```text
status: unavailable
code: missing-member
member_kind: occurrence
occurrence_id: occ-b
id/value: empty
semantic rows: exactly 0
diagnostic rows: exactly 1
```

completenessはtyped required inventoryがpresent physical projectionsのsubsetであることから導出する。normalized／packed complete layoutsのlogical equalityはauthoringからtrue-by-constructionであり、observable weightはinventory counts、missing-member、partial-complete negativeに置く。

Required evidence:

- layoutごとのphysical IDs／row counts。
- complete layoutsのnormalized relationとdifference 0。
- required／present／missing counts。
- complete-or-unavailable result envelope。
- partial rowsを`complete`として返すnegative。
- missing memberをempty Rootと混同するnegative。

Rejectable overclaims:

- real pack backend、compression、encodingを検証した。
- Root handleがphysical layout changeを跨ぐことを証明した。
- SQLite／Spanner performanceまたはbehavioral interchangeabilityを示した。

### R1.10 Review and Exit gates

Acceptanceは全manifest rows／negative identities／new totalを独立にrecountし、arithmeticとmanifest labelsを照合する。expected reviewはsource／evaluatorを読まずfixture constraintsから全rowsをhand-deriveし、E26の二layoutsを互いからderiveしない。

本batchのlegitimate payloads `locale:ja`、`role:operator`、representation labelsはSelection Exclusion violationではない。新しいmust-not-leak sentinelは現時点で導入しない。既存E4 exclusion self-testを回帰する。後からsentinelを導入する場合はAcceptance前にValue bytesを固定する。

Spanner noteのdowngradeは次である。

- contractが実際にSpannerへmapできたとは主張しない。
- contention、commit ordering、abort／retry loops、limits、latencyを検証していない。
- SQLiteとSpannerがbehaviorally interchangeableとは主張しない。
- read-write transactionの必要十分性を主張しない。
- schema、index、multi-region behaviorを決めない。

### R1.11 Optional findings adopted

F-E25b/c、F-E27b、F-E30b、F-D3を全て採用した。E9 result-envelope precedentを再利用し、E28／E29／E30 status tokensを`[RO] Result`／`Diagnostic` relationsへ統一する。各worklogへ修正前predictionを残してCorrectionをappendする。
