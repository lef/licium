---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, tdd, red, green, refactor, e19, e20, e21, e22, e23, e24
Description: E19–E24のcontract、review、RED、GREEN、negative control、REFACTOR、回帰、commitをappend-onlyで保存するTDD台帳。
---

# E19–E24 TDD Ledger

## Recording Rule

Entryは時系列で末尾へappendする。失敗、誤予測、review finding、actual、commit IDを削除または成功結果へ書き換えない。Correctionは元記録を残して追記する。

## 2026-07-16T08:20:00+09:00 — Draft model and plan fixed

Distributed Attribute／Relation Repositoryの日英design hypothesisとE19–E24 draft PLANをfixtureなしで作成した。

```text
d356acf9 Draft distributed attribute repository model and E19-E24 plan
```

## 2026-07-16T09:10:00+09:00 — Independent plan review

Fresh Claude Opus 4.8 high-effort processがcommit `d356acf9`と既存E1/E6/E10/E12/E16–E18 evidenceをread-only reviewした。review以外を変更せず、verdict `VALID AFTER CHANGES`と全findingを保存した。

```text
06780fef Record independent E19-E24 plan review
```

Blocking findingsはoccurrence-tag collision assumption、monotone tombstone、E21 order-axis control、opaque-signal selection、shared opaque merge Root assumption、E24 boundary precisionだった。

## 2026-07-16T09:20:00+09:00 — Plan revised from all findings

全findingを採用し、PLAN本文とRevision Record、日英design caveatを更新した。

```text
8ef74858 Revise E19-E24 plan from independent review
```

## 2026-07-16T09:35:00+09:00 — Acceptance and expected outputs authored

source、manifest、evaluator、self-testより先にAcceptance contractと22 expected TSVを作成した。

```text
main additions: E19 4 + E20 4 + E21 4 + E22 3 + E23 3 + E24 4 = 22
negative identities: 7 in 6 outer scripts
expected main total: 132 + 22 = 154
```

E21はpair-wideとorder-sensitiveの二negative identitiesを持つ。E23はshared fixture-delivered `rm`だけを扱い、independent merge-root generationを扱わない。次はfixture実装前のAcceptance／expected-output independent reviewである。

## 2026-07-16T10:20:00+09:00 — Acceptance review completed

Fresh Opus processが22 expected TSVをbyte inspectionし、20 relationsをuniquely derivable、E23 receipt countsをunderspecified、E22 authority selectionをoutput-indiscriminatingと判定した。全TSVは当時のAcceptance blockと逐語一致し、count／sort／empty fileは整合していた。

```text
417a34e8 Record independent E19-E24 acceptance review
verdict: VALID AFTER CHANGES
```

## 2026-07-16T10:30:00+09:00 — Acceptance Correction 1 authored

F-1のreceipt multiset／columnsとLOW scopesを追記した。F-2はcode inspectionへ格下げせず、E22 Profileをopaque `profile-one/two`へ変更してValue stringsと切り離し、value-keyed negative controlを追加した。旧selected rowsと7-identity countはreviewとGit historyに残る。normative totalは8 negative identities in 6 scripts、main 22／154 totalは不変。

## 2026-07-16T11:05:00+09:00 — Acceptance Correction 1 countersigned

同じfresh Opus processがCorrection 1だけを再評価し、F-1からF-5の解消、22 main／154 total、8 negative identities in 6 scriptsを再計数した。review本文をappend-onlyで保存し、exact marker `ACCEPTANCE_CORRECTION_ACCEPTED_E19_E24`でfixture着手可能と署名した。

```text
81837a2d Accept corrected E19-E24 authoring contract
```

## 2026-07-16T11:10:00+09:00 — Targeted runner refactor

### Prediction

既存runnerのmanifest discoveryだけを拡張し、experiments rootに加えて単一experiment directoryを直接渡せるようにしても、既存132 evaluations、legacy 3 cases、14 standalone self-testsの観測は変わらない。

### Before

```text
sh model/run-experiments.sh -> 132 evaluations passed
sh model/verify.sh -> 3 cases passed
model/self-test-*.sh -> 14 passed
```

### Change

引数directory自身に`manifest.tsv`があればそれだけを実行し、なければ従来どおり直下の各experimentを探索する。SQL、比較、status codeの意味論は変更しない。

### Actual

実装後の実測は次commitの末尾記録へ追記する。失敗した場合もこのPredictionとBeforeを残す。

## 2026-07-16T11:14:00+09:00 — Targeted runner refactor actual

```text
sh model/run-experiments.sh -> 132 evaluations passed
sh model/run-experiments.sh model/experiments/e19-delivery-idempotency -> status 2, no manifest.tsv found
sh model/verify.sh -> 3 cases passed
model/self-test-*.sh -> 14 passed
sh -n model/run-experiments.sh -> status 0
```

単一directory指定は認識され、RED fixture作成前なのでmanifest不在をstatus 2で正しく報告した。既存root探索と全回帰はPredictionどおり不変だった。

## 2026-07-16T11:25:00+09:00 — E19 RED authored

Acceptanceで固定済みのexpected TSVは変更せず、receipt source、4-row manifest、GREENにも継続利用するtargeted testだけを追加した。evaluatorは意図的にまだ存在しない。

### Prediction

最初のmanifest rowが要求する`evaluate-delivery-normalization.sql`をrunnerが見つけられずinner status 2、targeted wrapperはその失敗をouter status 1として報告する。

### Actual

実測はRED実行後の追記へ保存する。

## 2026-07-16T11:28:00+09:00 — E19 RED observed

```text
fixture not found: model/experiments/e19-delivery-idempotency/evaluate-delivery-normalization.sql
not ok e19-delivery-idempotency-targeted: inner status 2
outer status: 1
```

missing evaluator、inner 2、outer 1を個別にassertし、RED原因がSQL errorやexpected mismatchではないことを確認した。expected TSVは変更していない。

## 2026-07-16T11:35:00+09:00 — E19 GREEN implementation

4 evaluatorsを追加した。delivery normalizationはreceipt数とdistinct opaque payload label数を別々に集約する。occurrence relationはoccurrence tagを保持し、semantic Setだけが`case_id,id,value`へ射影する。collision diagnosticは同じdeliveryで複数payload labelが観測された場合だけ出力する。

### Prediction

targeted runnerは固定済み4 expected TSVを変更せず4 evaluations passed、wrapper status 0になる。

### Actual

実測はGREEN実行後の追記へ保存する。

## 2026-07-16T11:38:00+09:00 — E19 GREEN observed

```text
ok e19-delivery-normalization
ok e19-occurrences
ok e19-semantic-set
ok e19-collision-diagnostics
4 evaluations passed
ok e19-delivery-idempotency-targeted
main runner: 136 evaluations passed
```

expected TSVは契約commitの内容を維持した。二receiptは一deliveryへnormalizeされ、同値bytesの二occurrencesは保持され、semantic Setだけが一rowになり、opaque payload差はcollisionとして出た。

## 2026-07-16T11:45:00+09:00 — E19 negative control authored

意図的に`id,value`でgroup化して一occurrenceだけを返すbroken evaluatorとouter self-testを追加した。outerは任意non-zeroではなく、inner status 1とexact marker `not ok e19-negative-bytes-only-collapse (output mismatch)`の両方だけを受理する。

### Prediction

broken evaluatorは`occ-a`だけを返して固定expectedの`occ-b`を失い、inner status 1になる。outer self-testは指定markerを確認してstatus 0になる。main E19 targeted testはgreenのままである。

### Actual

実測はnegative-control実行後の追記へ保存する。

## 2026-07-16T11:48:00+09:00 — E19 negative control observed

```text
-case-replay<TAB>occ-b<TAB>x<TAB>y
not ok e19-negative-bytes-only-collapse (output mismatch)
ok e19-delivery-idempotency-negative-control
outer status: 0
targeted main: ok e19-delivery-idempotency-targeted
```

negative evaluatorは予測した一rowだけを失い、inner mismatch以外の失敗ではouterがgreenにならない条件を満たした。

## 2026-07-16T11:52:00+09:00 — E19 REFACTOR decision

source／evaluatorを再読した。4 queriesはそれぞれdelivery normalization、occurrence preservation、semantic projection、collision diagnosticsという異なるrelation boundaryを表し、共通Viewへ抽出すると検証対象の境界を隠す。SQLは短く重複も限定的なので、実装変更なしを選んだ。

```text
sh model/test-e19-delivery-idempotency.sh -> 4 evaluations passed; targeted ok
sh model/self-test-e19-delivery-idempotency.sh -> exact mismatch detected; outer status 0
```

REFACTOR gateは「変更したふり」ではなく、変更不要理由とgreen維持の実測で閉じる。

## 2026-07-16T12:05:00+09:00 — E20 RED authored

固定expectedを変更せず、A/B/Cのadditive records、12 full paths、3 duplicate-input idempotent paths、4-row manifest、targeted testを追加した。left/right labelは有限set-union harnessではtrue-by-constructionであり、grouping algorithmの実装を主張しない。evaluatorは未作成である。

### Prediction

missing `evaluate-path-mismatches.sql`でinner status 2、wrapper outer status 1になる。

### Actual

実測はRED実行後に追記する。

## 2026-07-16T12:08:00+09:00 — E20 RED observed

```text
fixture not found: model/experiments/e20-finite-merge-algebra/evaluate-path-mismatches.sql
not ok e20-finite-merge-algebra-targeted: inner status 2
outer status: 1
```

missing evaluatorをexact path、inner 2、outer 1で確認した。expectedは変更していない。

## 2026-07-16T12:18:00+09:00 — E20 GREEN implementation

pathごとのinput recordsをset-normalizeし、sourceで指定したreference scopeのrecordsとの対称差を数えるevaluatorを追加した。ほか三relationは全additive state、targeted retraction適用後のactive occurrence、occurrence／target／semantic pairの保存数を独立に出す。

### Prediction

15 pathsのmismatchは全0、normalized stateは二addと一retractを保持し、activeは`occ-b`だけ、countsは2／1／1になる。targeted 4 evaluationsとwrapperがstatus 0、main totalは140になる。

### Actual

実測はGREEN後に追記する。

## 2026-07-16T12:21:00+09:00 — E20 GREEN observed

```text
ok e20-path-mismatches
ok e20-normalized-state
ok e20-active-occurrences
ok e20-preservation-counts
4 evaluations passed
ok e20-finite-merge-algebra-targeted
main runner: 140 evaluations passed
```

全expectedは事前固定のまま一致した。全0 pathはset constructionからのentailmentであり、反証力は二occurrences、一target、active `occ-b`を失わない非空relationに置く。

## 2026-07-16T12:27:00+09:00 — E20 negative control authored

retractionをtarget occurrenceではなく同じ`id,value`全体へ適用するbroken evaluatorを追加した。この実装は順序非依存でも`occ-b`を消す。outerはinner status 1とexact markerだけを受理する。

### Prediction

broken active outputは0 rowsとなり、固定expected `occ-b x y`との差で指定mismatchを出す。outerはstatus 0、main targetedはgreenを維持する。

### Actual

実測は実行後に追記する。

## 2026-07-16T12:30:00+09:00 — E20 negative control observed

```text
-occ-b<TAB>x<TAB>y
not ok e20-negative-bytes-only-merge (output mismatch)
ok e20-finite-merge-algebra-negative-control
outer status: 0
targeted main: ok e20-finite-merge-algebra-targeted
```

bytes-only mergeは予測どおり独立occurrenceを消した。これによりE20の判定力をpathの全0ではなくpreservation failureへ接続した。

## 2026-07-16T12:34:00+09:00 — E20 implementation audit found weak path inputs

GREEN／negative後のREFACTOR auditで、12 path labelsは`abc`から`cba`を列挙していたが、sourceの`input_position`は全pathをA,B,Cの順で生成していたことを発見した。set-normalized resultとexpectedは変わらないためtestsはgreenだったが、「6 permutations」というFixture Constraintを入力が直接instantiateしていなかった。

### Correction

non-idempotent pathの先頭三文字からposition 1–3のreplicaを生成するようsourceを訂正する。過去のGREEN観測は削除せず、結果一致だけではfixtureの鋭さを保証しない実例として残す。

### Prediction

`acb`はA,C,B、`cba`はC,B,Aとしてsourceに入り、set evaluatorの4 expectedとnegative controlは不変のままgreenになる。

### Actual

訂正後にsource rowsを直接inspectしてから追記する。

## 2026-07-16T12:37:00+09:00 — E20 path correction observed

```text
acb-left<TAB>ACB
cba-right<TAB>CBA
ok e20-finite-merge-algebra-targeted
ok e20-finite-merge-algebra-negative-control
```

入力順がpath labelと一致し、main／negative resultsは不変だった。left/right groupingは依然labelであり、set-union結果がgroupingに依存しないことの構成的実演という限界は変わらない。

## 2026-07-16T12:40:00+09:00 — E20 REFACTOR decision

path generation訂正後に再監査した。sourceのpath table／input tableとevaluatorのactual／reference／symmetric differenceは、fixture、candidate normalization、comparisonを分離している。共通View化は短縮よりもこの分離を曖昧にするため追加変更なしとした。

```text
targeted: 4 evaluations passed; wrapper ok
negative: exact e20-negative-bytes-only-merge mismatch; outer ok
```

E20を閉じるが、実分散実行、unbounded replicas、tag collision detection、永久retentionは未検証のままである。

## 2026-07-16T12:50:00+09:00 — E21 RED

三pathのordered event source、manifest、targeted testだけを追加した。Predictionはmissing first evaluatorによるinner 2／outer 1。実測は次の追記に残す。

## 2026-07-16T12:52:00+09:00 — E21 RED observed

`evaluate-retained-occurrences.sql` missing、inner status 2、outer status 1を確認した。expectedは未変更。

## 2026-07-16T12:58:00+09:00 — E21 GREEN implementation

全receiptを先に保持し、active Viewだけをtarget occurrenceのretract存在で導出する4 evaluatorsを追加した。Predictionは4 passes、main 144。順序はsourceの観測対象だが正しいfoldはseqに依存しない。

## 2026-07-16T13:00:00+09:00 — E21 GREEN observed

4 evaluations、targeted wrapper、main 144がgreen。retract-firstでも`occ-old`はinactive、`occ-new`だけactive、duplicate receiptは2 raw／1 targetになった。expectedは変更していない。

## 2026-07-16T13:06:00+09:00 — E21 two negative controls

pair-wide retractionと「addが先に見えた場合だけretractを保持」の二broken evaluatorsを別inner runsにした。各inner status 1と各exact markerを一outer scriptが個別検査する。Predictionは前者が全同値occurrencesを消し、後者がretract-firstの`occ-old`を誤ってactiveにする。

## 2026-07-16T13:09:00+09:00 — E21 negatives observed

pair-wideはexpectedのactive三rowsを全削除、order-sensitiveは`retract-first occ-old`を一row余分に出した。両innerはstatus 1／各marker、outerはstatus 0、main targetedはgreen。二つのfailure axisを識別できた。

## 2026-07-16T13:12:00+09:00 — E21 REFACTOR decision

active predicateの重複はあるが、main queryと二broken controlsの差そのものが検査対象なのでhelperへ隠さない。短いstatic SQLを維持し変更不要とした。targeted 4 relationsと二negative identitiesを再実行してgreen。

## 2026-07-16T13:22:00+09:00 — E22 RED

二associationとopaque Profile→authority mapping、3-row manifest、targeted testを追加しevaluatorを欠いた。実測はmissing first evaluator、inner 2／outer 1。Correction 1のexpectedを維持した。

## 2026-07-16T13:25:00+09:00 — E22 GREEN

repository relation、authority joinによるsingleton selection、candidate count由来diagnosticを実装した。3 evaluations／targeted green、main 147。`profile-one→engineering`、`profile-two→sales`はValue bytesをpredicateに使わず導出され、expected未変更。

## 2026-07-16T13:30:00+09:00 — E22 negative controls

storage LWWで一associationを失うcontrolと、authority mappingを読まずProfile label bytesをValue検索するcontrolを別inner runsで追加。両方がinner 1／固有marker、outer 0になり、main targetedはgreen。前者はrepository preservation、後者はopaque authority keyingを判定した。

## 2026-07-16T13:33:00+09:00 — E22 REFACTOR decision

repository、selection、diagnosticの三query境界が設計上の分離なので統合しない。targeted 3 relationsと二negative identitiesをgreenで再確認し、変更不要とした。

## 2026-07-16T13:42:00+09:00 — E23 RED

parent DAGとCorrection 1の全receipt multiset、manifest、targeted testを追加し、missing frontier evaluatorでinner 2／outer 1を観測した。shared `rm`はfixture-given opaque handleである。

## 2026-07-16T13:47:00+09:00 — E23 GREEN

recursive ancestor closureから各observationのreceived rootsをfrontier reductionし、merged observationの分類とreceipt／distinct root／frontier countsを導出した。3 evaluations／targeted green、main 150。expected未変更。これはshared `rm` receipt後の収束であり、merge Root生成合意の証明ではない。

## 2026-07-16T13:52:00+09:00 — E23 negative control

merged observationsで`ra/rb/rm`を全てHeadとしてappendするbroken evaluatorはancestor rowsを余分に出し、inner 1／exact markerになった。outer 0、main green。frontier reduction欠落を検出した。

## 2026-07-16T13:55:00+09:00 — E23 negative scope correction

最初のbroken evaluatorはmerged observationsだけをdomainにし、local／replay expected rowsの欠落もmismatchへ混入していた。failure原因をnaive head appendだけへ限定するため全observationsを出し、`r0`だけを除外するよう訂正した。訂正後はlocal rowsが一致し、after-merge／replayでancestor `ra/rb`を余分に出す差だけでinner 1／marker、outer 0となった。

## 2026-07-16T13:58:00+09:00 — E23 REFACTOR decision

recursive closureは三evaluatorsに重複するが、harnessは一query一fresh databaseで共通temporary Viewを共有できない。runner contractを広げず各SQLをself-containedに保つ。targeted／sharpened negative greenを確認し変更不要とした。

## 2026-07-16T14:05:00+09:00 — E24 RED

同一opaque Valueを持つ二associationsと別unique-scope relation、manifest、targeted testを追加。missing first evaluatorでinner 2／outer 1を観測し、0-byte safe-owner expectedを維持した。

## 2026-07-16T14:08:00+09:00 — E24 GREEN

union保存、scope join candidates、count由来conflict、count=1だけをserveするsafe-ownerを実装。4 evaluations／targeted green、main 154。二candidatesのためsafe-ownerは0-byteのまま一致した。Value prefix／email syntaxは読まない。

## 2026-07-16T14:12:00+09:00 — E24 negative control

conflict時にも`MIN(id)`をownerとして返すbroken evaluatorはempty expectedへ一rowを追加し、inner 1／exact marker。outer 0、main green。repository unionの失敗ではなくexternal uniquenessを安全にserveできない境界を検出した。

## 2026-07-16T14:15:00+09:00 — E24 REFACTOR decision

candidate、diagnostic、safe outputを別relationsに保つことがfailure boundaryを明示するため統合しない。targeted 4とnegative 1をgreenで再確認し、変更不要。E19–E24 implementation cyclesを完了した。

## 2026-07-16T14:40:00+09:00 — Full regression and final countersign

main 154、legacy 3、pre-E19 self-tests 14、new outer 6／negative identities 8、state checks 4、targeted 6を再実行した。expectedはaccepted Correction 1以降byte不変。ORDER BY、rowid、prohibited runtime、0-byte output、sh syntax、Git whitespaceを検査した。

CS-MD初回full runはcompletion snapshotの`## References`欠落を1 MUSTとして検出した。失敗を残し、Referencesを追加して再実行し、87 files／0 MUST／455 SHOULDになった。

Fresh Opus processは全fixture／controls／history／layer boundaryを再評価し、commit `5371a694`で`FINAL_COUNTERSIGN_ACCEPTED_E19_E24`を保存した。E22 controlの軽さはnon-blockingとして記録された。

## 2026-07-16T14:44:00+09:00 — Expanded final pass

Exit Audit追加後に全gateを再実行し、main 154、legacy 3、state 4、distributed suite 6 targeted／8 negative、全standalone self-tests 20、CS-MD 0 MUST／456 SHOULD、sh syntax、Git whitespaceがgreenだった。pre-Audit 455 SHOULD countはExit Audit Correction 1で保持・訂正した。

## 2026-07-16T14:50:00+09:00 — Private publication

`main`を許可済みprivate `origin`へforward pushし、local／remote hash `e7081a73429cc90831336077997d552bed7de3a3`の一致を確認した。public operationは実行していない。publication evidence commitを追加後、final private pushを行う。

## References

- [Plan](PLAN-E19-E24.md)
- [Acceptance](ACCEPTANCE-E19-E24.md)
- [Plan Review](reviews/e19-e24-plan-review.md)
