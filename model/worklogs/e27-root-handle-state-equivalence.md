---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, e27, root, equivalence, provenance
Description: E27 opaque Root handleとresolved state equalityのpre-execution predictionと後続実測をappend-onlyで保存する。
---

# E27 Root Handle and State Equivalence Worklog

## Pre-execution prediction

異なるopaque handlesは同じsemantic stateへresolveできる。state equivalenceからhandle equality、content addressing、provenance deletionは導出しない。

## Execution log

Not executed. Fixture and expected output do not exist.

## Correction 1 — 2026-07-16T16:45:00+09:00

handle-only equality誤りに加え、state difference 0を理由にRootsをcollapseしてprovenanceを失う逆方向controlを追加する。provenance survivalはannotationでなくRoot別row countsから導出する。

## References

- [Plan](../PLAN-E25-E30.md)
- [TDD Ledger](../TDD-E25-E30.md)

## Acceptance authored — 2026-07-16T23:40:36+09:00

3 expected relationsをfixture実装前に固定した。`e27-ra/rb`はhandle不同かつstate difference 0、`ra/rc`はdifference 1とし、三Rootと各provenance countを残す。未実行である。

## Correction 2 — 2026-07-16T23:55:00+09:00

Review F-A1／F-A10を採用した。ra/rbの二facts、rcに追加する第三fact、bidirectional difference measure、三つの異なるparent handles、RootParent row countの由来とretained-rootsのscopeをAcceptanceへ固定した。expected値は変わらないが、fixture fittingの余地を除いた。

## Actual — 2026-07-17T02:25:00+09:00

3／3 green。ra/rbはhandle不同かつstate difference 0、ra/rcは1。handle-only判定とstate-equal Root collapseはそれぞれstate比較とretained provenanceを壊してstatus 1となった。

## Commit record correction — 2026-07-17T03:00:00+09:00

GREENと二negativeはbatch commit `09457776`に含まれる。初回3／3 green。段階別commitは存在しない。
