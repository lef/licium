---
Type: WORKLOG
Updated: 2026-07-16T09:35:00+09:00
Status: active
Tags: licium, model, experiment, e24, enrollment, uniqueness, view
Description: E24 repository unionとsingle-owner enrollment invariant境界の事前予測、TDD実行、判断をappend-onlyで保存する。
---

# E24 Single-owner Enrollment Worklog

## Pre-execution Prediction

repository unionは同じopaque login Valueに対するid-a／id-bの二associationを保持する。別relationのunique scopeを評価するViewはowner count 2とuniqueness conflictを返し、安全なsingle ownerを返さない。MIN(id) controlはconflictを隠す。

これはrepository merge failureではなく、independently accepted inputsからsingle-owner enrollment invariantを導出できない境界である。

## Execution Log

Not executed at the time of this entry. Expected TSVs were authored before source、manifest、evaluator。

## 2026-07-16T14:05:00+09:00 — RED

repository unionとexternal single-owner invariantを別tablesにし、evaluator欠落REDを確認した。

## 2026-07-16T14:08:00+09:00 — GREEN

repositoryは二associationsを保持し、別scope relationだけがcandidate count 2をconflictと判定してsafe ownerを返さない。

## 2026-07-16T14:12:00+09:00 — Negative control

arbitrary tie-breakをsafe ownerとして公開する誤りを0-byte expectedとの差で検出する。

## 2026-07-16T14:15:00+09:00 — REFACTOR judgment

候補の保存と安全なserve判定を分離したままにする。抽象化追加なしでtests greenを確認した。

## References

- [Acceptance](../ACCEPTANCE-E19-E24.md)
- [TDD Ledger](../TDD-E19-E24.md)
