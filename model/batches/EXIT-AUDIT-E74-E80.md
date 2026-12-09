---
Type: WORKLOG
Updated: 2026-08-08T00:00+09:00
Status: confirmed
Tags: licium, model, e74-e80, exit-audit, conflict, convergence
Description: E74–E80のrequirements-first ordering、runtime evidence、negative controls、claim scopeを監査する。
---

# E74–E80 Exit Audit

## Requirements and TDD Ordering

Plan／Acceptance／39 expected rows、missing-runner RED、command-contract RED、backend
GREENは到達可能な別commitとして保持されている。delivery／evaluation実装はこれらの
後に追加され、expected relationを書き換えてGREENにしていない。

```text
780bffe62fc2 Freeze E74-E80 six-peer conflict acceptance
918c427e12da Add E74-E80 command-contract RED tests
6fd47700c3e5 Implement atomic heterogeneous peer backend
20cccbd40eba Complete six-peer conflict convergence experiment
```

## Acceptance Coverage

| Gate | Evidence | Status |
| --- | --- | --- |
| physical separation | six independent directories, SQLite A–C and flat-file D–F | GREEN |
| fixed outputs | seven TSV files, 39 exact rows | GREEN |
| negative controls | all 16 required identities dynamically rejected | GREEN |
| fresh determinism | two isolated full scenarios byte-identical | GREEN |
| shell behavior | 6 examples under yash／dash／busybox sh | GREEN |
| exact dev-sh profile | pinned local commit and ShellSpec commit | GREEN |
| SQLite conformance smoke | `BC01_CONTRACT_VALID` | GREEN |
| protocol regression | 63 manifest-bound suites | GREEN |

## Aggregate Receipt

```text
make -C model/six-peer-conflict check
E74_E80_STATIC_VALID
E74_E80_SHELLSPEC_VALID
E74_E80_VERIFY_VALID
E74_E80_SELF_TEST_VALID
BC01_CONTRACT_VALID
PROTOCOL_INTEGRATION_FULL_REGRESSION_VALID 63 suites
E74_E80_ALL_VALID
```

The multi-hour backend-conformance campaign was not rerun. Acceptance requires
the existing SQLite backend conformance smoke, which is represented here by its
sealed BC01 contract gate rather than a new general SQLite certification claim.

## Claim Audit

Results are limited to finite deterministic scheduling under quiescence and
fair delivery. They do not claim a synchronization protocol, consensus,
unbounded convergence, canonical encoding, cryptographic trust, production
readiness, Spanner, or Rust conformance.

The observed two-group result for deterministic-content／semantic strategies
is comparison evidence, not selection of either strategy. The one-Head
coordinated candidate explicitly records its coordination dependency.

## Generic Defect Return

The incomplete-Root negative exposed a POSIX pipeline status false GREEN. The
fix and guard were committed to the pinned local `contextus-dev-sh` repository;
that repository remains unpublished pending separate authorization.

## References

- [Plan](PLAN-E74-E80.md)
- [Acceptance](ACCEPTANCE-E74-E80.md)
- [Results](RESULTS-E74-E80.md)
- [TDD Ledger](TDD-E74-E80.md)
