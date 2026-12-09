---
Type: Review
Updated: 2026-07-27T15:13:50+09:00
Status: accepted
Tags: sqlite, backend-conformance, bc06, runtime, evidence, tdd
Description: Independent safety, scope, and Japanese documentation review record for the BC06 SQLite runtime slice
---

# SQLite Conformance v0 BC06 Runtime Review

## Scope

- five BC06 assertions using one SQLite SUT operation and evidence shape;
- direct action receipts, raw／normalized coverage, and Repository inventories;
- two fresh runs, actual lifecycle sentinel, payload and session seals;
- exact command, artifact, file-mode, and directory custody;
- five PASS／78 UNTESTED partial report and full-gate refusal.

## Findings and corrections

The initial runtime review returned `CHANGES_REQUIRED`. The final working tree
closes the original findings:

- sealed verifiers re-run scenario semantics instead of trusting resealed
  artifacts;
- all eleven tracked negative／session controls are sealed and regenerated;
- report controls use frozen `neg-bc06-*` identities;
- the four axis assertions use `norm-bc06-observation`, while Repository
  equality uses `inventory-repository`;
- the lifecycle sentinel is created and observed in the filesystem;
- normalized Outcome status is derived from sealed action-receipt raw rows;
- preseal path inventories, reserved modes, and fixed argv digests are exact.

Fresh adversarial review found two further false-greens. An undeclared nested
session subtree could be added before sealing, and stdout custody was checked
for only a subset of command phases. The corrected session layout has an exact
directory inventory, and all ten command phases bind stdout, stderr, and argv.
Standalone regression coverage also proves that a changed raw status changes
the normalized Outcome status.

## Executable evidence

```text
BC06 contract mutations:       8 detected
BC06 runtime baselines:        5 valid
BC06 runtime self-controls:   12 detected
BC06 session controls:         3 detected
sealed run controls:           9 detected
sealed session controls:       3 detected
BC06_PARTIAL_GATE_VALID
historical evaluations:      188 passed
CS-MD:                         0 MUST errors
main gate:                     FAIL: FULL_GATE_NONPASS
```

Runtime and sealed self-control counts describe harness regression tests. They
are distinct from the eleven tracked controls sealed into conformance evidence.

## Final independent verdicts

- safety reviewer: `ACCEPTED`;
- scope reviewer: `ACCEPTED`;
- Japanese／CS-MD reviewer: `ACCEPTED`.

All three reviews were read-only. The safety reviewer reproduced the old and
new attacks against the corrected implementation. The scope reviewer confirmed
the frozen negative identities, evidence relations, seal custody, and exact
five-PASS boundary. The Japanese reviewer confirmed the non-production and
non-Spanner limitations and reported zero CS-MD MUST errors.

## Boundary

This verdict accepts only the BC06 SQLite partial runtime. It does not accept
BC01–BC05, BC07–BC12, Backend Conformance v0, SQLite product certification,
Spanner conformance, distributed behavior, or production readiness.

## Verdict

`SQLITE_CONFORMANCE_BC06_RUNTIME_ACCEPTED`

## References

- [Runtime contract](../BC06-SQLITE-RUNTIME.md)
- [SQLite acceptance](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
- [TDD record](../TDD-SQLITE-CONFORMANCE-V0.md)
- [Partial gate](../backend-conformance-v0/runner/verify-bc06-partial-gate.sh)
