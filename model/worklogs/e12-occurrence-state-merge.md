---
Type: WORKLOG
Updated: 2026-07-16T04:38:00+09:00
Status: active
Tags: licium, model, experiment, e12, occurrence, merge
Description: E12の事前予測、実行結果、判断をappend-onlyで記録する。
---

# E12 Occurrence State Merge Worklog

## Recording Rule

Predictionはevaluator初回実行前に固定した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- 同一`(id,value)`でも異なるoccurrence tagを持つ二作用はmerge後も2 occurrenceとして残る。
- 一方だけのtagを対象にremoveでき、他方を残せる。
- content keyだけのmergeは作用の多重度を1へ潰す。
- tag mintingとtombstone GCに関する定数行は非証拠annotationとしてのみ扱う。

## Execution Log

Not executed at the time of this entry.

## References

- [Plan](../PLAN-E10-E15.md)
- [Acceptance](../ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](../reviews/e10-e15-expected-output-review.md)

## Execution — 2026-07-16T04:40:00+09:00

Actual: E12の6 evaluationsは事前固定TSVへ一致した。case-aの異なるtagはmultiplicity 2、case-bの同一tagは1、case-cではocc-bだけinactiveとなりocc-aがactiveで残った。retained operation countは0だった。

Negative control `e12-negative-content-key-merge`はcase-aをmultiplicity 1へcollapseし、inner status 1、固定marker、outer status 0だった。

Observation: supplied state representationは履歴なしでもtargeted retractionの結果状態を保持できる。

Judgment: occurrence identityは必要な作用/stateへ与える候補であり、全entryのCore IDでもoperation historyそのものでもない。一般CRDT convergence、tag生成、tombstone GCは未検証。
