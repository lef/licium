---
Type: WORKLOG
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, e16, shadow-read, sqlite
Description: E16 shadow-read snapshot consistencyの事前予測、TDD実行、判断をappend-onlyで記録する。
---

# E16 Shadow-read Worklog

## Pre-execution Prediction

SQLite WALのreader transactionは最初のreadでr0 snapshotへbindし、別connectionがr1をcommitした後もr0を返す。commit後に開始した新readerはr1を返す。

これはSQLite reference backendの観測であり、Liciumのbackend-neutral contractとして採用する候補は「一read中にCommitted Stateを混ぜない」ことだけである。

## Execution Log

Not executed at the time of this entry.

## References

- [E16–E18 Plan](../PLAN-E16-E18.md)
- [E16–E18 Acceptance Contract](../ACCEPTANCE-E16-E18.md)
- [TDD Ledger](../TDD-E16-E18.md)

## RED — 2026-07-16T07:36:48+09:00

The pre-authored three-row expected TSV and test were executed before implementation. The test returned status 1 and reported runner status 2 because `run-sqlite.sh` did not exist. This is the intended first RED; no SQLite behavior has yet been observed.

## First GREEN Attempt — 2026-07-16T07:39:47+09:00

The first runner used SQLite `.shell` lines to signal and resume through named pipes. It hung after the first query. The partial output contained the expected first row followed by the synchronization marker `ready`; the marker had gone to SQLite stdout instead of `reader-ready`. The process was terminated, and the stale runtime directory was identified as `/tmp/licium-e16-run-1320145`.

No semantic result is claimed from this run. The next implementation retains the same prediction and replaces only the broken synchronization mechanism.

## GREEN — 2026-07-16T07:40:28+09:00

The revised runner holds a single reader connection through a command FIFO and recognizes its readiness marker on the output side. `test.sh` returned status 0 without changing `expected.tsv`.

Actual rows:

```text
reader-before\tr0\tx\told
reader-after\tr0\tx\told
new-reader\tr1\tx\tnew
```

Observation: in SQLite WAL mode, the reader transaction remained on r0 after another connection committed and published r1; a later reader observed r1. The backend-neutral candidate remains narrower than the mechanism: a logical read must not mix components from different Committed States.

## REFACTOR — 2026-07-16T07:41:03+09:00

The GREEN implementation is commit `3799d43e`. Common process-status and byte-for-byte output checking moved to `model/tdd/assert-output.sh`. E16 remained GREEN, and neither the experiment inputs nor outputs changed.
