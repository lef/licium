---
Type: WORKLOG
Updated: 2026-07-16T04:50:00+09:00
Status: archived
Tags: licium, model, experiment, exit-gate, audit, e10, e11, e12, e13, e14, e15
Description: PLAN-E10-E15とACCEPTANCE-E10-E15のExit Gateを実行結果、WORKLOG、fresh Opus countersignへ対応づけた完了監査。
---

# E10–E15 Exit Audit

## Recording Rule

この監査は2026-07-16T04:50:00+09:00時点のappend-only snapshotである。誤りは既存本文を削除または書き換えず、timestamp付きCorrectionを末尾へ追記する。

## Scope

Authoritative inputs:

- [Plan](PLAN-E10-E15.md)
- [Acceptance Contract](ACCEPTANCE-E10-E15.md), including Corrections 1–2
- [Plan Review](reviews/e10-e15-plan-review.md)
- [Acceptance Review](reviews/e10-e15-acceptance-review.md)
- [Pre-execution Expected-output Review](reviews/e10-e15-expected-output-review.md)
- [Results Ledger and Fresh Countersign](RESULTS-E10-E15.md)

受け入れるのはSQLite/POSIXによる破棄可能なnarrow fixture batchだけである。Licium Core schema、Rust implementation、content addressing、hash、encryption、CRDT、operation history、tenant ontology、protocol、publicationは承認しない。全成果物はprivate repository内にある。

## Environment and Tool Boundary

```text
SQLite 3.46.1
sqlite source id c9c2ab54ba1f5f46360f1b4f35d849cd3f080e6fc2b6c60e91b16c63f69aalt1
runner database target=:memory:
LC_ALL=C
```

実行surfaceは`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`。E10–E15 executable fixtures/scriptsにPerl、Python、Ruby、Node、Rust、Cargo、semantic `rowid` identityはない。

## Mechanical Verification

### Main, legacy, and counts

Implementation roleとfresh Claude Opus 4.8 processが独立に再実行した。

```text
sh model/run-experiments.sh -> 132 evaluations passed, status 0
sh model/verify.sh          -> 3 cases passed, status 0

E1–E9 independent recount  -> 101
E10 5  E11 6  E12 6  E13 4  E14 5  E15 5
E10–E15                    -> 31
total                       -> 132
```

Opusはfull runnerを2回実行し、出力byte一致も確認した。

### Negative controls

既存7本と新規6本のouter self-testはすべてstatus 0だった。新規6本は次のinner status 1と固有markerの論理積を検査する。

```text
E10 e10-negative-association-collapse
E11 e11-negative-prune-pinned-object
E12 e12-negative-content-key-merge
E13 e13-negative-cross-tenant-dedup
E14 e14-negative-storage-id-as-logical-id
E15 e15-negative-current-for-unpinned
```

各self-test dirは1 manifest rowで、labelがmarkerと一致する。Opusはbroken evaluatorとcorrect expected TSVを個別に読み、SQL error status 2や任意failureではgreenにならないことを確認した。

### Static and documentation gates

```text
all E10–E15 main and negative evaluators: explicit ORDER BY
rowid: absent
forbidden interpreter execution: absent
SECRET-XYZ and sentinel:unselected: absent from all main/NC expected TSV
SECRET-XYZ: present in E13 source; absent from every E13 runtime output
git diff --check and shell syntax: clean
CS-MD: 0 MUST errors; movable relative links emit known SHOULD suggestions only
```

## Exit Gate Evidence

### Gate 1 — E10 byte dedup and association non-collapse

Status: satisfied. One `shared-bytes` content object coexists with two SC associations. source/occurrence/Profile-derived distinctions remain separate relations. Content-only grouping reports each two-input distinction collapsing to one. Association-collapse negative control fails on the missing second association.

Judgment: content addressing remains a physical option; no Core column is added.

### Gate 2 — E11 pinned state and history loss

Status: satisfied. root-a closure is complete、root-b lacks a required bundle。pinned checkpoint state replays `x:y1` and `x:y2`, while transition order、unpinned r2、operation actor/time are unavailable/lost. Exact-byte availability is derived from object and encoding pin presence. Pruning a pinned object fails the negative control.

Judgment: pin/GC is repository policy and does not imply history or audit retention.

### Gate 3 — E12 occurrence-preserving merge with empty history

Status: satisfied. Distinct active tags retain multiplicity 2; same-tag input yields 1; targeted tombstone deactivates only occ-b and retains occ-a; retained operation rows are 0. Content-key collapse fails the negative control.

Judgment: occurrence identity is a candidate for actions/state that need it, not an ID for every entry and not retained operation history. General distributed convergence is untested.

### Gate 4 — E13 dedup-domain structural comparison

Status: satisfied. `COUNT(DISTINCT object_label)` derives global=`shared` and scoped=`not-shared` from one source. The scoped arm preserves tenant-a/object-a and tenant-b/object-b. Cross-tenant global collapse fails the negative control. Secret bytes are not emitted.

Judgment: this is a structural sharing comparison, not confidentiality、oracle、exploit evidence. Claim-boundary rows are annotations and are not cited as observation.

### Gate 5 — E14 logical, storage, and byte replay separation

Status: satisfied. logical-a maps across storage-v1/v2. Direct absent v1 replay is unavailable; current logical mapping resolves available v2; unpinned old exact bytes remain unavailable. Equating logical identity with old storage ID fails the negative control.

Judgment: logical identity construction、canonical bytes、hash/handle choice remain undecided. Constructibility annotation is non-evidence.

### Gate 6 — E15 unpinned root-only vs history replay

Status: satisfied. r3 is unavailable from pinned states only and from checkpoint labels/states without transition order. Ordered t1..t3 fold reconstructs `x:a`、`x:b`、`x:d`. The transient `x:d` exists in no pinned root and in neither non-history source, preventing accidental set interpolation. Returning current r5 for r3 fails the negative control.

Judgment: this supplied historical query requires retained transition information. Permanent append-only retention、wall-clock as-of、minimal retention cost are not established. Retention annotations are non-evidence.

### Gate 7 — Six specific harness-sensitivity identities

Status: satisfied. Each intended corruption causes its own output mismatch、inner status 1、fixed marker、outer status 0. Fresh reviewer inspected every mechanism rather than trusting the wrapper output.

### Gate 8 — Regression, ordering, Selection Exclusion, and tools

Status: satisfied. E1–E9 remains 101、legacy remains 3、existing seven self-tests remain green。Every new evaluator has explicit ordering and no `rowid`; forbidden interpreters are absent. Secret/sentinel static and runtime scans are clean under the narrow gate.

### Gate 9 — Independent countersign and audit

Status: satisfied. Fresh Opus independently reran commands、recounted manifests、inspected source/evaluator structure、checked all expected TSVs against the pre-execution review、and appended `ACCEPT (countersigned)` after the implementation verdict in RESULTS. This document supplies the required Exit Audit.

### Gate 10 — Layer separation

Status: satisfied.

```text
[SC]        (id,value) association / Relation interpretation
[RC]        conditional source, occurrence tag, tombstone/status, root/pin/history policy
[selection] Profile/version and Context
[PO]        content/storage/logical labels and dedup domain
[DC]        rebuildable index, Directory, materialized View
[opt-RC]    ordered transitions and provenance when historical requirements demand them
```

Fixture columns do not cross these boundaries into Core. A manifest、root、hash、handle is not called Digital Identity.

## Independent Expected-output and Annotation Audit

Opus compared every E10–E15 expected TSV, not merely one per E, with the pre-execution expected-output review. All matched verbatim after the recorded E10 header Correction and E15 transient Correction. No reverse-derivation signal was found.

The six constant annotation relations are excluded from Demonstration/Comparison/GREEN evidence. Exit judgments above rely on computed relations and fixture structure, not annotation truth values.

## Deviations Retained

1. Expected-output review initially included an accidental E10 header; its append-only Correction removes it before fixture execution.
2. Acceptance Correction 1's first E15 example was reconstructible by pinned-state intersection. Correction 2 replaced it before fixture execution with transient `x:d`; the superseded text remains recorded.
3. Individual E10–E15 WORKLOG frontmatter remains `active` to preserve its temporal state. [Completion Snapshot](worklogs/e10-e15-completion.md) supplies the archived terminal record.

## Acceptance Verdict

E10–E15 satisfies all ten Exit Gates for the supplied fixtures and disposable environment. Batch verdict is `accepted` and independently countersigned.

The useful design consequence is conditional rather than architectural: Minimal Semantic Core can remain very small while repository contracts separately carry enough identity、pinning、mapping、or history to satisfy an explicit operation or replay requirement. No public operation was authorized or performed.

## References

- [Results Ledger](RESULTS-E10-E15.md)
- [Completion Snapshot](worklogs/e10-e15-completion.md)
- [E6–E9 Exit Audit](EXIT-AUDIT-E6-E9.md)
