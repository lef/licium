---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, oidc, topology, evidence, routing
Description: data-driven six-component Provider topology and routing contract for E103–E110.
---

# OIDC Evidence Topology Harness

`nodes.tsv` defines provider／RP roles and loopback ports. `edges.tsv` defines directed
downstream-RP to upstream-OP relationships. `scenarios.tsv` selects an explicit join route
and `or`／`and` mode. Provider, client registration, redirect URI, and discovery configuration
must derive from these inputs rather than topology-specific server source.

Every broker invokes the protocol-neutral pinned evaluator before completing its login
interaction. Parallel graph branches are collected sequentially by the browser fixture; no
thread or first-success race is introduced.

## References

- [Acceptance](../../ACCEPTANCE-E102-E110.md)
- [Pinned evaluator](evaluator.md)
