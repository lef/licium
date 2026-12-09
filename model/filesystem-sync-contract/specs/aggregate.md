---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, sync, verification, aggregate, dev-sh
Description: E81–E87のprofile、static、behavior、positive、negative、prior regressionを一commandで検証するcontract。
---

# E81–E87 Aggregate Verification

The aggregate validates the exact dev-sh profile, shell sources, behavior under
yash／dash／busybox, 32 relations, 14 controls, normal／reverse schedules, and the
complete E74–E80 aggregate and the E41–E47 Publication／View targeted regression.
It emits `E81_E87_ALL_VALID` only after every gate succeeds.

## References

- [Acceptance](../../ACCEPTANCE-E81-E87.md)
