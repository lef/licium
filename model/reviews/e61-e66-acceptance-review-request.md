---
Type: REVIEW
Updated: 2026-07-17T21:45:00+09:00
Status: active
Tags: licium, model, acceptance, review-request, e61, e66
Description: fixture未実装状態のE61–E66 Acceptanceと35 expected relationsに対するcritical review依頼。
---

# E61–E66 Acceptance Review Request

## Task

[Acceptance](../ACCEPTANCE-E61-E66.md)、[Plan](../PLAN-E61-E66.md)、35 `model/experiments/e6[1-6]-*/expected-*.tsv`をread-onlyでcritical reviewする。source fixture、evaluator、runnerはまだ存在しない。

## Required Checks

1. relation schemasとrowsは各PLAN predictionを判定できるか。
2. expected自体に結論を埋めただけのfalse-green、constant-output可能性がないか。
3. negative identitiesはAccepted relationと同じshapeでmeaningful mismatchを作れるか。
4. E61 closure外secret、E62 physical handler、E63 semantic limit、E64 minimal roles、E65 cache／peer、E66 linkageをnon-vacuousにできるか。
5. missing、explicit empty、complete-empty、unavailable、invalid、incompleteが混同されていないか。
6. sorted expected rowsに矛盾、重複、column mismatch、insufficient evidenceがないか。
7. implementation前に訂正すべき過剰な設計winnerがないか。

## Required Output

findingを重要度順に`experiment / severity / issue / consequence / minimal correction`で記録する。最後に`妥当`、`修正後妥当`、`再設計が必要`を明示する。

review全文を新規CS-MD `model/reviews/e61-e66-acceptance-review.md`だけへ保存し、既存ファイルを変更しない。完了後`ACCEPTANCE_REVIEW_SAVED`と表示する。

## References

- [Acceptance](../ACCEPTANCE-E61-E66.md)
- [Plan](../PLAN-E61-E66.md)
