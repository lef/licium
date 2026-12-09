---
Type: ACCEPTANCE
Updated: 2026-07-16T03:52:00+09:00
Status: draft
Tags: licium, model, experiment, acceptance, red-team, e10, e11, e12, e13, e14, e15
Description: PLAN-E10-E15.mdと独立plan reviewに基づき、fixture実装前にmethod class、expected relations、negative-control identity、過剰結論、回帰gateを固定する。
---

# E10–E15 Acceptance / Red-team Contract

## Status and Authority

- fixture、evaluator、expected TSV、self-test、WORKLOGの実装前に作成した。
- Source of truthは[PLAN-E10-E15](PLAN-E10-E15.md)と[Independent Plan Review](reviews/e10-e15-plan-review.md)。
- 本契約はreview完了後append-onlyへ切り替える。訂正はtimestamp付きCorrectionで追記する。
- 受け入れはnarrow SQLite/POSIX fixtureの観測を意味するだけで、Core、content-addressing、hash、encryption、CRDT、operation history、Tenant ontology、Rust schemaの採用ではない。

## Method-class Contract

```text
Demonstration:
    fixture schema/queryから構成的に得られる情報差。GREENでも仮説を反証したとは呼ばない。

Comparison:
    候補表現の差を並べる。どちらを採用するか決定しない。

Falsifiable negative control:
    GREEN evaluatorの狭い不変条件を意図的に破り、inner runner status 1と
    E固有markerの両方をouter self-testが確認する。
```

E10、E11、E12、E15のnegative controlはgenuine harness-sensitivity test。E13はscoped-arm invariantだけ、E14はstorage IDをlogical IDとして扱わない狭い不変条件だけをfalsifiableとする。E13/E14のGREEN本体はComparison/consequence demonstrationである。

## Global Gates

1. `run-experiments.sh`一つでE1–E15を実行し、E1–E9のmanifest row数は101のまま維持する。
2. `verify.sh`はlegacy 3 casesを維持する。
3. 既存7 self-testsと新規6 self-testsが全てgreenになる。
4. 各新規self-testはinner status `1` **かつ**固有markerの論理積だけでgreenになる。SQL error/status 2や任意diffではgreenにしない。
5. manifestは4列で、各output relationを別rowにする。datasetが異なる場合は別source fileを使う。
6. `schema.sql`が`pairs`をprependするため、新sourceは`pairs`を再定義しない。
7. 全SQL outputは明示的`ORDER BY`を持ち、`rowid`と挿入順を使わない。`LC_ALL=C`。
8. E13のsecret fixture bytesと共通sentinelは、diagnosticを含む全expected TSVに現れない。出力にはopaque object labelだけを使う。
9. 実hash、実暗号、実parallel writerを使わない。opaque labelからsecurity/concurrency一般を結論しない。
10. expected TSVのうち各E最低一つをOpusがPLAN/Acceptanceから独立導出し、fixture実行前にreview fileへ固定する。

## Layer Boundary Required in Every Verdict

```text
[SC] minimal semantic association:
    (id, value) / Relation interpretation

[RC conditional] repository state metadata:
    source, occurrence tag, tombstone/status

[selection input]:
    Profile/version and Context

[PO] physical option:
    content object, content/storage/logical labels, dedup domain, pack/location

[DC] rebuildable projection:
    storage/semantic indexes, Directory, materialized View

[opt-RC] retained history:
    operation IDs, ordered transitions, transition provenance
```

fixture列は上記分類を越えてCoreへ昇格しない。

## E10 Acceptance — Dedup Non-collapse

### Required source distinctions

- 同じopaque bytesを参照する異なる`id` associationが最低2件。
- 同じ`id/source/bytes`を持つ異なるoccurrenceが最低2件。
- 同じbytesを持つ異なるsourceが最低2件。
- 同じbytesをLiteral/Refとして異なって解釈するProfile-derived comparisonが最低1組。

### Required relations

1. `content-objects`: unique content labelは一件。
2. `semantic-associations`: `(id,value-ref)`を保持し、layer=`SC`。
3. `conditional-metadata`: source/occurrenceを保持し、layer=`RC-conditional`。
4. `profile-interpretation`: Literal/Ref intentを保持し、layer=`Profile-derived`。
5. `collapse-loss`: content-key-only候補が失う`id/source/occurrence/intent`をnon-emptyで列挙する。

GREENの意味は「bytes object一件でも上位の区別を保持できる」。content hashやmetadata列の採用ではない。

### Negative-control identity

```text
self-test: model/self-test-e10-dedup-non-collapse.sh
target:    association evaluatorをcontent labelだけでGROUP BYするcontrol
require:   inner status 1
marker:    not ok e10-negative-association-collapse (output mismatch)
```

## E11 Acceptance — Pinned Snapshot and GC

### Required arms

- `complete-root`: pinned root closureがassociation、content、Profile fixture objectを全て含む。
- `broken-pruner`: complete rootからreachable objectを誤って削除するnegative control。
- `under-specified-root`: prunerは宣言closureどおり正しく動くが、root declaration自体が必要object/Profileを欠くComparison。state reproductionは明示的`incomplete-root`。
- `pruned-history`: pinned rootsとclosureを残し、operations、operation-only actor/time、unpinned rootを削除する。

### Required relations

1. `retained-objects`: pin closureのobject一覧。
2. `checkpoint-state`: complete pinned rootsのstate。
3. `root-completeness`: complete=`true`、under-specified=`false`とmissing object kind。
4. `lost-history`: unpinned root/transition=`unavailable`。
5. `provenance-boundary`: association-carried provenance=`retained`、operation-only actor/time=`lost`。
6. `reproducibility-boundary`: semantic state、byte representation、historyを別行にし、byteはencoding/object pin条件を明示する。

### Negative-control identity

```text
self-test: model/self-test-e11-pinned-snapshot-gc.sh
target:    complete pinned rootのreachable contentをpruneするcontrol
require:   inner status 1
marker:    not ok e11-negative-prune-pinned-object (output mismatch)
```

root-incompleteness Comparisonはnegative controlとは別で、正しいprunerでも失敗することを示す。

## E12 Acceptance — Occurrence State Merge

### Preconditions and limits

- `occ-a`/`occ-b`のcollision-free mintingはfixture preconditionであり、実験結果ではない。
- same-tag caseはintentional idempotent reuseを仮定する。偶発collisionと観測上区別できないことをdiagnostic relationへ出す。
- SQLiteは実並行実行、causal clock、任意interleaving convergenceを検証しない。
- OR-Set/CRDTを採用しない。

### Required state

- active occurrence tagsだけでなく、observed-removeしたtagのtombstone/statusをbranch rootへ保持する。
- operation/history relationはmerge evaluator入力で空であることを固定する。
- tombstone GCとresurrection preventionは未解決として出力する。

### Required relations

1. `merged-occurrences`: distinct tagsは2件、intentional same tagは1件。
2. `merged-multiplicity`: 上記countを固定する。
3. `history-absence`: retained operations=`0`。
4. `targeted-remove`: removed tagはinactive/tombstoned、他tagはactive。
5. `tag-precondition`: collision-free minting=`assumed-not-tested`、same-tag ambiguity=`undetectable`。
6. `tombstone-boundary`: tombstone retained=`required-by-this-fixture`、tombstone GC=`not-tested`。

### Negative-control identity

```text
self-test: model/self-test-e12-occurrence-state-merge.sh
target:    tagged mergeをcontent labelだけでcollapseするcontrol
require:   inner status 1
marker:    not ok e12-negative-content-key-merge (output mismatch)
```

## E13 Acceptance — Dedup-domain Structural Comparison

### Narrow invariant

declared tenant-scoped armでは、同じopaque bytesを持っていてもphysical object labelをtenant境界越しに共有しない。これはfixtureのscoped policy invariantであり、Tenant ontologyやsecurity guaranteeではない。

### Required relations

1. `global-domain-mapping`: object label共有を示すがsecret bytesは出さない。
2. `tenant-domain-mapping`: tenant別object labelを示す。
3. `shared-object-observation`: global=`shared`、scoped=`not-shared`。
4. `claim-boundary`: security exploit/oracle/confidentiality=`not-tested`。

### Negative-control identity

```text
self-test: model/self-test-e13-dedup-domain.sh
target:    scoped evaluatorがcross-tenant shared object labelを返すcontrol
require:   inner status 1
marker:    not ok e13-negative-cross-tenant-dedup (output mismatch)
```

## E14 Acceptance — Storage Rotation Consequences

### Assumption

stable logical label `logical-a`はfixtureが存在を仮定する。生成可能性、canonicalization、hash安全性を検証しない。E14は「そのようなlabelが存在する場合の結果」を比較するだけである。

### Required relations

1. `rotation-mapping`: logical-aがstorage-v1→storage-v2へmapping変更。
2. `storage-only-replay`: old storage prune後は`unavailable`。
3. `logical-reference-replay`: logical mapping経由でsemantic targetは`available`。
4. `byte-replay-boundary`: v1 exact bytesはold object pinなしでは`unavailable`。
5. `constructibility-boundary`: stable logical identity=`assumed-not-proven`。

### Negative-control identity

```text
self-test: model/self-test-e14-storage-identity-rotation.sh
target:    logical replay evaluatorがstorage IDをlogical IDとして固定するcontrol
require:   inner status 1
marker:    not ok e14-negative-storage-id-as-logical-id (output mismatch)
```

## E15 Acceptance — Unpinned Historical Reconstruction

### Required arms

- `root-only`: current rootとpinned rootsだけ。r3はunavailable。
- `checkpoint-labels-only`: r0/r2/r4のlabelとstateを持つがr3 transitionを持たない。r3はunavailable。
- `ordered-history`: t1..t4を明示順序で保持し、r3 stateを再構築する。
- wall-clock timeは入力にせず、fixture checkpoint/sequence labelだけを扱う。

### Pre-execution hand derivation

Acceptance review後、fixture実装前に`e10-e15-expected-output-review.md`へt1..t3のfoldを逐語的に記録し、r3 expected stateを固定する。evaluator出力から逆算しない。

### Required relations

1. `root-only-historical`: `r3 unavailable unpinned-state-and-history-not-retained`。
2. `checkpoint-labels-only`: `r3 unavailable transition-order-not-retained`。
3. `history-replayed-state`: hand-derived r3 state。
4. `retained-inputs`: root-only、labels-only、historyの情報差。
5. `retention-boundary`: H3=`qualitatively-forces-history`かつ`retention-cost-not-minimal`。

### Negative-control identity

```text
self-test: model/self-test-e15-unpinned-history.sh
target:    r3 requestへcurrent r4またはnearest pinned stateを返すcontrol
require:   inner status 1
marker:    not ok e15-negative-current-for-unpinned (output mismatch)
```

## Selection Exclusion Gate

- E13 sourceにopaque secret sentinelを置く。
- expected TSVはbytesを一切出さず、`object-global`、`object-a`等のopaque labelsだけを出す。
- E10–E15の全expected TSVにsecret sentinelおよび`sentinel:unselected`が存在しないことをliteral scanする。
- negative controlがsecretを出す場合は、専用Selection Exclusion self-testとして別markerで検出し、E13 dedup-domain NCと混同しない。実装時に必要性をreviewerが再判定する。

## Independent Expected-output Review Scope

fixture実行前に最低限次を独立導出する。

- E10: content object count 1とnon-empty collapse-lossの一行。
- E11: complete pinned r1 state、under-specified root missing-object行、operation-only provenance lost。
- E12: distinct tags multiplicity 2、same tag 1、targeted tombstone後のactive tag。
- E13: global shared/scoped not-shared。secret bytesは出力しない。
- E14: storage-only unavailable、logical-reference available、constructibility assumed-not-proven。
- E15: t1..t3 hand-fold r3 state、root/labels-only unavailable。

## Rejectable Batch Conclusions

- GREEN outputを仮説の反証と呼ぶ。
- content addressing、canonical/storage hash、encryption、tenant scope、OR-Set/CRDTを採用したと記す。
- occurrence/source/status/Profileをunconditional Core列とする。
- occurrence tag in stateとoperation ID/historyを同一視する。
- E11 pinがhistory/auditを保存すると記す。
- E12が一般のdistributed convergenceを証明すると記す。
- E13がsecurity side-channel exploitを証明すると記す。
- E14がstable logical identityを構成できると証明したと記す。
- E15がwall-clock as-of semanticsまたは安価な全履歴再生を確立すると記す。
- manifest/root/hash/handleをDigital Identityと呼ぶ。

## Exit Evidence Required

- main runner総数とE別manifest row数。
- E1–E9独立recount=101、legacy=3。
- 既存7と新規6 self-testのcommand/status/marker。
- secret/sentinel expected-output scan。
- forbidden tool、`rowid`、暗黙order scan。
- 各E最低一つのexpected-output独立照合。
- implementation verdictより後のOpus countersign。
- 具体的証拠へ対応したExit Audit。

## Correction 1 — 2026-07-16T04:02:00+09:00 — derive-not-declare and fixture handoff

[Acceptance Review](reviews/e10-e15-acceptance-review.md)の判定`ACCEPT AFTER CHANGES`を受け、fixture実装前に次を契約へ追加する。元の契約は削除しない。本Correctionが競合時に優先する。

### Fourth method class: Declared scope annotation

`tag-precondition`、`tombstone-boundary`、`claim-boundary`、`constructibility-boundary`、`retention-boundary`、`retained-inputs`のscope部分は`Declared scope annotation`である。

- fixture authorが限界または前提をconstant rowとして宣言する。
- non-falsifiableであり、Demonstration、Comparison、GREEN evidenceとして数えない。
- independent expected-output derivationの証拠対象から除外する。
- Exit Auditはannotation rowを観測結果として引用しない。

### Global derive-not-declare gate

次のdiscriminating verdictはsource tableのanswer labelから読まず、evaluatorが構造信号から導出しなければならない。

```text
E10 collapse-loss:
    content-key groupingとassociation/metadata/Profile-comparison rowsの差から導出

E11 root-completeness:
    declared root edgesとrequired object/reference edgesの差から導出

E12 merged-multiplicity / targeted-remove:
    occurrence tag集合とtombstone集合から導出

E13 shared-object-observation:
    tenant/object mappingのCOUNT(DISTINCT object_id)から導出

E14 storage-only/logical replay availability:
    referenced objectの存在、logical mapping、pin relationから導出

E15 historical availability:
    requested checkpointに対応するrootまたはordered transitionの存在から導出
```

sourceは`complete`、`shared`、`lost`、`unavailable`、expected multiplicity、expected statusを入力labelとして持たない。case IDは`case-a`等のopaque labelにする。Declared scope annotationだけはこのgateの対象外だが、evidenceとして数えない。

### Cross-arm source mapping

- E10の比較対象は一つのsourceに全association/metadata/Profile-comparison inputを含め、各relation evaluatorが同じsourceから導出する。
- E11 `root-completeness`はcomplete rootとunder-specified rootを一つのsourceに含めて比較する。pruned datasetとnegative controlは別source。
- E12 distinct-tag、intentional-same-tag、observed-removeを一つのsourceにcase分けして含める。operation relationは同source内で0 rows。
- E13 global/scoped mappingは一つのsourceにdomain_kindで区別して含める。secret bytesは出力しない。
- E14 pre/post rotationとlogical mappingを一つのsourceに含める。pruned old objectはpresence relationで表現する。
- E15 `root-only-historical`、`checkpoint-labels-only`、`history-replayed-state`はそれぞれ別source file/manifest rowとする。`retained-inputs`はcomputed cross-source relationではなくDeclared scope annotationへ変更する。

### Pinned row schemas

```text
E10 collapse-loss:
    distinction_kind<TAB>content_label<TAB>input_count<TAB>content_only_count

E11 reproducibility-boundary:
    reproducibility_kind<TAB>status<TAB>condition

E11 provenance-boundary:
    provenance_kind<TAB>status

E12 tag-precondition / tombstone-boundary:
    annotation_kind<TAB>value

E13 claim-boundary:
    claim_kind<TAB>value

E14 constructibility-boundary:
    claim_kind<TAB>value

E15 retained-inputs / retention-boundary:
    annotation_kind<TAB>value
```

各computed relationの詳細rowは`e10-e15-expected-output-review.md`でfixture前に固定する。

### E10 intent-layer clarification

E10 sourceのintent labelはProfile interpretation outputを模したfixture convenienceであり、association-intrinsic column、Core、[RC] stateとして採用しない。可能なら同じbytesとcontext ruleからevaluatorでLiteral/Refを導出する。少なくともoutputは`Profile-derived`と明示する。

### E11 required source distinctions

- operationだけに存在するactorまたはtransition-time相当のopaque provenance fieldを最低1件置く。
- pinned rootとunpinned/under-specified rootが参照する共有content objectを最低1件置く。
- interpretationにProfile fixture bundleを要するRefを最低1件置き、under-specified rootだけbundle closureを欠かせる。
- broken-pruner controlとunder-specified-root Comparisonを同一視しない。

### Selection Exclusion decision

static literal scanをこのbatchのnarrow Selection Exclusion gateとして必須とする。専用injection self-testはoptionalであり、新規6 negative controlsの受け入れ条件には含めない。追加する場合はE13 markerを再利用しない。

### E15 exact hand-fold input

expected-output reviewが逆算なしに導出できるよう、E15のordered transitionsを次に固定する。sequenceはfixture labelであり時間意味論ではない。

```text
r0: empty
t1: add    x:a    -> r1 = {x:a}
t2: add    x:b    -> r2 = {x:a, x:b}
t3: remove x:a    -> r3 = {x:b}
t4: add    x:c    -> r4 = {x:b, x:c}

pinned roots: r0, r2, r4
requested unpinned state: r3
hand-derived expected r3: x:b
```

`r3`、`available/unavailable`、expected pairをsourceのanswer labelとして保存しない。request label、pinned root contents、ordered transitionsからevaluatorが導出する。

### Lock transition

本CorrectionによりAcceptance review A1–A7を採用した。次のindependent re-reviewが`ACCEPT`を出した時点で本契約はappend-only lockへ移行する。fixture authoringはその後に開始する。

## Correction 2 — 2026-07-16T04:12:00+09:00 — discriminating E15 transient

Acceptance Re-review 1のR1を採用する。Correction 1のE15 exact hand-foldは、`r3 = r2 ∩ r4`でpinned bracketing statesから偶然復元でき、checkpoint-labels-only armが情報不足を示せなかった。次のtransient fixtureで置き換える。

```text
r0: empty
t1: add    x:a    -> r1 = {x:a}
t2: add    x:b    -> r2 = {x:a, x:b}          pinned
t3: add    x:d    -> r3 = {x:a, x:b, x:d}     requested, unpinned
t4: remove x:d    -> r4 = {x:a, x:b}          pinned
t5: add    x:c    -> r5 = {x:a, x:b, x:c}     pinned/current

pinned roots: r0, r2, r4, r5
requested unpinned state: r3
hand-derived expected r3: x:a, x:b, x:d
```

`x:d`はr3だけに存在し、どのpinned rootにも存在しない。root-onlyとcheckpoint-labels-only datasetは`x:d` bytes、association、answer labelを保持しない。ordered-history datasetだけがt3/t4を持つ。したがってr3 stateはordered transitionsからのみ導出できる。これは任意の履歴圧縮一般を証明せず、このfixtureの情報差を固定する。

Re-review R2も採用する。E11 `reproducibility-boundary`のbyte rowはconstant annotationではなく、exact objectとencoding-versionのpin presenceから次を導出する。

```text
byte<TAB>available<TAB>exact-object-and-encoding-pinned
byte<TAB>unavailable<TAB>exact-object-or-encoding-not-pinned
```

fixtureは両caseを置く。実canonicalizationまたはhashの正しさは検証しない。

Correction 1の旧E15 fixtureは誤りの記録として残すが、fixture authoringとexpected-output reviewではCorrection 2だけを使用する。次のindependent re-reviewが`ACCEPT`を出した時点でappend-only lockへ移行する。
