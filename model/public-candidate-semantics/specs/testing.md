---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: draft
Tags: licium, shell, testing, semantics, e156, e164
Description: E156–E164 shell runner、portable report、mutation detector、resource boundary。
---

# E156–E164 Testing Profile

## Runner contract

Production-like experiment scripts use POSIX `sh`, set `LC_ALL=C`, accept only
documented arguments, use fresh temporary state, and leave the repository
unchanged. The POSIX and SQLite evaluators do not invoke each other and do not
read `expected/`.

## Comparison

Reports are header plus full-row `LC_ALL=C` sorted TSV. `assert.sh` performs a
byte comparison against the independently frozen relation. Cross-executor
comparison is additional evidence and never substitutes for the oracle.

## Mutation

A mutation run first proves its normal positive precondition. Its detector then
reads the exact illegal row from the mutated actual report. A flag, case name,
generic nonzero exit, or aggregate comparison is not sufficient evidence.

## Resource boundary

Quick and static components stay low-load. The actual OIDC／M2M integration is
the only planned long component and runs through the existing owned-session
resource guard. No existing extended-heavy aggregate is invoked.

## References

- [Executable contract](contract.md)
- [Plan](../../PLAN-E156-E164.md)
- [Acceptance](../../ACCEPTANCE-E156-E164.md)
