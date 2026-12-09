---
Type: WORKLOG
Updated: 2026-07-16T04:38:00+09:00
Status: active
Tags: licium, model, experiment, e13, deduplication, domain
Description: E13の事前予測、実行結果、判断をappend-onlyで記録する。
---

# E13 Deduplication Domain Worklog

## Recording Rule

Predictionはevaluator初回実行前に固定した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- global domainでは同じsecret bytesがtenant間で同一objectへ写像される。
- tenant-scoped domainでは同じbytesでも異なるobjectへ写像される。
- これは共有objectの観測差を示すだけで、confidentiality、oracle、exploitの成立は検証しない。
- secret bytesはsourceに存在するがexpected outputへは一切出さない。

## Execution Log

Not executed at the time of this entry.

## Implementation Sharpening

E4から持ち越した「異なるsource IDが同値Valueを共有したときValues-only出力では出自が消える」という比較観点は、E13のglobal/scoped mappingで具体化する。これを忘却可能な任意事項には戻さない。

## References

- [Plan](../PLAN-E10-E15.md)
- [Acceptance](../ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](../reviews/e10-e15-expected-output-review.md)

## Execution — 2026-07-16T04:40:00+09:00

Actual: E13の4 evaluationsは事前固定TSVへ一致した。global mappingは2 tenantで`object-global`を共有し、scoped mappingは`object-a`、`object-b`へ分離した。COUNT(DISTINCT object label)からglobal=`shared`、scoped=`not-shared`が導出された。

Negative control `e13-negative-cross-tenant-dedup`はscoped期待にglobal共有を返し、inner status 1、固定marker、outer status 0だった。`SECRET-XYZ`はsourceに存在し、全expected TSVに存在しない。

Observation: dedup domainの選択は同値Valueの物理共有範囲と出自保持を変える。

Judgment: tenant scopeはrepository policyでありCoreではない。confidentiality、oracle、security exploitはannotationの宣言どおり未検証で、観測結果として数えない。
