---
Type: Review
Updated: 2026-07-26T18:00+09:00
Status: accepted
Tags: sqlite, backend-conformance, execution-contract, tdd
Description: Independent review record for the SQLite conformance v0 declarative execution contract
---

# SQLite Conformance v0 Execution Contract Review

## Scope

- `model/backend-conformance-v0/*.tsv`
- `model/verify-backend-conformance-v0.sh`
- ordered fault execution for BC02, BC08, and BC09
- exact registry coverage and reference validation

## Review sequence

The first safety review found that all five BC09 fault phases were assigned to one
generic case. The execution contract was corrected to bind accepted write, stale,
incomplete, rejected, and duplicate hooks to separate cases.

The second safety review found that hook IDs and phases could be exchanged within
one BC while the phase-set and ordered-step checks independently remained green.
L014 fixed all twelve hook ID／BC／phase／SUT operation tuples exactly.

## Final independent verdicts

- ordered-execution reviewer: `SQLITE_ORDERED_EXECUTION_ACCEPTED`
- safety reviewer: `ACCEPTED`

The safety reviewer confirmed:

- current verifier reaches only the missing-profile RED with status 1;
- exchanging BC09 accepted-write and rejection-stale phases fails as
  `invalid fault hook registry`;
- no new circular oracle or unresolved registry reference was found;
- POSIX shell syntax and whitespace checks pass.

Reviewers made no file changes.

## Local verification

- `model/run-experiments.sh`: 188 evaluations passed
- `publication/public-reviewer-v2/self-test.sh`: all nine mutations detected
- CS-MD lint over the four changed planning／review documents: 0 MUST errors
- repository-wide CS-MD lint still reports ten pre-existing MUST findings outside
  this execution-contract change; this review does not reclassify or erase them

## Verdict

`SQLITE_CONFORMANCE_EXECUTION_CONTRACT_ACCEPTED`

## References

- [Plan](../PLAN-SQLITE-CONFORMANCE-V0.md)
- [Acceptance](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
- [TDD record](../TDD-SQLITE-CONFORMANCE-V0.md)
- [Verifier](../verify-backend-conformance-v0.sh)
