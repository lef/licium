---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e23, replica, root, frontier
Description: E23 shared opaque Root受信後のfrontier normalizationと非結論の事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E23 Frontier Normalization Worklog

## Pre-execution Prediction

同じopaque `rm`を両replicaがfixture deliveryから受信すれば、known descendantを持つr0／ra／rbをfrontierから除きrm一件へnormalizeできる。rm再受信はfrontierを増やさない。

ancestor reductionはgraph定義から構成的に生じる。independentにmintされたopaque merge handlesの収束、content-derived identity、agreement mechanismは検証しない。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T13:42:00+09:00 — RED

四Root DAGと六observationsの2／4／5 receipt multisetsをsourceへ明記し、evaluatorなしのREDを確認した。

## 2026-07-16T13:47:00+09:00 — GREEN

received distinct rootsから、received descendantを持つrootをancestorとして除くfrontierを導出した。replay receiptはcount 5でもdistinct root 4／frontier 1となる。

## 2026-07-16T13:52:00+09:00 — Negative control

naive head appendが`ra/rb`を残す差をstatus 1／固有markerで検出した。shared opaque `rm`という前提自体はcontrol対象外である。

## 2026-07-16T13:55:00+09:00 — Negative scope correction

初版controlのobservation domain不足を発見した。全observationsへ広げ、localを正しく返しつつmerged／replayのancestor accumulationだけを誤るcontrolへ鋭利化した。

## 2026-07-16T13:58:00+09:00 — REFACTOR judgment

closure重複より一query完結性を優先した。物理実装ではmaterialized ancestry index候補だが、本fixtureでは導入しない。

## Pre-execution Correction — 2026-07-16T10:30:00+09:00

Acceptance review F-1を受け、各observationのreceipt multisetと`receipt_count | distinct_root_count | frontier_size` columnsをAcceptance Correction 1へ固定した。expected 2/4/5、2/4/4、1は変更しない。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
