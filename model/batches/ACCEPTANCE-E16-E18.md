---
Type: ACCEPTANCE
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, acceptance, tdd, e16, e17, e18
Description: E16–E18のRED identity、逐語expected rows、GREEN最小条件、回帰、Git履歴完全性を実装前に固定するAcceptance契約。
---

# E16–E18 Acceptance Contract

## Recording Rule

本契約はtestおよびimplementation作成前に固定した。以後はappend-onlyとし、誤りはtimestamp付きCorrectionで追記する。expected rowsを実出力へ黙って合わせない。

## TDD Gates

各Eについて次を満たす。

1. expected outputとtestをimplementationより先にcommitする。
2. RED commandを実行し、non-zero statusとfailure reasonをTDD Ledgerへ記録する。
3. RED commitはprivate Git historyへ残し、squashしない。
4. 最小implementationで同じtestをgreenにする。
5. GREEN commit後にREFACTORを検討し、変更または変更不要の理由を記録する。
6. REFACTOR後もtargeted testと回帰をgreenに保つ。

## E16 Pinned Rows

Columns: `observation | root | id | value`。row orderは観測順としてtest runnerが結合し、各SELECT内は`ORDER BY id,value`を持つ。

```text
reader-before<TAB>r0<TAB>x<TAB>old
reader-after<TAB>r0<TAB>x<TAB>old
new-reader<TAB>r1<TAB>x<TAB>new
```

GREENは同じreader transactionがwriter commit後もr0を返し、新transactionだけがr1を返すこと。reader-afterがr1ならRED。mixed rowsを出さないこと。

## E17 Pinned Rows

Columns: `selector | root | id | value`。sort keyはselector ordinalをevaluator内部で固定する。

```text
current-available<TAB>r1<TAB>x<TAB>new
exact<TAB>r0<TAB>x<TAB>old
receipt<TAB>r1<TAB>x<TAB>new
```

GREENはcurrent、explicit root、commit receiptが同じopaque handle interfaceで別stateを選べること。manifest/hash/timestamp形式の採用ではない。

## E18 Pinned Rows

Columns: `observation | root | component | value`。各観測内は`ORDER BY component`。

```text
during-build<TAB>r0<TAB>association<TAB>old-value
during-build<TAB>r0<TAB>relation<TAB>old-target
after-publish<TAB>r1<TAB>association<TAB>new-value
after-publish<TAB>r1<TAB>relation<TAB>new-target
```

GREENはtransaction中readerがr0の二component、commit後readerがr1の二componentを返すこと。current=r1かつcomponent欠落のstateを一行でも返せばRED。

Negative control identity:

```text
script: model/self-test-e18-atomic-publication.sh
inner status: 1
marker: not ok e18-negative-partial-publication (output mismatch)
```

## Boundary Gates

- SQLite WAL observationをbackend-neutral proofと呼ばない。
- `rowid`、wall-clock ordering、sleep durationを判定に使わない。
- thread、network、queue、Spanner simulationを使わない。
- root labelをDigital Identityと呼ばない。
- queue/fast/slow/process topologyをdata modelへ追加しない。
- test runtime temporary database/FIFO以外のgenerated artifactをrepositoryへ残さない。

## Completion Evidence

- [TDD Ledger](TDD-E16-E18.md)に各RED/GREEN/REFACTORのcommand、status、commit ID、判断がある。
- 各EのWORKLOGに事前予測、actual、supported、unsupportedがある。
- final runnerでE16–E18がgreen。
- E18 negative controlが固有mismatchを検出する。
- E1–E15 132 evaluations、legacy 3、既存13 self-testsが回帰しない。
- Git logで契約、各RED、各GREEN、各REFACTOR、final auditが個別commitとして到達可能。
