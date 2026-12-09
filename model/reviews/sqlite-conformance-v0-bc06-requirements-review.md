---
Type: Review
Updated: 2026-07-26T21:00+09:00
Status: accepted
Tags: sqlite, backend-conformance, bc06, requirements, tdd
Description: Independent review record for the BC06 SQLite semantic-slice requirements freeze
---

# SQLite Conformance v0 BC06 Requirements Review

## Scope

- one sealed observation spine for all five BC06 assertions
- explicit pinned-source boundary and two action occurrences
- action receipts, write-axis inventories, and whole-Repository inventory
- raw／normalized coverage and pre-normalization raw seal
- false-green controls for no-op, synthesis, copying, drift, leakage, and tamper

## Review findings and corrections

Reviews found and corrections closed:

- the original evidence shape could not distinguish two actual SUT reads from a
  hard-coded one-row observer;
- the pinned boundary needed to name the source object while leaving complete
  Root closure to BC05;
- correct expected observations had to remain separate from mutant actual data;
- three write axes needed targeted oracles in addition to whole-Repository
  equality;
- raw evidence needed a seal before normalization;
- a bare AWK assignment triggered the default print action and contaminated the
  verifier's success output.

The corrected contract freezes two occurrences, eleven-field action receipts,
request／subject／pinned-source provenance, axis and whole inventories, and
tracked controls for copied runs, second-run drift, sentinel leakage, post-seal
tamper, no-op, and observer synthesis. The self-test additionally requires the
baseline stdout to be exactly `BC06_CONTRACT_VALID`.

## Final independent verdicts

- safety reviewer: `ACCEPTED`
- scope reviewer: `ACCEPTED`

Both reviewers were read-only. Eight digest mutations are rejected. The main
verifier still exits 1 at `FAIL: FULL_GATE_NONPASS`.

## Boundary

This verdict accepts the BC06 requirements freeze. It does not accept a runtime
validator, SUT implementation, BC06 semantic PASS, or Backend Conformance v0.

## Verdict

`SQLITE_CONFORMANCE_BC06_REQUIREMENTS_ACCEPTED`

## References

- [BC06 slice](../BC06-SQLITE-SLICE.md)
- [Acceptance](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
- [TDD record](../TDD-SQLITE-CONFORMANCE-V0.md)
- [Contract verifier](../backend-conformance-v0/runner/verify-bc06-contract.sh)
- [Contract self-test](../backend-conformance-v0/runner/self-test-bc06-contract.sh)
