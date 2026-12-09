---
Type: SPEC
Updated: 2026-08-12T00:00:00+09:00
Status: active
Tags: licium, shell, testing, e165, e169
Description: E165–E169 disposable evaluator test contract.
---

# E165–E169 Testing Contract

Executors accept exactly one fresh output directory, read only accepted input
fixtures plus the actual E156 Version manifest, stage complete relations before
publication, and never read frozen expected output or another executor.

The normal verifier compares each independently produced relation to frozen
expected bytes and then compares POSIX with SQLite. Mutation verification is a
separate phase and may emit a frozen marker only after observing the specified
illegal artifact at its actual decision site.

The mutation verifier first executes the normal POSIX evaluator and checks the
specific positive precondition for each mutation.  It then executes exactly
one faulty decision in a fresh artifact root.  Difference reports, disposable
authority state, eligibility, Receipt-backed artifact stores, per-Head Results,
Context／Delegation Views, parent Result storage, and archive resolution are
read as actual artifacts.  Mutation identifiers, generic failure, and report
post-processing are not kill evidence.  MX02 may create only disposable
synthetic authority state; the actual Version manifest must remain
byte-identical.

This is a disposable model-validation contract, not a stable Core API or
production profile. It grants no Version or public authorization.

## References

- [Plan](../../PLAN-E165-E169.md)
- [Acceptance](../../ACCEPTANCE-E165-E169.md)
- [Development Profile](profile.md)
