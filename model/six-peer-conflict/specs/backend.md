---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, dev-sh, backend, experiment
Description: E74–E80 disposable peer backend command contract。
---

# Peer Backend Contract

`backend.sh init DIR KIND`, `ingest DIR BUNDLE`, `export DIR`, and `count DIR`
provide one logical Object store over `sqlite` and `flatfile` physical states.

An Object is one ten-column TSV row. Exact replay is idempotent. The same
Object ID with different bytes rejects the whole bundle before persistent
state changes. Export is byte-sorted and deterministic.

## References

- [E74–E80 Acceptance](../../ACCEPTANCE-E74-E80.md)
