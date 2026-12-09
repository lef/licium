---
Type: WORKLOG
Updated: 2026-07-16T02:35:59+09:00
Status: archived
Tags: licium, model, experiment, exit-gate, audit, e6, e7, e8, e9
Description: PLAN-E6-E9とACCEPTANCE-E6-E9のExit-level要件を実行結果、WORKLOG、fresh Opus countersignへ対応づけた完了監査。
---

# E6–E9 Exit Audit

## Recording Rule

この監査は2026-07-16T02:35:59+09:00時点のappend-only snapshotである。後から誤りが見つかった場合、本文を削除または書き換えず、timestamp付きCorrectionを末尾へ追記する。

## Scope

Authoritative inputs:

- [E6–E9 Plan](PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](ACCEPTANCE-E6-E9.md), including Correction 1
- [Independent Plan Review](reviews/e6-e9-plan-review.md)
- [Independent Acceptance Review](reviews/e6-e9-acceptance-review.md)
- [Pre-execution Expected-output Review](reviews/e6-e9-expected-output-review.md)
- [E6–E9 Results Ledger](RESULTS-E6-E9.md)

この監査が受け入れるのは、SQLite/POSIXによる破棄可能なcheap experiment batchと、そのnarrow fixturesだけである。Licium Core、operation/Profile/envelopeの採用、Rust、backend schema、protocol、publicationは承認しない。すべてprivate repository内にある。

## Environment

```text
SQLite 3.46.1
sqlite source id c9c2ab54ba1f5f46360f1b4f35d849cd3f080e6fc2b6c60e91b16c63f69aalt1
runner database target=:memory:
LC_ALL=C
```

Allowed surface remained `sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`。E6–E9 executable fixtures/scriptsにPerl、Python、Rust、Cargo、`rowid` semantic identityはない。

## Mechanical Verification

### Main and legacy runners

```sh
sh model/run-experiments.sh
sh model/verify.sh
```

Observed by implementation role and independently by a fresh Claude Opus process:

```text
101 evaluations passed, status 0
3 legacy cases passed, status 0
```

Independent manifest counts:

```text
E1  5
E2  7
E3  9
E4 15
E5 28
------
E1–E5 64

E6  9
E7  6
E8  8
E9 14
------
E6–E9 37

Total 101
```

### New negative controls

```text
E6 e6-negative-pair-wide
    inner status 1, fixed output-mismatch marker, outer status 0
E7 e7-negative-current-for-historical
    inner status 1, fixed output-mismatch marker, outer status 0
E8 e8-negative-silent-fallback
    inner status 1, fixed output-mismatch marker, outer status 0
E9 e9-negative-partial-as-complete
    inner status 1, fixed output-mismatch marker, outer status 0
```

Each outer script checks both inner status `1` and its E-specific marker. An arbitrary SQL/harness failure is not accepted.

Existing E1–E5 runner, Selection Exclusion, and determinism negative controls also remain green.

### CS-MD and structural scans

All E6–E9 PLAN、Acceptance、review、RESULTS、WORKLOG、Exit Audit files report zero CS-MD MUST errors. Relative internal links retain the repository's existing movable-document convention and therefore emit only known SHOULD suggestions.

Structural checks:

```text
E6 count-only columns: id,value,source_id,delta; no occurrence/order identity
E9 source SQL: no declared complete/partial/invalid status label
E9 expected outputs: no sentinel:unselected bytes
E9 five shape evaluators: explicit ORDER BY
E6–E9 executable boundary: no rowid/forbidden interpreter use
```

## Exit-level Requirement Evidence

### Gate 1 — Independent plan review

Status: satisfied. Initial Opus review raised 8 findings; all were reflected and re-evaluated `妥当`. Full text is durable CS-MD, not terminal scrollback.

### Gate 2 — Pre-fixture Acceptance contract

Status: satisfied with append-only Correction 1. Acceptance was authored before fixtures. A later red-team caught the non-entailed E6 `2 -> 0` strawman; the original remains and Correction 1 supersedes it with count=`1` plus occurrence-identity discrimination.

### Gate 3 — One command and E1–E5 regression

Status: satisfied. One `sh model/run-experiments.sh` runs 101 evaluations; the original 64 remain.

### Gate 4 — Legacy cases

Status: satisfied. Human、NHI、Relation legacy cases remain 3/3 green.

### Gate 5 — CS-MD WORKLOG per E

Status: satisfied. Each E has pre-execution prediction, actual, observation, judgment, and unsupported claims. Their original `active` frontmatter is preserved; [E6–E9 Completion Snapshot](worklogs/e6-e9-completion.md) supplies the terminal `Status: archived` record requested by PLAN.

### Gate 6 — E6 independent retraction

Status: satisfied under Correction 1.

Evidence:

```text
cross-source pair-wide View       empty
cross-source operation View       x:y
same-source count-only count      1
same-source operation count       1
same-source count occurrence      empty
same-source operation occurrence  assert-2
```

This observes View survival separately from occurrence identification. The count fixture has no ordering/timestamp/operation identity that could fabricate `assert-2`.

### Gate 7 — E7 checkpoint and equality separation

Status: satisfied for explicit fixture order. c0–c5 active assertions and Set-collapsed Views reconstruct; View equality=`true` and history equality=`false`; checkpoint-label reference equality is separate. Negative control targets discriminating empty checkpoint c4 rather than a pair-equal checkpoint.

### Gate 8 — E8 Profile replay

Status: satisfied. identity-only/latest resolves v2 and loses target reachability; recorded v1 reproduces it. Same identity/version label remains invariant under content substitution while content-aware output differs. Missing、unknown version、content conflict are separate diagnostics; silent byte fallback fails red.

### Gate 9 — E9 result completeness and derive-not-declare

Status: satisfied after recorded Correction.

- three selected TSVs are byte-identical;
- no source table supplies a status/class label;
- evaluator derives status only from dangling/cutoff/resolved/conflict signals;
- partial-as-complete derivation break fails red;
- diagnostics/status distinguish all three supplied cases.

The first comparison fixture used semantic case IDs and was explicitly rejected as evidence. Opaque `case-a/b/c` input was rerun before countersign.

### Gate 10 — Selection Exclusion regression

Status: satisfied in the narrow E4 sense. Sentinel bytes exist in E9 sources and occur in no selected、diagnostic、status、relation、input expected output. No confidentiality-general claim is made.

### Gate 11 — Four specific negative controls

Status: satisfied. Each fixed marker and inner status `1` was reproduced by implementation and reviewer roles.

### Gate 12 — Fresh reviewer countersign

Status: satisfied. A newly started Opus process independently ran all six required commands, inspected evaluator/source structure, compared at least one expected relation per E with the pre-execution record, and appended verdict `ACCEPTED` to RESULTS.

### Gate 13 — Exit Audit mapping

Status: satisfied by this document. Every Exit-level requirement maps to commands, output, Worklogs, and the reviewer countersign.

### Gate 14 — No semantic branch smuggled into implementation

Status: satisfied. Records explicitly reject interpreting experiment acceptance as operation identity、event sourcing、Profile encoding、result schema、status vocabulary、canonical bytes、retention、GC、or concurrency adoption.

## Deviations and Corrections Retained

1. Claude TUI scrollback lost the start of an early plan-review display. Review transport moved to authoritative CS-MD files; no review stage completes without the file.
2. Acceptance initially pinned E6 same-source count `2 -> 0`. Red-team rejected it as algorithm-dependent; Correction 1 re-pinned occurrence capacity while keeping count correctly at `1`.
3. First E9 comparison run used semantic class names as case IDs. It was retained historically but excluded from evidence; opaque IDs were rerun and independently verified.
4. Individual pre-execution WORKLOG frontmatter remains `active`; a separate archived completion snapshot preserves both the original temporal fact and terminal status.

## Acceptance Verdict

E6–E9 satisfies all 14 Exit-level Acceptance requirements for the supplied fixtures and the stated disposable environment. The batch verdict is `accepted` and is independently countersigned.

Remaining choices are design inputs for the next discussion, not failed gates. No public operation was authorized or performed.

## References

- [E6–E9 Plan](PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](ACCEPTANCE-E6-E9.md)
- [E6–E9 Results Ledger](RESULTS-E6-E9.md)
- [E6–E9 Completion Snapshot](worklogs/e6-e9-completion.md)
- [E1–E5 Exit Audit](EXIT-AUDIT.md)
