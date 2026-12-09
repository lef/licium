---
Type: LOG
Updated: 2026-09-13T01:40:00+09:00
Status: active
Tags: licium, conformance, evidence, continuity
Description: Append-only decisions and evidence for the retained S5 mapping pilot.
---

# Conformance pilot work log

## Preparation — model before shell infrastructure

Owner approved go after agreeing on model-based conformance testing and
Astra/Sol/Luna delegation. Initial private HEAD/remote readback by Luna:
`69a9c3c4ae0ac1e81171ed69c1971594f6d66745`.
Existing user config and paused planning files were preserved.

Astra read README/DESIGN/domain instructions and resolved S4
`licium-private:389e36a` after cs-query recall. Luna resolved S5 contract and
report and inventoried reusable exact runner/observations without execution.
Sol independently inspected the model/implementation boundary.

Two useful pre-implementation findings were accepted:

1. Do not label S5's six/seven-row slice as S4's fourteen/nineteen-fact Need.
   The pilot defines its own explicit `PilotInput` projection.
2. S5 final-001 was not aggregate GREEN. Select final-002 evidence instead;
   verify individual source/case bindings, not a prose status alone.

The first packet checks retained-evidence mapping and its oracle, not fresh
S5 execution. This is deliberately narrower than a full MBCT system or an
S8 auditor migration. No tests, new model adoption, Rust, TLC or public write
have occurred at this preparation entry.

## Fresh-context routing review

Native Luna `s8_runner` read the bilingual explanation and task routing
without editing or running tests. It found no substantive Japanese/English
scope mismatch, but identified residual imperatives in the historical draft.
Astra explicitly labeled the old DESIGN paragraph and P0–P5 heading as paused,
added a final current-task pointer to the old work log, and clarified that the
new execution is of the mapping/checker over retained evidence, not S5.
This is a continuity/document review, not independent semantic acceptance.

## Model/profile review corrections

Sol reviewed the actual files and required narrow revisions before code:
define Input0/Input1 aliases; keep raw stderr/row mechanics out of neutral
requirements; retain INVALID reasons and channels; and state code-path
independence as a requirement, not an already-observed implementation fact.
Astra accepted these changes in MODEL/PLAN.

A more important layering correction split the initial combined expected
records. Model expectations now live under `expected/model/`; S5-only stdout,
capture and channel-envelope expectations under `expected/s5-profile/`.
Sol retained the original combined drafts, split without using actual output,
and statically checked that their union preserved every original expectation.
The checker will require both partitions, but a future port can reuse the
model partition without carrying S5's stdout format. No implementation or
mapping test had run at this correction entry.

## 2026-09-13T02:00:38+09:00 JST — role and construction correction

Role boundary is now explicit: Astra owns semantic model/expectations and
final independent review; Sol owns mapping/test logic and implementation; Luna
owns mechanical runtime, manifests, bounded commands and Git/jj operations.
Luna will not edit Sol's in-progress `bin/`, `lib/` or ShellSpec paths.

The only construction execution used the initial stub-asserting spec and
returned ShellSpec exit 0 with 2 examples/0 failures under a valid E140 guard.
It is retained as an invalid construction attempt, not a Licium finding. Astra
then found two additional static defects in that spec: the retained-case path
used `COMPONENT/../../core-modeling-s5` instead of `../core-modeling-s5`, and
the checker received the raw case directory rather than a mapped actual file.
The corrected spec was not rerun. Its source-before/source-after digest
difference is preserved as evidence of post-run correction, not success.

Next: wait for Sol's corrected pipeline and root/Astra source-review
authorization before any new construction run or checkpoint operation.

## 2026-09-13 — construction-001 manifest correction

The retained `construction-red-001/source-before.sha256` and
`source-after.sha256` compare equal (exit 0). Both bind hash
`54c9714f…437109`, matching the original bad-spec blob at `893a358…f6229`,
not corrected blob `9fd688d…24ebd`. The raw run remains invalid: ShellSpec
reported 2 examples/0 failures because the initial spec asserted the
intentional stub failure. The earlier “manifests differ” statement remains
historical context only; exact output is retained under
[`ops/preservation-001/`](preservation-001/). No execution order is inferred.

## 2026-09-13T02:54:54+09:00 JST — candidate closure evidence

Luna ran fresh candidate directories 001–005 under the unchanged E140 guard.
The sequence exceeded the original single-candidate packet; this is recorded
as a deviation, not retroactive authorization or an internal retry loop.
Candidates 002–004 retain setup/path failures. Candidate005 is guard-valid
and reports 8 examples/0 failures, covering construction, the pilot suite and
six shape controls; the underlying finite inventory is 6 primary + 5 controls.
The 174-entry evidence check passed; source/expected bytes were stable. The
first guard sample had 27 owned processes but was transient, followed by zero;
this log makes no sustained process-limit claim. See `REPORT.md` and raw
candidate directories. No S5 evaluator/backend or Core behavior was run.
