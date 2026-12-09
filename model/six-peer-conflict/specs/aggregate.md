---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, dev-sh, experiment, verification, aggregate
Description: E74–E80の全local evidenceと既存smoke regressionを一commandで検証するcontract。
---

# E74–E80 Aggregate Verification Contract

The aggregate gate validates the exact dev-sh profile, shell sources, behavior
under yash／dash／busybox, 39 positive relations, 16 negative controls, two
fresh-run determinism, the SQLite backend contract smoke, and the existing
Protocol Integration Proof regression.

It emits `E74_E80_ALL_VALID` only after every delegated gate succeeds. It does
not run the multi-hour backend-conformance campaign and does not broaden the
experiment's conclusions beyond the accepted finite fixtures.

## References

- [Acceptance](../../ACCEPTANCE-E74-E80.md)
- [Scenario contract](scenario.md)
