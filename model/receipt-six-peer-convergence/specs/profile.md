---
Type: SPEC
Updated: 2026-08-10T00:00:00+09:00
Status: active
Tags: licium, dev-sh, profile, e140, e147
Description: E140–E147 consumerがexact contextus-dev-sh revisionとproject contractを検証する境界。
---

# E140–E147 Dev-sh Profile Verification

The profile command reads the repository lock, verifies the exact sibling
`contextus-dev-sh` Git revision, and delegates tool, project, and test checks to
that pinned checkout. It installs or updates nothing. The local frozen-artifact
profile remains a separate gate.

## References

- [Bound profile](../../../.contextus/project/DEV-SH-PROFILE.md)
- [Executor Contract](executor.md)
