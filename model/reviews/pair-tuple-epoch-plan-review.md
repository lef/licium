---
Type: REVIEW
Updated: 2026-07-17T07:26:06+09:00
Status: draft
Tags: licium, model, pair, tuple, epoch, gc-free, experiment-plan, review
---

# Pair／Tuple and GC-Free Epoch Experiment Plan Review

## 総合判定

条件付きで妥当。

計画は表現等価性と隠れた複雑性を分離するという正しい問いを立てており、fixture-first、TDD、negative controlの方法論は堅実である。ただし、fixture語彙のPair寄りバイアス、PT5判定条件の循環リスク、Epoch checkpointが実質的GCと区別不能になる境界条件、およびportability主張の射程を修正しなければ結果の信頼性が損なわれる。

## 実験欠陥

### PT1–PT5全体 / high / Fixture語彙がPair構造を暗黙に前提

問題:

F1–F7の自然言語はsubjectとvalueの二項分解、およびattestationをfactの外側へ置く戦略と近く、Tupleを追加構造に見せる認知バイアスを持つ。

反証例または根拠:

F1を`alice : preferred-name = Alice`と書けば、逆にTupleが自然でPairがAttributeをValueへ隠しているように見える。

最小修正:

fixtureをmodel-neutralなlogical tableへ正規化し、自然言語を補助説明に降格する。encoding前に表記の中立性をreviewする。

### PT5 / high / 選択肢A–DがPair-first循環を含む

問題:

Hybrid CもKernelをPairに固定しており、Tuple KernelとPair backend encodingという対称な候補がない。

反証例または根拠:

Tupleのtop-level Attributeがqueryとvalidationを単純化する結果が出ても、既存A–Dへ自然に分類できない。

最小修正:

Hybridを`Kernel={Pair|Tuple}`、`Contract={Pair|Tuple}`として対称化し、Kernelは結果が決めると明記する。

### PT4 / high / KVS portabilityの問いがPairに有利

問題:

「PairのKVS portabilityが実在するか」はPair有利を初期仮説とする。一方、Tupleも複合keyにAttributeを置ける。

反証例または根拠:

PairがValue内部にAttributeを埋めるなら、predicate queryにはValue scanかsecondary indexが必要だが、TupleはAttributeをkey prefixへ置ける。

最小修正:

両modelのkey設計、index数、lookup、writeを対称に比較する問いへ変更する。

### ER1–ER4全体 / high / Epoch rotationとroutine GCの境界が未定義

問題:

旧Epochをactive resolverから外し、そのactive copyのspaceを解放する操作は、定義次第ではgeneration-level GCと機能的に等しい。

反証例または根拠:

spaceを解放しなければactive storageは有限化しない。解放するなら、何をGCと呼ばないのかを説明する必要がある。

最小修正:

GC-freeの操作的定義として、object-level reachability sweepを行わないこと、sealed Epoch単位のdetachだけを許すこと、archive receipt後のactive replica回収を明示的かつauditedにすることを区別する。

### PT2 / medium / Fact／Attestation分離がPair戦略に偏る

問題:

Fact、Attestation、Storage Object IDの三層はreified Attestationを使うPair案と親和的である。

反証例または根拠:

Datomic風の`(E, A, V, Tx, Added?)`なら、Tupleにtransaction metadataを付けて別Attestation objectなしで表現できる可能性がある。

最小修正:

Tuple-native transaction metadata案も計測対象にする。

### PT1 / medium / hidden Tupleの操作的定義がない

問題:

PairのValueが必ずAttribute／Relationを持つ場合に、いつPairの単純性が失われたと判定するかが曖昧である。

反証例または根拠:

`subject_id + Scalar(attribute_id, type_id, bytes)`はsemanticには三項以上でも、現計画ではPT4まで評価が留保される。

最小修正:

mandatory semantic field、decode／validation、mandatory indexの観測によるhidden Tupleの仮操作定義をPT1に置く。

### ER1 / medium / checkpoint completeness比較が循環し得る

問題:

旧Epochをdetachした後に旧Epoch Viewと比較する手順では、比較元を生成するため旧storageが必要になる。

反証例または根拠:

bootstrap、detach、比較という現在の順序では、比較が旧Epochへのhidden accessを起こし得る。

最小修正:

detach前にexpected TSVを固定し、detach後はEpoch 2出力をそのfileと比較する。

### PT4 / medium / Spanner mappingはdocument-onlyで反証不能

問題:

実instanceを使わないschema、transaction、hotspot評価はpeer reviewであり、実験結果ではない。

反証例または根拠:

documentだけではhotspot推定やtransaction boundaryの正しさを実測できない。

最小修正:

`unverified candidate`と明示しPT5でのweightを制限するか、Spanner-like制約をSQLiteで模擬する。

### F9 / medium / Delegation fixtureがreificationを前提

問題:

Grant中心の記述はreified Grant objectを自然に見せる。

反証例または根拠:

TupleでもGrantをEntityとし、そのattributesとして五項を持てる。

最小修正:

要件をactor、principal、action、scope、caveatを独立にquery、retract、auditできることへ中立化する。

### ER2 / medium / conflictがjj semanticsへ暗黙依存

問題:

PT2のfact contradictionとEpoch跨ぎのoperation conflictの関係が未定義である。

反証例または根拠:

jjのtree-level conflictとLiciumのfact-level contradictionは粒度が異なる。

最小修正:

ER2固有のoperation conflictを定義し、PT2およびjjとの差を明記する。

### 計画全体 / medium / 768行の単一文書

問題:

PT1–PT5とER1–ER4は異なる問いであり、単一文書は独立reviewabilityを下げる。

反証例または根拠:

九実験を一度に読む必要があり、系列ごとの合否が見えにくい。

最小修正:

Pair／Tuple、Epoch、共通methodを別文書へ分けcross-referenceする。

### PT3 / medium / Context isolationのnegative controlが片方向

問題:

無関係なValueの混入は検査するが、必要Relationを過剰除外するfalse negativeを検査しない。

最小修正:

Context定義から必要Relationを意図的に除外し、expectedとの差を検出するnegative controlを追加する。

### PT全体 / medium / write amplificationの定量定義がない

問題:

write数を列挙するが、一論理操作あたりの物理write数として比較する式がない。

最小修正:

`write amplification = total physical writes / logical operation count`を定義し、各fixtureで計測する。

### ER4 / low / duplication ratioの判断基準がない

問題:

値を観測しても、設計を変えるthresholdがない。

最小修正:

production sizingまでthresholdを決めないなら、その制約をcompletion evidenceにも明記する。

## 設計思想上の異論

### low / GC-freeという命名

Epoch rotationはobject-level GCを避ける一方、generation-level reclamationに見える。結果文書では`object-level reachability-sweep free`などの正確な表現を併記すべきである。

### low / Pair／Tupleがfalse dichotomyである可能性

Neitherを選べる構造はあるが、その場合の後続計画がない。Dの場合のnext-step skeletonをPT5 completion evidenceへ足すとよい。

## 肯定的評価

- 表現等価性ではなく隠れた複雑性で判断する問いは妥当である。
- fixture-first、negative control、TDDは既存E1–E35で実績がある。
- Non-GoalsとNon-conclusionsは過剰な主張を防ぐ。
- tool boundaryはscope creepを防ぐ。
- Strict Reference Survey Boundaryは無限research loopを防ぐ。
- E36–E40への実行順修正は正当で明確である。

## 既存ファイルの変更

Opusはread-only reviewとして実施し、対象計画およびその他の既存ファイルを変更していない。最初のfile writeがpermission待ちで停止したため、同一sessionから画面へ出力したレビューをCodexが内容を欠落させずCS-MDへ転記した。
