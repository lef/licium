---
Type: PLAN
Updated: 2026-07-16T03:30:00+09:00
Status: draft
Tags: licium, model, experiment, sqlite, posix, content-addressing, snapshot, dedup, gc, history
Description: Value bytes、association、snapshot root、retained historyの境界をE10–E15のcheap semantic experimentsとして事前定義する。
---

# Cheap Semantic Experiments E10–E15

## Goal

E1–E9と二つのdesign reviewから得た次の仮説を、SQLiteとPOSIX toolsによる破棄可能な模型で検証する。

> Value bytesの物理的一意化、意味を持つassociation、pinned snapshot、retained operation historyは別の層である。

このbatchの目的は、content-addressed storage、Merkle tree、canonical serialization、暗号方式、operation DAG、CRDT、製品schemaを採用することではない。どの情報を一意化またはGCすると、associationの区別、checkpoint復元、tenant境界、key rotation後の参照、unpinnedな過去の再構築が失われるかを、固定fixtureで可視化する。

構成的に必ず得られる情報損失は`Demonstration`、候補表現の差は`Comparison`、壊れたevaluatorをharnessが固定markerで検出する項目だけを`Falsifiable negative control`と呼ぶ。実験のGREEN出力だけをもって仮説を反証済みとは呼ばない。

## Authoritative Inputs

- [Content-addressed State and History Evaluation](reviews/content-addressed-state-and-history-evaluation.md)
- [Operation and History Evaluation](reviews/operation-history-design-evaluation.md)
- [E6–E9 Exit Audit](EXIT-AUDIT-E6-E9.md)
- [Minimal Data Model](../docs/licium-minimal-data-model.md)

このPLANでは次の区別を維持する。

```text
Digital Identity
    selected values and relations

ID / handle
    operation、occurrence、snapshot、manifest等を参照する識別子

Value content identity
    Value bytesの物理的同一性候補。意味的同一性ではない

Association identity
    idとvalueの結び付きまたはそのoccurrenceを区別する情報

Snapshot identity
    ある時点のassociation集合を参照する情報
```

`Identity`をmanifest、hash、root IDの意味で使用しない。fixtureの`content-*`、`root-*`、`occ-*`は実験labelであり、Core primitiveまたはencodingの採用ではない。

## Tool and Publication Boundary

使用できるものは`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`に限定する。Perl、Python、Rust、アプリケーションライブラリ、実暗号処理は使用しない。

- SQLite `rowid`、挿入順、暗黙の型変換を意味論へ昇格しない。
- 全output relationに明示的`ORDER BY`を置き、`LC_ALL=C`で比較する。
- hash、ciphertext、canonical bytesはopaque fixture labelとし、暗号学的性質を実証したと主張しない。
- public repositoryへのcopy、commit、pushはユーザーの明示的許可と公開手順なしに行わない。

## Recording Rule

PLAN、Acceptance、RESULTS、WORKLOG、Exit Auditはappend-only recordとして扱う。

- 観測、review指摘、誤予測を削除しない。
- 訂正はtimestamp付きCorrectionとして追記する。
- expected TSVはevaluator初回実行前にPLANまたはAcceptanceから導出する。
- evaluatorの実出力をexpectedへ黙ってcopyしない。
- reviewer countersignはimplementation verdictより後に置く。
- plan review中のdraft refinementは許すが、指摘と採否を`Review-driven Revision Record`へ残す。

## Artifacts

```text
model/
├── PLAN-E10-E15.md
├── ACCEPTANCE-E10-E15.md
├── RESULTS-E10-E15.md
├── EXIT-AUDIT-E10-E15.md
├── reviews/
│   ├── e10-e15-plan-review.md
│   ├── e10-e15-acceptance-review.md
│   └── e10-e15-expected-output-review.md
├── experiments/
│   ├── e10-dedup-non-collapse/
│   ├── e11-pinned-snapshot-gc/
│   ├── e12-occurrence-state-merge/
│   ├── e13-dedup-domain/
│   ├── e14-storage-identity-rotation/
│   └── e15-unpinned-history/
└── worklogs/
    ├── e10-dedup-non-collapse.md
    ├── e11-pinned-snapshot-gc.md
    ├── e12-occurrence-state-merge.md
    ├── e13-dedup-domain.md
    ├── e14-storage-identity-rotation.md
    └── e15-unpinned-history.md
```

既存`run-experiments.sh`を後方互換に再利用する。E1–E9の101 evaluations、legacy 3 cases、既存7 negative controlsを継続して再実行できなければならない。

## Staged Workflow

1. Implementation roleが本PLANを作る。
2. Claude Opusがfixture未実装状態でcritical plan reviewを専用review fileへ保存する。
3. Implementation roleが指摘の採否と本文修正を記録する。
4. Acceptance/red-team contractをfixture前に固定し、Opusが再評価する。
5. expected outputの独立導出をreview fileへ固定する。
6. fixture、runner、self-test、WORKLOGを実装する。
7. Implementation roleが全commandを実行し、RESULTSへprovisional verdictを追記する。
8. Opusがfresh processから独立再実行し、RESULTSへcountersignだけを追記する。
9. Implementation roleがExit Auditを作る。
10. Userだけがsemantic branchまたは次batchを決定する。

herdrのterminal outputをauthoritative recordにしない。各reviewは専用CS-MD fileへ保存する。

## Dependency Order

```text
E1/E6 occurrence distinction
 └─> E10 bytes vs association
      └─> E12 occurrence-tagged state merge

E7 snapshot/history separation
 └─> E11 pinned snapshot and GC
      └─> E15 unpinned historical reconstruction

E10 physical dedup boundary
 ├─> E13 tenant/dedup domain
 └─> E14 canonical vs storage reference under rotation
```

## E10: Deduplicate Bytes, Not Associations

### Method Class

byte-object tableとassociation tableを分ければ同一bytesを一件にしつつ複数associationを保持できることは`Demonstration`。global content keyだけでassociationを表現するとsource/occurrenceが消えることも構成的な情報損失である。falsifiable要素は、GREEN evaluatorへcontent-key collapseを混入させたnegative controlが固定markerで失敗することに置く。

### Question

同一Value bytesを一意に保存しても、異なるID、source、occurrence、Literal/Ref intentを区別できる最小の分離は何か。

### Fixtures

- 同一bytes `shared-value`を`id-a`と`id-b`が参照する。
- `id-a`は同一sourceから二occurrenceを持つ。
- 同一bytesを一方はLiteral、一方はRefとして解釈する候補を置く。
- content objectは一件、associationは複数件になる。

### Predictions

- content-object countは1でもassociation countとoccurrence countは減らない。
- content keyだけをfact keyにするとID/source/occurrence/intentの少なくとも一つが失われる。
- hash equalityはValue bytes equality候補であり、association equality、Ref equality、semantic equalityを意味しない。

### Required Outputs and Negative Control

- `content-objects`: unique bytes object一覧。
- `associations`: ID/source/occurrence/intentを保持した一覧。
- `collapse-loss`: content-key-only候補が失う区別。
- negative control marker: `e10-negative-association-collapse`。

### Rejectable Overclaims

- content hashまたはcanonical encodingを採用したと記す。
- occurrence/source/intentをCore列へ採用したと記す。
- byte equalityをValueの意味的同一性と記す。

## E11: Pinned Snapshot Survives History GC

### Method Class

self-contained rootのreachable closureを保持すればoperation/history削除後もstateを復元できることは`Demonstration`。pinを無視したpruneで必要objectを消すevaluatorをnegative controlとして検出する。

### Question

checkpoint以前のoperationとunpinned intermediate rootをGCした後、pinned checkpointから何を再現でき、何を再現できないか。

### Fixtures

- roots `r0`、`r1`、`r2`、`r3`。
- `r1`と`r3`をpinし、`r2`はunpinnedとする。
- rootsからassociation/content/Profile fixture objectsへのreachabilityを明示する。
- prune後datasetではpre-checkpoint operationsと`r2`を削除し、pinned closureだけを残す。

### Predictions

- `r1`と`r3`のstateは復元できる。
- `r2`とtransition order/actorは復元不能で、明示的`unavailable`になる。
- association内に保存したprovenanceは残るが、operationだけに保存したprovenanceは失われる。
- byte reproducibilityはexact objectとencoding-versionをpinした場合だけ比較可能で、semantic reproducibilityと別である。

### Required Outputs and Negative Control

- `retained-objects`、`checkpoint-state`、`lost-history`、`provenance-boundary`。
- negative control marker: `e11-negative-prune-pinned-object`。

### Rejectable Overclaims

- pinned state復元をhistory replayまたはaudit preservationと呼ぶ。
- fixture root labelをsnapshot identityの最終定義とする。
- 物理GC方式やretention期間を決定する。

## E12: Occurrence-tagged State Merge Without Retained History

### Method Class

occurrence tagをcurrent branch rootに保持すればoperation rows削除後もBag mergeできることは`Demonstration`。content-key-only mergeがmultiplicityを潰すnegative controlを置く。

### Question

multi-writer Bag/occurrence mergeに必要なのはretained operation DAGか、それともcurrent snapshot state内のstable occurrence tagで足りるか。

### Fixtures

- base `r0`からbranch A/Bを作る。
- Aは`x:y#occ-a`、Bは`x:y#occ-b`を独立assertする。
- idempotent comparisonとして両branchが同じtagを持つcaseも置く。
- merge時点ではoperation/history tableを空にする。
- observed-remove comparisonとして一方のtagだけをretractしたstateを置く。

### Predictions

- distinct tagsはmultiplicity 2、same tagは1へ収束する。
- tag-targeted removalは他方のoccurrenceを残す。
- content-key-only mergeはdistinct occurrenceを1へcollapseする。
- この結果はoperation DAG不要を一般証明せず、act-addressed revert/audit/unpinned replayを扱わない。

### Required Outputs and Negative Control

- `merged-occurrences`、`merged-multiplicity`、`history-absence`、`targeted-remove`。
- negative control marker: `e12-negative-content-key-merge`。

### Rejectable Overclaims

- OR-Set/CRDTを製品設計として採用する。
- occurrence tagをoperation IDまたはCore primitiveと同一視する。
- historyがあらゆる用途で不要と記す。

## E13: Dedup Domain and Tenant Boundary

### Method Class

global dedup keyがbyte-identical secretをtenant横断で同一objectへ対応させ、tenant-scoped keyが対応を分離することは`Comparison/Demonstration`。SQLite fixtureはtiming、暗号学的oracle、攻撃成功を証明しない。

### Question

content equalityの観測範囲をtenant/realm境界より広くすると、どの構造情報が共有されるか。

### Fixtures and Predictions

- tenant A/Bが同一opaque secret bytesを保存する。
- global key候補はphysical object count 1、tenant-scoped key候補は2。
- global mappingは同じobject IDを両tenantへ露出する。scoped mappingは別object IDになる。
- key方式、暗号方式、Tenant ontologyは決定しない。

### Required Outputs and Negative Control

- `global-domain-mapping`、`tenant-domain-mapping`、`shared-object-observation`。
- negative control marker: `e13-negative-cross-tenant-dedup`。

### Rejectable Overclaims

- 実side-channel exploitまたは機密性をSQLiteで証明したと記す。
- Tenant/RealmをCore Entityとして採用する。
- per-tenant dedupだけを唯一の対策とする。

## E14: Stable Logical Reference Across Storage Rotation

### Method Class

同じlogical contentを異なるstorage representationsへ置換したとき、storage-only referenceは変わり、別のstable logical referenceを持つ候補は継続できることを示す`Comparison`。fixture labelは実hash、暗号、canonicalizationではない。

### Question

key rotationやrepackingでstorage bytesが変わるとき、checkpoint/View referenceをstorage identityだけへ結び付けると何が壊れるか。

### Fixtures and Predictions

- logical content label `logical-a`にstorage representation `storage-v1`と`storage-v2`を対応させる。
- rotation前後でstorage IDは変わる。
- storage-only snapshotは旧objectをpruneするとunavailableになる。
- logical-to-current-storage mapping候補はlogical referenceを維持する。
- exact byte replayは旧storage objectをpinしない限り失われる。

### Required Outputs and Negative Control

- `rotation-mapping`、`storage-only-replay`、`logical-reference-replay`、`byte-replay-boundary`。
- negative control marker: `e14-negative-storage-id-as-logical-id`。

### Rejectable Overclaims

- `canonical_hash`の計算方法または安全性を確定する。
- plaintext hash、ciphertext hash、keyed hashのいずれかを採用する。
- logical reference維持をbyte-identical replayと呼ぶ。

## E15: Unpinned Intermediate Requires Retained History

### Method Class

current stateと有限のpinned rootsに存在しない過去stateは、それらだけから復元不能であることは`Demonstration`。retained ordered transitionsがfixture上で復元できることも構成的である。falsifiable要素は、historical requestへcurrent/nearest pinned stateをsilentに返すnegative controlに置く。

### Question

act-addressed historyを保持しないroot modelが答えられない最小のhistorical queryは何か。

### Fixtures

- ordered transitions `t1..t4`とstates `r0..r4`。
- pinは`r0`、`r2`、`r4`だけ。`r1`、`r3`はGCする。
- root-only datasetとretained-history datasetを別relationで比較する。
- queryはunpinned `r3`相当の時点を要求する。

### Predictions

- root-onlyは`r3 unavailable unpinned-state-and-history-not-retained`を返す。
- retained historyは明示順序から`r3`stateを再構築する。
- nearest/current fallbackは誤りとしてnegative controlで検出する。
- wall-clock as-of semantics、全履歴保存、retention期間は決定しない。

### Required Outputs and Negative Control

- `root-only-historical`、`history-replayed-state`、`retained-inputs`。
- negative control marker: `e15-negative-current-for-unpinned`。

### Rejectable Overclaims

- 任意時刻queryの完全な時間意味論を確定する。
- operation historyをCoreまたは永久append-only logとして採用する。
- pinned checkpoint復元にもhistoryが必須と記す。

## Cross-experiment Invariants

1. Content bytes、association、occurrence、operation、snapshot、Identityを同一視しない。
2. Dedupは物理候補であり、意味的associationをcollapseしない。
3. Pinはreachable stateを保持するが、暗黙にhistory/auditを保持しない。
4. Occurrence tag in stateとretained operation historyを分離する。
5. Identityはselected values/relationsであり、manifest/rootはrepresentationまたはhandleである。
6. Directory、storage index、semantic indexは正本ではなくrebuildable projectionである。
7. 実暗号、実hash、実parallel writerを使わないfixtureからsecurity/concurrency一般を結論しない。

## Completion Evidence

- fixture実装前のOpus plan reviewとAcceptance reviewがdurable fileに存在する。
- 各Eに事前expected-output根拠、明示sort key、除外行がある。
- E10–E15の全manifest evaluationがrunner 1本で再実行できる。
- E1–E9の101 evaluationsとlegacy 3 casesが回帰しない。
- E10–E15それぞれのnegative controlがinner status 1と固有markerを要求する。
- 各WORKLOGがprediction、execution、supported、unsupportedを分離する。
- Opusがfresh processから独立再実行し、RESULTSへcountersignする。
- Exit Auditが各gateを具体的command/outputへ対応づける。

## Exit Gate

このbatchを完了扱いにできるのは、次がすべて満たされた場合だけである。

1. E10がbyte dedupとassociation non-collapseを別relationで示す。
2. E11がpinned state保存とhistory lossを同時に示す。
3. E12がhistory-empty状態でoccurrence-preserving mergeを示す。
4. E13がglobal/scoped dedup domainの構造差だけを示し、security proofへ過剰一般化しない。
5. E14がlogical reference、storage reference、byte replayを分離する。
6. E15がunpinned historical queryのroot-only unavailableとhistory replayを分離する。
7. 6個のnegative controlsが固有failure identityでharness感度を示す。
8. 回帰、tool boundary、row ordering、Selection Exclusionが維持される。
9. reviewer countersignとExit Auditが存在する。
10. 結論がsemantic core、repository contract、physical option、derived cacheを混同しない。

## Review-driven Revision Record

fixture実装前のreview指摘、採否、修正理由をここへ時系列で追記する。

### 2026-07-16T03:30:00+09:00 — Initial draft

二つのdesign reviewからE10–E15を初稿化した。fixture、Acceptance、expected TSVは未作成。特に次をreview対象とする。

- E12がoccurrence tagとoperation historyを本当に分離できているか。
- E13がsecurity demonstrationを過剰主張していないか。
- E14が未決定のcanonical/storage identityを暗黙に採用していないか。
- E15のH3がretained historyの最小counterexampleとして十分か。

### 2026-07-16T03:50:00+09:00 — Opus plan review disposition

[Independent Plan Review](reviews/e10-e15-plan-review.md)は`VALID AFTER CHANGES`と判定した。指摘は削除せず、次の通りAcceptanceとfixtureへ採用する。

- F-E10a/b: `id`=[SC]、`source/occurrence`=[RC conditional]、`intent`=Profile-derivedをoutputで明示し、collapse-lossを必ずnon-emptyにする。採用。
- F-E11a/b/c: broken prunerとは別にunder-specified root closureを比較し、byte/semantic reproducibility relationとoperation-only provenance lossを置く。採用、blocking。
- F-E12a/b/c: collision-free tag mintingを未検証preconditionとし、observed-remove stateへtombstone/statusを残す。実並行性、因果順序、任意interleaving convergenceは未検証とする。採用、blocking。
- F-E13: tenant-scoped armの狭い不変条件を「declared boundaryを跨ぐphysical object ID共有なし」と固定し、structural Comparisonへ格下げする。採用。実security proofではない。
- F-E14a/b: stable logical referenceはfixtureが仮定するlabelでありconstructibilityを示さない。consequence demonstrationへ格下げし、negative controlだけをfalsifiable要素とする。採用。
- F-E15a/b/c: checkpoint-labels-only armを追加し、transition orderとwall-clockを分離する。H3はretained historyを質的に要求する最小capabilityであって、保持量が最小・安価ではないと明記する。`r3`はfixture前に手計算する。採用、blocking。
- F-X1–X4: E13 secret/sentinelを全outputから除外し、per-relation manifest、`pairs` table collision回避、E1–E9=101の独立再集計、inner status 1かつ固有markerの論理積をAcceptanceへ固定する。採用。

E13/E14延期案は不採用とする。理由は、狭いComparison/negative-controlへ格下げすれば、physical optionの境界をregressionとして固定する費用が許容範囲であり、security/cryptographyの採否を決めずに実行できるためである。
