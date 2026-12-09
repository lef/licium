---
Type: REVIEW
Updated: 2026-09-08T13:00:00+09:00
Status: active
Tags: licium, review, e186, e193, e194
Description: Astra再レビューの実装バグ二件と検証の穴二件、再現条件と証拠の限界。
---

# E186–E193 Adversarial Re-review

## Verdict and Provenance

REVISE: High 2, Medium 2. Reviewer: primary Codex agent, identified by the user
as Astra. Target: bfe9268bfcdfbb07908bde25810f4b9aa7214a22, whose executable
component is unchanged from accepted target 5515c22a1f83.
This records the preceding conversation review; it is not an independent review
of the subsequent correction. No general model invalidity was demonstrated.

## Findings

| ID | Severity | Finding | Evidence |
| --- | --- | --- | --- |
| R1 | High | Mapper awk errors are masked by downstream sort success; partial output is published. | Valid input returns exit 0 / rows 2. Second Binding mismatch returns 0 / 1; second provenance mismatch 0 / 1; absent local View 0 / 0. All print rows=2. |
| R2 | High | Set-union produces bag output in POSIX and set output in SQLite. | Add root-b role alice engineer text to the original relations. Merged POSIX emits the alice/engineer tuple twice; SQLite once. |
| R3 | Medium | ST40/ST43 change duplicate verifier logic, not mapper validation; ST27 edits a completed report. | Static inspection of verify-protocol-integration.sh; prohibited by original contract's mutation boundary. |
| R4 | Medium | Sequence observations retain counts, not order or provenance associations. | Reverse positions of occurrences 1 and 3 and exchange provenance of occurrences 1 and 2. Both backend sequence reports remain byte-identical. |

Both backends' original 14 reports matched frozen expected in the preceding
review. Six bounded evaluator executions and four direct mapper executions were
performed; no long corpus or actual OIDC rerun was performed for this review.
Temporary directory /tmp/licium-astra-review.jXbqOO was reported retained, but
was absent at correction start. Do not treat reconstructed fixtures as recovered
original files. Fresh execution is recorded in the new TDD ledger.

## Adjudication

User authorized the corrective plan: preserve this review, add expected-first
tests, correct real decision sites, and independently review the new evidence.
The old ACCEPTED remains historical, not authority for these unresolved claims.

## References

- [Historical final review](e186-e193-final-implementation-review.md)
- [Correction plan](../PLAN-E194-E197.md)
- [Original contract](../semantic-saturation-e186-e193/specs/contract.md)
