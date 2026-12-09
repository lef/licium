---
Type: PLAN
Updated: 2026-07-17T15:45:00+09:00
Status: archived
Tags: licium, review, opus, rust, type-safety, e36, e37, e38, e39, e40
Description: Fresh Opusへ渡すE36–E40 Rust type boundary planの独立critical review mandate。
---

# E36–E40 Independent Plan Review Request

## Suspension — 2026-07-17T15:50:00+09:00

このrequestは実行前にsuspendされた。Claude CodeのOpus processは起動しておらず、review fileも作成されていない。当面Opusは使用しない。将来independent reviewが必要な場合は、user directionに従いagy経由のOpusを候補とし、このrequestを黙って再利用せず新しい実行記録を追加する。

## Mandate

Fresh Claude Opus 4.8 high-effort processとしてcommit `8150d5ac`の次を独立critical reviewする。

- `model/PLAN-E36-E40.md`
- `docs/rust-type-safety-and-backend-boundary.ja.md`
- `docs/rust-type-safety-and-backend-boundary.en.md`
- E31–E35 executable evidenceとExit Audit

Rust source／Cargo／ORMはまだ作らない。reviewはplanとdesign contractだけを対象とする。

## Required attack surface

1. jj comparisonがsourceと一致し、表面的newtype列挙に留まらないか。
2. compile-time guaranteeとruntime graph validationを混同していないか。
3. `RootDraft -> CompleteRoot`等がtypestate theatre、state explosion、unsafe escape hatchを招かないか。
4. decode、structural validation、semantic validation、backend snapshot bindingの境界が十分か。
5. ORM排除が手書きmapping boilerplateへ問題を移しただけになっていないか。
6. normalized／packed／KVS／Spannerへ共通domain modelを強制していないか。
7. 巨大traitを避ける一方、細分化しすぎたcapability traitsがtransaction atomicityを壊さないか。
8. `AttemptId` replay未決のままE39の型を固定してしまわないか。
9. GCを`AuditedSweepPlan`にすることでTOCTOU／snapshot freshnessを型が解決したように誤称しないか。
10. E36–E40が反証可能／rejectableで、Rust実装前に判断できる具体的counterexampleを持つか。

さらに、canonical bytes未決、opaque Root、backend-provided IDs、serde／protobuf／SQL entity leakage、async trait object safety、transaction lifetime、error taxonomy、conformance suiteの循環を調べる。

## Output contract

Review全文を`model/reviews/e36-e40-plan-review.md`へCS-MDとして直接作成する。

- Severity順のfindingにstable IDを付ける。
- evidence、impact、minimal correctionを含める。
- Findingsのplan/design反映matrixを要求する。
- Rust／Cargo files、production code、PLAN、design docsは変更しない。
- Review fileだけを`apply_patch`で作成し、commitしない。
- 最終行をexactly `PLAN_REVIEW_ACCEPTED_E36_E40`または`PLAN_REVIEW_CHANGES_REQUIRED_E36_E40`にする。

## References

- [E36–E40 Plan](../PLAN-E36-E40.md)
- [Rust type-safety design](../../docs/rust-type-safety-and-backend-boundary.ja.md)
- [E31–E35 Exit Audit](../EXIT-AUDIT-E31-E35.md)
