---
Type: SPEC
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, receipt, six-peer, convergence, e140, e147
Description: E140–E147 disposable executor contract bound to frozen fixtures and expected relations.
---

# Receipt Six-Peer Convergence Executor Contract

The suite consumes only the frozen TSV fixtures in `fixtures/`. It derives reports in a fresh work directory and
compares normalized relations with `expected/`. Production code must not read expected artifacts.

The executable boundary is:

```text
scenario.sh WORK
    -> validation-ledger.tsv
    -> receipt-availability.tsv
    -> eligibility.tsv
    -> schedules.tsv
    -> cache.tsv
    -> collision.tsv
    -> comparison.tsv
    -> tips.tsv

mutations.sh WORK
    -> one dedicated killed marker for each RV01–RV24
```

SQLite peers A／B／C and flat-file peers D／E／F must use separate storage code paths. Schedule rows are observations
from directed round execution; they are not copied from the expected table. All sorting uses `LC_ALL=C`.

This is a disposable model-validation harness, not a production repository, wire protocol, or final Core API.

Aggregate execution is additionally bound by the [Resource Guard Contract](resource-guard.md). The quick,
behavior, and regression tiers must not recursively invoke prior `verify-all.sh` aggregates.

## References

- [E140–E147 Plan](../../PLAN-E140-E147.md)
- [E140–E147 Acceptance](../../ACCEPTANCE-E140-E147.md)
- [Resource Guard Contract](resource-guard.md)
