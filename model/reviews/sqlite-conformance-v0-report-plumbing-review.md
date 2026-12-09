---
Type: Review
Updated: 2026-07-26T19:00+09:00
Status: accepted
Tags: sqlite, backend-conformance, report, tdd
Description: Independent review record for the SQLite conformance v0 structural report plumbing
---

# SQLite Conformance v0 Report Plumbing Review

## Scope

- report schema and all-UNTESTED materialization
- structural report validation
- aggregate derivation and precedence
- full-conformance fail-closed boundary
- report mutation self-tests

## First review findings

The first reviews reproduced a critical false-green: a forged all-PASS assertion
file plus an empty `full-gates.tsv` could reach `FULL_GATE_PASS` without a SUT or
profile execution.

The reviews also found:

- all-PASS aggregate initialization was incomplete;
- control PASS did not require both evidence and a trigger;
- `report-schema.tsv` was not authoritative;
- exact whole-file aggregate comparison prevented future binding rows;
- mixed disposition precedence lacked a positive test.

## Corrections

- full conformance now fails closed as `FULL_GATE_VALIDATOR_UNIMPLEMENTED` until
  the exact session evidence validator exists;
- all-PASS aggregation is initialized and positively tested;
- positive PASS requires evidence; control PASS requires evidence and trigger;
- report schema is exact-validated and has a schema mutation test;
- validated unique `meta`／`binding` rows coexist with an exact aggregate
  projection;
- mixed precedence verifies
  `INVALID > FAIL > UNAVAILABLE > UNTESTED > PASS`.

## Final independent verdicts

- safety reviewer: `ACCEPTED`
- scope reviewer: `ACCEPTED`

Both reviewers were read-only. They confirmed fifteen named report mutations,
the all-UNTESTED structural GREEN／full RED boundary, POSIX shell syntax, and no
new report-level false-green.

The exact required-unsupported-capability to `UNAVAILABLE` mapping remains an
explicit RED for the next profile unit.

## Verdict

`SQLITE_CONFORMANCE_REPORT_PLUMBING_ACCEPTED`

## References

- [Acceptance](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
- [TDD record](../TDD-SQLITE-CONFORMANCE-V0.md)
- [Report verifier](../backend-conformance-v0/runner/verify-report.sh)
- [Report self-test](../backend-conformance-v0/runner/self-test-report.sh)
