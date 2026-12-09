---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, dev-sh, delivery, experiment
Description: file-based deterministic delivery scheduler contract。
---

# Delivery Contract

The scheduler exports a complete sender inventory and ingests it at a receiver
in normal or reverse order. Delivery may be repeated. It models ordering,
delay, retry, and partition schedules, not a production wire protocol.

## References

- [E74–E80 Plan](../../PLAN-E74-E80.md)
