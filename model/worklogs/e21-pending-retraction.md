---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e21, retraction, tombstone, order
Description: E21 add-before／retract-before、pending tombstone、二negative controlsの事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E21 Pending Retraction Worklog

## Pre-execution Prediction

add-first、retract-first、duplicate-retractの三pathは、両input受信後に`occ-old` inactive、`occ-new` activeへnormalizeする。retract-firstは対象add不在でもtombstoneを保持しなければならない。

pair-wide retractは`occ-new`を誤って消し、add-must-precede evaluatorはretract-firstで`occ-old`を誤って復活させると予測する。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T12:50:00+09:00 — RED setup

add-first、retract-first、duplicate-retractのreceipt順をsourceへ明示し、evaluatorなしでREDを開始した。

## 2026-07-16T12:52:00+09:00 — RED observation

missing evaluatorだけを原因とするinner 2／outer 1を観測した。

## 2026-07-16T12:58:00+09:00 — GREEN implementation

retractionをpending可能なadditive recordとして保持し、全receipt受領後のViewをtarget occurrenceの存在差で構成した。

## 2026-07-16T13:00:00+09:00 — GREEN observation

三順序の最終Viewが`occ-new`一件へ一致し、duplicate retractionも一targetへnormalizeされた。これは全eventが到着した有限snapshot下の観測である。

## 2026-07-16T13:06:00+09:00 — Negative controls

identity axisのpair-wide誤りとorder axisのpending tombstone喪失を独立controlsにした。任意failureではなく各status 1／markerを要求する。

## 2026-07-16T13:09:00+09:00 — Negative observations

予測どおりpair-wideは三active rowsを失い、order-sensitiveはretract-firstだけoldを復活させた。outerは二controlsの両方を確認してgreenになった。

## 2026-07-16T13:12:00+09:00 — REFACTOR judgment

correct／pair-wide／order-sensitive predicatesを比較可能な独立SQLとして残す。抽象化による意味差の隠蔽を避け、変更なしでtests greenを確認した。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
