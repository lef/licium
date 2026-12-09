---
Type: WORKLOG
Updated: 2026-07-16T04:38:00+09:00
Status: active
Tags: licium, model, experiment, e14, storage, rotation
Description: E14の事前予測、実行結果、判断をappend-onlyで記録する。
---

# E14 Storage Identity Rotation Worklog

## Recording Rule

Predictionはevaluator初回実行前に固定した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- stable logical labelはstorage-v1からstorage-v2へ写像を更新できる。
- storage-v1だけを参照する再生はobject消失後に失敗する。
- logical labelから現行storage-v2を解決する再生は成功する。
- old exact bytesの再生はold objectがpinされなければ保証されない。
- stable logical identityの構成可能性は非証拠annotationであり、このfixtureの観測から証明しない。

## Execution Log

Not executed at the time of this entry.

## References

- [Plan](../PLAN-E10-E15.md)
- [Acceptance](../ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](../reviews/e10-e15-expected-output-review.md)

## Execution — 2026-07-16T04:40:00+09:00

Actual: E14の5 evaluationsは事前固定TSVへ一致した。logical-aのstorage mappingはv1からv2へ変化し、absent storage-v1の直接再生はunavailable、logical mapping経由はavailable、unpinned v1 exact bytesはunavailableだった。

Negative control `e14-negative-storage-id-as-logical-id`はabsent storage IDをlogical identityとして扱いunavailableを返してinner status 1、固定marker、outer status 0だった。

Observation: supplied mappingではstable logical referenceとrotatable storage identityを分離すると現行参照を維持できる一方、旧exact bytesは別pinを要する。

Judgment: stable logical identityをどう構成するか、hash/handle/canonical bytesの採用は未決定。constructibility annotationは証拠に数えない。
