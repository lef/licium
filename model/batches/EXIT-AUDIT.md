---
Type: WORKLOG
Updated: 2026-07-16T01:41:19+09:00
Status: archived
Tags: licium, model, experiment, exit-gate, audit, e1, e2, e3, e4, e5
Description: model/PLAN.md E1–E5 Exit Gateの要件ごとに、実行結果と記録を対応づけた完了監査。
---

# E1–E5 Exit Audit

## Recording Rule

この監査は2026-07-16T01:41:19+09:00時点のappend-only snapshotである。後から誤りが見つかった場合、この内容を削除または書き換えず、新しいCorrection WORKLOGから該当sectionを参照する。

## Scope

Authoritative plan: [Cheap Semantic Experiments E1–E5](PLAN.md)

This audit checks completion of the cheap model batch. It does not approve a
Licium Core model, Rust implementation, public release, or protocol design.
All artifacts remain in the private repository.

## Environment

```text
SQLite 3.46.1
sqlite source id c9c2ab54ba1f5f46360f1b4f35d849cd3f080e6fc2b6c60e91b16c63f69aalt1
LC_ALL=C in both runners
database target=:memory:
```

Allowed execution surface remained SQLite, POSIX `sh`, POSIX utilities,
`sed`, and `awk`. No Perl, Python, or Rust executable reference was found in
experiment shell or SQL files.

## Mechanical Verification — 2026-07-16T01:41:19+09:00

### Main experiment runner

Command:

```sh
sh model/run-experiments.sh
```

Result:

```text
64 evaluations passed
status=0
```

Manifest count was independently counted with `awk`:

```text
64 manifest evaluations
```

Breakdown:

```text
E1  5
E2  7
E3  9
E4 15
E5 28
------
   64
```

### Negative self-tests

```text
model/self-test-runner.sh
    inner mismatch detected
    outer status=0

model/self-test-selection-exclusion.sh
    sentinel inclusion detected
    outer status=0

model/self-test-determinism.sh
    unordered forward/reverse mismatch detected
    outer status=0
```

Each fixed negative control required the inner runner to return status `1` and
required its specific mismatch marker. A generic runner failure would not meet
the self-test condition.

### Legacy regression

Command:

```sh
sh model/verify.sh
```

Result:

```text
ok human
ok nhi
ok relation
3 cases passed
status=0
```

### Shell syntax

`sh -n` returned `0` for:

- `model/run-experiments.sh`
- `model/self-test-determinism.sh`
- `model/self-test-runner.sh`
- `model/self-test-selection-exclusion.sh`
- `model/verify.sh`

### Boundary scans

```text
ok no forbidden tool references in executable fixtures
ok no rowid references in experiment SQL
ok git diff --check
```

### CS-MD validation

Every Markdown file under `model/` and `model/worklogs/` was checked
individually with `cs-lint.sh`.

Result:

```text
0 MUST errors for every checked file
```

SHOULD warnings remain for relative internal links. Relative links are retained
because the documentation graph is intended to remain movable within the
repository rather than pin working documents to blob IDs.

The E1–E5 WORKLOG frontmatter used `Status: complete`. The current registry does
not recognize `complete` and emitted a SHOULD warning. The body and this audit
record semantic completion, while the original frontmatter is retained under
the append-only instruction. Future terminal WORKLOG snapshots should use the
registered `archived` status. This warning does not hide a MUST failure.

## Exit Gate Evidence

### Gate 1 — Multi-query and multi-output runner

Status: satisfied.

Evidence:

- 64 manifest rows executed by one `sh` command.
- E1 was the first positive multi-evaluator manifest.
- Harness implementation and first run are recorded in
  [Harness Worklog](worklogs/harness.md).

### Gate 2 — Intentional runner mismatch

Status: satisfied.

Evidence: fixed `harness` expected/actual mismatch returns inner status `1` and
the outer self-test returns `0` only for that condition.

### Gate 3 — One CS-MD WORKLOG per E

Status: satisfied.

Evidence:

- [E1 Worklog](worklogs/e1-duplicate-removal.md)
- [E2 Worklog](worklogs/e2-literal-ref.md)
- [E3 Worklog](worklogs/e3-traversal.md)
- [E4 Worklog](worklogs/e4-view-shape.md)
- [E5 Worklog](worklogs/e5-determinism.md)

Each separates observations, supported claims, unsupported claims, and
remaining decisions.

### Gate 4 — E1 Set, Bag, and occurrence branches

Status: satisfied without selecting a branch.

Evidence: Bag, Set, multiplicity, pair-wide DELETE, and semantic-column outputs
are fixed. Conditions that might require Set, multiplicity, or operation
identity are recorded in E1.

### Gate 5 — E2 Literal and Ref additional information

Status: satisfied without selecting an interpretation layer.

Evidence: identical Core pairs produce the same byte edge for two intentions;
Profile and tagged-Value alternatives expose their added information.

### Gate 6 — E3 silent success conditions

Status: satisfied for supplied fixtures.

Evidence: isolated byte reachability erases a Profile-declared dangling Ref;
separate diagnostics preserve it. Cycle termination and depth cutoff are
distinct outputs.

### Gate 7 — E2×E3 spurious edge

Status: satisfied.

Evidence: byte equality reaches `spur/target` and selects `sensitive-value`;
Profile-aware traversal retains the literal pair but does not traverse it or
select target data.

### Gate 8 — E4 candidate information loss

Status: satisfied without choosing a View shape.

Evidence: five shapes across Human, NHI, and Relation show loss or addition of
source association, provenance, interpreted relations, and diagnostics.

### Gate 9 — E4 Selection Exclusion

Status: satisfied under the stated narrow scope.

Evidence: three domain sentinels are absent from all 15 E4 outputs; a fixed
negative evaluator includes a sentinel and is rejected with inner status `1`.
No confidentiality-general claim is made.

### Gate 10 — E5 equality levels and fixed snapshot

Status: satisfied for fixture semantics.

Evidence:

- four source-construction variants have equal normalized Core multiplicities;
- explicit sort keys produce exact common TSV for five shapes;
- Set and Bag outputs are reported separately;
- unordered forward and reverse controls differ and trigger a fixed mismatch;
- TSV bytes are explicitly not accepted as canonical Licium encoding;
- source snapshot determinism remains out of scope.

### Gate 11 — Unknowns not to smuggle into Rust

Status: satisfied as a carry-forward record.

The following remain unresolved and must not be silently fixed by Rust types:

- Set versus Bag versus identifiable occurrence;
- Core typed Ref versus Profile interpretation;
- Identity View shape;
- provenance and diagnostics placement;
- result policy for dangling or partial traversal;
- Selector identity, version, scope, and trust;
- canonical bytes and content identity;
- snapshot identity, freshness, and concurrency semantics.

## Acceptance Verdict

The E1–E5 cheap semantic experiment batch satisfies every Exit Gate in
`model/PLAN.md` for the supplied fixtures and narrow execution environment.

This verdict accepts the experiment batch and its records. It does not accept
one of the remaining semantic branches, does not start Rust implementation,
and does not authorize publication.

Detailed red-team verdicts are appended in the
[Acceptance Results Ledger](RESULTS.md).

## References

- [Cheap Semantic Experiments E1–E5](PLAN.md)
- [Acceptance / Red-team Contract](ACCEPTANCE.md)
- [Acceptance Results Ledger](RESULTS.md)
- [Cheap Semantic Model](README.md)
