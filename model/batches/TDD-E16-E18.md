---
Type: WORKLOG
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, tdd, red, green, refactor, git-history
Description: E16–E18の各TDD cycleをcommand、実出力、commit、判断とともにappend-onlyで保存する台帳。
---

# E16–E18 TDD Ledger

## Recording Rule

Entryは時系列で末尾へappendする。REDを含む過去state、失敗output、誤予測、commit IDを削除または書き換えない。commit前には一時change IDを記録し、commit後のGit IDを後続entryで追記する。

## 2026-07-16T07:34:11+09:00 — Contract fixed before tests

E16–E18の問い、逐語expected rows、RED identity、GREEN最小scope、negative control、回帰、Git履歴gateをPLANとAcceptanceへ固定した。testおよびimplementationはまだ存在しない。

Current parent:

```text
c725731d Document committed state and experiment evidence
```

次のmutationはE16 testとexpectedだけであり、implementationを同じcommitへ含めない。

## References

- [E16–E18 Plan](PLAN-E16-E18.md)
- [E16–E18 Acceptance Contract](ACCEPTANCE-E16-E18.md)

## 2026-07-16T07:36:48+09:00 — E16 RED observed

Contract commit:

```text
115e7dda Define E16-E18 TDD acceptance contract
```

Added only `e16-shadow-read/test.sh` and its pre-authored `expected.tsv`; `run-sqlite.sh` does not exist.

Command and actual:

```text
$ sh model/tdd/e16-shadow-read/test.sh
sh: cannot open .../run-sqlite.sh: No such file
not ok e16-shadow-read (runner status 2)
outer status=1
```

RED identity matches the Acceptance contract: failure is caused by the absent implementation runner, not by an output copied from an implementation. The next mutation may add the minimal runner but must not change `expected.tsv`.

## 2026-07-16T07:39:47+09:00 — E16 first GREEN attempt hung

The first implementation attempted to pause one `sqlite3` process with `.shell` commands that wrote and read named pipes. The run did not reach GREEN and was terminated.

Observed partial `reader.tsv`:

```text
reader-before\tr0\tx\told
ready
```

The `ready` marker was emitted into the SQLite process output rather than the named pipe, so the parent remained blocked reading `reader-ready`. This invalidates the synchronization mechanism, not the pre-authored E16 prediction. The failed mechanism will be replaced with a command FIFO and an output-side marker filter; `expected.tsv` remains unchanged.

## 2026-07-16T07:40:28+09:00 — E16 GREEN observed

The replacement runner keeps the reader connection alive through a command FIFO. An output-side filter turns a SQLite `.print` marker into the readiness signal without relying on elapsed time.

Command and actual:

```text
$ sh model/tdd/e16-shadow-read/test.sh
ok e16-shadow-read
outer status=0

$ sh model/tdd/e16-shadow-read/run-sqlite.sh
reader-before\tr0\tx\told
reader-after\tr0\tx\told
new-reader\tr1\tx\tnew
```

The pre-existing `expected.tsv` was not changed. E16 is GREEN: one reader transaction stayed bound to r0 across publication of r1, while a reader opened afterward observed r1.

## 2026-07-16T07:41:03+09:00 — E16 REFACTOR stayed GREEN

GREEN commit:

```text
3799d43e GREEN E16 bind reads to one SQLite snapshot
```

The duplicated runner-status and expected-output assertion was extracted to `model/tdd/assert-output.sh`; E16's test now supplies only its label, expected file, and runner. Shell syntax checks and the E16 test both returned status 0 after the refactor:

```text
ok e16-shadow-read
```

No fixture, expected row, SQLite transaction, or synchronization behavior changed.

## 2026-07-16T07:41:43+09:00 — E17 RED observed

E16 REFACTOR commit:

```text
7e5ffe33 REFACTOR share TDD output assertion
```

Added only the pre-authored E17 expected TSV and test. Command and actual:

```text
$ sh model/tdd/e17-opaque-root-handle/test.sh
sh: cannot open .../run-sqlite.sh: No such file
not ok e17-opaque-root-handle (runner status 2)
outer status=1
```

The failure matches the pinned RED identity: the evaluator runner is absent. No output was learned from an implementation, and the next mutation must not change `expected.tsv`.

## 2026-07-16T07:42:11+09:00 — E17 GREEN observed

RED commit:

```text
f57ca860 RED E17 opaque root selection requires a runner
```

The minimal in-memory evaluator maps three selector modes to the same opaque `root_handle` column. Command and actual:

```text
$ sh model/tdd/e17-opaque-root-handle/test.sh
ok e17-opaque-root-handle

$ sh model/tdd/e17-opaque-root-handle/run-sqlite.sh
current-available\tr1\tx\tnew
exact\tr0\tx\told
receipt\tr1\tx\tnew
```

The pinned expected file was unchanged. The result establishes that these three selection routes fit one opaque-handle interface; it does not choose a root encoding or prove retention of r0.

## 2026-07-16T07:42:54+09:00 — E17 REFACTOR stayed GREEN

GREEN commit:

```text
0e1476d4 GREEN E17 resolve selectors through opaque root handles
```

The fixture schema/data moved to `source.sql`, and selector evaluation moved to `evaluate.sql`. The runner now only composes those inputs into an in-memory SQLite process. Both completed state-contract tests remained GREEN:

```text
ok e16-shadow-read
ok e17-opaque-root-handle
```

The refactor changed neither selector semantics nor expected rows.

## 2026-07-16T07:43:58+09:00 — E18 RED observed

E17 REFACTOR commit:

```text
134e74d7 REFACTOR separate E17 fixture from selector evaluation
```

The later follow-up note about risk-based authentication and LLMs is independently preserved in commit `5fff3bb7`; it does not modify the E18 contract.

Added only the pre-authored E18 expected TSV and test. Command and actual:

```text
$ sh model/tdd/e18-atomic-publication/test.sh
sh: cannot open .../run-sqlite.sh: No such file
not ok e18-atomic-publication (runner status 2)
outer status=1
```

The missing runner is the pinned RED identity. No transaction behavior has been observed, and the next mutation must not change `expected.tsv`.

## 2026-07-16T07:44:41+09:00 — E18 GREEN observed

RED commit:

```text
89ab75b4 RED E18 atomic publication requires a runner
```

The writer is held after staging only r1's association inside an uncommitted transaction. A separate reader then queries the published root before the writer stages the relation, advances current, and commits.

Command and actual:

```text
$ sh model/tdd/e18-atomic-publication/test.sh
ok e18-atomic-publication

$ sh model/tdd/e18-atomic-publication/run-sqlite.sh
during-build\tr0\tassociation\told-value
during-build\tr0\trelation\told-target
after-publish\tr1\tassociation\tnew-value
after-publish\tr1\trelation\tnew-target
```

The expected TSV was unchanged. On this SQLite WAL fixture, readers observed either the old complete state or the new complete state, not the staged partial state. This does not prove distributed atomic commit.

## 2026-07-16T07:45:38+09:00 — E18 negative control detected partial publication

GREEN commit:

```text
3b080d2e GREEN E18 publish complete state atomically
```

An intentionally broken publisher commits r1 with only its association and advances current. Comparing it with the same pinned expected TSV returned the required failure identity:

```text
not ok e18-negative-partial-publication (output mismatch)
inner status=1
```

The diff showed both old-state rows absent and, critically, `after-publish r1 relation new-target` absent. `model/self-test-e18-atomic-publication.sh` verified inner status 1 and the exact marker, then returned:

```text
ok e18-atomic-publication-self-test
```

The normal E18 test remained GREEN. This demonstrates harness sensitivity to the planned partial-publication counterexample.

## 2026-07-16T07:46:08+09:00 — E18 REFACTOR stayed GREEN

Negative-control commit:

```text
9098a89d TEST E18 detect partial publication counterexample
```

The completed E16–E18 tests and E18 sensitivity check were collected into `model/run-state-contract-tests.sh`. Command and actual:

```text
$ sh model/run-state-contract-tests.sh
ok e16-shadow-read
ok e17-opaque-root-handle
ok e18-atomic-publication
ok e18-atomic-publication-self-test
4 state contract checks passed
```

This is harness composition only. It changes no fixture, evaluator, expected row, transaction, or negative-control identity.

## 2026-07-16T07:47:30+09:00 — Static audit command correction

The first diff-whitespace check invoked `jj diff --check`, which is not a supported jj option and returned status 2. No repository state changed as a result. The audit switched to `git diff --check <base> <result>` for the complete commit range.

That correct command initially found one extra blank line at EOF in both the pre-test PLAN and Acceptance files. The blank lines were removed as formatting-only corrections; no contract text, expected row, or acceptance condition changed. CS-MD also reported `Status: accepted` as an unknown SHOULD-level value in RESULTS, so it was corrected to the supported archival status while retaining the explicit verdict in the document body.

## 2026-07-16T07:51:11+09:00 — Final pre-audit verification

The complete regression and the expanded documentation/static check both returned status 0 immediately before creating the Exit Audit commit.

```text
132 evaluations passed
3 cases passed
13 existing self-tests passed
4 state contract checks passed
CS-MD: 14 files checked, 0 MUST errors, 95 movable-link SHOULD warnings
git range whitespace check: clean
shell syntax: clean
```

The SHOULD count increased from 38 because the final pass intentionally included the pre-existing design index and model README as well as the new Exit Audit and completion snapshot. All warnings are the known preference for blob-stable links; no unresolved target or frontmatter MUST error remains.

## 2026-07-16T07:51:30+09:00 — Exit Audit committed

The accepted Exit Audit, completion snapshot, document-index links, formatting corrections, and final verification record are preserved in:

```text
cfef015d AUDIT accept E16-E18 state contract experiments
```

This commit follows the contract, all three RED/GREEN/REFACTOR cycles, the E18 negative-control commit, and the results-document commit without squashing them.
