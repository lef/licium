---
Type: PLAN
Updated: 2026-07-16T02:00:00+09:00
Status: draft
Tags: licium, model, experiment, sqlite, posix, operation, snapshot, profile, result-envelope
Description: E1–E5から残ったoperation、snapshot、Profile、result envelopeの意味論を、独立reviewとRED/GREENを伴うcheap experimentとして定義する。
---

# Cheap Semantic Experiments E6–E9

## Goal

E1–E5で顕在化した未決定事項のうち、Rustの型や永続化実装へ混入しやすい次の四つを、SQLiteとPOSIX toolsによる破棄可能な模型で分離する。

1. 同一pairに対する独立したassertionとretraction。
2. operation history、current View、snapshotの同一性。
3. Selector/Profileのidentityとversionを含む再評価条件。
4. selected dataが同じでも評価状態が異なるresultの表現。

このbatchは、Liciumをevent sourcing systemとして確定するものでも、operation IDをCore primitiveとして採用するものでもない。E1–E5で残った分岐を安価に比較し、どの情報を捨てると独立retraction、historical replay、reproducible evaluation、complete/partialの区別が不可能になるかを再現可能にする。

構成的に必ず成立する情報損失は`Demonstration`、複数候補を並べるだけの項目は`Comparison`、事前予測に反する出力が得られれば失敗できる項目だけを`Falsifiable behavioral test`と呼ぶ。

## Carry-forward Evidence

この計画は、会話上の記憶ではなく次の記録を入力とする。

- [E1–E5 Plan](PLAN.md)
- [E1–E5 Acceptance Contract](ACCEPTANCE.md)
- [E1–E5 Results Ledger](RESULTS.md)
- [E1–E5 Exit Audit](EXIT-AUDIT.md)

E1–E5から持ち越す未決定事項は次のとおりである。

- Set、Bag、multiplicity、identifiable occurrenceのどれを必要とするか。
- Literal/RefをCore typingと上位Profileのどちらで解決するか。
- Identity Viewがselected pairs以外に何を含むか。
- provenanceとdiagnosticsをIdentity、result、Repository metadataのどこへ置くか。
- danglingまたは打ち切りをcomplete、partial、invalidのどれとして扱うか。
- Selector/Profileのidentity、version、scope、trustをどう固定するか。
- canonical bytesとcontent identityをどう定義するか。
- snapshot identity、freshness、transaction、concurrencyをどう定義するか。

このbatchは先頭四群の境界を主に扱う。canonical encoding、backend間のcontent hash、実並行更新、Directory再構築、retention、物理削除とGCは後続へ残す。

## Experiment Boundary

使用してよい実行手段は次に限定する。

- `sqlite3`
- POSIX `sh`
- POSIX utilities
- `sed`と`awk`

Perl、Python、Rust、アプリケーションライブラリ、独自Selector DSLは使用しない。SQLite schema、SQL evaluator、TSV encodingはすべてfixtureであり、製品schema、API、wire format、canonical representationではない。

実験ではSQLiteの`rowid`をsemantic identityとして参照しない。SQLite固有の型変換、暗黙の行順、transaction挙動をLiciumの意味論へ昇格しない。出力比較には明示的な`ORDER BY`と`LC_ALL=C`を使う。

すべての成果物はprivate repository内に置く。public repositoryへの移動、公開commitへのcopy、public remoteへのpushは、ユーザーの明示的な許可と別途定めた公開手順なしには行わない。

## Recording Rule

このbatchのPLAN、Acceptance、RESULTS、WORKLOG、Exit Auditはappend-only recordとして扱う。

- 観測、判定、review指摘を後から削除しない。
- 誤りは元の記述を残し、timestamp付きCorrectionを追記する。
- 状態の変化は古いoverviewを書き換えず、新しいsnapshotを追記する。
- fixture自体の誤りを修正する場合も、WORKLOGに旧予測、失敗出力、修正理由を残す。
- E1–E5の記録をE6–E9の都合で編集しない。
- `RESULTS-E6-E9.md`は古いentryを移動せず、常に時系列で末尾へappendする。insert-above markerは置かない。
- reviewer countersignはimplementation verdictより後の、独立したtimestamp entryにする。

計画review中の本文修正は、fixture実装前のdraft refinementとして許す。ただし、reviewの指摘と修正理由を本PLANの`Review-driven Revision Record`へ追記する。最初のAcceptance contractが作成された後は、契約本文もappend-onlyに切り替える。

## Artifact Layout

E1–E5の成果物と混同しないよう、このbatchは別の契約と台帳を持つ。

```text
model/
├── PLAN-E6-E9.md
├── ACCEPTANCE-E6-E9.md
├── RESULTS-E6-E9.md
├── EXIT-AUDIT-E6-E9.md
├── reviews/
│   └── e6-e9-plan-review.md
├── experiments/
│   ├── e6-independent-retraction/
│   ├── e7-operation-view-snapshot/
│   ├── e8-profile-version-replay/
│   └── e9-result-envelope/
└── worklogs/
    ├── e6-independent-retraction.md
    ├── e7-operation-view-snapshot.md
    ├── e8-profile-version-replay.md
    └── e9-result-envelope.md
```

既存の`run-experiments.sh`を再利用または後方互換に拡張してよい。ただしE1–E5の64 evaluationsとlegacy 3 casesを継続して再実行できなければならない。

## Collaboration Protocol

### Roles

```text
User
    semantic decision authority and publication authority

Implementation role
    PLAN draft、fixture、runner、WORKLOG、provisional verdictを作る

Review role: Claude Opus or another independent reviewer
    planの判定力をread-only評価する
    Acceptance / red-team contractを実装前に固定する
    fixture完成後に独立再実行し、RESULTSへcountersignする
```

実装役は自分の緑だけをもって受け入れを宣言しない。レビュー役は好みの設計を採用させるのではなく、method class、最小反例、circularity、過剰結論を点検する。Userだけが未決定のsemantic branchを採用できる。

### Staged Workflow

1. 実装役が本PLAN draftを作る。
2. レビュー役がfixtureを変更せずplan reviewを行い、許可された専用review recordだけへ全文を追記する。
3. 実装役が指摘ごとの採否と理由を`Review-driven Revision Record`へ追記し、必要な本文修正を行う。
4. レビュー役が修正版を再評価し、残余指摘または妥当判定を返す。
5. レビュー役またはレビュー役と実装役が、実装前に`ACCEPTANCE-E6-E9.md`を作る。
6. 実装役がexpected outputの根拠を先に固定してからfixtureを実装する。
7. 各Falsifiable testについてGREENだけでなく、意図的に不変条件を破るRED controlを実行する。
8. 実装役が各WORKLOGと`RESULTS-E6-E9.md`へprovisional verdictを追記する。
9. レビュー役がfresh processから全commandを独立再実行し、RESULTSへreviewer countersignを追記する。
10. 実装役が`EXIT-AUDIT-E6-E9.md`でExit Gateと証拠を対応づける。
11. Userが次の設計判断または次batchへの持ち越しを決める。

Claudeをherdr paneで使用する場合も、shared working treeへ無断で変更させない。terminalのalternate-screen表示は長いreviewのscrollbackを完全には保持しない場合があるため、pane outputをauthoritative recordにしない。plan reviewでは`model/reviews/e6-e9-plan-review.md`だけの作成または追記を許可し、fixture後のverificationでは`RESULTS-E6-E9.md`への追記だけを許可するなど、mutation可能なpathを依頼ごとに明示する。

review recordにはreviewer名、model、timestamp、review対象commitまたはworking-copy state、全指摘、総合判定を保存する。再評価は初回reviewを編集せず、同じfile末尾の新しいtimestamp sectionへ追記する。herdr paneからの画面取得に失敗しても、review recordから全文を回収できなければreview stageを完了扱いにしない。

## Expected-output Authorship

E1–E5 reviewで残ったcircularity懸念を、今回は実装手順で扱う。

- 各`expected-*.tsv`の内容は、対応するevaluatorを最初に実行する前にPLANのpredictionまたはAcceptance invariantから導出する。
- WORKLOGへ、期待行の根拠、sort key、除外すべき行を記録する。
- evaluator出力をそのままcopyしてexpected fileにしない。
- predictionが外れた場合、expectedを黙って現実へ合わせない。REDとして記録し、PLANの仮説、fixture、evaluatorのどれが誤っていたかを分ける。
- reviewerは全TSVの逐語監査までは必須としないが、各Falsifiable claimについて少なくとも一つのexpected outputをPLANから独立に照合する。

## Dependency Order

```text
E1 occurrence ambiguity
 └─> E6 Independent retraction
      └─> E7 Operation, View, and Snapshot
           ├─> E8 Profile-version replay
           └─> E9 Result envelope input references

E2/E3 Profile and traversal diagnostics
 └─> E8 Profile-version replay
      └─> E9 Result envelope completeness

E3 dangling and cutoff signals
 └──────────────────────────> E9 partial completeness

E4 View shapes
 └─> E9 Result envelope
```

E6でoperation identityの必要条件を観測する前にE7のhistory modelを安定contractとしない。E7でsnapshot入力を区別する前にE8の「同じsource」を曖昧にしない。E9はE7とE8が示す入力参照を候補として比較するが、return typeを確定しない。

## E6: Independent Assertion and Retraction

### Method Class

二列current-state表現が同一pairの二つのassertionを区別できないことは`Demonstration`。provenance count、occurrence identity、append-only operationの情報差は`Comparison`。一方のassertionだけをretractした後も他方がViewを支えるという事前不変条件は`Falsifiable behavioral test`である。

active-set導出のGREEN自体は、採用した補助schemaとqueryから構成的に得られるdemonstrationである。Falsifiableな判定力は、pair-wideまたはsource-count挙動をGREEN evaluatorへ混入させたnegative controlがexpected outputを破ることに置く。

### Question

異なるactorまたはsourceが同じ`(ID, Value)`を独立にassertしたとき、一方だけのretractionを他方へ波及させず表現するには何が必要か。entry identityではなくoperation identityで十分な条件はどこまでか。

### Fixtures

最低限、次の履歴を固定する。`op-*`、`source-*`、sequenceはfixture labelであり、Core採用候補ではない。

```text
op-1 source-a assert x:y
op-2 source-b assert x:y
op-3 source-a retract op-1
op-4 source-b retract op-2
op-5 source-a assert x:y
```

追加counterexampleとして次を置く。

- 同一sourceが同じpairを二回assertし、一方だけをretractする。
- 存在しないoperationをretractする。
- すでにretract済みのoperationを再度retractする。
- retract対象をoperationではなくpairだけで指定する。
- retract operation自体を重複投入する。

次の候補表現を別queryで比較する。

1. 二列current-state tableへのpair-wide `DELETE`。
2. `(ID, Value, source, active-count)`相当の集約fixture。
3. assertion occurrenceにidentityを与えるfixture。
4. append-only operationにidentityとtargetを与え、Viewでactive assertionを導出するfixture。

追加列はすべて実験用の補助relationであり、二列Coreの拡張決定ではない。

### Predictions

- pair-wide `DELETE`はsource-aだけのretraction後にsource-bのassertionまで消す。
- source別countは異なるsource間の独立retractionを保てるが、同一sourceの二assertionを個別に指定できない。
- identifiable assertionまたはそれを一意にtargetするoperation情報は、同一source内の独立retractionを表現できる。
- nonexistent target、double retraction、duplicate retractをsilent no-op、diagnostic、invalidのどれにするかは追加policyである。

### Required RED/GREEN

```text
RED:
    source-aだけをretractした後、pair-wide modelのViewからx:yが消える。

GREEN:
    operation-target modelでは同じcheckpointでsource-b由来のx:yが残る。

FINAL GREEN:
    source-bもretractしたcheckpointではx:yが消える。

SAME-SOURCE RED:
    source-aによる二つのassertionの一方だけをretractした後、
    source別countだけのmodelが両方を消すか、どちらを消したか表現できない。

SAME-SOURCE GREEN:
    assertionを一意にtargetするoperation modelでは、一方のactive assertionだけが残る。
```

REDはrunner failureそのものではなく、棄却候補が予測どおり不変条件を破ることを固定expected outputで可視化する。加えてGREEN evaluatorへ意図的なpair-wide挙動を混入させるnegative controlを作り、harnessが不一致を検出することを確認する。

### Completion Evidence

- 異なるsourceと同一sourceの二種類で独立retractionを比較できる。
- pair、source count、assertion occurrence、operation targetが区別できる情報を列挙できる。
- operation identityがentry identityの単なるrenameである場合と、履歴上のaction identityとして異なる場合を説明できる。
- invalid target policyを未決定のまま明示できる。
- logical retractionと物理削除またはGCを同一視しない。

## E7: Operation, View, and Snapshot

### Method Class

current-stateだけでは過去checkpointを復元できないことは`Demonstration`。異なるoperation historyが同じcurrent Viewを生成することは`Demonstration`と`Comparison`。事前に固定したcheckpointごとのViewを再構築できることは`Falsifiable behavioral test`である。

明示順序をfoldしてcheckpointを再構築するGREEN自体は、fixture表現から構成的に得られるdemonstrationである。Falsifiableな判定力は、historical requestへcurrent Viewを返すnegative controlがcheckpoint expected outputを破ることに置く。

### Question

operationの山から構築されるcurrent Viewと、特定時点のsnapshotと、そこへ至るhistoryは、どの同一性を共有し、どこで区別される必要があるか。

### Fixtures

E6のoperation fixtureを使い、少なくとも各operation直後のcheckpointを評価する。

```text
c0 empty
c1 after op-1
c2 after op-2
c3 after op-3
c4 after op-4
c5 after op-5
```

さらに、current Viewが同じになる異なるhistoryを作る。

```text
history-a: assert x:y
history-b: assert x:y, retract it, assert x:y again
```

この二historyのcurrent View equality比較には、fixture parameterとして`Set-collapse`を明示する。E1で未決定のoccurrenceまたはmultiplicity semanticsでは同じ二historyが等しいとは限らないため、Set-collapse下の観測をLicium一般のView equalityへ拡張しない。

比較対象は次とする。

1. current-state pairsだけを保存したfixture。
2. append-only operationsから任意checkpointを評価するfixture。
3. materialized Viewに、入力checkpoint参照を別metadataとして付けたfixture。

### Predictions

- current-state pairsだけではc1からc4の過去状態を復元できない。
- append-only operationsと明示的なordering/checkpoint規則があれば、fixture内の各checkpoint Viewを再構築できる。
- history-aとhistory-bは同じcurrent pair集合を生成できるが、operation historyとしては等しくない。
- 同じView contentであることは、同じhistory、同じsnapshot identity、同じfreshnessを意味しない。
- logical retraction後も古いcheckpointを再評価できることと、source bytesを永続保持すべき期間は別問題である。

### Required RED/GREEN

```text
RED:
    current-state-only fixtureに対し過去c1を要求すると、現在値を返すか復元不能になる。

GREEN:
    operation fixtureはc0からc5の事前expected Viewをすべて再構築する。

SEPARATION:
    明示したSet-collapse下ではhistory-aとhistory-bのcurrent View equalityはtrue、
    history equalityはfalseになる。occurrence/multiplicity branchでは別判定として残す。
```

current-state-onlyの復元不能をSQL errorへ固定する必要はない。明示的な`unavailable` diagnosticでもよい。ただしcurrent Viewを過去snapshotとしてsilentに返してはならない。

### Completion Evidence

- checkpointごとのexpected Viewと、その根拠となるactive assertionsを並置できる。
- View equality、history equality、snapshot reference equalityを別relationで比較できる。
- snapshot reference equalityはfixture checkpoint labelというmetadataの比較に限定し、snapshot identity、freshness、backend transaction semanticsを決めない。
- replayに必要なoperation orderがfixtureで明示され、SQLiteの挿入順や`rowid`に依存しない。
- snapshotのcontent address、wall-clock time、backend transaction IDは採用しない。
- retentionとGCはreplay可能性への制約として記録するだけで、実験内で物理削除しない。

## E8: Profile Identity, Version, and Replay

### Method Class

Profileを記録せず「現在のProfile」で再評価すると過去結果が変わり得ることは`Falsifiable behavioral test`。Profile identity、version、contentをどこまでresultへ参照するかは`Comparison`である。

### Question

同じsource snapshotから同じIdentity Viewを再現するために、Selector/Profileのidentity、version、parametersのどれを固定する必要があるか。Profileが欠損したときsilent fallbackを許してよいか。

### Fixtures

E2/E3のcollision sourceを固定snapshotとして再利用する。

```text
start:middle
middle:target
target:sensitive-value
```

同じProfile identityに二versionを用意する。

```text
profile/example v1: middle:target is Ref
profile/example v2: middle:target is Literal
```

同じbytesで異なるidentityを持つProfile、および同じidentity/version labelなのに異なるcontentを持つ矛盾fixtureも比較する。parametersについては、start IDまたはselection purposeを一つだけ変える最小例を置く。

評価は次を分離する。

1. source snapshot + recorded Profile identity/version + parameters。
2. source snapshot + Profile identityだけを使い、latest versionへ解決。
3. source snapshot + Profile contentそのもの。
4. Profileがmissingまたはidentity/version/content対応が矛盾する場合。

### Predictions

- v1では`target`へ到達し、v2では到達しない。
- v1で作った結果をProfile identityだけで再評価し、latestがv2なら同じ結果を再現できない。
- recorded identity/versionが解決できれば、fixed fixtureではv1結果を再現できる。
- identity/version labelだけではcontent substitutionを検出できない。
- content bytesまたはcontent identityを加えると置換を観測できるが、canonical Profile encodingという新しい未決定事項を持ち込む。
- missing Profileをbyte-equality ruleへsilent fallbackすると、結果またはSelection Exclusionが変わり得る。

### Required RED/GREEN

```text
RED:
    v1 resultをidentity-only/latest解決でreplayし、v2結果へ変化する。

GREEN:
    recorded identity/versionによるreplayがv1 expected resultと一致する。

NEGATIVE CONTROL:
    missingまたは矛盾Profileをbyte ruleへsilent fallbackするevaluatorを、
    explicit diagnostic expected outputとの不一致として検出する。

CONTENT-SUBSTITUTION COMPARISON:
    同じProfile identity/version labelのままcontentだけをv1相当からv2相当へ
    差し替えると、identity/version参照だけでは置換を検出できないことを固定出力で示す。
    content bytesまたはfixture content identityを比較対象に加えた場合だけ差を観測する。
```

### Completion Evidence

- 同じsource snapshotでProfile versionだけが結果を変える。
- identity-only、identity/version、content参照の情報差を比較できる。
- pinned identity/version下のcontent substitutionをrequired Comparisonとして再現できる。
- parametersの差をProfile version差へ混ぜない。
- missing、unknown version、label/content conflictを別diagnosticとして観測できる。
- Profile registry、署名、trust、distributionは後続課題として残す。
- ProfileをCore第三列へ暗黙に取り込まない。

## E9: Result Envelope and Completeness

### Method Class

selected pairsだけでは、同じdataを返すcomplete評価とpartial評価を区別できないことは`Demonstration`。候補envelopeの情報差は`Comparison`。partialまたはinvalid評価がcompleteとしてsilentに出力されないという不変条件は`Falsifiable behavioral test`である。

### Question

Identity generationのresultは、Identity View候補に加えて、どの入力参照、relations、diagnostics、completenessを保持しなければ再現、説明、誤用防止ができないか。

### Fixtures

同じselected pairsを返すが評価状態が異なる三例を構成する。

```text
complete:
    全参照を解決し、selected pairを返す。

partial:
    同じselected pairを返すが、別branchにdangling Refまたはdepth cutoffがある。

invalid:
    同じselected pair候補は計算できるが、required Profileがmissingまたは矛盾する。
```

次のoutput relationsを別TSVとして比較する。

```text
selected.tsv
relations.tsv
diagnostics.tsv
status.tsv
inputs.tsv
```

`inputs.tsv`の候補列はsource snapshot reference、Profile identity/version、Selector/parameters referenceである。これらはresultの正式schemaではなく、情報損失比較のためのfixture encodingである。

`status.tsv`はfixtureへ事前に記入したstatus列を読み出してはならない。E3のdangling/cutoff signalとE8のProfile resolution signalからevaluatorが導出する。fixtureが直接与えてよいのはsource、Profile、parameters、期待される解決条件までであり、`complete`、`partial`、`invalid`という正解labelそのものはevaluatorへの入力にしない。

候補shapeは最低限次とする。

1. selected pairs only。
2. selected pairs + diagnostics。
3. selected pairs + status。
4. selected pairs + diagnostics + status。
5. selected pairs + relations + diagnostics + status + input references。

### Predictions

- selected pairs onlyではcomplete、partial、invalidが同じbytesになり得る。
- diagnosticsだけでは「diagnosticなし」がcompleteなのかdiagnostic収集を行わなかったのか区別できない。
- statusだけでは何が欠損または矛盾したか説明できない。
- explicit statusとdiagnosticsを分ければ、fixture内のcomplete/partial/invalidを区別できる。
- input referencesを落とすと、E7/E8のどのsnapshotとProfileで評価したかをresult単独から復元できない。
- relationとprovenanceをresult envelopeへ含めるべきか、外部traceへ置くべきかは観測だけでは決まらない。

### Required RED/GREEN

```text
RED:
    selected-only shapeでcompleteとpartialまたはinvalidがbyte-identicalになる。

GREEN:
    explicit status + diagnosticsでは三classが区別される。

NEGATIVE CONTROL:
    dangling/cutoff signalを無視するようstatus導出を壊し、partial fixtureをcompleteとする
    evaluatorをexpected statusとの差分で検出する。
```

GREENは`complete|partial|invalid`という語彙の採用を意味しない。必要な区別を保持できる候補であることだけを示す。

### Completion Evidence

- selected dataが同じ三状態を再現する。
- statusがfixtureの正解labelではなくE3/E8 evaluation signalから導出される。
- shapeごとに失われる情報をexpected outputで並置する。
- status、diagnostics、relations、input referencesを別relationとしてsortできる。
- partialを成功、error、別typeのどれにするかを決めない。
- result envelopeとIdentity Viewの同一性を同一視しない。
- E4 Selection Exclusionを再実行し、diagnosticsまたはinputsへsentinel Valueそのものを不用意に複製しない。

## Cross-experiment Invariants

E6–E9を通じて次を守る。

- `ID:Value`二列sourceを最小候補として保持し、補助relationをCore列と呼ばない。
- logical retractionはpairの物理削除やGCを意味しない。
- operation orderは明示列で固定し、SQLiteの挿入順や`rowid`に依存しない。
- snapshot、Profile、parametersのいずれかを変えた比較を「同じ入力」と呼ばない。
- selected output、diagnostics、metadataを別relationとして扱い、偶然の一行順へ混ぜない。
- non-selected sensitive Valueがselected outputへ現れないE4のnarrow invariantを回帰確認する。
- provenance、history、diagnosticsが保存できることと、それらをIdentity定義へ含めることを区別する。
- fixture内のoperation ID、checkpoint ID、Profile IDをUUIDv7などの製品形式へ昇格しない。

## Harness and Negative Controls

既存runnerを使う場合、manifestごとにsource、evaluator、expected outputを明示する。複数output relationは別evaluationとして登録し、各relationのsort keyをSQL内に明示する。

最低限、次のnegative controlを必要とする。

1. E6 GREENへpair-wide removalを混入させ、surviving assertion消失を検出する。
2. E7 historical requestへcurrent Viewを返し、checkpoint mismatchを検出する。
3. E8 missing Profileをbyte ruleへfallbackし、explicit diagnosticとの差を検出する。
4. E9 partial resultへcomplete statusを付け、status mismatchを検出する。

negative controlは「任意の失敗」をpassとしない。inner runnerがexit `1`で、意図したevaluation名または固定markerの差を報告した場合だけouter self-testを緑とする。

## Worklog Requirements

各EのWORKLOGは最低限次を含む。

- Method Class。
- fixtureと実行command。
- expected outputを実行前に導いた根拠。
- actual outputとstatus。
- RED、GREEN、negative controlの対応。
- 観測から支持されるclaim。
- 観測だけでは支持されないclaim。
- E1–E5から解消した項目と、残った分岐。
- 設計判断を行わず次へ持ち越す項目。

WORKLOGのterminal snapshotにはCS-MD registryで認識される`Status: archived`を使う。途中記録を残す場合は新しいtimestamp sectionをappendする。

## Review Protocol for Claude Opus or Another Reviewer

### Plan Review

実装前reviewはfixtureを作らず、計画の判定力を評価する。少なくとも次に答える。

1. Method Classは妥当で、entailmentをfalsificationと呼んでいないか。
2. E6のoperation identityが、仮定したschemaを再確認するだけの循環になっていないか。
3. E7のcheckpoint replayが、operation orderを先に仮定して結論を過大化していないか。
4. E8のversion replayに、identity/content substitutionの最小反例があるか。
5. E9のcomplete/partial/invalidがselected dataを固定した比較になっているか。
6. 不足するcross-case counterexampleがないか。
7. SQLite固有の挙動をLicium semanticsへ昇格していないか。
8. Core、operation log、Repository metadata、Profile、result envelopeを混同していないか。
9. expected-output authorshipとRED controlがcircularityを防げるか。
10. 許可されたtool boundaryで全項目を実行できるか。
11. 観測から許される結論が過剰でないか。
12. E6–E9の依存順とbatch scopeは妥当か。

指摘は次の形式を使う。

```text
E<number or ALL> / severity(high|medium|low) / affected claim
counterexample or missing observation
smallest proposed correction
```

レビュー役は最終行に`妥当`、`条件付き妥当`、`要修正`のいずれかと、その判定を変える最小条件を書く。

### Acceptance Contract

PLANが妥当になった後、fixture実装前に`ACCEPTANCE-E6-E9.md`を作る。Acceptanceは次を固定する。

- Eごとの必須observation。
- Falsifiable claimごとのREDとGREEN。
- negative controlが検出すべき固有failure。
- rejectとなる過剰結論。
- expected outputの独立照合範囲。
- reviewer countersignに必要なcommand。

### Independent Verification

fixture完成後、レビュー役は少なくとも次を独立に行う。

```sh
sh model/run-experiments.sh
sh model/verify.sh
sh model/self-test-e6-independent-retraction.sh
sh model/self-test-e7-snapshot-replay.sh
sh model/self-test-e8-profile-replay.sh
sh model/self-test-e9-result-envelope.sh
```

実際のself-test名が変わる場合、Acceptance contractで確定する。レビュー役はcommand、status、主要RED/GREENの直接観測、未確認範囲を`RESULTS-E6-E9.md`へappendし、実装役のverdictとは別entryでcountersignする。

## Exit Gate

E6–E9は、次をすべて満たしたときcheap experiment batchとして完了する。

- Opusまたは同等のreviewerによる実装前plan reviewと修正版の再評価が記録されている。
- fixture実装前にAcceptance / red-team contractが固定されている。
- 一つのPOSIX `sh` commandでE1–E9を再実行でき、E1–E5の64 evaluationsが回帰していない。
- legacy `verify.sh`の3 casesが回帰していない。
- 各EにCS-MD WORKLOGがあり、prediction、actual、observation、judgmentが分離されている。
- E6で異なるsourceと同一sourceの独立retraction、およびpair-wide REDが再現されている。
- E7で全checkpointを再構築し、View equality、history equality、snapshot reference equalityを分離できる。
- E8でidentity-only/latest RED、recorded version GREEN、missing/conflict diagnosticが再現されている。
- E9で同じselected dataを持つcomplete/partial/invalid候補が区別され、partial-as-complete negative controlが失敗する。
- E4 Selection Exclusionのnarrow invariantがE9 output relationsを含めて回帰していない。
- 各negative controlが意図したinner status `1`を検出している。
- reviewerがfresh executionを行い、RESULTSへ独立countersignしている。
- Exit Auditが各gateをcommand、output、WORKLOGへ対応づけている。
- operation log、Profile version、result envelopeをCore採用決定と誤記していない。
- canonical bytes、content identity、real concurrency、retention、GCが未決定なら、そのまま次batchへ残っている。

完了は実験batchの受け入れであり、Licium Core設計、Rust implementation、backend schema、protocol、public releaseの承認ではない。

## Review-driven Revision Record

このsectionには、実装前reviewの指摘、採否、修正理由、再評価結果をtimestamp順に追記する。

### 2026-07-16T02:00:00+09:00 — Claude Opus 4.8 initial plan review

判定は`条件付き妥当`。tool boundary内で実行可能であり、E1–E5のmethod-class discipline、expected-output authorship、specific negative-control ruleを適切に継承していると評価された。一方、次の8件が指摘された。元reviewを会話上の記憶へ委ねず、すべて採用して本文へ反映した。

1. `E9 / high`: statusをfixture列からechoできるならcompleteness GREENが循環する。採用。statusをE3 dangling/cutoff signalとE8 Profile-resolution signalから導出し、negative controlはその導出を壊すものへ限定した。
2. `E6 / high`: cross-source RED/GREENだけではsource-countとoperation targetを分離できない。採用。同一sourceのdouble assertionから一方だけをretractする専用RED/GREENを追加した。
3. `E7 / medium`: history-aとhistory-bのView equalityはSet semanticsを前提にする。採用。`Set-collapse`をfixture parameterとし、occurrence/multiplicity branchへ一般化しないと明記した。
4. `E8 / medium`: pinned identity/version下のcontent substitutionがfixtureとpredictionにあるだけでrequired observationではなかった。採用。固定出力を持つrequired Comparisonを追加した。
5. `E6/E7 / medium`: GREENは補助schemaから構成的に得られ、falsifiabilityはnegative controlにある。採用。各Method Classへその境界を明記した。
6. `E9 / low`: dependency graphにE3 dangling/cutoffからE9 partialへの直接edgeがなかった。採用。E8経由のinvalid pathとは別に追加した。
7. `E7 / low`: snapshot reference equalityがsnapshot identity/freshnessの決定に読めた。採用。fixture checkpoint label metadataの比較だけに限定した。
8. `E-ALL / low`: E1–E5でinsert-above markerが二writer運用と衝突した。採用。RESULTS-E6-E9は末尾へのstrict chronological appendとし、reviewer countersignを後続の独立entryに固定した。

blocking conditionは1と2であり、両方を修正した。3から8もAcceptance作成のblockerではないが、忘却可能な任意事項にせず本文へ固定した。修正版は同じreviewerへread-onlyで再評価を依頼する。

### 2026-07-16T02:03:00+09:00 — Durable review transport correction

初回reviewはOpusのterminal応答として生成されたが、Claude Code TUIのalternate screenとherdrのrecent-screen取得の組合せにより、最初の取得では応答冒頭が欠けた。Opusへ全指摘のcompact restatementを依頼して8件を回収できたため、review内容自体は失われていない。

しかしpane scrollbackをreview transportとして信頼できないことが分かったため、専用のappend-only CS-MD review recordをartifact layoutとCollaboration Protocolへ追加した。以後、terminal outputはauthoritative evidenceにせず、Opusへ許可したreview fileから初回reviewと再評価の全文を回収する。

### 2026-07-16T02:06:47+09:00 — Claude Opus 4.8 re-evaluation

Opusは修正版について8件すべてが本文で解決され、blocking condition 2件も単なるacknowledgementではなくRequired RED/GREENとstatus derivationへ反映されたことを独立に確認した。再評価判定は`妥当`であり、fixture実装前の`ACCEPTANCE-E6-E9.md`作成へ進めるとされた。

Acceptanceで固定すべきlow noteは二つある。E6 SAME-SOURCE REDの選言を一つの具体的なexpected outputへ落とすこと、E9のderive-not-declare要件をExit-level acceptance requirementとして繰り返すことである。これらは専用review recordに保存され、Acceptance authoring依頼へ明示的に渡した。

Authoritative record: [E6–E9 Independent Plan Review](reviews/e6-e9-plan-review.md)

## References

- [Cheap Semantic Model](README.md)
- [E1–E5 Plan](PLAN.md)
- [E1–E5 Acceptance Contract](ACCEPTANCE.md)
- [E1–E5 Results Ledger](RESULTS.md)
- [E1–E5 Exit Audit](EXIT-AUDIT.md)
- [Licium design documentation](../docs/DESIGN.md)
- [Licium Minimal Data Model](../docs/licium-minimal-data-model.md)
- [Identity Generation Hypothesis](../docs/identity-generation-hypothesis.md)

## Review-driven Revision Record — Continued

### 2026-07-16T02:13:39+09:00 — E6 SAME-SOURCE RED disjunction resolved (post-Acceptance red-team)

Acceptance red-team [E6–E9 Acceptance Contract Review](reviews/e6-e9-acceptance-review.md) resolved the SAME-SOURCE RED disjunction
(`両方を消すか、どちらを消したか表現できない`) toward the entailed second horn only. The first horn
(count model erases both / active-count `2 -> 0`) is NOT entailed by candidate 2 and is withdrawn as a
RED observable; it would test algorithm quality, not representational capacity. The pinned RED is now the
occurrence-identity relation: count-only returns `count=1` (View correct) but cannot name the surviving
assertion, while the operation-target model returns `assert#2`. See
[E6–E9 Acceptance Contract Correction 1](ACCEPTANCE-E6-E9.md).
