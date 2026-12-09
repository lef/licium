---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e19, delivery, idempotency, occurrence
Description: E19 delivery replayとindependent equal-byte occurrenceの事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E19 Delivery Idempotency Worklog

## Pre-execution Prediction

同じdelivery labelとpayloadの再送は一deliveryへnormalizeできる。異なるdelivery／occurrence labelが同じ`x:y`を持つ場合、occurrence relationは二件を保持し、semantic Set Viewだけが一pairになる。

この区別はrepresentation-givenでありbytesから発見されない。same occurrence tag + same bytesのintentional replayとcollisionは観測不能で、tag mintingは未検証である。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T11:25:00+09:00 — RED setup

sourceはreceipt identity、delivery identity、opaque payload label、occurrence identity、`id:value`を別columnとして保持する。`case-replay`には`delivery-a`の二receiptと独立`delivery-b`、`case-collision`には同じ`delivery-c`の異なる二payloadを置いた。evaluatorを追加せず、missing evaluatorをREDの原因として固定した。

## 2026-07-16T11:28:00+09:00 — RED observation

Predictionどおり最初のmissing evaluatorでinner status 2、targeted testはouter status 1になった。sourceとmanifestがrunnerに到達したこと、まだ意味論を実装していないことを分離して観測した。

## 2026-07-16T11:35:00+09:00 — GREEN implementation

normalization boundaryをdelivery、preservation boundaryをoccurrence、semantic equalityを`id:value` Setとして別queryにした。collisionはopaque label差だけを観測し、canonical bytesの一致やtag mintingの正しさは推論しない。

## 2026-07-16T11:38:00+09:00 — GREEN observation

targeted 4 evaluationsとwrapperがgreen、main totalは132から136になった。これはdelivery-level idempotencyとoccurrence preservationを同時に表現できる一候補の構成的実演であり、delivery／occurrence labelの真正性や生成方式の証明ではない。

## 2026-07-16T11:45:00+09:00 — Negative control

bytes-only collapseを別fixtureで意図的に実装した。これがexpected occurrencesとの差をstatus 1と固有markerで出さなければ、main GREENには独立occurrence保存を判定する力がない。

## 2026-07-16T11:48:00+09:00 — Negative observation

broken evaluatorは`occ-b`だけを失ってinner status 1／固有markerを出し、outerはstatus 0になった。main targeted testも継続greenだった。よってfixture内ではbytes-only collapseを検出できる。

## 2026-07-16T11:52:00+09:00 — REFACTOR judgment

relationごとの独立queryは設計上の観測境界そのものなので統合しない。短い集約のためだけに共通Viewを導入する利益はなく、現段階では変更不要と判断した。targeted／negative testsはともにgreenを再確認した。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
