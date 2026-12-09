---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, e29, publication, compare-and-swap, conflict
Description: E29 competing Rootsのconditional publicationに関するpre-execution predictionと後続実測をappend-onlyで保存する。
---

# E29 Conditional Publication Worklog

## Pre-execution prediction

同じbaseからの二proposalでは一方だけがCurrentへpublishされ、他方はstale resultになる。loser Root／factsはrepositoryに残り、same proposal retryは新しい作用を作らない。

## Execution log

Not executed. Fixture and expected output do not exist.

## Correction 1 — 2026-07-16T16:45:00+09:00

`AlreadyCurrent`を削除し、`Published | StaleExpected(actual)`の二variantsへ統一する。a-first／b-first各4 stepsを逐語固定し、retryはeffect-idempotentだがresult-idempotentでない。これはfixture order上のclassification／loser retentionでありconcurrency／CAS実験ではない。

## References

- [Plan](../PLAN-E25-E30.md)
- [TDD Ledger](../TDD-E25-E30.md)

## Acceptance authored — 2026-07-16T23:40:36+09:00

4 expected relationsをfixture実装前に固定した。a-first／b-first各4 stepsはそれぞれPublished 1、StaleExpected 3で、loserを含む三Rootsを保持する。これはfixture orderの分類であって並行CASの実測ではない。

## Correction 2 — 2026-07-16T23:55:00+09:00

Review F-A3／F-A4を採用した。初期Current、各Root facts、expected root、writers/new roots、二trace順序をAcceptanceへ固定した。retained-rootsを実際にresolveしたfact count付き三列へ訂正し、loser handleだけでなくloser factsの保持を観測可能にした。relation数は4のままである。

## Actual — 2026-07-17T02:25:00+09:00

4／4 green。各serial traceはPublished 1／StaleExpected 3で、r0=1、ra=2、rb=2 factsをwinnerにかかわらず保持した。unconditional LWWとwinner-only storageは各status 1。実concurrencyは未実施。

## Commit record and review correction — 2026-07-17T03:00:00+09:00

GREENと二negativeはbatch commit `09457776`に含まれる。初回4／4 green。F-F2により初期Currentをrelation化しstep 1もconditionalに計算した。retained fact countsのtrace CROSS JOINはwinner非依存を定義するDemonstrationで、保持behaviorのfalsifiable weightはwinner-only negativeに置く。
