---
Type: SPEC
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, shell, testing, semantic-composition
Description: E170–E177 independent executor、long corpus、checkpoint、mutation testing contract。
---

# E170–E177 Testing Contract

Executors read fixtures only and never read frozen expected data or each other. Every output directory is fresh and published only after complete private evaluation.

## Finite operation contract

For the bounded three-node corpus, `R` is a finite binary relation without
self-edge inputs. Set union returns `R`. Selection keeps the binary tuples whose
source is `a`; projection maps those selected tuples to a unary set of their
destinations. They may have equal bit patterns in this corpus, but their output
types and equations remain distinct. Composition returns every `(s,d)` for
which some intermediate `m` connects `(s,m)` and `(m,d)`. Fixed point is the
least positive transitive closure; it does not add reflexive identity unless a
positive path derives it.

Each segment executor hashes canonical rows containing graph identities,
operation, merged result, parent-result union, and mismatch classification.
Both the complete-case digest and mismatch-only digest must agree. Aggregate
counts alone are not executor-parity evidence.

The long corpus has 64 segments keyed by the first graph mask. A checkpoint is
valid only when all fixture, expected, executor, verifier, and guarded-runner
hashes match. Each completed segment has an atomically published ledger record
bound to those hashes and to both executor outputs. Completed segments are not
rerun or recounted on resume; the resume verifier requires `executed=0`,
`skipped=64`.

The guarded long run uses one process, effective nice 19, idle I/O where available, a twelve-hour timeout, and unchanged memory／swap／PSI／task／temporary-space safeguards.

Mutation markers are emitted only after the verifier reads the named illegal state or artifact. A mutation ID, generic nonzero status, or summary mismatch is not kill evidence.

This is bounded model validation, not a stable merge specification, Version enactment, or public authorization.

## References

- [E170–E177 Plan](../../PLAN-E170-E177.md)
- [E170–E177 Acceptance Contract](../../ACCEPTANCE-E170-E177.md)
