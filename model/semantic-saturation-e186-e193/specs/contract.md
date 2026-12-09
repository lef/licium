---
Type: SPEC
Updated: 2026-08-21T00:00:00+09:00
Status: active
Tags: licium, semantics, test-contract, e186, e193
Description: E186–E193のfixture-authoritative state transitions、portable reports、mutation、resource boundary。
---

# E186–E193 Executable Contract

Evaluators consume only `fixtures/`, build private state, and publish reports after complete evaluation. They do not read `expected/`, peer output, case-name-derived answers, ambient Current, or public repositories.

The portable contract consists of causal coverage, Observation materialization, resolution algebra, Result cache, finite algebra, sequence graph, distribution／Federation, restart／archive, and cold-start reports. Sorting is `LC_ALL=C` over complete rows below exact headers.

Opaque Root identity is exact. Equal contents do not imply equal Root handles. Head reduction uses accepted Publications and explicit ancestry in the same Authority Domain. Observation persistence and cached Result reuse are optional state transitions whose failure cannot erase the original Outcome or Source closure.

Mutation controls change one actual decision site. Detectors read resulting state or artifact relations. A mutation name, generic nonzero status, or report-field substitution is not a kill.

Long execution binds all semantic fixtures, expected relations, executors, verifiers, and runners. Completed ledgers are atomic and must be validated before any executor starts on resume.

Same-attempt retry enters one durable operation handler twice across reopen. A completed attempt produces one Effect and the retry is inert. The finite crash witness interrupts after the idempotently keyed Effect is durable but before completion publication; reopen must finish completion without duplicating the Effect. `COMPLETED` is observable only with that Effect present. Archive replay validates retained relation and Definition bytes against its closure manifest, disconnects ambient Current, and derives the historical View from those reopened bytes.

This is a finite model-validation contract, not a stable specification, production durability contract, Version assignment, or public authorization.

## References

- [E186–E193 Plan](../../PLAN-E186-E193.md)
- [E186–E193 Acceptance Contract](../../ACCEPTANCE-E186-E193.md)
- [Licium CS-MD-only Domain Binding](../../../.contextus/project/DOMAIN-BINDING.md)

## Correction — E194–E197

The subsequent [re-review](../../reviews/e186-e193-adversarial-rereview.md)
found that the previous executable evidence did not establish every acceptance
claim. [The correction contract](../../semantic-review-corrections-e194-e197/specs/contract.md)
adds real mapper failure controls, complete Result tuple set membership, exact
sequence relation observations and unavailable-input failures.
LICIUM_EVALUATION_SCOPE=relations executes the same algebra/sequence functions
or SQL as full evaluation, skipping unrelated lifecycle/distribution work only.
ST47/ST48/ST49 modify real order/provenance/set construction decisions.

The old count reports and expected outputs are retained. New relation artifacts
are additive. Source records and occurrence identity are not deduplicated merely
because Result tuples are equal. Historical long-run receipts are not evidence
for the changed executable tree; current bounded verification is recorded in
[E194–E197 Results](../../RESULTS-E194-E197.md).
