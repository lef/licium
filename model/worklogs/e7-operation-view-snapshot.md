---
Type: WORKLOG
Updated: 2026-07-16T02:25:00+09:00
Status: active
Tags: licium, model, experiment, e7, operation, snapshot, replay
Description: E7 operation/View/snapshot fixtureの事前予測、実行結果、判断をappend-onlyで記録する。
---

# E7 Operation, View, and Snapshot Worklog

## Recording Rule

Predictionはevaluator初回実行前にPLANとAcceptanceから導出した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- Set-collapse checkpoint Views: c1、c2、c3、c5=`x y`; c0、c4=empty。
- active assertions: c1=op-1; c2=op-1/op-2; c3=op-2; c5=op-5。
- current-state-only historical request c1: `unavailable history-not-recorded`。
- Set-collapse下でhistory-a/history-bのView equality=`true`、history equality=`false`。
- fixture checkpoint label equality: c3/c3=`true`、c3/c4=`false`。

Sort keysはcheckpoint/pair、checkpoint/op_id、reference pair。SQLiteの挿入順と`rowid`は使用しない。

## Execution Log

Not executed at the time of this entry.

## Execution — 2026-07-16T02:27:01+09:00

Command:

```sh
sh model/run-experiments.sh
sh model/self-test-e7-snapshot-replay.sh
```

Actual:

```text
6 E7 evaluations matched their pre-execution expected TSVs.
e7-negative-current-for-historical: inner status 1 at c4, fixed marker present.
self-test outer status 0.
```

The negative control uses c4 rather than a pair-equal checkpoint, sharpening the independent prediction review's F4: current c5 contains `x:y`, while c4 is empty. Main outputs still record c1 as explicitly unavailable for a current-state-only representation and record c3 active occurrence `op-2`.

### Supported observations

- the explicit ordered operation fixture reconstructs c0–c5 active assertions and Set-collapsed Views.
- current-state-only input cannot derive a historical relation it does not store; returning current data for c4 is detected.
- under declared Set-collapse, equal current Views do not imply equal histories.
- checkpoint-label reference equality is distinct from View and history equality.

### Unsupported conclusions

- the constructive fold does not establish event sourcing as Licium architecture.
- fixture checkpoint labels do not define snapshot identity, freshness, transaction, concurrency, retention, or GC semantics.
- Set-collapse remains a declared fixture parameter, not an adopted branch.

Terminal worklog state: `archived` in body. The original `Status: active` frontmatter is retained under append-only recording.

## References

- [E6–E9 Plan](../PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [Independent expected-output review](../reviews/e6-e9-expected-output-review.md)
