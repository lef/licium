---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: active
Tags: licium, core-v1, kernel, experiment
Description: E148–E155 experiment-local operation envelope and state boundary.
---

# Core v1 Integration Kernel Contract

The dispatcher operates on an explicit peer directory and never discovers an ambient current peer. Repository
Objects use the existing ten-column E74 backend contract. Local relations live below `peer/local/` and never appear
in Repository export.

`evaluate` is write-free. `record-result` writes only the local Result store. `apply-effect` atomically ingests the
association, State Transition, Decision Observation, and complete Root Objects. `publish-root` is separate.

Every read names a Root. Missing members, invalid Definition, unavailable Receipt, missing accepted binding, or
missing capability return a typed failure without partial semantic output.

`CORE_V1_H2_CONTROL` is an experiment-only falsification hook. Normal execution uses `none`; the three declared
values alter exactly one occurrence aggregation, merge selection, or causal Result link so the test tier can prove
that portable observations are derived from actual state. It is not part of the Core contract or a public interface.

This is not a stable CLI, wire contract, or serialization.

## S5 correction — checked input and use-time conditions

The evaluator now captures and validates a complete requested Root/member
slice, then consumes that same slice. Advancing the published Head does not
retarget it. This disposable adapter copies rows; it does not mandate copying,
a transaction API, or a physical schema for future implementations.

After checking, the executor tests its declared local capability source again
at the use boundary. This is a synchronous finite-schedule guarantee, not an
atomic resource lease, OS failure recovery, or revocation policy. A future
implementation may instead retain the required resources. Definition Receipts
are still reusable without adding every Source Root to their binding.

`CORE_V1_AFTER_CHECK`, `CORE_V1_EVALUATION_TRACE`, and `CORE_V1_USE_MUTANT`
are trusted experiment-only instrumentation. The first invokes one synchronous
test hook; the second writes raw input and exact output relations outside peer
state; the third deliberately selects latest input or an earlier capability
observation. Default execution has none of these external test effects. Existing
stdout and Repository fields are unchanged; trace bindings are not a complete
portable Result contract. The trace may contain secret raw inputs; selected
relations and stdout may not. S5 does not prove the legacy Definition validator,
dynamic dependency completeness, generic provenance validity or concurrent
check/use atomicity.

See [S5 mapping and tests](../../core-modeling-s5/PLAN.md). Earlier evidence
remains historical; changed-source acceptance requires fresh checks.

## References

- [Integration plan](../../PLAN-E148-E155.md)
- [Testing contract](testing.md)
