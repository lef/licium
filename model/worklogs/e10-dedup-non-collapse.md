---
Type: WORKLOG
Updated: 2026-07-16T04:38:00+09:00
Status: active
Tags: licium, model, experiment, e10, deduplication, semantics
Description: E10の事前予測、実行結果、判断をappend-onlyで記録する。
---

# E10 Deduplication without Semantic Collapse Worklog

## Recording Rule

Predictionはevaluator初回実行前にPLAN、Acceptance、独立expected-output reviewから固定した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- byte-identicalな2 associationは1 content objectへ物理重複排除できる。
- `(id,value)` associationは2行のままで、source、occurrence、Profile interpretationも保持できる。
- contentだけへのcollapseではassociation、source、occurrence、Profileの区別が失われる。
- content addressingは物理選択肢であり、Minimal Semantic Coreへの追加とは判定しない。

## Execution Log

Not executed at the time of this entry.

## References

- [Plan](../PLAN-E10-E15.md)
- [Acceptance](../ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](../reviews/e10-e15-expected-output-review.md)

## Execution — 2026-07-16T04:40:00+09:00

Actual: E10の5 evaluationsは事前固定TSVへ一致した。content objectは1行、semantic associationは2行、conditional metadataは4行、Profile-derived interpretationは4行だった。content-only groupingはID、intent、occurrence、sourceの各入力2件を1件へ潰す差を出した。

Negative control `e10-negative-association-collapse`はassociation 2行を1行へ潰してinner status 1、固定markerを発生させ、outer self-testはstatus 0だった。

Observation: このfixtureでは物理content共有とsemantic association非collapseを同時に表現できる。

Judgment: content addressingは採用しない。Minimal Semantic Coreは`(id,value)`のまま、source/occurrenceはconditional repository state、Profile interpretationは上位意味論として扱う。
