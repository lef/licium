---
Type: WORKLOG
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, e17, root, handle
Description: E17 opaque root handle comparisonの事前予測、TDD実行、判断をappend-onlyで記録する。
---

# E17 Opaque Root Handle Worklog

## Pre-execution Prediction

rootの物理encodingをfixtureで決めなくても、opaque handleをcurrent selector、exact selector、commit receiptとして渡せばr0/r1を区別できる。

このGREENはopaque handleというinterface capacityだけを示し、manifest、hash、timestamp、MVCC tokenの採用を意味しない。

## Execution Log

Not executed at the time of this entry.

## References

- [E16–E18 Plan](../PLAN-E16-E18.md)
- [E16–E18 Acceptance Contract](../ACCEPTANCE-E16-E18.md)
- [TDD Ledger](../TDD-E16-E18.md)

## RED — 2026-07-16T07:41:43+09:00

The pre-authored expected TSV and test were run before adding an evaluator. The shared assertion reported runner status 2 because `run-sqlite.sh` did not exist, and the outer test returned status 1. No opaque-handle behavior has yet been observed.

## GREEN — 2026-07-16T07:42:11+09:00

The RED state is commit `f57ca860`. A minimal in-memory SQLite evaluator resolved `CurrentAvailable`, `Exact(root)`, and a commit receipt to one `root_handle` interface. `test.sh` returned status 0 without changing the expected TSV.

Actual rows:

```text
current-available\tr1\tx\tnew
exact\tr0\tx\told
receipt\tr1\tx\tnew
```

Supported: selector semantics can be separated from the physical form of a state handle. Unsupported: a label is the production encoding, the handle preserves history by itself, or a backend-native MVCC token is necessarily durable.

## REFACTOR — 2026-07-16T07:42:54+09:00

The GREEN implementation is commit `0e1476d4`. Fixture construction and evaluation were separated into `source.sql` and `evaluate.sql`; the shell runner retains only composition and SQLite invocation. E16 and E17 both remained GREEN.
