---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: active
Tags: licium, core-v1, testing, living-tests
Description: E148–E155 test tiers and living-test migration rules.
---

# Core v1 Integration Testing Contract

`quick` has no Node dependency. `integration` owns one actual OIDC flow. `extended` invokes living legacy assets as
leaf entrypoints. No aggregate may invoke another aggregate that repeats the same descendant suite.

The H2 derivation controls are separate from IV01–IV16. Each control changes one actual decision site for source
occurrence aggregation, explicit merge choice, or Decision Observation linkage. A control passes only when the
corresponding generated report or Repository Object exposes the exact illegal field value; generic process failure or
post-generation report editing is not evidence.

A test may be refactored, superseded, or retired only when its inventory row identifies the old claim and witnesses.
Supersession additionally requires a checked mapping showing equal or stronger decision reachability, mutation kill,
and postconditions. Historical file identity and test count are not protected outcomes.

## S5 additive regression

The quick tier additionally invokes `model/core-modeling-s5/bin/verify.sh`
once. It runs actual check/use schedules over flatfile and SQLite, preserves
same-schedule normal controls for the injected faults, and compares complete
input/output observations. Its observer self-tests are not evaluator mutants.
No original living-test row, expected relation or OIDC path is retired.
`model/core-modeling-s5/bin/verify-regressions.sh` is the bounded changed-path
leaf selection; it is not another full Core acceptance receipt. The separately
invoked S5 static gate runs three-shell checks, not another quick-tier call.

## References

- [Integration plan](../../PLAN-E148-E155.md)
- [Acceptance criteria](../../ACCEPTANCE-E148-E155.md)
- [Kernel contract](kernel.md)
