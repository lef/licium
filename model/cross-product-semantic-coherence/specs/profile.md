---
Type: SPEC
Updated: 2026-08-12T00:00:00+09:00
Status: draft
Tags: licium, shell, profile, contextus-dev-sh, e165, e169
Description: E165–E169 componentのpinned dev-sh consumer profile。
---

# E165–E169 dev-sh Profile

The component-local lock binds the exact `contextus-dev-sh` and ShellSpec
revisions without changing the repository-wide scope or any inherited leaf
closure.  The pinned checker validates tools, shell contracts, and ShellSpec
tests for this disposable model-validation component.

Contextus conformance remains limited to the repository's `cs-md-only` Domain
Binding.  This profile grants no Version or public authorization.

## References

- [Testing Contract](testing.md)
- [Plan](../../PLAN-E165-E169.md)
