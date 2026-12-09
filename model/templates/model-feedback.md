---
Type: TEMPLATE
Updated: 2026-09-10T09:28:34+09:00
Status: draft
Tags: licium, modeling, feedback, template, language-neutral
Description: A bounded model-to-implementation feedback record, without adopting a proof tool or Core schema.
---

# Model-feedback record / モデル補正記録

Copy only when a concrete boundary needs examination. This template is not a
mandatory new project gate. Fill unknowns explicitly; do not replace them with PASS.

## Question and authority / 問いと判断権限

One contract clause and why current evidence may miss a fault:
Allowed scope; contract change versus implementation correction:

## Small model / 小さなモデル

State, input equality, permitted transitions, success/failure observations:
Bounds, exclusions, environmental assumptions:
Healthy witness; minimal deliberate fault; same-schedule control:
Paper argument or tool and exact model revision; why that method is sufficient:

## Implementation correspondence / 実装対応

Map each relevant input/state/action/observation to actual implementation sites.
List hidden internal steps, mutable conditions, resource holding, and operations
that cannot occur. No public API or language type is implied by model notation.

## Expected-first tests / テストへの還元

Independent expected full relations, allowed state deltas, failure absence:
Actual decision-site mutation and exact violated assertion:
Observer controls; avoid using one implementation as the sole oracle:
Retained prior tests and changed-source impact closure:

## Execution evidence / 実行証拠

Source, fixtures, expected, tools, commands and fixed refs:
RED/GREEN/mutation outcomes; skipped/refused/aborted remain distinct:
Resource budget, measurements, owned-process cleanup:

## Return and stop / 還元と停止

What changed: contract / implementation / test / observation / assumption:
Unproven correspondence obligations; future invalidation trigger:
Next decision and its owner; do not automatically broaden scope:

## References

- [Feedback rationale](../../docs/model-to-implementation-feedback.en.md)
- [日本語の背景](../../docs/model-to-implementation-feedback.ja.md)
