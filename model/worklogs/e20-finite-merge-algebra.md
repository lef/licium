---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e20, merge, idempotency, commutativity, associativity
Description: E20 finite ACI pathとoccurrence／retraction preservationの事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E20 Finite Merge Algebra Worklog

## Pre-execution Prediction

static set-SQLで15 pathsが同じnormalized rowsを返すこと自体はtrue-by-constructionである。観測の価値は、同じnormalizationが二independent occurrencesと一retraction targetを失わず、bytes-only controlが失敗することに置く。

retractionはadditive tombstone rowとして保持し、対象addより先にfoldされても失わない。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T12:05:00+09:00 — RED setup

Aは`add occ-a`、Bは同値bytesの独立`add occ-b`、Cは`retract occ-a`を持つ。12 full pathsはABCの同じ有限入力集合、3 idempotent pathsは同じreplicaを二slotで受け取る。sourceにpath入力を明示し、evaluatorを欠いた状態をREDとした。

## 2026-07-16T12:08:00+09:00 — RED observation

最初のpath evaluator欠落でinner status 2、outer status 1を観測した。SQL結果の不一致ではなく未実装が原因である。

## 2026-07-16T12:18:00+09:00 — GREEN implementation

mergeはinput rowsの`DISTINCT` unionとして表し、各pathのnormalized stateとreference scopeの対称差を数える。これは分散transportやconcurrent timingの実験ではなく有限set algebraの実演である。保存性はpath mismatchとは別relationで測る。

## 2026-07-16T12:21:00+09:00 — GREEN observation

targeted 4 relations、wrapper、main 140がgreenになった。15 pathsの一致だけから実システムのACIを推論しない。有限fixtureではadditive recordsが順序labelやduplicate inputにかかわらず同じnormalized setを作り、targeted retraction後も独立`occ-b`を保持した。

## 2026-07-16T12:27:00+09:00 — Negative control

order-independentであってもbytes-only identityならtargeted retractionが独立occurrenceまで消す。この破壊をactive outputの非空expectedで検査する。

## 2026-07-16T12:30:00+09:00 — Negative observation

broken evaluatorはactive outputを空にし、expected `occ-b`との差、inner status 1、固有markerを出した。outer status 0とmain greenを確認した。したがって有限fixtureは「順序非依存なら十分」という誤った結論を拒否する。

## 2026-07-16T12:34:00+09:00 — Fixture correction

最初のsourceはpath名だけをpermuteし、全full pathのpositionをABCとしていた。結果集合は正しいが入力順fixtureとして弱い。Git上の旧sourceと成功結果を保持したまま、path prefixから実際のreplica順を生成するよう訂正した。

## 2026-07-16T12:37:00+09:00 — Correction observation

direct inspectionで`acb-left=ACB`、`cba-right=CBA`を確認した。targeted／negative testsはgreenを維持した。この訂正はexpectedに合わせる変更ではなく、既存Acceptanceの入力制約へsourceを合わせる変更である。

## 2026-07-16T12:40:00+09:00 — REFACTOR judgment

fixture入力、set normalization、reference comparisonを現在の別table／CTEのまま保つ。抽象化を増やさず、directly inspectableな有限モデルを優先した。全targeted／negative testsを再実行してgreenを確認した。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
