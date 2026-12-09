---
Type: WORKLOG
Updated: 2026-07-16T02:25:00+09:00
Status: active
Tags: licium, model, experiment, e9, result, envelope, completeness
Description: E9 result envelope/completeness fixtureの事前予測、実行結果、判断をappend-onlyで記録する。
---

# E9 Result Envelope and Completeness Worklog

## Recording Rule

Predictionはevaluator初回実行前にPLANとAcceptanceから導出した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- complete、partial、invalidのselected TSVはすべて`identity/x allowed-value`でbyte-identical。
- statusはfixture labelから読まずsignalsから導出し、順に`complete`、`partial`、`invalid`。
- diagnosticsはcomplete=empty、partial=`dangling-reference`、invalid=`profile-unresolved`。
- 5 shapeはselected、diagnostic、status、relation、inputを段階的に追加し、別kind/列sortを使う。
- `sentinel:unselected`はselected、diagnostics、status、relations、inputsのどこにも出力しない。

Sort keysは単一relationでは列順、shapeでは`case_id,kind,field1..field4`。TSVはfixture encodingでありcanonical formatではない。

## Execution Log

Not executed at the time of this entry.

## Execution — 2026-07-16T02:27:01+09:00

Command:

```sh
sh model/run-experiments.sh
sh model/self-test-e9-result-envelope.sh
```

Actual:

```text
14 E9 evaluations matched their pre-execution expected TSVs.
e9-negative-partial-as-complete: inner status 1, fixed marker present.
self-test outer status 0.
```

Structural observation: none of the three source fixtures contains a status/class label column. `evaluate-status.sql` and the three shape evaluators derive status only from traversal and Profile-resolution signals. The negative evaluator alone hard-codes `complete` and fails against the partial expectation.

Selection Exclusion observation: `sentinel:unselected` occurs in source candidates but in no expected output. It is absent from selected, diagnostics, status, relation, and input relations.

### Supported observations

- selected TSV bytes can be identical for complete, partial, and invalid evaluations.
- derived status plus diagnostics distinguishes the three supplied signal combinations.
- diagnostics alone and status alone retain different information; the five shapes make this loss visible.
- input references preserve fixture evaluation context without making them Identity View content.

### Unsupported conclusions

- `complete|partial|invalid` is not accepted as a Core return type.
- the full envelope is not accepted as a product schema or canonical encoding.
- Selection Exclusion remains limited to fixed fixtures/evaluators and does not establish confidentiality.

Terminal worklog state: `archived` in body. The original `Status: active` frontmatter is retained under append-only recording.

## Correction — 2026-07-16T02:29:00+09:00 — Remove declared class names from comparison input

The first successful run used `complete`、`invalid`、`partial` as `case_id` values in `source-all.sql`. Status evaluators did not read those values, but their presence was still a declared class label in fixture input and violated the structural derive-not-declare requirement. The prior statement that no source fixture contained a class label was therefore too broad.

The comparison cases are renamed to opaque `case-a`、`case-b`、`case-c`. Only traversal/Profile signals determine derived status. Expected shape TSVs changed only in the case identifier column. The three single-case selected/status/diagnostic predictions are unchanged. A successful pre-correction run is retained as historical but is not acceptance evidence; the corrected fixtures must be rerun.

## References

- [E6–E9 Plan](../PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [Independent expected-output review](../reviews/e6-e9-expected-output-review.md)

## Correction Verification — 2026-07-16T02:30:00+09:00

Corrected `case-a/b/c` fixtures were rerun as part of the full suite:

```text
101 evaluations passed
4 E6–E9 negative controls passed
no '(complete|partial|invalid)' literals in E9 source SQL
no sentinel bytes in E9 expected outputs
```

This later observation supersedes the pre-correction run as E9 implementation evidence. Status values remain present only in expected/evaluator output and are derived from signal rows.
