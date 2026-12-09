---
Type: REVIEW
Updated: 2026-07-17T12:30:00+09:00
Status: draft
Tags: licium, model, review, final-review, countersign, e31, e32, e33, e34, e35, repository-kernel, sqlite, prototype, tdd, mutation
Description: commit 2923a5d8のE31–E35 Repository Kernel prototypeに対するindependent final countersign。12 targeted tests、5 regression runners、static gatesを再実行し、14 ledger commit IDsのRED→GREEN ancestryをgitで検証し、6 RED commitsをarchive展開して実際に記録どおりfailすることを再現し、4 mutantsと7 behavioral probesでtest strengthを検査した。evidence、history、overclaim disciplineはintactだが、12 testsがどのrunnerにも接続されていないこと、normalized Root completenessがFK pragmaに依存して無testであること、provenance非retentionがledger GREEN主張に反して無testであることをCHANGES REQUIREDとして記録する。
---

# E31–E35 Final Independent Countersign

## Provenance, Intent, Scope

- Author role: fresh independent Opus reviewer per [E31–E35 Final Review Request](e31-e35-final-review-request.md)
  ("Fresh Claude Opus 4.8 high-effort processとして…先行会話の結論を追認せず、repo evidenceと再実行を根拠に独立判定する")。
- Object under review: commit `2923a5d8` and every E31–E35 artifact reachable from [PLAN-E31-E35.md](../PLAN-E31-E35.md)
  onward — 24 execution-side commits from `900ee92` to `31dcf63`.
- Read in full: [PLAN-E31-E35.md](../PLAN-E31-E35.md); [TDD-E31-E35.md](../TDD-E31-E35.md) (537 lines);
  [RESULTS-E31-E35.md](../RESULTS-E31-E35.md); both [design results](../../docs/repository-kernel-prototype-e31-e35.en.md);
  `kernel.sh` (361 lines); both schemas; all 12 test scripts and all 20 expected TSVs;
  [E25–E30 Final Countersign](e25-e30-final-review.md) (precedent and format only).
- Method: re-run every gate rather than read its recorded result; verify process claims against `git` rather
  than against prose; extract RED commits with `git archive` and execute them; and — because a green suite
  proves only that the tests pass, not that they *bind* — **mutate the implementation and check which tests
  die**. Rust production design was not requested and is not required by this review.
- Constraint honored: no existing file was read-modified. This file is the only filesystem change inside the
  repository. Nothing was committed. No `jj`/`git` write operation was performed. All mutation and probe work
  was done on `git archive` extracts under a scratchpad outside the working tree, which was verified clean
  before and after (`git status --porcelain` empty).

## Commands and observed counts

Every line below was executed by this reviewer, not copied from RESULTS.

```text
git rev-parse HEAD                            -> 2923a5d85ee0d83e3c52ff39e95a445af5dc7784
git status --porcelain                        -> clean (empty), before and after

12 E31-E35 targeted scripts, each run individually
    e31-restart/test.sh                       -> 0  ok e31-real-file-restart
    e32-atomicity/test-root-construction.sh   -> 0  ok e32-root-construction-atomicity
    e32-atomicity/test-packed-root-construction.sh -> 0  ok e32-packed-root-construction-atomicity
    e32-atomicity/test-publication.sh         -> 0  ok e32-publication-atomicity
    e33-competing-publish/test.sh             -> 0  ok e33-two-process-competing-publish
    e34-layout/test.sh                        -> 0  ok e34-physical-layout-replacement
    e35-retention/test-forget.sh              -> 0  ok e35-forget-is-logical-only
    e35-retention/test-gc.sh                  -> 0  ok e35-retention-mark-and-gc
    e35-retention/test-packed-gc.sh           -> 0  ok e35-packed-retention-mark-and-gc
    e35-retention/test-backup.sh              -> 0  ok e35-backup-preserves-forgotten-history
    e35-retention/test-dependency-gc.sh       -> 0  ok e35-dependency-closure-retained
    e35-retention/test-publication-audit-gc.sh -> 0 ok e35-publication-audit-does-not-pin-root
                                              -> 12/12    RESULTS l.86 "12 scripts passed" CONFIRMED

sh model/run-experiments.sh                   -> 178 evaluations passed          RESULTS l.80 CONFIRMED
sh model/verify.sh                            -> 3 cases passed                  RESULTS l.81 CONFIRMED
sh model/run-state-contract-tests.sh          -> 4 state contract checks passed  RESULTS l.82 CONFIRMED
sh model/run-distributed-repository-tests.sh  -> 6 targeted + 8 negative identities passed   l.83 CONFIRMED
sh model/run-repository-kernel-tests.sh       -> 6 targeted + 11 negative identities passed  l.84 CONFIRMED
sh model/self-test-runner.sh                  -> ok runner-mismatch-detection

sh -n over every model/*.sh                   -> 64 files checked, 0 failures    RESULTS l.87 CONFIRMED
git diff --check HEAD                         -> clean                           RESULTS l.90 CONFIRMED
grep -rn '\browid\b' kernel-prototype tdd/e3* -> 0 hits                          RESULTS l.88 CONFIRMED
grep -rniE 'cargo|rustc|python|perl|ruby|node|\.rs' in new scope -> 0 hits       RESULTS l.89 CONFIRMED

E33 repeat stability                          -> 15/15 green (ledger l.175 claimed 10/10)
```

The RESULTS l.79–91 regression snapshot is accurate in every line I can execute. The one gate I **cannot**
verify is PLAN l.160 ("private origin hashとlocal `main` hashが一致する"): `origin` resolves to
`https://github.com/lef/licium-private.git` and no `origin/main` ref is reachable from this environment. That
gate belongs to the Exit Audit and is neither claimed nor discharged by RESULTS; I record only that it remains
open, not that it fails.

## History authenticity — the anti-fabrication gate

PLAN l.83 forbids fabricating REDs after the fact ("REDを後から履歴へ捏造しない"). The request's check 8 asks
whether the RED→GREEN→REFACTOR commits exist, match the ledger, and are not retrospective fiction. This is the
control that matters most, and it is **fully intact**.

All 24 commit IDs named in the ledger exist and are ancestors of `HEAD`. Every RED→GREEN pair is a true
ancestor relation, verified with `git merge-base --is-ancestor`:

```text
ee340de8 -> 7b0b297c   E31 restart                     ANCESTOR
26f2dd96 -> 782e6482   E32 root construction           ANCESTOR
0afc9693 -> 9797e8c0   E32 publication                 ANCESTOR
e064a86b -> 5438f31a   E33 competing publish           ANCESTOR
eda780f0 -> cee76001   E34 layout    (+ 4039a08f RED refinement, also ancestor)
8959e8bd -> e9435919   E35 pin/forget                  ANCESTOR
eb2f553c -> cc4f23c    E35 GC                          ANCESTOR
369ce203 -> c5834fb    E35 backup                      ANCESTOR
a9f551ad -> f797086    E35 packed GC                   ANCESTOR
edd58885 -> 985474d5   E35 dependency closure          ANCESTOR
e403c813 -> 6c994050   E32xE34 packed completeness     ANCESTOR
23f5cd93 -> e9435919   E33xE35 audit/retention split   ANCESTOR
d758a486 -> 9b07b08f   E32xE33 audited publication     ANCESTOR
```

I did not take the REDs on trust. I extracted six of them with `git archive` into a scratchpad and ran their
tests at that commit. **Every one fails, at status 1, for exactly the reason the ledger records:**

```text
ee340de8  E31 RED         -> 1  "not ok e31-restart: kernel prototype missing"        ledger l.49  EXACT
26f2dd96  E32 root RED    -> 1  "not ok e32-root-atomicity: failpoint was ignored"    ledger l.89  EXACT
e403c813  E32 packed RED  -> 1  "not ok e32-packed-root-atomicity: missing member was accepted"
                                                                                      ledger l.415 EXACT
d758a486  E32 audited RED -> 1  "not ok e32-publication-atomicity: failpoint was ignored"
                                                                                      ledger l.476 EXACT
e064a86b  E33 RED         -> 1  "kernel: unknown operation: publish-attempt" x2       ledger l.156 EXACT
eda780f0  E34 RED         -> 1  "kernel: unsupported layout: packed"                  ledger l.200 EXACT
```

This is the strongest part of the batch and it is a genuine improvement over E25–E30, whose single-commit
squash the previous countersign charged as blocking (F-F1). Here the staged evidence is individually
reachable, each RED is independently reproducible, and the ledger's account is byte-accurate. The E34 entry
even preserves a RED that was *sharpened* rather than silently replaced (`4039a08f`, ledger l.207–209: the
`set -e` harness flaw is recorded, not deleted), and the E33→REFACTOR entry (l.497–511) explains why an
earlier deferral was reversed instead of pretending it never happened. **No fabricated history exists.**

## Required checks 1–10, adjudicated

```text
 1 E31 real-file reopen uses a real separate process on the same DB file
       CONFIRMED (with an observation, F-6). Each kernel.sh invocation is its own process and spawns
       its own sqlite3 process; all state crosses the boundary through the file. Verified by running
       `current`/`resolve-current` as independent commands against the file written by earlier ones.
 2 E32 normalized/packed Root construction and audited publication failure are atomic
       CONFIRMED. Root failpoint -> root=0, root-object=0. Packed missing member -> pack/pack-member/
       root/root-pack all 0. Audited publish failpoint -> Current stays r0, publication_event=0,
       complete proposal r1 still resolves. Packed completeness is a REAL defect test, not an injected
       failpoint — the stronger form. (Normalized has no such twin: F-2.)
 3 E33 two-process competition: exactly one publish, one stale, persistent events, winner not fixed
       CONFIRMED, and stronger than the expected file requires. expected-invariants.tsv pins
       published=1, stale=1, attempt-count=2, distinct-actual-root=1, ra/rb fact-count=2 each,
       root-count=3 — no winner identity. I instrumented 12 independent runs: at-a won 7, at-b won 5.
       The race is real and the winner genuinely varies. 15/15 stable.
 4 E34 normalized/packed have different physical paths and the same logical result
       CONFIRMED. Same Root handle r1 -> byte-identical logical facts; physical evidence differs
       (root_object 2 direct members vs root_pack -> 1 pack -> 2 ordinal members). The test diffs
       normalized against packed directly, not merely each against expected.
 5 E35 forget/Pin/backup/mark/dependency closure/audit-before-delete/layout-specific sweep separated
       CONFIRMED as separate operations, with two coverage gaps (F-3 provenance, F-5 backup status).
       forget removes only the Pin (old Root still resolves); GC is the only physical deletion;
       gc_deletion rows are inserted BEFORE the DELETEs inside one transaction (kernel.sh l.266-275,
       l.290-300) — audit-before-delete is real, not asserted.
 6 Publication audit preserves logical handles without becoming an implicit Pin
       CONFIRMED, and this is the sharpest design decision in the batch. `23f5cd93` RED proved the
       FK made the audit a retention root; `e9435919` removed only the liveness FK, keeping columns
       and bytes. test-publication-audit-gc.sh then GCs r0 and rb while both remain named in surviving
       publication_event rows. I re-derived its expected file independently: retained={ra}, so roots
       r0+rb and object-b are collected = 3 deletion rows, events=2, base-object survives via ra.
       Derives exactly.
 7 No unaudited publication path remains; failed audited event rollback is checked
       CONFIRMED. `9b07b08f` deleted the unaudited `publish` operation; grep confirms `publish-attempt`
       is the only path that writes current_root outside bootstrap. expected-publish-rollback-audit.tsv
       pins publication-events=0 after a failed attempt — the rollback IS checked.
       `bootstrap-current` (l.143-150) writes current_root with no event, but it INSERTs an initial
       scope rather than advancing a Current, and every test uses it only to seed. I do not charge it;
       see "Considered and not charged".
 8 RED->GREEN->REFACTOR commits exist and match the ledger; no fabricated history
       CONFIRMED by execution, not by reading. See "History authenticity" above.
 9 RESULTS/docs do not overgeneralize the SQLite fixture
       CONFIRMED. See "Overclaim audit" below. This is exemplary.
10 Independent re-execution of regressions, static gates, CS-MD
       CONFIRMED for all but the origin-hash gate, which is not reachable here.
```

## Test-strength inspection — mutation, not reading

A suite that passes tells you nothing about what it would catch. I mutated `kernel.sh` and the schemas on
scratchpad extracts and re-ran all 12 tests against each mutant. **Three of four mutants survived.**

```text
MUTANT                                                        RESULT      MEANING
PRAGMA foreign_keys=ON -> OFF  (kernel.sh l.31)               0 failures  SURVIVES -> F-2
retained_root follows dependency AND provenance edges         0 failures  SURVIVES -> F-3
  (schema-normalized.sql l.100, schema-packed.sql l.89)
backup failure branch records 'succeeded' (kernel.sh l.327)   0 failures  SURVIVES -> F-5
retained_root drops the recursive dependency term entirely    1 failure   KILLED by test-dependency-gc.sh
```

The fourth mutant is the control: it proves the harness *can* kill a retention-closure mutation, which is why
the survival of the second one is a coverage fact rather than a harness artifact. Dependency closure is
genuinely bound by a test; its provenance counterpart is not.

## Findings by severity

### Required before Exit Audit

#### F-1 / HIGH / no runner wires the 12 E31–E35 tests; `model/run-*.sh`; PLAN l.153, l.157; RESULTS l.86

**The 12 E31–E35 test scripts are referenced by no runner script anywhere in the repository. Every previous
batch's TDD tests are wired into one. The batch's central exit gate is therefore green only via a manual,
unrecorded invocation, and no regression suite will ever notice if the kernel prototype breaks.**

```text
grep -rn 'e3[1-5]-|kernel-prototype|tdd/e3' model/*.sh          -> EMPTY

precedent, same repo, same artifact class:
model/run-state-contract-tests.sh l.10  sh "$root/tdd/e16-shadow-read/test.sh"
                                  l.11  sh "$root/tdd/e17-opaque-root-handle/test.sh"
                                  l.12  sh "$root/tdd/e18-atomic-publication/test.sh"
                                  l.13  sh "$root/self-test-e18-atomic-publication.sh"

repo-wide grep for e31..e35 in any *.sh -> only the 12 test scripts themselves. No runner.
```

PLAN l.153 makes "E31–E35全tests green" an exit gate and l.157 requires the E1–E30 suites to regress green.
The five runners I executed cover E1–E30 and pass — but **none of them executes a single line of E31–E35
code**. RESULTS l.86 reports "E31-E35 targeted: 12 scripts passed" beside five lines that each name a runnable
script; that line alone corresponds to no command in the repository. I reproduced it only by enumerating the 12
paths by hand from `find`.

*Why it matters:* this is the difference between a gate and a memory of a gate. E16–E18 established the
convention and E31–E35 silently drops it. The concrete consequence is forward-looking and certain: when E36+
runs `run-experiments.sh`, `verify.sh`, `run-state-contract-tests.sh`, `run-distributed-repository-tests.sh`,
and `run-repository-kernel-tests.sh` and sees five greens, the Repository Kernel prototype will be entirely
unexercised. Any later edit to `kernel.sh` or either schema regresses silently. F-2, F-3, and F-5 below are
individual holes in the net; F-1 is that the net is not hung. It is also the cheapest finding here to close.

*Minimal correction:* add `model/run-kernel-prototype-tests.sh` in the shape of `run-state-contract-tests.sh`,
invoking the 12 scripts in a stable order and ending with a count line; point RESULTS l.86 at that command;
and record it in the ledger as a REFACTOR-class append. No test content changes.

#### F-2 / MEDIUM / `kernel.sh` l.31, l.126; `schema-normalized.sql` l.55-61; no test

**Normalized Root completeness rests entirely on a per-connection `PRAGMA foreign_keys=ON` that no test
asserts. Turning it off makes an incomplete Root construct silently, and `resolve-root` then returns partial
facts as if complete — the exact "partial-as-complete" failure this repo maintains an E30 negative control
against — while all 12 E31–E35 tests still pass.**

The asymmetry is explicit in the ledger's own reasoning at l.410: "normalizedのFK failureと違い、packed
implementationの`INSERT ... SELECT`はmissing sourceが0 rowsでもSQL成功になり得る". That is correct, and it is
why packed got the `root_complete` CHECK (`kernel.sh` l.132-135) plus a real missing-member test. But the
normalized side's protection was reasoned about and never tested. Its only E32 test uses an injected failpoint,
which exercises rollback — not completeness.

Behavior at HEAD is correct; I verified it. The finding is that nothing holds it there:

```text
PROBE A, HEAD as committed, normalized, create-root with a missing member:
    -> "Runtime error near line 6: FOREIGN KEY constraint failed (19)", status 1, root=0    CORRECT

MUTANT, foreign_keys=OFF, same construction path:
    -> INSERT status 0. root-exists=1, members=2 for an INCOMPLETE Root.
    -> kernel.sh resolve-root broken   ->   bare  -  alice  locale:ja
       ONE fact silently returned for a two-member Root. No error. No diagnostic.
    -> all 12 E31-E35 tests: STILL GREEN
```

*Why it matters:* PLAN l.61 makes "complete Root inventory" a candidate contract the prototype exists to
demonstrate, and RESULTS l.17 claims as a batch outcome that "packed Rootへmissing Objectを要求しても
complete扱いしない". The packed half of that claim is defended by a test; the normalized half is defended by a
pragma that any refactor of `run_sql` could drop without a single test turning red. `resolve-root` fails
*open* here — returning fewer facts rather than an error — which is precisely the failure mode E30's
`partial-as-complete` negative was built to forbid.

*Minimal correction:* add `model/tdd/e32-atomicity/test-normalized-root-completeness.sh` as the twin of the
existing packed test — `create-root` with one present and one absent object, assert non-zero status and
`root`/`root-object` counts of 0. That single test kills the mutant. Optionally also assert the pragma
directly. No production change is needed, because the behavior is already right.

#### F-3 / MEDIUM / `schema-normalized.sql` l.100; `schema-packed.sql` l.89; ledger l.384; RESULTS l.45

**"provenance edges do not retain" is asserted as GREEN'd behavior in the ledger and as a result in RESULTS,
but no test binds it. Making `retained_root` follow provenance edges too — collapsing exactly the distinction
the ledger says it refuses to collapse — leaves all 12 tests green.**

The claim is made three times and each time as settled:

```text
ledger l.384   "provenance edgesはmark closureへ含めない。dependencyとprovenanceの意味を同じparent
                relationへ潰さない。GREENをcommitする."
ledger l.369   "provenance edge retentionは別意味として混ぜない。"
RESULTS l.45   "`provenance` edgeは自動retention dependencyにしない。"
docs EN l.50   "GC marks `Current ∪ Pins` and their dependency ancestors"
```

The evidence:

```text
grep -rn 'provenance' model/tdd/                 -> 0 hits. Not one test mentions it.

MUTANT: WHERE e.edge_kind='dependency'
     -> WHERE e.edge_kind IN ('dependency','provenance')      (both schemas)
    -> all 12 E31-E35 tests: STILL GREEN

CONTROL: drop the recursive term entirely
    -> test-dependency-gc.sh FAILS.   The harness can kill retention-closure mutations.
       It just never asks this one.
```

`link-root` accepts `provenance` (`kernel.sh` l.156) and both schemas type the column
(`CHECK (edge_kind IN ('dependency','provenance'))`), so the vocabulary is fully built — and entirely
unexercised. test-dependency-gc.sh creates only a `dependency` edge.

*Why it matters:* the ledger commits a GREEN on a behavior with no test behind it, which is the one shape of
claim this workflow exists to prevent. The typed-edge distinction is the batch's principal retention-semantics
contribution — it is what makes `retained_root` a *closure* rather than a flat seed set — and half of it is
undefended. A future author reading l.384 would reasonably believe a test enforces it.

*Minimal correction:* extend `test-dependency-gc.sh` with a third root linked to the Current root by a
`provenance` edge and assert it appears in the dry-run candidates and is collected by apply — the mirror of
the `r-base` dependency assertion already there. Both expected TSVs gain one row each. If the intent is instead
that provenance *should* retain, that is a semantic change and RESULTS l.45 is wrong; I read the ledger as
clear that it should not.

### Non-blocking

#### F-4 / LOW-MEDIUM / `kernel.sh` l.273, l.295; `schema-*.sql` l.113 / l.102

**GC deletes `root_edge` rows but cannot audit them: `gc_deletion.kind` is `CHECK (kind IN ('root','object'))`.
A retained Root's provenance edge to a collected Root is destroyed with no record that it ever existed.**

```text
PROBE D: r-head (Current) --provenance--> r-prov ; gc-apply
    gc_deletion rows   -> object o-prov ; root r-prov          (2 rows)
    root_edge remaining -> 0            the edge is GONE
    gc_deletion has no 'edge' kind, so the loss is structurally unrecordable
```

The audit records that `r-prov` died, but not that a *surviving* Root had pointed at it. Strictly, PLAN l.91
requires only that "削除対象のRoot／Object IDs"be recorded first, and that is honored — so this is a boundary
worth stating rather than a violated gate. But the request asks after "GC mark/sweepの情報欠落" and "Root edge
deletion", and this is where information is lost: the deleted edge is provenance, whose whole purpose is
historical evidence, and it is the one thing GC erases without a trace.

*Minimal correction:* either add `'edge'` to the `kind` CHECK and insert `child->parent` rows before the
`DELETE FROM root_edge` (cheap, one line per layout plus the CHECK), or record the limitation explicitly in
RESULTS' "Unsupported conclusions and known windows" list, which currently does not mention edge loss.

#### F-5 / LOW / `kernel.sh` l.314-329; `test-backup.sh` l.33-39

**`backup_event.status` is never asserted by any test, and the `failed` branch is entirely uncovered.**
test-backup.sh asserts only `COUNT(*)=1` for the event; `pending`, `succeeded`, and `failed` are
indistinguishable to the suite. The mutation that makes a *failed* backup record `succeeded` — inverting the
field's only safety-relevant meaning — leaves all 12 tests green.

The associated non-atomicity is disclosed well and I do not re-charge it: ledger l.327, RESULTS l.72, and both
design docs state the window plainly. I confirmed the concrete artifact of it:

```text
PROBE E: source backup_event -> backup-1  succeeded
         the BACKUP FILE's own copy      -> backup-1  pending      (permanently)
```

That is inherent to a self-referential backup and is correctly documented. The finding is narrower and
undisclosed: the status field has zero test coverage.

*Minimal correction:* assert `status='succeeded'` in test-backup.sh's state query (one column, one expected
line). The `failed` branch needs a fault-injectable destination to test properly and can reasonably stay
uncovered if that is recorded.

#### F-6 / LOW / `test.sh` l.26-27 (e31-restart)

The reopen reads run as `sh -c 'exec "$1" current "$2" scope-main' sh "$kernel" "$db"`. The restart property
is **real** — every `kernel.sh` invocation is already a fresh process spawning a fresh `sqlite3`, and all state
crosses through the file — but the `sh -c ... exec` wrapper contributes no boundary that a plain
`"$kernel" current "$db" scope-main` would not. Ledger l.68 leans on it ("最終readは明示的な別`sh -c`
processから"). Recorded so the wrapper is not later read as evidence of a stronger isolation than the plain
call provides. No correction required; a one-line worklog note would settle it.

#### F-7 / LOW / `schema-normalized.sql` l.13, l.29-32, l.41-42; `schema-packed.sql` l.13; `kernel.sh`

Retraction is dead schema. Both layouts type `retraction` in their `kind` CHECK, normalized carries a full
`retraction_payload` table plus a `logical_object` branch for it, and `gc-apply` deletes from it (l.299) — but
`kernel.sh` has **no `put-retraction` operation** (`grep -c put-retraction` -> 0) and no test mentions
retraction (`grep -rn retraction model/tdd/` -> 0). PLAN l.46-47's skeleton lists "Bare / Occurrence /
Retraction payloads" as the object triple. Packed has no retraction path at all beyond the CHECK, so the
layouts are asymmetric in a dimension E34 claims parity over — untested and unreachable in both. Not charged
higher because no claim rests on it. *Minimal correction:* record in RESULTS that retraction objects are
schema-reserved and unexercised in this prototype.

#### F-8 / LOW / `kernel.sh` l.315

`backup` records `(SELECT root_id FROM current_root ORDER BY scope LIMIT 1)` as the backup's `current_root` —
the lexicographically first scope, arbitrary once more than one scope exists. Every test uses exactly one
scope (`scope-main`), so this cannot bite now. Recorded because `current_root` is scope-keyed everywhere else
in the schema and a multi-scope backup would silently attribute the wrong Root.

### Considered and not charged

- **`bootstrap-current` is unaudited** (l.143-150) — it INSERTs an initial scope rather than advancing a
  Current, cannot overwrite (scope is PRIMARY KEY), and every test uses it only to seed. Check 7's concern is
  unaudited *advancement*, and `publish-attempt` is now the sole path for that. Sound as scoped.
- **`attempt_id` replay is not idempotent** — I confirmed it (PROBE C: a retried `attempt-x` dies on
  `UNIQUE constraint failed: publication_event.attempt_id`, status 1, raw SQLite text). This is disclosed three
  times, deliberately and with reasoning: ledger l.511 ("idempotent retry contractは本batchの未決事項として
  勝手に追加しない"), RESULTS l.37 and l.74, docs EN l.46. Declining to invent a contract is the right call.
- **E32's failpoints are synthetic** (`SELECT * FROM licium_injected_failure`) — they test that the kernel
  wraps work in a transaction that SQLite will roll back, which is a real property of the kernel. The packed
  completeness test is a genuine defect test alongside them.
- **`token()` restricts values to `[A-Za-z0-9._:-]`** — blocks SQL injection through the string-built SQL, at
  the cost of values with spaces. Correct for a disposable prototype; the string interpolation would be
  indefensible in production, which the docs already say the prototype is not.
- **Packed dependency closure is untested but works** — no test exercises `link-root` on packed
  (test-dependency-gc.sh is normalized-only). I ran it: packed retains `r-base` through the dependency edge,
  collects only garbage, and the retained parent still resolves. A coverage gap subsumed by F-1/F-3, not a
  defect.

## Overclaim audit

Request check 9 asks whether RESULTS or the design docs overgeneralize the SQLite fixture toward distributed,
lock-free, production, Spanner, or canonical-bytes claims. **They do not — and the discipline here is better
than the check demands.** Each forbidden claim is not merely absent but affirmatively denied.

```text
distributed / partition   DENIED. RESULTS l.71 lists "distributed GC、partition tolerance" as unverified.
                          docs EN l.60 "does not support ... distributed GC".                    CLEAN
lock-free / concurrency   NOT claimed. RESULTS l.35 attributes the result to "SQLite serialization後";
                          ledger l.179 "process gateは開始機会を近づけるだけで同時実行やwinnerを保証
                          しない". My own 12-run instrumentation shows the race IS real (7/5 split) —
                          the docs claim LESS than the evidence would support.                   CLEAN
production                DENIED. docs EN l.15 "does not yet need a production Rust implementation";
                          l.60 "The prototype code is intentionally disposable."                 CLEAN
Spanner                   DENIED. RESULTS l.71 "Spanner transactions ... は未検証"; docs EN l.60 lists
                          Spanner under not-supported. No Spanner file in scope. The E25-E30
                          countersign's F-F6 ("したがって/therefore") regression has NOT recurred.  CLEAN
canonical bytes / hash    DENIED. RESULTS l.70; ledger l.224 "packed payloadはcanonical bytes、
                          compression、Git pack互換ではない"; docs EN l.60.                        CLEAN
crash durability          DENIED. RESULTS l.27 "crash durabilityやremote replicationの証明ではない";
                          ledger l.147 disclaims disk corruption and power-loss.                  CLEAN
Rust API / trait          DENIED. RESULTS l.69; ledger l.239 "将来Rust traitやpublic SQL Viewを決めない";
                          docs EN l.40. Rust absent from the tree; PLAN l.162-172 records that
                          rustc was observed then explicitly superseded rather than deleted.      CLEAN
audit => restorability    DENIED, and precisely. ledger l.465 "referenced Rootの内容をauditだけから
                          復元できるという主張ではない"; RESULTS l.75; docs EN l.52 "Audit evidence and
                          restorability are distinct". This is exactly right and easy to get wrong. CLEAN
```

`RESULTS.md` l.67-75 ("Unsupported conclusions and known windows") lists seven limitations including the backup
failure window and the retry gap **before** any reviewer raised them. Ledger l.400-402 and l.513-515 record two
*tooling* failures (a `jj diff --check` misuse and an `rm -f` policy rejection) that no one would have known to
ask about, and neither is dressed up as a test result. The ja/en docs are heading-for-heading parallel and
carry identical content. RESULTS l.96 correctly says the fresh review is 未実施 and instructs that the line be
kept — which is what this file answers.

## What the batch gets right

Recorded so the verdict is not mistaken for a judgment on the substance.

- **The staged history is real and reproducible.** 24 reachable commits, 14 verified RED→GREEN ancestries, and
  6 REDs I checked out and executed — all failing at status 1 for exactly their recorded reason. This directly
  remediates the E25–E30 blocking finding (F-F1), and does so without a single fabricated commit.
- **The three cross-boundary counter-examples are the best work here.** Packed missing-member, publication-audit-as-implicit-Pin, and audited-publication-failure atomicity were each found by asking what the
  *intersection* of two experiments would break — and each was driven RED first. `23f5cd93`'s RED (an FK
  quietly making the audit a retention root) is a subtle, real defect that a less careful batch ships.
- **`publish-attempt` is the sole publication path** and the unaudited `publish` is gone, with the ledger
  (l.497-511) explaining why the earlier deferral was reversed rather than pretending consistency.
- **Audit-before-delete is structural, not asserted**: `gc_deletion` inserts precede every `DELETE` inside one
  `BEGIN IMMEDIATE`, in both layouts.
- **E33's race is genuine.** The test pins only winner-independent invariants, and my instrumentation
  (at-a 7, at-b 5 over 12 runs) confirms both outcomes actually occur — the expected file could not have been
  fitted to a winner even if someone tried, and 15/15 stability shows the `.timeout 5000` serialization holds.
- **E34 diffs the two layouts against each other**, not merely each against expected — logical equality is
  observed, not inferred from two independent matches.
- **The disclosure discipline is exemplary and unprompted.** The backup failure window, the retry gap, and the
  ledger's own tooling errors were all recorded before review, which is the behavior this workflow is for.

## Supported and unsupported conclusions

**Supported by this batch's evidence, as re-executed and re-derived by this reviewer:**

- Real-file persistence and reopen across independent OS processes (E31).
- Transactional rollback of incomplete Root construction in both layouts, and of failed audited publication,
  with a separately-committed complete proposal Root preserved (E32).
- Two-process conditional publication yielding exactly one `published` and one `stale-expected` with durable
  events and a winner that genuinely varies (E33).
- Physical-layout replacement under one logical contract: same Root handle, same facts, different tables,
  joins, and sweep order (E34).
- Separation of forget, Pin, backup, mark, dependency closure, audit-before-delete, and layout-specific sweep;
  and publication audit that preserves opaque handles without pinning Roots (E35).

**Not supported, and correctly not claimed:** Rust API or trait design; canonical bytes, hashing, content-derived
Roots, Merkle or Git-pack compatibility; any non-SQLite backend, Spanner mapping, distributed GC, or partition
tolerance; performance; crash or power-loss durability; reader-safe reclamation; retention duration; remote
backup lifecycle; idempotent `attempt_id` replay; restorability from audit alone.

**Not supported, and additionally not defended by any test** — the delta this review adds: normalized Root
completeness (F-2), provenance non-retention (F-3), backup status transitions (F-5), packed dependency
closure, and retraction objects (F-7). These are claims whose *behavior* I verified correct at `HEAD` by direct
probing; what is missing is anything that keeps them correct.

**Unverifiable here:** PLAN l.160's private-origin/local-`main` hash parity — no `origin/main` ref is reachable
from this environment. It remains an open Exit Audit gate.

## Verdict

**CHANGES REQUIRED — on test binding and regression wiring, not on evidence, behavior, or history.**

Every executable gate passes at the counts claimed, and I re-ran all of them rather than reading their recorded
results: 12/12 targeted, 178 main, 3 legacy, 4 state, 6+8 distributed, 6+11 repository-kernel, `sh -n` 64 clean,
whitespace clean, no semantic `rowid`, no forbidden tooling. Every behavior the batch claims, I probed
independently and found **correct**. Every commit ID in the ledger exists, every RED→GREEN pair is a true
ancestry, and six REDs extracted and executed fail at status 1 for precisely their recorded reasons. The
overclaim discipline is the strongest I have seen in this repo's history: each forbidden generalization is not
merely avoided but affirmatively denied, and the known windows were disclosed before any reviewer asked. The
E25–E30 blocking finding is remediated rather than repeated.

Three findings require action before Exit Audit, and all three are cheap:

- **F-1** — the 12 E31–E35 tests are wired into no runner, while E16–E18's equivalents are wired into
  `run-state-contract-tests.sh` l.10-12. PLAN l.153's "E31–E35全tests green" gate is green only by manual
  enumeration, and RESULTS l.86's "12 scripts passed" names no command that exists. When E36+ runs the five
  suites and sees green, the Repository Kernel prototype will be entirely unexercised.
- **F-2** — normalized Root completeness depends solely on `PRAGMA foreign_keys=ON` (`kernel.sh` l.31), which
  no test asserts. With it off, an incomplete Root constructs and `resolve-root` silently returns partial facts
  — the fail-open "partial-as-complete" shape E30 keeps a negative control against — with all 12 tests green.
  Packed got a CHECK *and* a real defect test; normalized got neither.
- **F-3** — "provenance edges do not retain" is committed as GREEN at ledger l.384 and published as a result at
  RESULTS l.45, yet `grep provenance model/tdd/` returns zero and the mutation that makes `retained_root`
  follow provenance edges leaves all 12 tests green. The control mutant proves the harness could catch it.

The common thread is that this batch's *implementation* is more careful than its *net*. Three surviving mutants
and a missing runner mean several load-bearing claims are currently true by authorship rather than by
construction. Nothing here is wrong; several things are merely unheld. That distinction is exactly what a final
countersign is for, and the remedy is one runner script and two small tests — no production change, no expected
file rewrite, no history rewrite.

**No result is withdrawn. No expected file is wrong. No behavior I probed is defective. No history is
fabricated.** F-4 through F-8 sharpen and do not gate. E31–E35's substance survives independent re-execution,
re-derivation, and adversarial mutation intact; what it lacks is the tests and wiring that would keep it that
way.

## References

- [E31–E35 Final Review Request](e31-e35-final-review-request.md) — the mandate; required checks 1–10 and the
  output contract this file answers
- [PLAN-E31-E35.md](../PLAN-E31-E35.md) — l.61 candidate contract (F-2); l.83 no-fabrication rule (verified);
  l.91 GC audit scope (F-4); l.153, l.157 exit gates (F-1); l.160 origin parity (unverifiable here);
  l.162-172 the superseded Rust observation
- [TDD-E31-E35.md](../TDD-E31-E35.md) — l.369, l.384 the provenance GREEN claim (F-3); l.410 the normalized-FK
  reasoning (F-2); l.327 the backup window disclosure; l.400-402, l.513-515 tooling corrections;
  l.497-511 the publication REFACTOR rationale; all 24 commit IDs verified against `git`
- [RESULTS-E31-E35.md](../RESULTS-E31-E35.md) — l.17 packed completeness claim (F-2); l.45 provenance claim
  (F-3); l.67-75 known windows (confirmed, and F-4 absent from them); l.79-91 regression snapshot, all re-run;
  l.86 the unwired count (F-1); l.96 the 未実施 line this file answers
- [Japanese design result](../../docs/repository-kernel-prototype-e31-e35.ja.md) ·
  [English design result](../../docs/repository-kernel-prototype-e31-e35.en.md) — overclaim audit; heading
  parity confirmed; EN l.46 retry disclosure, l.50 dependency-only mark (F-3), l.52 audit-vs-restorability,
  l.54 backup window, l.60 unsupported list
- `model/kernel-prototype/kernel.sh` — l.31 FK pragma (F-2); l.126 normalized membership; l.132-135 packed
  completeness CHECK; l.143-150 bootstrap-current (not charged); l.156 link-root; l.266-275, l.290-300
  audit-before-delete; l.273, l.295 unaudited edge deletion (F-4); l.314-329 backup (F-5, F-8)
- `model/kernel-prototype/schema-normalized.sql` — l.13, l.29-32, l.41-42 retraction (F-7); l.55-61 root_object
  (F-2); l.100 dependency-only closure (F-3); l.113 gc_deletion kind CHECK (F-4)
- `model/kernel-prototype/schema-packed.sql` — l.13 retraction (F-7); l.89 dependency-only closure (F-3);
  l.102 gc_deletion kind CHECK (F-4)
- 12 test scripts under `model/tdd/e31-restart/`, `e32-atomicity/`, `e33-competing-publish/`, `e34-layout/`,
  and `e35-retention/`, with 20 expected TSVs — all executed; `e31-restart/test.sh` l.26-27 (F-6);
  `e35-retention/test-backup.sh` l.33-39 (F-5)
- `model/run-state-contract-tests.sh` l.10-13 — the wiring precedent E31–E35 drops (F-1)
- [E25–E30 Final Countersign](e25-e30-final-review.md) — precedent and format only; its F-F1 staged-commit
  finding is the gate E31–E35 now passes

FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35

---

## Findings Re-evaluation — 2026-07-17T14:10:00+09:00

Narrow re-evaluation of commits `97c37883` "Bind E31-E35 review coverage gaps" and `f7172268` "Record E31-E35
review remediation evidence" against findings F-1 through F-8 recorded above. Same reviewer role, same
read-only constraint on existing files, same re-run-and-mutate-don't-read method. **Nothing above this heading
is altered**: the original verdict `FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35` and all eight findings stand as
the record of what commit `2923a5d8` was. This section records only whether the response resolves them.

### Scope and provenance

```text
git log --oneline -5
    -> f717226 Record E31-E35 review remediation evidence   <- object of this re-evaluation
       97c3788 Bind E31-E35 review coverage gaps            <- object of this re-evaluation
       27f5545 Record E31-E35 final review findings         <- this review file, committed verbatim
       2923a5d Request independent E31-E35 final review     <- object of the original countersign

git show 97c37883 --stat   -> 10 files, 97 insertions(+), 3 deletions(-)
git show f7172268 --stat   ->  4 files, 48 insertions(+), 1 deletion(-)

git diff 97c37883^ HEAD -- model/reviews/e31-e35-final-review.md
    -> EMPTY. This review's original text was committed unaltered and has not been edited since.

git diff 27f5545 HEAD -- model/TDD-E31-E35.md | grep -c '^-[^-]'
    -> 0 deleted lines. The ledger is append-only across both commits.

kernel.sh / schema-normalized.sql / schema-packed.sql
    -> NOT TOUCHED by either commit. Zero production change.

git status --porcelain   -> clean; nothing committed by this reviewer
```

**No production code changed.** Both commits are tests, a runner, and records. That is the correct shape: every
behavior the original review probed was already correct at `2923a5d8`, so a response that altered `kernel.sh`
would have been a red flag rather than a fix.

The four expected-file changes were the first thing I checked for fitting, since three of them modify files
that already existed:

```text
expected-normalized-root-rollback.tsv    NEW,  2 rows   (F-2)
expected-dependency-candidates.tsv       +2 rows        (F-3)
expected-dependency-state.tsv            +2 rows        (F-3)
expected-backup-state.tsv                1 row changed  (F-5: backup-events -> backup-succeeded)
```

I re-derived each from the contract rather than diffing against actual output. For F-3: retained =
`Current(r-head) ∪ Pins(∅) ∪ dependency-ancestors = {r-base}`; `r-provenance` is reachable only by a
`provenance` edge and so must **not** be retained; `r-garbage` is unlinked. Candidates must therefore be
exactly `object-garbage, object-provenance, root-garbage, root-provenance` — which is what the file says.
State must be `base-root 1, dependency-edge 1, garbage-root 0, head-root 1, provenance-edge 0,
provenance-root 0`. Same. **These derive from the retention contract; none is fitted to an observation.**

### F-1 — RESOLVED. The net is hung.

```text
model/run-kernel-prototype-tests.sh   NEW, executable, 13 scripts in stable order, count line at the end
sh model/run-kernel-prototype-tests.sh  -> exit 0, "13 kernel prototype checks passed"

RESULTS l.90 (was l.86):
    -"E31-E35 targeted: 12 scripts passed"
    +"E31-E35 targeted: 13 checks passed through model/run-kernel-prototype-tests.sh"
```

The runner takes the shape the finding proposed and the shape `run-state-contract-tests.sh` set. RESULTS'
regression line now names a command that exists — I ran it verbatim from the file rather than enumerating
paths by hand, which is the whole point. The 12 original scripts plus the new normalized-completeness test = 13,
and the `sh -n` count moves 64 → 66 (runner + new test), which recounts exactly. E36+ running the suites will
now exercise the Repository Kernel prototype.

### F-2 — RESOLVED, and verified by mutation rather than by reading.

`test-normalized-root-completeness.sh` is the twin of the packed test, exactly as proposed: `create-root` with
one present and one absent object, assert non-zero status, assert `root`/`root-object` counts of 0. I repeated
my own mutation independently on a `git archive HEAD` extract:

```text
MUTANT: PRAGMA foreign_keys=ON -> OFF   (kernel.sh l.31)
    original review: 0 of 12 tests failed      SURVIVED
    now:             1 of 13 tests failed      KILLED
                     -> test-normalized-root-completeness.sh
                     -> "not ok e32-normalized-root-completeness: missing member was accepted"
```

The fail-open partial-as-complete shape the finding named — an incomplete Root constructing silently and
`resolve-root` returning one fact for a two-member Root — is now bound by a test. The pragma can no longer be
dropped from `run_sql` without the suite turning red.

### F-3 — RESOLVED, and the mutant that motivated it is dead.

`test-dependency-gc.sh` gains a fourth Root linked to the Current Root by a `provenance` edge and asserts it
appears in the dry-run candidates and is collected — the mirror of the `r-base` dependency assertion, which is
precisely the correction proposed.

```text
MUTANT: WHERE e.edge_kind='dependency' -> WHERE e.edge_kind IN ('dependency','provenance')
        (both schemas)
    original review: 0 of 12 tests failed      SURVIVED
    now:             1 of 13 tests failed      KILLED
                     -> test-dependency-gc.sh
                     -> object-provenance and r-provenance vanish from the GC candidates
```

The claim committed as GREEN at ledger l.384 ("provenance edgesはmark closureへ含めない") and published at
RESULTS l.45 is now defended by a test rather than by authorship. Both halves of the typed-edge distinction —
dependency retains, provenance does not — are bound; before this commit only the first was.

`grep -rn 'provenance' model/tdd/` now returns hits where it returned zero.

### F-5 — RESOLVED on the axis it named; the uncovered branch is disclosed, not hidden.

```text
test-backup.sh:
    -SELECT 'backup-events',COUNT(*) FROM backup_event WHERE backup_id='backup-1'
    +SELECT 'backup-succeeded',COUNT(*) FROM backup_event WHERE backup_id='backup-1' AND status='succeeded'
```

Verified by mutation, and I checked **both** directions because my original mutant hit a branch a successful
backup never executes:

```text
MUTANT 5a: success branch never updates status (event stays 'pending')
    -> test-backup.sh status 1      KILLED   <- the status field is now genuinely bound
MUTANT 5b: failed branch mis-records 'succeeded'   (my original mutant 3)
    -> test-backup.sh status 0      SURVIVES <- as F-5 predicted; unreachable without fault injection
```

5b surviving is not a gap in the response. The finding said the `failed` branch "needs a fault-injectable
destination to test properly and can reasonably stay uncovered if that is recorded", and RESULTS l.79 now
records it: "Backup success statusはpositive pathで検査するが、failed status branchはfault injection未実装の
ため未coverageである." The disclosure is precise about which half is covered — it does not claim the field is
tested, it claims the positive path is. That is accurate.

### F-4, F-7, F-8 — RESOLVED by the disclosure branch, in the place the findings named.

All three took the branch the finding offered, appended to RESULTS' "Unsupported conclusions and known windows"
list — the list the original review noted did not mention edge loss:

```text
F-4  "GCはRoot／Object logical IDsをauditするが、回収Rootへ向いた`root_edge`自体はauditせず削除する。
      特にprovenance edgeの完全保存は未対応。"
F-7  "Retractionはnormalized schemaで予約され、packed kind vocabularyにも存在するが、prototype CLIと
      testsから到達不能である。"
F-8  "Backup eventの`current_root`は複数scope時にlexicographic first scopeを選ぶ暫定値であり、
      multi-scope attribution contractではない。"
```

Each states the limitation in the terms the finding used and none overstates the remedy — F-4 in particular
says the edge is deleted *without* audit rather than implying it is now recorded. There is a pleasing
side-effect: F-3's new `provenance-edge 0` assertion now *documents* F-4's behavior in an expected file — the
edge demonstrably dies with its Root, so the limitation is observable rather than only asserted.

### F-6 — RESOLVED as recording, which is all it asked.

Ledger l.13:25 entry: "F-6は`sh -c` wrapper自体が追加isolationを証明しないとのreview observationを採用する."
The test is unchanged, correctly — the restart property is real and the wrapper is harmless; only the reading
of it as extra rigor needed correcting.

### Re-run gates — all green, all counts recount

```text
sh model/run-experiments.sh                   -> 178 evaluations passed
sh model/verify.sh                            -> 3 cases passed
sh model/run-state-contract-tests.sh          -> 4 state contract checks passed
sh model/run-distributed-repository-tests.sh  -> 6 targeted + 8 negative identities passed
sh model/run-repository-kernel-tests.sh       -> 6 targeted + 11 negative identities passed
sh model/run-kernel-prototype-tests.sh        -> 13 kernel prototype checks passed        NEW
sh -n over every model/*.sh                   -> 66 files, 0 failures   (was 64; +2 recounts)
git diff --check HEAD                         -> clean
semantic rowid / forbidden tools in new scope -> 0 / 0
13 tests at HEAD, unmutated                   -> 13/13 green
```

Every regression count is identical to the original countersign; the only moved numbers are the two the
remediation explains (12 → 13 checks, 64 → 66 shell files), and both recount independently. The E1–E30 suites
are untouched at 178/3/4/6+8/6+11.

### Ledger, worklog, and RESULTS accuracy

The five appended ledger entries are an accurate account of an adverse review. The 13:10 entry states the
prediction **before** the result ("初回からGREENになる予測である") and — the part that matters most — refuses
to manufacture a RED: "存在しないproduction defectを作ってREDを演出せず、reviewerが用いたFK-off／
provenance-following mutantsを再評価でkillすることを要求する." That is exactly right. These are
characterization tests over already-correct behavior; fabricating a production defect to stage a RED would have
been theatre, and PLAN l.83 forbids precisely that. They are labeled "characterization" in both worklogs rather
than dressed as discoveries.

The 13:15 entry then records a **failed attempt at the mutation testing itself** — `git archive HEAD` did not
contain the not-yet-committed tests, so the scratch run exited 2 — and explicitly refuses to score it:
"これはmutant survival／killの結果ではない." Recording a tooling error that nobody would have known to ask
about, and declining to read it as evidence, is the same discipline the original ledger showed at l.400-402 and
l.513-515. It holds under adverse review, which is when it counts.

RESULTS records the `FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35` verdict and its three blocking causes without
deleting the pre-existing "Fresh Opus final reviewは未実施" line, exactly as that line instructs. No worklog or
ledger entry claims a RED that does not exist, and no entry overstates a remedy. The append-only discipline
holds across all six documents.

### Re-evaluation verdict

**All three blocking findings resolved; F-5 sharpened; F-4, F-6, F-7, F-8 disclosed.**

F-1 is closed by a committed 13-check runner that RESULTS now names as a command — I ran it from the file
rather than by hand. F-2 and F-3 are closed **substantively, not nominally**, and I verified both by repeating
my own mutations on `git archive` extracts rather than by reading the diff: the foreign-keys-off mutant and the
provenance-retains mutant each survived all 12 tests at `2923a5d8` and each now dies at status 1 against the
new tests. The two claims that were true by authorship — normalized Root completeness and provenance
non-retention — are now true by construction. F-5's positive path is bound and its uncovered `failed` branch is
disclosed with precision rather than papered over. F-4, F-7, and F-8 take the disclosure branch each finding
offered, in the list each finding named.

No production code changed, no expected file was fitted, no history was rewritten, and no RED was fabricated
for behavior that was already correct. The four expected-file changes all re-derive from the retention and
completeness contracts. Every gate re-runs at its original count, with only the two numbers the remediation
explains having moved.

The original verdict on commit `2923a5d8` stands unchanged as recorded above:
`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E31_E35`. This section records that the changes were made.

**E31–E35 may proceed to Exit Audit and private push.** Two items travel forward, neither gating this
countersign: PLAN l.160's private-origin/local-`main` hash parity remains unverifiable from this environment
and is the Exit Audit's to discharge; and the backup `failed` branch, retraction reachability, and GC edge
auditing remain recorded limitations rather than closed ones — the Exit Audit should carry them as such and
must not assert coverage the suite does not have.

FINAL_COUNTERSIGN_ACCEPTED_E31_E35
