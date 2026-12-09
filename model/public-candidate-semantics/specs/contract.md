---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: draft
Tags: licium, semantics, experiment, e156, e164
Description: E156–E164 expected-first fixture、portable relation、mutation observationの実行境界。
---

# E156–E164 Executable Contract

## Authority order

1. `PLAN-E156-E164.md` and its Corrections;
2. `ACCEPTANCE-E156-E164.md` and C01–C08;
3. frozen files in `fixtures/` and `expected/`;
4. independent POSIX and SQLite executors;
5. generated actual reports.

An executor does not generate or rewrite expected data. A mutation marker is
valid only when its positive precondition succeeds and the detector reads the
exact illegal observation from an actual portable report.

## Portable artifacts

Every TSV relation has the header shown in its expected file, uses literal tab
separators and newline-terminated rows, and is compared after an explicitly
declared `LC_ALL=C` full-row sort beneath the header. This is a test comparison
encoding, not a canonical Core Object encoding.

## Time and effects

All validity instants are fixture data. Evaluators do not read the ambient
clock, network, randomness, file modification time, or process start time.
Evaluation is effect-free. Archive and Publication controls operate only in a
fresh temporary test location.

## Non-claims

This contract does not define a surface language, Rust API, canonical encoding,
wire protocol, cryptographic trust, production durability, performance,
Byzantine behavior, or formal proof.

## References

- [Plan](../../PLAN-E156-E164.md)
- [Acceptance](../../ACCEPTANCE-E156-E164.md)
- [Independent requirements review](../../reviews/e156-e164-plan-acceptance-review.md)
