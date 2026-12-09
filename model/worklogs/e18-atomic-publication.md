---
Type: WORKLOG
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, e18, atomic-publication, mixed-state
Description: E18 atomic publicationとmixed-state negative controlの事前予測、TDD実行、判断をappend-onlyで記録する。
---

# E18 Atomic Publication Worklog

## Pre-execution Prediction

writerがr1を同一transaction内で構成してcurrent pointerを最後に更新する場合、transaction中の別readerは完全なr0、commit後readerは完全なr1だけを読む。

associationだけをcommitしてcurrentを先にr1へ進めるbroken publisherはrelation欠落を公開し、fixed expected outputと不一致になる。

## Execution Log

Not executed at the time of this entry.

## References

- [E16–E18 Plan](../PLAN-E16-E18.md)
- [E16–E18 Acceptance Contract](../ACCEPTANCE-E16-E18.md)
- [TDD Ledger](../TDD-E16-E18.md)

## RED — 2026-07-16T07:43:58+09:00

The pre-authored four-row expected TSV and test were executed before implementation. The shared assertion reported runner status 2 because `run-sqlite.sh` did not exist; the outer test returned status 1. No atomic-publication behavior has yet been observed.

## GREEN — 2026-07-16T07:44:41+09:00

The RED state is commit `89ab75b4`. A FIFO-controlled SQLite writer began an immediate transaction and staged only r1's association. While that transaction remained open, another connection returned both components of published r0. The writer then staged r1's relation, advanced current, and committed; the later reader returned both components of r1.

Actual rows:

```text
during-build\tr0\tassociation\told-value
during-build\tr0\trelation\told-target
after-publish\tr1\tassociation\tnew-value
after-publish\tr1\trelation\tnew-target
```

Supported: the reference implementation can construct state privately and publish its root in the same transaction, avoiding a mixed-state read. Unsupported: a general distributed atomic-commit proof, a production manifest, or a Spanner transaction design.

## Negative Control — 2026-07-16T07:45:38+09:00

The GREEN implementation is commit `3b080d2e`. The broken runner committed r1 after inserting only its association. The shared assertion returned inner status 1 and the exact marker `not ok e18-negative-partial-publication (output mismatch)` because the pinned relation row was missing. The dedicated self-test recognized that failure, returned status 0, and the normal E18 test remained GREEN.

## REFACTOR — 2026-07-16T07:46:08+09:00

The negative-control implementation is commit `9098a89d`. E16, E17, E18, and the E18 sensitivity self-test were composed into `model/run-state-contract-tests.sh`. All four checks remained GREEN; experiment behavior was unchanged.
