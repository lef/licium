---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: draft
Tags: licium, shell, profile, contextus-dev-sh, e156, e164
Description: E156–E164 componentのpinned dev-sh consumer profile。
---

# E156–E164 dev-sh Profile

The component-local lock binds the exact `contextus-dev-sh` and ShellSpec
revisions without changing the earlier repository-wide lock scope. The pinned
upstream checker validates tools, production shell contracts, and the presence
of ShellSpec tests.

This is a dev-sh consumer check. Contextus conformance remains limited to the
repository's `cs-md-only` Domain Binding.

## References

- [Testing Profile](testing.md)
- [Executable Contract](contract.md)
