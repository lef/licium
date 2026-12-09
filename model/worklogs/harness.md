---
Type: WORKLOG
Updated: 2026-07-16T01:27:03+09:00
Status: active
Tags: licium, model, harness, sqlite, posix, experiment
Description: E1–E5 experiment runnerの構築、self-test、訂正をappend-onlyで記録する。
---

# Experiment Harness Worklog

## Recording Rule

このWORKLOGはappend-onlyで運用する。過去のentryに誤りが見つかった場合、その本文を削除または置換せず、後続の`Correction` entryから誤ったentryのtimestampと記述を参照する。fixtureやrunnerを訂正した場合も、変更前の観測と訂正理由を残す。

一時fileは実験結果の記録ではないためrunner終了時に削除する。固定fixture、expected output、command output、判断はrepositoryへ追加して保持する。

## 2026-07-16T01:27:03+09:00 — Runner prerequisite implementation

### Context

- Repository HEAD before the harness changes: `e0b5eb29e785060498603c1ac244f49a2273d60e`
- SQLite: `3.46.1 2024-08-13 09:16:08 c9c2ab54ba1f5f46360f1b4f35d849cd3f080e6fc2b6c60e91b16c63f69aalt1 (64-bit)`
- Upstream plan: [Cheap Semantic Experiments E1–E5](../PLAN.md)

### Added artifacts

- `model/run-experiments.sh`
- `model/self-test-runner.sh`
- `model/harness-self-test/intentional-mismatch/manifest.tsv`
- `model/harness-self-test/intentional-mismatch/source.sql`
- `model/harness-self-test/intentional-mismatch/evaluate.sql`
- `model/harness-self-test/intentional-mismatch/expected-mismatch.tsv`

The runner accepts a directory containing experiment subdirectories. Each
`manifest.tsv` row has four columns:

```text
label<TAB>source.sql<TAB>evaluate.sql<TAB>expected.tsv
```

It distinguishes these exit classes:

```text
0   all evaluations matched
1   SQL completed but output differed from expected TSV
2   malformed manifest, missing fixture, SQL error, or missing manifest
127 sqlite3 unavailable
```

### Syntax checks

Commands:

```sh
sh -n model/run-experiments.sh
sh -n model/self-test-runner.sh
```

Observed result: both commands exited `0` with no output.

### Intentional mismatch self-test

Command:

```sh
sh model/self-test-runner.sh
```

Observed output, excluding volatile temporary-file timestamps and process ID:

```diff
-harness expected
+harness actual
```

Observed markers:

```text
not ok harness-intentional-mismatch (output mismatch)
ok runner-mismatch-detection
self-test status=0
```

The inner runner returned status `1`; `self-test-runner.sh` accepted only that
status and required the mismatch marker. The outer self-test then returned
status `0`.

### Legacy harness regression check

Command:

```sh
sh model/verify.sh
```

Observed output:

```text
ok human
ok nhi
ok relation
3 cases passed
legacy verify status=0
```

### Observation

The fixed negative fixture demonstrates that the new runner can detect and
display a row-level mismatch. The self-test does not temporarily corrupt a
passing expected file and therefore leaves the evidence reproducible.

The legacy three-case harness still passes after adding the new runner. The old
runner was not removed or replaced.

### What this establishes

- A mismatch in evaluator output can produce runner status `1`.
- The negative self-test can distinguish the expected mismatch exit from a
  successful evaluation.
- Existing Human, NHI, and Relation fixtures remain executable.

### What this does not establish

- A positive multi-evaluation manifest has not yet been exercised.
- Exit status `2` branches have not yet received fixed self-test fixtures.
- The runner has not yet executed E1–E5.
- Harness correctness does not establish any Licium semantic claim.

### Next action

Use E1 as the first positive manifest with multiple evaluators and expected
outputs. Preserve any runner defect discovered there as a Correction entry.

## References

- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [Cheap Semantic Model](../README.md)

## 2026-07-16T01:41:19+09:00 — Final batch validation

This later entry supersedes the initial “positive multi-evaluation manifest not
yet exercised” limitation without deleting it.

Observed final state:

```text
64 manifest evaluations
64 evaluations passed
main runner status=0
```

Three fixed negative controls were also exercised:

```text
generic mismatch              inner status=1, self-test status=0
Selection Exclusion mismatch  inner status=1, self-test status=0
unordered determinism mismatch inner status=1, self-test status=0
```

All five shell scripts passed `sh -n`. The legacy three-case harness remained
green. Detailed command output and Exit Gate mapping are retained in
[E1–E5 Exit Audit](../EXIT-AUDIT.md).
