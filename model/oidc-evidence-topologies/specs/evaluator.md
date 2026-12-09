---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, oidc, evidence, evaluator, pinned
Description: protocol-neutral broker Evidence evaluation contract for E102–E110.
---

# Pinned Broker Evidence Evaluator

The evaluator accepts one twelve-field TSV request: topology, broker, Root, Definition,
Profile, Trust revision, input assurance, parent evidence refs, root evidence refs,
producer authority, evidence subject, and join mode. It validates exact closure pins,
distinct-root requirements, and non-escalation. It returns an accepted or typed rejected
result without accepting OIDC tokens, state, nonce, cookie, redirect, or PKCE vocabulary.

The envelope and finite `or`／`and` modes are experiment-local candidates, not Core types
or a general Definition language.

## References

- [Acceptance](../../ACCEPTANCE-E102-E110.md)
- [Topology harness](topology.md)
