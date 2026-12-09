---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, authentication-evidence, placement, sync, process
Description: inline、transient、Repository placementと別process consumerの比較境界。
---

# Evidence Placement and Process Boundary

inline bundle、transient ref file、Repository exportは同じObject bytesをevaluatorへ渡す。
Repository pathは既存BackendとFilesystem Syncだけを使う。consumer processはsender pathや
process-local registryを受け取らず、receiver peerまたはexplicit placementだけを読む。

配置同値性はmandatory persistence、stable wire format、canonical bytesを意味しない。

## References

- [Evidence graph](evidence.md)
- [Aggregate verification](aggregate.md)
