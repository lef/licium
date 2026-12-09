---
Type: SPEC
Updated: 2026-08-13T00:00:00+09:00
Status: draft
Tags: licium, collision, result-transport, e178, e185
Description: E178–E185 disposable comparison contract.
---

# Collision／Result Transport Disposable Contract

The substrate stores observed ID–Value pairs and optional occurrence relations. `EligibleObject` is a derived relation under an exact Object Definition and knowledge cut; it is not a physical uniqueness constraint.

Functional comparison state treats `Object ID -> exact bytes` as a partial function and rejects an incompatible transaction atomically. Multivalue comparison state retains every observed candidate and returns a typed collision when a selected cut contains more than one exact representation for one Object ID.

Roots identify exact representations. Publications, acceptance, HeadSet derivation, Evaluation Result, Result recording, Effect, Decision Observation, and executor receipt remain separate observations.

Result reuse requires equality of the complete evaluation tuple:

```text
(knowledge cut, Definition, Profile, Context, Semantics,
 authority decision, Receipt closure, evaluator semantics)
```

Authority Domain equality alone is not Result equality. A foreign Result is Evidence for another local Evaluation, not a local Result copied across a Federation boundary.

No experiment token, TSV schema, SQLite table, shell function, encoding, or hash becomes a Core API through this contract.

## References

- [Plan](../../PLAN-E178-E185.md)
- [Acceptance contract](../../ACCEPTANCE-E178-E185.md)
- [Results](../../RESULTS-E178-E185.en.md)
