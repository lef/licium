---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, sync, filesystem, contract, dev-sh
Description: inventory cut、delta planning、incremental transfer、resume、receiptのcommand contract。
---

# Filesystem Sync Command Contract

`sync.sh cut PEER CUT CUT_ID` captures immutable `objects.tsv` and a sorted
inventory. `plan SENDER_CUT RECEIVER_CUT SESSION SENDER RECEIVER` freezes the
missing set. `transfer SESSION RECEIVER LIMIT ORDER` accepts at most LIMIT
pending Objects in normal or reverse order. `status SESSION` emits one
normalized receipt.

Session state is executor evidence, not a Repository Object. Incremental
accepted Objects remain after interruption. Same Object ID with different bytes
fails the session without replacing the accepted local Object.

## References

- [Acceptance](../../ACCEPTANCE-E81-E87.md)
