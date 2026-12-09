---
Type: AUDIT
Updated: 2026-08-10T00:00:00+09:00
Status: confirmed
Tags: licium, audit, validation-receipt, six-peer, convergence, e140, e147
Description: E140–E147のTDD ancestry、Acceptance closure、runtime gates、resource safety、claim boundaryを監査する。
---

# E140–E147 Exit Audit

## Ancestry

| Stage | Commit | Evidence |
|---|---|---|
| PLAN | `a7d44dfe` | initial E140–E147 scope |
| Decision-complete corrections | `bcbeeaef`／`405e0676`／`2b78950e` | exact events, closure, schedules, cache, mutation cases |
| Readiness review accepted | `42ab3806` | arithmetic and execution readiness |
| Fixtures／expected／RED | `d7973145`／`88e4f499` | frozen oracles before executors |
| Initial implementation | `ae8ca7dc` | first six-peer model implementation |
| Long gate and guard refactor | `7d9f43ce`／`04d51a7b` | de-duplicated suites and owned-session guard |
| Completion oracle corrections | `c893545e`／`7bef51fc`／`4d67474b` | missing controls and dual eligibility agreement frozen first |
| Completion implementation | `4c712d3a` | actual evidence paths and RV01–RV24 mutations |
| Comparison correction | `d2c3872b` | two-placement aggregation fixed |
| Final review artifact | `1f0e912b` | exact-commit review exposed RV02 early-return confound |
| RV02 predicate correction | `5f02bed6` | Q20 otherwise eligible; only specified closure predicates skipped |
| Corrected behavior evidence | `1d776dc2` | current behavior SID `3837359`, remaining 0 |
| Independent regression evidence | `01b9bdd6` plus current TDD successor | current E74–E139 suites split into four successful guarded sessions |
| Final implementation acceptance | `eb553a58` | exact commit `56868c04…` independently re-reviewed `ACCEPTED` |

No public or remote repository operation is part of this goal.

## Acceptance closure

Acceptance 1–28 have frozen coverage through 21 portable scenario relations plus one mutation relation, two fresh runs,
actual mixed-backend stores, independent SQLite/POSIX validator and eligibility executors, exact schedule/control rows,
restart replay, freshness self-test, and RV01–RV24 decision mutations. A later exact-commit review found RV02 still
bypassed too many predicates; the corrected current behavior is GREEN with SID `3837359`. All current regression
suites subsequently passed in four independent guarded sessions: E74–E80 SID `139278`, E81–E87 SID `123534`,
E88–E101 SID `129202`, and E132–E139 SID `138765`, each with remaining 0. Acceptance 29 awaits the final current
CS-MD／Contextus rerun and independent re-review.

Acceptance 30 is GREEN for current corrected behavior SID `3837359`; it was waited and reported zero remaining owned
processes. All four current regression sessions likewise ended with zero remaining. Historical SIDs `2569171`,
`2720097`, `656582`, and `274605` remain correction-stage evidence only. External-pressure aborts are also retained as
correction-history evidence and are not called completion GREEN.

## Runtime evidence

- guarded quick after final correction: yash／dash／BusyBox shで各3 examples／0 failures、SID `485955`、remaining 0;
- guarded behavior: two fresh E140–E147 scenarios, all reports, all 24 mutants GREEN;
- guarded regressions: E74–E80 SID `139278`, E81–E87 SID `123534`, E88–E101 SID `129202`, E132–E139 SID `138765` GREEN;
- behavior and regression sessions ended with remaining process 0;
- successful completion sessions ended without resource-guard breach; load average alone used an operator-authorized
  per-run override while all other guard dimensions remained active;
- poisoned output root returned status 73／`E140_E147_OUTPUT_NOT_FRESH` before write and retained its sentinel.

Corrected behavior additionally exercises data-driven Root／binding／executor controls, five non-accepted audit requests,
the exact nine-group relation, actual per-edge duplicate／prefix sessions, P01 through the eligibility evaluator, C01
through the filesystem sync contract, and restart through reopened Repository exports and both eligibility executors.

The first post-correction behavior run failed only at comparison metric 7 because one awk program attempted to
distinguish two occurrences of the same pathname through `FILENAME`. It ended normally with remaining process 0. The
aggregation was corrected to collect both placements in one scan; the component oracle, full behavior, and full
regression gates then passed.

## Corrections retained

- Completion review downgraded the prior label-only RV01–RV24 evidence and missing schedule/restart/local-boundary
  claims to `REVISE`. Frozen expected relations were extended before correction executors.
- The first long aggregate that caused operator-observed host pressure is explicitly not completion evidence. Nested
  prior `verify-all` calls were removed before rerun.
- A resource guard now refuses unsafe starts and monitors adaptive load, memory availability, swap deltas, memory/I/O
  PSI, owned tasks, TMPDIR size, and timeout. Persistent breach terminates only the owned process group and verifies
  zero survivors; it does not enable an OOM killer or `MemoryMax`.
- Temporary component outputs accidentally entered one checkpoint because they were created under repo root. They were
  removed from the same logical implementation change, and `/.tmp-e140-*` is now ignored. No temporary artifact remains
  in the resulting commit content.
- Executor corrections for Receipt-owned closure capability, observed-Semantics binding, awk portability, duplicate
  replay, scenario arguments, and comparison aggregation are additive in TDD/jj history. Frozen fixture meaning was
  not rewritten to fit executor output.

## Residual risk

- the 72 schedules and three topologies are finite witnesses, not a distributed-systems proof;
- peers are non-Byzantine and identities are experiment-local strings;
- SQLite and POSIX executors may still share a misunderstanding outside frozen domains;
- synchronized Receipt placement remains a candidate, not an adopted product policy;
- no cryptographic integrity, Trust Framework, production storage, GC/retention, DoS guarantee, Rust/Spanner, or real
  authentication protocol is implemented.

## Exit status

The audit is `confirmed`. The exact implementation commit `56868c04…` received an additive independent
`ACCEPTED` re-review after the RV02 correction. The final current document set passed CS-MD with 0 MUST errors and
the `cs-md-only` Contextus binding check. All current behavior and regression sessions cited above ended with
remaining 0. The finite-fixture and non-production claim boundary remains unchanged.

## References

- [Plan](PLAN-E140-E147.md)
- [Acceptance](ACCEPTANCE-E140-E147.md)
- [TDD Ledger](TDD-E140-E147.md)
- [Results](RESULTS-E140-E147.md)
- [English Results](RESULTS-E140-E147.en.md)
