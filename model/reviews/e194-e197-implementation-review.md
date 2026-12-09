---
Type: REVIEW
Updated: 2026-09-08T13:00:00+09:00
Status: active
Tags: licium, review, e194, e197
Description: 独立reviewerの実診断、二つの追加findingと修正後再レビューを追記する記録。
---

# E194–E197 Independent Implementation Review

## Round 1 — REVISE

Reviewer: actual subagent /root/correction_review. Scope: correction source
inspection plus two direct mapper calls and tiny unmodified-function diagnostics.
The semantic source reviewed was committed as 92272778. No full suite, OIDC,
long corpus or cold-start matrix was run by the reviewer.

Medium 2, no remaining High finding in the four original finite counterexamples:

1. POSIX eval_algebra still pipes awk into sort. Missing relations file produced
   awk fatal error, returned 0 and published a header-only artifact.
2. Mapper source Evidence rows silently overwrite the same ID. Wrong-Binding
   evidence-b then valid evidence-b returned 0 and two mapped rows; reverse order
   returned BINDING_UNAVAILABLE / 41 without output. Inherited consumer contract
   rejects different bytes for one Evidence ref while allowing exact replay.

The reviewer independently confirmed genuine mapper validation/projection
mutations, complete Result tuple membership checks, exact reopened sequence
relations and ordinary-oracle rejection plus specific illegal artifacts.
Initial diagnostic directory: /tmp/licium-independent-review.TDip7E.

## Adjudication

Both findings accepted. New tests were committed as 643a7c20 before corrections.
Fresh source-collision oracle had 6 failures; evaluator-input-error oracle had
4 failures. These are additional coverage within the existing fail-open and
identity-collision boundaries, not new Core requirements.

## References

- [Plan](../PLAN-E194-E197.md)
- [TDD](../TDD-E194-E197.md)
- [Inherited Evidence contract](../protocol-neutral-evidence/specs/contract.md)

## Round 2 — ACCEPTED

Exact target 36ecf6f1551c32e344fd038d0fb0fd340a702d58. Same independent reviewer;
High 0 / Medium 0 / Low 0. Both findings were independently rechecked:

- Three actual mapper calls: conflicting Evidence in either order gives
  44 / EVIDENCE_IDENTITY_COLLISION, no final/staged mapping; exact replay returns
  0 and byte-matches original expected.
- Unchanged current eval_algebra function: missing relation returns 2 and no
  final report. Raw staging is owned by whole-evaluator cleanup. Supplemental
  expected-first tests verify whole-entrypoint failure and cleanup on both backends.

Reviewer inspected 39/39 and 18/18 receipts but did not independently rerun those
complete groups. Shell-selection forwarding reaches actual mapper/evaluator
processes. No regression found in the original four corrections or the
ordinary-oracle-plus-specific-artifact mutation boundary.
Diagnostics: /tmp/licium-independent-rereview.QdxvAa.

This accepts finite implementation corrections, not renewed E186–E193 long or
cold-start acceptance. Final portability, regression, manifests and documentation
remain separately verified by the primary agent.
