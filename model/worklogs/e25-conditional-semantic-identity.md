---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, e25, identity, storage
Description: E25 conditional semantic identityのpre-execution predictionと後続実測をappend-onlyで保存する。
---

# E25 Conditional Semantic Identity Worklog

## Pre-execution prediction

bare pair、occurrence-bearing pair、targeted retractは共存できる。storage migrationでrow identityが変わってもbare pairのsemantic multiplicityは変わらず、storage identityをoccurrenceへ昇格するcontrolだけが余分なoccurrencesを出す。

## Execution log

Not executed. Fixture and expected output do not exist.

## Correction 1 — 2026-07-16T16:45:00+09:00

generic member keyを採用せず、`RootBare(root,id,value)`、`RootOccurrence(root,occurrence_id)`、`RootRetraction(root,target)`へ分ける。E25自身がtyped Root inventoryと1／2／1 semantic counts、2 storage rows→1 bare pairを観測する。storage separationの先行evidenceはE14／E10と明記する。

## References

- [Plan](../PLAN-E25-E30.md)
- [TDD Ledger](../TDD-E25-E30.md)

## Acceptance authored — 2026-07-16T23:40:36+09:00

4 expected relationsをfixture実装前に固定した。2 storage rows→1 bare pair、2 retained occurrences、1 active occurrence、typed Root inventory 1／2／1を別relationとして保存する。未実行であり観測結果ではない。

## Actual — 2026-07-17T02:25:00+09:00

4／4 green。storage rows 2→bare pair 1、occurrences 2、active `occ-b` 1、Root inventory 1／2／1。storage IDをoccurrenceへ昇格するnegativeはlocale二occurrencesを生成してstatus 1となった。

## Commit record correction — 2026-07-17T03:00:00+09:00

GREENとnegativeは個別commitでなくbatch commit `09457776`に含まれる。初回4／4 green。PLANの段階別commit contract逸脱はTDD Correction 2で開示した。
