---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, e26, root, checkpoint, delta
Description: E26 full manifest versus delta checkpointのpre-execution predictionと後続実測をappend-onlyで保存する。
---

# E26 Root Materialization Worklog

## Pre-execution prediction

full manifestとcheckpoint plus deltaは同じnormalized facts／active Viewを返せる。これはlayout adoptionではなくsemantic equivalence comparisonであり、parent chainを打ち切るcontrolはancestor factを失う。

## Execution log

Not executed. Fixture and expected output do not exist.

## Correction 1 — 2026-07-16T16:45:00+09:00

linear chainを`r0→ra,rb→rm` diamondへ変更する。full manifestはtombstonesを含むancestor-fact closure。full／delta equalityはdefinitionalと明記し、first-parent-onlyとone-levelの二negative axesを要求する。

## References

- [Plan](../PLAN-E25-E30.md)
- [TDD Ledger](../TDD-E25-E30.md)

## Acceptance authored — 2026-07-16T23:40:36+09:00

5 expected relationsをfixture実装前に固定した。merge parents二件、full／delta各4 resolved facts、`occ-b`だけのactive Viewをdiamond DAGから導出した。両layoutのexpectedは独立にreviewする。未実行である。

## Actual — 2026-07-17T02:25:00+09:00

5／5 green。recursive set traversalはshared ancestor bareを一件に保った。first-parent-onlyは`occ-b`、one-level-onlyはbare ancestorを失い、二negativeが別々にstatus 1となった。

## Commit record correction — 2026-07-17T03:00:00+09:00

GREENと二negativeはbatch commit `09457776`に含まれる。初回5／5 green。段階別commitは存在しない。
