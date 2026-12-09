---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, sync, evaluation, root, publication
Description: complete Root Viewとexplicit Publication acceptance inputをSyncから分離するcontract。
---

# Sync Boundary Evaluation Contract

`root-view` emits selected Fact member rows only after every direct Root member
exists. An incomplete Root fails with `SYNC_ROOT_UNAVAILABLE` and empty stdout.

`publication-status` distinguishes storage from acceptance using an explicit
accepted-Publication input. Sync never creates or modifies that input.

## References

- [Acceptance](../../ACCEPTANCE-E81-E87.md)
