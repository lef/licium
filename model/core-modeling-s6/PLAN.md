---
Type: PLAN
Updated: 2026-09-12T18:36:07+09:00
Status: active
Tags: licium, modeling, s6, definition, receipt, dependencies, language-neutral
Description: S4 J2の依存先完全性と検証再利用の境界を、既存検査の棚卸しと日英の紙モデルにする。
---

# S6: What did Definition validation depend on?

## Authority and stopping point / 今回の範囲

Owner's `ok go` approves the proposed inventory, small plan, and bilingual
paper model for S4 J2. Start from `d6bf228f`. Preserve the user's uncommitted
`.codex/config.toml`. No implementation edits, executable fixtures, new tests,
TLC, Rust, heavy runs, public operations, Version assignment/freezing, or push.
Commit task documentation with jj; stop and explain the paper result.

This is a design/model-validation project, under `cs-md-only`. Paper scenarios
are not executed results, model-check results, formal proofs, or review acceptance.

## Question / 問い

Can a validation claim bind the Definition and its relevant immutable
dependencies completely enough to be reused, without depending on unrelated
Repository data or automatically depending on every Source Root?

S5 corrected a bounded check/use implementation path. It did not implement
dynamic Definition dependency extraction. S6 examines that separate assumption.
An immutable old schema does not change when a new revision is added. Distinguish
changing the requested validation subject from changing current availability,
receiver acceptance, or the executor's ability to use a still-valid claim.

## Expected-first work / 作業順

1. Use cs-query and resolved references for S2, S4 J2, S5 feedback, and the
   schema-as-data boundary; inspect relevant E125–E161 and integration sources.
   Record fixed source references and actual coverage, not inferred PASS counts.
2. Commit this plan before authoring the model and its expected scenarios.
3. Describe a finite explicit-reference fragment: complete role-resolved Pair
   slices, a pinned reference interpretation, an indirect dependency, and a
   shared dependency. Keep expected reference edges independent from a future
   collector. IDs or a `closure_ref` label alone are not content correspondence.
4. Define state, actions, equality, assumptions, observations and allowed state
   changes. Separate Definition validation from Source completeness, local
   Receipt acceptance and use-time capability. Do not prescribe public methods,
   Receipt fields, Rust types, encoding, or a new privileged meta-object.
5. Write the same model in Japanese and English, including the normal and
   deliberately defective scenarios below. Supply a human-readable explanation
   before notation. Preserve historical evidence and add navigation/progress.
6. Perform bounded documentation checks: CS-MD, links, bilingual label/meaning
   correspondence, source hashes and scoped whitespace. Record what was and
   was not checked. Commit only task paths, then stop.

## Required distinctions / 紙上で区別すること

| Scenario family | Expected boundary, not an execution claim |
| --- | --- |
| Same subject; unrelated Pair added | Same validation claim remains reusable; unrelated invalid data cannot poison it |
| New schema revision added; old Definition explicitly requested | Continue with old exact dependencies; no ambient-latest substitution |
| Different Definition/schema dependency requested | Old claim does not cover it, even when the eventual Identity View is equal |
| Indirect required dependency absent | No successful fresh validation; receiving that dependency can enable a later attempt |
| Collector omits a dependency | Detect incomplete coverage independently of its self-reported read list |
| Shared dependency reached twice | Preserve both reference edges without inventing two object occurrences |
| Same IDs, different resolved content | No reuse by label equality; no overwrite or global uniqueness imposed on raw KV |
| Different pinned interpretation/validator/shape/capability requirement | No automatic reuse of the old claim for a different validation contract |
| Different Source Root | Source-independent validation can be reused; Source resolution and Result reuse are separate |
| Receiver acceptance or use capability changes | Historical validation is not rewritten; current use may be unavailable |

Model required-input coverage soundness separately from noninterference under
unrelated additions. Do not claim a globally minimal dependency set. Complete
explicit references are a deliberate restriction, not a proof that arbitrary
query-based validation dependencies can always be collected this way.

## Residual obligations / 意図的に残すもの

Show why a present-object list cannot certify an unscoped negative lookup such
as "no other schema exists". Pinned query/absence scope, hidden branch-dependent
reads, dependency discovery under dynamic schemas, bootstrap interpretation,
cycles with semantic meaning, failure caching, and concurrent read consistency
remain explicit obligations. Finite graph traversal alone does not prove schema
validity or the validator's correctness. Do not introduce three-valued Identity
logic, mandatory Source binding for all Receipts, or a new Core algebra.

## Next gate / この後は別段階

If the paper boundary is useful, choose a small implementation adapter and
independent expectations before TDD. Record real decision-site defects and full
observations, retaining old regressions. Use TLC only if ordering exploration
adds evidence beyond those cases. Neither implementation nor TLC starts in S6.

## References

- [S4 fixed J2 and role boundaries](licium-private:935c239)
- [S2 fixed paper model](licium-private:b36ef59)
- [Schema-as-data fixed discussion](licium-private:de5a77d)
- [S5 implementation feedback](../../docs/model-to-implementation-feedback.ja.md)
- [S5 execution record](../core-modeling-s5/REPORT.md)
- [Model-feedback template](../templates/model-feedback.md)
