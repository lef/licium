---
Type: SPEC
Updated: 2026-09-08T13:00:00+09:00
Status: draft
Tags: licium, e194, e197, shell, contract
Description: 実mapper、集合則、sequence関係、実decision mutantの有限な修正contract。
---

# Review Correction Contract

The ordinary oracle checks exact success artifacts and exact failure behavior.
Malformed mapping never publishes a final artifact or leaves partial stage files;
typed failure is BINDING_UNAVAILABLE, LOCAL_VIEW_UNAVAILABLE, or
EVIDENCE_CARDINALITY_INVALID. Diagnostic stdout must not announce success.

Algebra reports are sets of complete declared result tuples; original input
facts are not erased. Sequence relation observations have columns sequence_id,
branch_ref, occurrence_id, position, value, provenance_ref, sorted as complete
rows under LC_ALL=C. They derive from reopened graph state, not fixture counts.
Two equal values with distinct occurrences and provenance remain distinct.

Mutation controls modify only the actual evaluator's construction/validation
decisions. Test outcomes are computed by the same ordinary oracle; detectors
must also identify the illegal artifact (not merely nonzero exit).
The finite mutation names do not become model vocabulary.

New evidence supplements historical reports. It does not imply native List,
canonical encoding, Rust types, protocol conformance or production readiness.

## References

- [Plan and acceptance](../../PLAN-E194-E197.md)
- [Bound development profile](../../../.contextus/project/DEV-SH-PROFILE.md)

## Supplemental Error Boundary

EVIDENCE_IDENTITY_COLLISION (44) rejects a repeated source Evidence ref with
different bytes in either input order; exact source replay is permitted.
Missing input files fail complete evaluation rather than publishing partial
relations. This preserves the inherited Evidence collision rule and the original
complete-evaluation publication boundary.
