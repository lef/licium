---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, e28, immutable, retry, collision
Description: E28 immutable put retry versus collisionのpre-execution predictionと後続実測をappend-onlyで保存する。
---

# E28 Immutable Put Contract Worklog

## Pre-execution prediction

同じobject ID／payloadのretryはstate不変、同じID／異なるpayloadはcollisionとなる。LWWはcollisionを隠すためnegative controlで拒否する。

## Execution log

Not executed. Fixture and expected output do not exist.

## Correction 1 — 2026-07-16T16:45:00+09:00

E19 collisionの言い換えをやめる。同じsemantic factsを持つ二exact representationsを同じobject IDへ提示するcollisionと、別object IDsで保持して同じsemantic projectionを得るcaseを交差させる。exact labelをcanonical bytes／hash／collision-freeとは呼ばない。

## References

- [Plan](../PLAN-E25-E30.md)
- [TDD Ledger](../TDD-E25-E30.md)

## Acceptance authored — 2026-07-16T23:40:36+09:00

4 expected relationsをfixture実装前に固定した。same ID／same exact representation、same ID／different representation、different RK Objects／same semantic projectionを分離した。`object-a2`はPO repackではない。未実行である。

## Correction 2 — 2026-07-16T23:55:00+09:00

Review F-A2／F-A8を採用した。S/Tを具体的fact sets、第三列をbidirectional semantic difference countとして固定し、0／1をfixtureより先に導出可能にした。result分類のtrue-by-construction性と判定力を置くrelationsも明記した。

## Actual — 2026-07-17T02:25:00+09:00

4／4 green。object-aはencoding-v1を保持し、encoding-v2提示を拒否した一方、別object-a2は同semantic projectionで保持された。representation LWWとsemantic storage collapseは各status 1。

## Commit record correction — 2026-07-17T03:00:00+09:00

GREENと二negativeはbatch commit `09457776`に含まれる。初回4／4 green。段階別commitは存在しない。bare role factはaccepted oracleのexperiment-local fixtureであり、他Eのvocabularyへ一般化しない。
