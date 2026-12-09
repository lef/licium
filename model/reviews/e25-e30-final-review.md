---
Type: REVIEW
Updated: 2026-07-17T03:10:00+09:00
Status: draft
Tags: licium, model, experiment, review, final-review, countersign, e25, e26, e27, e28, e29, e30, repository, root, publication, regression, overclaim
Description: commit 09457776のE25–E30 Repository Kernel実験に対するindependent final countersign。178 main／6 targeted＋11 negatives／legacy 3／state 4／E19–E24 6＋8／26 standalone self-tests／CS-MD／sh -n／whitespace／rowid／ORDER BYを再実行し、24 positive・11 negative SQLをsemanticに検査し、E30初回REDの再現、24 manifest arithmetic、accepted oracle以後のexpected fitting不在、typed detail discipline、E26 DAG dedup、E27 provenance、E28 exact-vs-semantic境界、E29 effect-idempotence／loser fact retention、E30 complete-or-unavailable、RESULTSと日英docsのoverclaimを検証し、PLAN l.92／l.95のper-E commit・commit ID記録の未開示逸脱をblockingとして記録する。
---

# E25–E30 Final Independent Countersign

## Provenance, Intent, Scope

- Author role: fresh independent reviewer at [PLAN-E25-E30.md](../PLAN-E25-E30.md) l.93 workflow step 7
  ("full regression、fresh final countersign、Exit Audit、private push")。
- Object under review: commit `09457776` "Run E25-E30 repository kernel experiments" and every E25–E30
  artifact reachable from it.
- Authorities, read in full and treated as binding: [PLAN-E25-E30.md](../PLAN-E25-E30.md) including Revision 1
  (R1.1–R1.11); [ACCEPTANCE-E25-E30.md](../ACCEPTANCE-E25-E30.md) including Correction 1;
  [E25–E30 Acceptance and Expected-Output Independent Review](e25-e30-acceptance-review.md) including its
  Correction 1 Re-evaluation, whose closing marker `ACCEPTANCE_EXPECTED_REVIEW_ACCEPTED_E25_E30` is the
  accepted oracle this review measures the run against.
- Also read: [TDD-E25-E30.md](../TDD-E25-E30.md); all six E25–E30 worklogs; [RESULTS-E25-E30.md](../RESULTS-E25-E30.md);
  both [E25–E30 design results](../../docs/repository-kernel-experiments-e25-e30.en.md);
  [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md); [TDD-E19-E24.md](../TDD-E19-E24.md) (precedent only).
- Method: re-run every gate rather than read its recorded result; read all 24 positive evaluators and all 11
  negative evaluators as SQL against their fixtures; re-derive the disputed values; verify process claims
  against `git` rather than against prose.
- Constraint honored: no existing file was edited. This file is the only filesystem change. Nothing was
  committed. No `jj`/`git` write operation of any kind was performed.

## Commands and observed counts

```text
git rev-parse HEAD                        -> 09457776e7fd3d4cee0566a369b3e265d5551e2d
git status --porcelain                    -> clean (empty)

sh model/run-experiments.sh               -> 178 evaluations passed
sh model/run-repository-kernel-tests.sh   -> 6 targeted tests and 11 negative identities passed
sh model/verify.sh                        -> 3 cases passed
sh model/run-state-contract-tests.sh      -> 4 state contract checks passed
sh model/run-distributed-repository-tests.sh -> 6 targeted tests and 8 negative identities passed

all model/self-test-*.sh, each run individually
    -> 25 scripts excluding self-test-runner.sh, 25 PASS / 0 FAIL
    -> sh model/self-test-runner.sh -> ok runner-mismatch-detection
    -> 26 standalone outer scripts pass  (20 pre-E25 + 6 new)   RESULTS l.35 "26" CONFIRMED

independent manifest recount (wc -l over every model/experiments/*/manifest.tsv)
    -> 27 manifests, 178 rows total
    -> E25 4 + E26 5 + E27 3 + E28 4 + E29 4 + E30 4 = 24
    -> 178 - 24 = 154 pre-E25                    matches EXIT-AUDIT-E19-E24 l.18
    -> per experiment: manifest rows == expected-*.tsv count == evaluate-*.sql count, 4/5/3/4/4/4

negative identity recount
    -> 11 distinct "not ok <id> (output mismatch)" markers emitted, 0 "(SQL execution)" markers
    -> 1+2+2+2+2+2 = 11 across 6 outer scripts

sh -n over every tracked *.sh          -> clean, 0 syntax failures
git diff --check                       -> clean
git diff --check HEAD~1 HEAD           -> clean
grep -rniE 'rowid' model/ --include=*.sql --include=*.sh
    -> single hit: model/schema.sql:2, a prohibition comment. No semantic rowid use.
grep -rniE '\b(oid|_rowid_)\b' model/ --include=*.sql   -> none
explicit ORDER BY over all 35 E25–E30 evaluators (24 positive + 11 negative)
    -> 35/35 present, 0 missing

CS-MD structural gate over the 14 new/changed E25–E30 markdown files
    -> 14/14: `---` frontmatter, 5/5 required keys (Type, Updated, Status, Tags, Description),
       exactly 1 H1, `## References` present, single trailing newline, no EOF extra blank line
    -> 0 MUST-level structural errors. Relative-link SHOULD warnings are the standing repo posture
       recorded at EXIT-AUDIT-E19-E24 "Static gates" and do not fail the MUST gate.
```

RESULTS l.42–43 carry `CS-MD: pending final gate` and `git diff --check: pending final gate`. Both are
discharged here: CS-MD 0 MUST, whitespace clean. RESULTS l.48 ("Fresh Opus final countersignは未実施") is
accurate as of the commit and is what this file answers.

## Oracle-precedence verification — the gate that matters most

Verified against `git`, not against prose. This is the anti-circularity control the whole workflow exists for,
and it is **fully intact**.

```text
git show 09457776 --numstat --format="" | grep 'expected-.*\.tsv'
    -> EMPTY. The run commit modified ZERO expected files.

per-file history of all 24 expected-*.tsv
    -> 23 files: authored at 9652214 only, never touched since
    -> 1 file:  e29-conditional-publication/expected-retained-roots.tsv -> 9652214, then e4be926
    -> e4be926 is exactly the F-A3 correction the accepted oracle reviewed and approved
       (acceptance-review "F-A3 — RESOLVED, relationally, at 24 files")

commits touching model/experiments/e2[5-9]*|e30* since 9652214
    -> 9652214  24 expected TSVs           (oracle authored)
    -> e4be926  1 expected TSV             (reviewed correction)
    -> 0945777  source/manifest/evaluators ONLY, 0 expected
```

**No expected fitting occurred after the accepted oracle, and the only pre-acceptance expected change is the
previously reviewed E29 `retained-roots` correction.** The requirement is met exactly.

### E30 initial RED and its correction — reproduced, not taken on trust

TDD l.96–103 records that the first targeted run was 23/24 with E30 `diagnostics` RED. I reconstructed the
pre-correction evaluator (the committed one minus its kind-aware `CASE` normalization) and ran it against the
committed E30 fixture:

```text
reconstructed pre-correction evaluator, actual output:
    corrupt-packed  missing-member  occurrence  occ-b  alice  role:operator
TDD-E25-E30.md l.100 recorded actual:
    corrupt-packed  missing-member  occurrence  occ-b  alice  role:operator     BYTE-IDENTICAL
committed expected-diagnostics.tsv (never modified):
    corrupt-packed  missing-member  occurrence  occ-b  -      -
```

The ledger's account of the RED is exact. The correction is **contract-derived, not output-derived**: Acceptance
l.30 restricts detail to an opaque occurrence ID for an occurrence-kind member and routes bare members to typed
`Diagnostic.id,value`. The committed evaluator's `CASE WHEN r.kind='bare' THEN r.id ELSE '-' END` implements
that rule and keeps the bare path live for a bare missing member. The expected file was not touched. This is
the correct direction of repair — the evaluator was moved to the contract, not the oracle to the actual.

## Semantic inspection — 24 positive relations

Every positive evaluator was read as SQL against its fixture and re-derived independently.

```text
E25  normalized-bare        DISTINCT id,value over 2 storage rows -> 1                        derives
     retained-occurrences   LEFT JOIN retract -> occ-a inactive, occ-b active, both retained  derives
     root-inventory         typed UNION ALL, bare/occurrence/retract, no scalar member_key    derives
     preservation-counts    8 measures, all non-zero: 1/1/1/2/1/1/2/2                         derives
E26  resolved-facts         RECURSIVE ancestors via UNION (not UNION ALL) + DISTINCT          derives
     layout-difference      bidirectional EXCEPT, 0                                           derives
     merge-parents          parents(e26-rm) = {ra, rb}, 2 rows                                derives
     active-view            occurrences minus retracted, per layout -> occ-b                  derives
     resolution-counts      4/1/2/1 per layout; 1+2+1 = 4 consistent                          derives
E27  state-comparison       ra/rb 0 0 ; ra/rc 0 1 under declared bidirectional EXCEPT         derives
     retained-roots         scoped WHERE root IN (ra,rb,rc), parents excluded                 derives
     provenance-counts      COUNT(*) over real e27_parent rows, 1 each                        derives
E28  put-results            5 steps, first-attempt/same-rep/mismatch classification           derives
     accepted-objects       MIN(step) per object -> object-a still encoding-v1 after step 3   derives
     semantic-comparison    S/T bidirectional EXCEPT -> 0 and 1                               derives
     collision-diagnostics  exactly 1 row, retained v1 before presented v2                    derives
E29  publication-results    8 rows, published/stale-stale-stale per trace                     derives
     final-current          a-first ra ; b-first rb                                           derives
     retained-roots         r0=1, ra=2, rb=2 per trace, winner-independent                    derives
     transition-counts      1 published / 3 stale per trace                                   derives
E30  resolution-results     LEFT JOIN required->present; 3/3/0, 3/3/0, 3/2/1                  derives
     resolved-facts         complete cases only -> corrupt yields exactly 0 semantic rows     derives
     layout-difference      compares (kind,occurrence_id,id,value), NOT storage_id/ordinal    derives
     diagnostics            exactly 1 typed row, occurrence detail normalized to -/-          derives
```

**E26 DAG traversal and dedup — CONFIRMED, and the double-count check is genuinely live.** The recursive CTE is
`ancestors(root) AS (VALUES('e26-rm') UNION SELECT p.parent FROM e26_parent p JOIN ancestors a ON p.root=a.root)`.
`UNION` (not `UNION ALL`) plus the downstream `SELECT DISTINCT` means the diamond's shared ancestor `e26-r0`,
reachable by two paths (via `ra` and via `rb`), is absorbed to multiplicity 1. `resolution-counts.bare_count = 1`
is precisely what breaks if a resolver double-counts, and it holds. `e26_full` is a hand-authored materialized
closure and `e26_local` + traversal is a genuine delta resolution, so full≡delta is the true-by-construction
Demonstration the Acceptance l.26 declares it to be — not an empirical discovery, and not presented as one.

**E27 provenance — CONFIRMED.** `e27_parent` carries `ra->pa`, `rb->pb`, `rc->pc`, three distinct handles;
`provenance-counts` is `COUNT(*) ... GROUP BY root` over those real rows, satisfying R1.6/F-E27b's "counted
rows, not annotation"; `retained-roots` is explicitly scoped to the three compared Roots per Correction 1, so
the parents do not leak into it. `handle_equal` is computed as `left_root=right_root`, and `state_difference_count`
as bidirectional `EXCEPT` — the two axes are computed separately, which is what lets each collapse direction be
detected by its own negative.

**E28 exact-vs-semantic boundary — CONFIRMED.** The two dimensions are carried by two independent tables:
`e28_attempt(step, object_id, representation)` for exact representation and `e28_semantic(object_id, kind, id, value)`
for the projection. Their intersection is what E28 is for, and all four combinations are exercised: same ID/same
representation (step 2, `already-present-same`), same ID/different representation with **identical semantics**
(step 3, `id-representation-mismatch` — semantic equality does not rescue it), different IDs/different
representations with identical semantics (`object-a` vs `object-a2`, both retained, difference 0), and different
semantics (`object-c`, difference 1). `accepted-objects` uses `MIN(step)`, so `object-a` still holds `encoding-v1`
after the rejected step 3 — the load-bearing cross-check that the collision did not overwrite. The
`exact_representation_label` is never treated as a hash or as collision-free.

**E29 effect-idempotence and loser fact retention — CONFIRMED as specified, with the limits correctly disclosed.**
`transition-counts.published_count = 1` per trace is effect-idempotence expressed as a counted relation: the
retries at steps 3–4 produce no second `Current` transition. Result-idempotence is correctly *absent* —
`a-first` step 3 is writer-a retrying its own successful publish and receiving `stale-expected e29-ra`, the
counter-intuitive row the two-variant contract forces, and it is carried verbatim. `AlreadyCurrent` appears
nowhere in any source, evaluator, or expected file. `retained-roots` returns `r0=1, ra=2, rb=2` in **both**
traces, so in `a-first` the loser `e29-rb` still resolves 2 facts — loser retention observed at fact
granularity, and `e29-negative-winner-only-storage` destroys exactly that.

**E30 complete-or-unavailable — CONFIRMED.** Completeness is derived as `required ⊆ present` per typed member
via `COUNT(p.kind)=COUNT(*)` on a LEFT JOIN over `(kind, occurrence_id, id, value)`, not asserted. The corrupt
case has present 2 — both real rows — so `resolved-facts` returning **exactly 0** rows for it is a genuine
fail-closed choice over a live temptation, not a vacuous empty scan. `corrupt-packed` is absent from
`resolved-facts` and present in `diagnostics` with exactly one typed row. `layout-difference` compares only the
logical columns and excludes `storage_id`/`ordinal`, which is correct: the point is logical equality across
physically distinct layouts, and the fixture does make them physically distinct (`n-locale`/`n-occ-a`/`n-occ-b`
vs `pack-a` ordinals 1–3).

**Typed detail discipline — CONFIRMED across all 24 relations.** `detail_key` appears in exactly one relation
(E28 `put-results`), holding an object ID or `-`. E29's Root-valued column is `detail_root`, narrower than a
generic key and only ever holding a Root ID. E30 names its member through typed `member_kind`/`occurrence_id`/
`id`/`value` columns. No `(id,value)` tuple is scalar-encoded anywhere in any source, evaluator, or expected
file. Acceptance l.30 holds in the data.

## Semantic inspection — 11 negative controls

Each was checked against the criterion that it be a **valid status-1 output mismatch for its stated mechanism**,
not a domain, SQL, or file error. The harness makes this checkable: `run-experiments.sh` exits 2 with
`(SQL execution)` for an SQL failure and 2 for a missing fixture or malformed manifest, but exits 1 with
`(output mismatch)` only on a real diff; each self-test asserts **both** `status -eq 1` **and** its own verbatim
marker. A negative that broke its SQL or its file paths would therefore fail the self-test rather than pass it.

Observed: 11 `(output mismatch)` markers, 0 `(SQL execution)` markers, 11 distinct identities. Every negative
manifest points at the **real oracle expected file** of its positive experiment, not at a bespoke expected file —
so each is a broken evaluator judged against the true oracle.

```text
e25-negative-storage-id-as-occurrence   promotes storage_id to occurrence identity; emits the 2 bare
    vs expected-retained-occurrences    storage rows as 2 'active' occurrences of locale:ja instead of
                                        occ-a/occ-b role:operator.  Mechanism = R1.4.            VALID
e26-negative-first-parent-only          MIN(parent) chain -> ancestors {rm, ra, r0}; drops rb, loses
    vs expected-resolved-facts          occ-b. 7 rows vs 8. Mechanism = R1.5 first-parent loss.   VALID
e26-negative-one-level-only             roots {rm, ra, rb}; never reaches r0, loses the ancestor
    vs expected-resolved-facts          bare fact. 7 rows vs 8. Mechanism = R1.5.                 VALID
e27-negative-handle-is-state            emits left<>right as state difference; calls ra/rb
    vs expected-state-comparison        different-state. Mechanism = R1.6 negative 1.             VALID
e27-negative-state-collapse-provenance  collapses state-equal Roots to the lexicographically least;
    vs expected-retained-roots          drops e27-rb entirely. 2 rows vs 3. Mechanism = R1.6 neg 2. VALID
e28-negative-representation-lww         MAX(step) -> object-a becomes encoding-v2, overwriting the
    vs expected-accepted-objects        retained v1. Mechanism = R1.7 LWW.                        VALID
e28-negative-semantic-storage-collapse  drops objects whose semantic projection equals a lesser
    vs expected-accepted-objects        object's; loses object-a2. 2 rows vs 3. Mechanism = R1.7.  VALID
e29-negative-unconditional-lww          every step 'published'; stale diagnostics vanish.
    vs expected-publication-results     Mechanism = R1.8 unconditional LWW.                       VALID
e29-negative-winner-only-storage        retains only the step-1 winner's facts; 2 rows vs 6, loser
    vs expected-retained-roots          Root AND facts gone. Mechanism = R1.8 loser deletion.     VALID
e30-negative-partial-as-complete        counts present rows and calls every case complete;
    vs expected-resolution-results      corrupt-packed complete 2 2 0 vs unavailable 3 2 1.       VALID
e30-negative-missing-as-empty           emits no diagnostic for the missing member.
    vs expected-diagnostics             0 rows vs 1. Mechanism = R1.9 missing-vs-empty.           VALID (see F-F5)
```

All eleven are valid SQL, fire on status 1, carry unique markers, and fail for their stated mechanism. None is
a domain error, SQL error, or file error.

## Overclaim audit

RESULTS, both design docs, DESIGN.md, and all six worklogs were checked against every forbidden claim.

```text
real concurrency          NOT claimed. RESULTS l.21 "これはconcurrency／CAS executionの証明ではない".
                          EN l.54 "E29 did not execute real concurrency". JA l.54 mirrors.
                          E29 worklog Actual: "実concurrencyは未実施". Acceptance l.26 + Correction 1
                          carry the disclaimer into the fixture premises themselves.       CLEAN
arbitrary DAG             NOT claimed. RESULTS l.28 lists "arbitrary DAG merge" as 未決; both docs list
                          "任意DAGの自動merge" / "automatic arbitrary-DAG merge" under NOT shown
                          necessary. The fixture is a fixed diamond and is described as one.  CLEAN
Merkle / content address  NOT claimed. RESULTS l.28 lists "content-derived Root、Merkle structure" as
                          未決; both docs list them under NOT shown necessary. No hash, no content-
                          derived ID, no fingerprint appears in any of the 35 evaluators.     CLEAN
Spanner execution         NOT claimed. EN/JA l.54 "E30 used neither a real pack backend nor Spanner".
                          No Spanner file among the 24; Spanner notes excluded from all counts.
                          RESULTS l.26 hedges correctly ("なり得る" / could be).               CLEAN (see F-F6)
retention / GC            NOT claimed. RESULTS l.28 lists "retention／GC" as 未決; both docs defer
                          retention/forget/backup/GC to a later experiment.                   CLEAN
physical-model adoption   NOT claimed. No document says delta layout, pack format, or a Git/jj physical
                          model was adopted. The docs' claim runs the other way ("does not need Git's or
                          jj's physical data model"). No checkpoint interval or policy is decided.  CLEAN
true-by-construction      CORRECTLY disclosed. RESULTS l.21 and both docs' Evidence boundary state that
  dressed as empirical    much of E26/E27/E29 is fixture-given finite demonstration and place the
                          stronger evidence on the negative controls. Matches Acceptance l.26.  CLEAN
```

A scan for adoption/proof language (`採用した|adopted|証明した|proved|verified that|...`) across RESULTS, both
docs, and all six worklogs returns only (a) adoptions **of review findings** into Corrections and (b) the
Evidence-boundary sentences that *deny* proof. No result is overstated. The worklogs preserve their
pre-execution predictions above their Corrections and Actuals, and the E30 worklog records its own RED
("初回3／4 green … 正規化して4／4 green") rather than reporting only the final green.

## Findings by severity

### Blocking

#### F-F1 / BLOCKING / PLAN-E25-E30.md l.92, l.95; commit `09457776`; TDD-E25-E30.md l.94–105; all six worklogs

**The batch abandoned PLAN step 6's per-experiment RED/GREEN/negative/REFACTOR commits and PLAN l.95's
commit-ID recording, and discloses the deviation nowhere — regressing a gate the immediately preceding batch
passed and had audited.**

PLAN-E25-E30.md states two explicit, unambiguous workflow requirements:

```text
l.92  6. 各EをRED、GREEN、negative、REFACTORで個別commitする。
l.95  terminal outputだけを記録にせず、prediction、actual、status、failure、correction、
      commit IDをTDD LedgerとWORKLOGへappendする。
```

Observed:

```text
git log --oneline 3cb35f5..HEAD
    -> 0945777 Run E25-E30 repository kernel experiments      <- ALL SIX experiments, one commit
       336b897 Accept revised E25-E30 experiment oracle
       ... (plan/oracle commits, correctly granular)

git show 09457776 --stat
    -> 76 files: all 6 sources, all 24 evaluators, all 6 manifests, all 11 negatives,
       all 6 self-tests, both runners' wiring, RESULTS, TDD, both design docs, DESIGN.md

grep for commit IDs in TDD-E25-E30.md 02:25 entry   -> NONE
grep for commit IDs in any E25-E30 worklog          -> NONE
```

Against the immediately preceding batch, which followed the same clause in the same PLAN family:

```text
git log --oneline -- model/experiments/e24-single-owner-enrollment
    -> f8ac067 GREEN E24 single-owner enrollment boundary
       6e4e646 RED E24 on missing enrollment evaluators
    (plus 3155fd4 "Prove E24 rejects arbitrary conflict ownership" negative,
          fb053f4 "Record E24 enrollment boundary decision" REFACTOR)

TDD-E19-E24.md
    -> seven entries per experiment: RED authored / RED observed / GREEN implementation /
       GREEN observed / negative authored / negative observed / REFACTOR decision, with commit IDs

EXIT-AUDIT-E19-E24.md, "Recording and correction audit"
    -> "RED、GREEN、negative、REFACTORはsquashせず個別到達可能。"   <- an ATTESTED, PASSED gate
```

E25–E30's ledger collapses all six experiments into a single 02:25 entry with no commit IDs and no per-E
RED/GREEN/negative/REFACTOR entries.

*Why it matters:* the point of a committed RED is that the failing state is independently reachable, so
"predicted → failed → corrected" is auditable rather than asserted. Here it is asserted. I was able to
reproduce E30's RED only by *reconstructing* the pre-correction evaluator from the committed one and inferring
what had been removed; it matched byte-for-byte, which is strong corroboration, but a reviewer cannot check out
the RED state, and for E25–E29 no RED state is recorded or reachable at all. The next artifact due is
EXIT-AUDIT-E25-E30, which must either repeat E19-E24's "squashせず個別到達可能" attestation — which would be
false — or silently drop it, letting an audited standard regress with nobody deciding to. A final countersign
is the correct place to catch that.

*What this finding does NOT say:* no experimental result is affected. The oracle-precedence gate — the control
that actually protects against circularity — is airtight and independently verified above. No expected file is
wrong and none needs to change. Every executable gate passes. This is a recording and traceability defect, not
an evidence defect.

*Minimal correction (append-only; history MUST NOT be rewritten):* fabricating RED/GREEN commits after the fact
would manufacture evidence and would be strictly worse than the deviation. The honest remedy is disclosure:

1. Append a Correction to [TDD-E25-E30.md](../TDD-E25-E30.md) recording that PLAN l.92's per-E commit
   granularity was not followed, that the entire run landed as single commit `09457776`, and that this departs
   from E19–E24 practice and from EXIT-AUDIT-E19-E24's attested gate.
2. In the same Correction, satisfy l.95 by recording commit `09457776` against the run, and state that E25–E29
   were green on first execution while E30 `diagnostics` was the batch's only RED — so that the absence of five
   RED commits is explained rather than merely observed.
3. Record that E30's RED is preserved as ledger prose and is reproducible by removing the kind-aware `CASE`
   normalization from `evaluate-diagnostics.sql` (this review reproduced it byte-identically), so the claim is
   checkable even without a RED commit.
4. EXIT-AUDIT-E25-E30, when authored, must not carry E19-E24's "squashせず個別到達可能" line, and should state
   the deviation and its disposition explicitly.

Whether to relax PLAN l.92 for future batches or to hold it is the author's decision; either is defensible, but
it should be a recorded decision rather than a silent lapse.

### Required before Exit Audit (non-blocking)

#### F-F2 / MEDIUM / `e29-conditional-publication/source.sql`; `evaluate-publication-results.sql`, `evaluate-final-current.sql`, `evaluate-transition-counts.sql`

**E29's initial `Current(scope-main) = e29-r0` is an Acceptance premise with no relation in the fixture, and the
three recursive evaluators hard-code step 1's outcome as `'published'` instead of computing it.**

Correction 1 pins "`Current(scope-main)`の初期値は`e29-r0`". The fixture has no `Current` table, and the
recursive seeds read:

```text
SELECT p.trace,p.step,p.writer,p.new_root,'published',p.new_root,p.new_root
    FROM e29_proposal p WHERE p.step=1
```

The string `e29-r0` never appears in any E29 evaluator — only in `e29_proposal.expected_root` and `e29_fact.root`.
The outputs are unaffected: every step's `expected_root` is `e29-r0` and the initial Current is `e29-r0`, so a
computed step 1 would publish anyway, and all four relations match. But the conditional test that defines the
experiment is not exercised at step 1; it is assumed there and computed only from step 2 onward.

*Why it matters:* it narrows E29's already-Demonstration-class evidence by one step, and it means an
implementation whose step-1 precondition check was absent entirely would still pass. `e29-negative-unconditional-lww`
does not catch this, because it perturbs steps 2–4.

*Minimal correction:* add a one-row `e29_current(scope, root)` seeded to `('scope-main','e29-r0')` and seed the
recursion from it, deriving step 1's result by the same `expected_root = current_root` comparison as every other
step. Expected outputs are unchanged by construction. Alternatively, record in the E29 worklog that the step-1
seed is a deliberate fixture shortcut and that the premise is discharged by fixture text.

#### F-F3 / MEDIUM / `e30-layout-completeness/*`; acceptance-review "Non-blocking observations for fixture authoring" item 1

**R1.9's required-evidence bullet "layoutごとのphysical IDs／row counts" still has no expected relation, and the
accepted oracle's instruction to either add one or record the discharge was not actioned.**

The accepted oracle raised this and left fixture authoring an explicit either/or: "At fixture authoring, either
add a per-layout physical row/ID count column or record that this R1.9 bullet is intentionally discharged by
fixture text rather than by a relation." Neither was done. `e30_present` carries `storage_id` and `ordinal`
columns — and they *do* differ across layouts, as Correction 1 requires (`n-*` vs `pack-a` ordinals 1–3) — but
no evaluator projects them, so no output confirms the two layouts are physically distinct rather than the same
rows read twice. The E30 worklog and RESULTS are silent on the bullet.

This does not inflate any claim: the Acceptance assigns layout equality **zero** observable weight (l.26; R1.9),
and an unobserved physical distinctness cannot overstate an argument nobody is making. It is charged only
because the accepted oracle named a required disposition and neither branch was taken. The same reasoning
applies to E26's full/delta physical distinctness.

*Minimal correction:* record the discharge in the E30 worklog (cheapest, and consistent with the zero weight
assigned), or add a physical-count column — the latter changes relation content and would need the Acceptance
amended first.

### Optional sharpening

#### F-F4 / LOW / `e29-conditional-publication/evaluate-retained-roots.sql`

`WITH traces(trace) AS (VALUES('a-first'),('b-first')) SELECT t.trace,f.root,COUNT(*) FROM traces t CROSS JOIN
e29_fact f GROUP BY t.trace,f.root` — the `CROSS JOIN` means `trace` has literally no influence on the counts,
so winner-independence is true by the shape of the query rather than observed across two runs. This is exactly
what Correction 1 specifies ("winnerにかかわらず`r0=1`、`ra=2`、`rb=2`を返す") and the falsifiable weight sits
correctly in `e29-negative-winner-only-storage`, which does join through the winner and does fire. Recorded so
the relation is not later read as evidence that publication preserved facts — nothing in the fixture could ever
delete them.

#### F-F5 / LOW / `e30-layout-completeness-self-test/missing-as-empty/evaluate-missing-as-empty.sql`

`SELECT ... FROM e30_required WHERE 0 ORDER BY ...` realizes "missing treated as empty" with a constant-false
predicate rather than with a resolver that actually conflates missing with empty. It is valid SQL, fires at
status 1 with its unique marker against the real oracle, and does discriminate the required behavior (a
diagnostic must be emitted), so the gate is sound. But it is the weakest of the eleven — contrast its sibling
`partial-as-complete`, which genuinely computes over `e30_present`. A stronger form would derive emptiness from
the corrupt layout's own rows, e.g. diagnosing only members absent from `e30_required` rather than from
`e30_present`. Not gating; the E19-E24 audit recorded an equivalent observation about E22's empty-output control
and accepted it.

#### F-F6 / LOW / `docs/repository-kernel-experiments-e25-e30.ja.md` l.44; `.en.md` l.44; `docs/DESIGN.md` l.73–77

"したがってSpannerのtransaction、index、replicaを利用してよい。" / "Spanner transactions, indexes, and replicas
may therefore implement the model." The modal is properly hedged and the same document's Evidence boundary
states Spanner was not used — but "したがって/therefore" draws the inference *from* this batch, and PLAN R1.10's
downgrade is explicit: "contractが実際にSpannerへmapできたとは主張しない". RESULTS l.26 gets the register right
("なり得る" — could be); the design docs are one notch stronger. Cheapest fix is to attribute the Spanner
statement to the [unverified capability note](../../docs/spanner-backend-capability-mapping.ja.md) rather than
to E25–E30, e.g. "Spannerのtransaction、index、replicaで実装する候補は別途unverified noteで比較している".

Separately, DESIGN.md's new entry 12 renders an English sentence with ideographic commas ("SQLite、Spanner、or
packed physical layouts"). Entry 11 has the same mixture, so this is consistent with local practice; noted only
for completeness.

#### F-F7 / LOW / `e28-immutable-put-contract/source.sql`

Carried forward from the accepted oracle's adversarial observation, now confirmed in the fixture: E28 makes
`alice/role:operator` a **bare** fact, whereas E25, E26, E27, E29, and E30 uniformly carry `role:operator` as
occurrence-borne and `locale:ja` as bare. E28's fixture is self-contained, no relation joins it to another
experiment's, and no derivation changes — the oracle reviewer recorded it "not charged" and I reach the same
conclusion. Noted because it remains a cross-experiment vocabulary inversion a later author could mis-copy.

#### F-F8 / LOW / `e30-layout-completeness/evaluate-diagnostics.sql`

Carried forward from the accepted oracle's observation 2: the sort key `case_id,kind,occurrence_id,id,value`
omits `code` (column 2), so it is not a left-prefix of the column list. The relation is pinned at exactly one
row (R1.9), so it cannot bite in this batch; two diagnostics differing only in `code` would order
non-deterministically. Cheap to close by appending `code` to the key.

## What the batch gets right

Recorded so F-F1 is not mistaken for a verdict on the evidence.

- **The oracle held.** All 24 expected files predate every source, manifest, and evaluator; the run commit
  touched none of them; the single pre-run change is the one the accepted oracle reviewed and approved. Verified
  from `git`, not from prose. This is the control that matters and it is intact.
- **The one RED is real, recorded, and correctly repaired.** E30's failure is reproducible byte-for-byte from
  the ledger's account, and the fix moved the *evaluator* to Acceptance l.30's typed-detail rule while leaving
  the oracle untouched — the correct direction, and the worklog says so rather than reporting only the green.
- **The eleven negatives are genuine.** All valid SQL, all status 1, all uniquely marked, all judged against the
  real oracle files, none a domain/SQL/file error, and each fails for its stated mechanism. The harness's
  status-1-vs-status-2 split makes this checkable rather than asserted.
- **E26's diamond dedup is live**, not incidental: `UNION` plus `DISTINCT`, with `bare_count = 1` as the cell
  that breaks if the shared ancestor is counted twice.
- **E29 carries its own counter-intuitive row** (a-first step 3) instead of softening it, and `AlreadyCurrent`
  appears in no source, evaluator, or expected file.
- **E30 fails closed over a live temptation**: present = 2 real rows, semantic output exactly 0.
- **Typed detail discipline holds in the data** across all 24 relations; no bare tuple is scalar-encoded
  anywhere, and E29's `detail_root` is narrower than a generic key.
- **The honesty statements are specific and load-bearing**, in RESULTS, both design docs, and every worklog, and
  they travel with the fixture premises rather than living only in a disclaimer paragraph. Nothing
  true-by-construction is dressed as empirical.
- **Every arithmetic claim recounts**: 4/5/3/4/4/4 = 24 additions, 154 + 24 = 178 against an independently
  recounted 154, 11 negatives across 6 outer scripts, 26 standalone self-tests = 20 + 6.

## Verdict

**CHANGES REQUIRED — on recording, not on evidence.**

Every executable gate passes at the counts claimed, and I re-ran all of them rather than reading their recorded
results: main 178, targeted 6 + 11 negatives, legacy 3, state 4, E19–E24 6 + 8, 26 standalone self-tests, CS-MD
0 MUST, `sh -n` clean, `git diff --check` clean, no semantic `rowid`, explicit `ORDER BY` in 35/35 evaluators.
The manifest arithmetic recounts independently to 24 additions and 178 total against a verified pre-batch 154.

All 24 positive relations derive from their fixtures, and I re-derived each rather than diffing against the
committed files. All 11 negatives are valid status-1 output mismatches against the real oracle for their stated
mechanisms — none is a domain, SQL, or file error. E26's DAG traversal dedups the diamond's shared ancestor and
`bare_count = 1` makes that observable; E27 computes handle equality and state difference on separate axes over
real `RootParent` rows; E28 separates exact representation from semantic projection and shows `object-a` still
holding `encoding-v1` after the rejected collision; E29 shows one transition per trace with the loser's facts
retained at count granularity in both serializations; E30 derives `required ⊆ present` and returns exactly 0
semantic rows plus one typed diagnostic for the corrupt case. Typed detail discipline holds in all 24 relations.
RESULTS and both design docs claim no real concurrency, no arbitrary DAG, no Merkle or content addressing, no
Spanner execution, no retention/GC, and no physical-model adoption; the true-by-construction disclosures are
present, specific, and correct.

Most importantly, **the oracle-precedence gate is fully intact**: the run commit modified zero expected files,
23 of 24 have been byte-stable since `9652214`, and the single exception is the E29 `retained-roots` correction
at `e4be926` that the accepted oracle reviewed and approved. There is no expected fitting after the accepted
oracle. E30's initial RED reproduces byte-identically to the ledger's account, and its correction is derived
from Acceptance l.30 rather than from the observed output.

One finding blocks:

- **F-F1** — PLAN l.92 ("各EをRED、GREEN、negative、REFACTORで個別commitする") and l.95 (commit IDs in the TDD
  Ledger and WORKLOG) were both abandoned. All six experiments landed as the single commit `09457776`; no
  worklog or ledger entry carries a commit ID; the ledger collapses six experiments into one entry. E19–E24
  followed the same clause precisely — four commits per experiment, seven ledger entries per experiment — and
  EXIT-AUDIT-E19-E24 attests "RED、GREEN、negative、REFACTORはsquashせず個別到達可能" as a passed gate. E25–E30
  fails that gate and discloses the deviation nowhere.

The remedy is an append, not a rewrite: disclose the deviation and its scope in the TDD Ledger, record
`09457776` per l.95, state that E30 was the batch's only RED and that it is reproducible from the committed
evaluator, and ensure EXIT-AUDIT-E25-E30 does not inherit E19-E24's individually-reachable attestation.
**History must not be rewritten to manufacture RED/GREEN commits after the fact** — that would fabricate
evidence and be strictly worse than the lapse it concealed.

F-F2 (E29's initial `Current` is a premise with no relation and step 1's result is hard-coded) and F-F3 (R1.9's
physical IDs/row-counts bullet has neither a relation nor a recorded discharge, contrary to the accepted
oracle's explicit either/or) should be closed before the Exit Audit. F-F4 through F-F8 sharpen and do not gate.

No expected file is wrong. No experimental conclusion is withdrawn. Nothing in this verdict impugns the
evidence — E25–E30's substance survives independent re-derivation and re-execution intact, and the batch's
anti-circularity discipline is the strongest part of it. What is missing is the audit trail PLAN promised and
the previous batch delivered.

## References

- [PLAN-E25-E30.md](../PLAN-E25-E30.md) — l.92 step 6 and l.95 commit-ID clause (F-F1); R1.1 layer tags;
  R1.4–R1.9 per-experiment contracts; R1.10 Spanner downgrade (F-F6)
- [ACCEPTANCE-E25-E30.md](../ACCEPTANCE-E25-E30.md) — l.13 recording rule, l.26 true-by-construction
  classification, l.30 typed detail restriction, Correction 1 global schemas and pinned fixtures
- [E25–E30 Acceptance and Expected-Output Independent Review](e25-e30-acceptance-review.md) — the accepted
  oracle; `ACCEPTANCE_EXPECTED_REVIEW_ACCEPTED_E25_E30`; its non-blocking observations 1 and 2 carried forward
  as F-F3 and F-F8, and its E28 vocabulary observation as F-F7
- [E25–E30 Independent Plan Review](e25-e30-plan-review.md) — context
- [TDD-E25-E30.md](../TDD-E25-E30.md) — l.94–105 the single run entry; l.100 the recorded E30 RED, reproduced
- [RESULTS-E25-E30.md](../RESULTS-E25-E30.md) — l.32–44 regression snapshot, all re-run and confirmed;
  l.42–43 CS-MD and whitespace gates discharged here; l.48 the countersign line this file answers
- [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md) — l.18 pre-batch 154, verified by recount; "Recording and
  correction audit" the "squashせず個別到達可能" attestation E25–E30 regresses (F-F1)
- [TDD-E19-E24.md](../TDD-E19-E24.md) — per-E RED/GREEN/negative/REFACTOR ledger granularity, the precedent
- 24 expected relations and 6 sources under `model/experiments/e25-conditional-semantic-identity/`,
  `e26-root-materialization/`, `e27-root-handle-state-equivalence/`, `e28-immutable-put-contract/`,
  `e29-conditional-publication/`, `e30-layout-completeness/`
- 11 negative controls under `model/e2{5,6,7,8,9}-*-self-test/` and `model/e30-layout-completeness-self-test/`
- [Japanese design result](../../docs/repository-kernel-experiments-e25-e30.ja.md) ·
  [English design result](../../docs/repository-kernel-experiments-e25-e30.en.md) — overclaim audit, F-F6
- [Spanner capability note](../../docs/spanner-backend-capability-mapping.ja.md) — confirmed excluded from all
  counts

FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30

---

## Findings Re-evaluation — 2026-07-17T03:40:00+09:00

Narrow re-evaluation of commit `74878c8f` "Resolve E25-E30 final review findings" against every finding F-F1
through F-F8 recorded above. Same reviewer role, same read-only constraint on existing files, same
re-run-don't-read method. **Nothing above this heading is altered**: the original verdict
`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30` and all eight findings stand as the record of what commit
`09457776` was. This section records only whether the response resolves them.

### Scope and provenance

```text
git log --oneline -3
    -> 74878c8f Resolve E25-E30 final review findings      <- object of this re-evaluation
       29d2e543 Record E25-E30 final review findings       <- this review file, committed verbatim
       09457776 Run E25-E30 repository kernel experiments   <- object of the original countersign

git show 74878c8f --stat
    -> 16 files changed, 45 insertions(+), 7 deletions(-)

git show 74878c8f --numstat --format="" | grep 'expected-.*\.tsv'
    -> EMPTY. ZERO expected files touched.

git diff 29d2e543 HEAD -- model/reviews/e25-e30-final-review.md
    -> EMPTY. This review's original text was committed unaltered and has not been edited since.

git log --oneline --format='%h' -- <all 24 expected-*.tsv> | sort -u
    -> 9652214 e4be926     UNCHANGED from the original countersign

git status --porcelain   -> only this file's append; nothing committed by this reviewer
```

The seven deletions in the commit are the seven single-line SQL/prose replacements enumerated below; every
other change is an append. **The oracle remains untouched: no expected file has moved since `e4be926`, and the
run's own commit and this response commit both touched zero expected files.** No history was rewritten — the
log still shows exactly three E25–E30 execution-side commits and no fabricated RED/GREEN commits appeared.

### Re-run gates — all counts unchanged

```text
sh model/run-experiments.sh                   -> 178 evaluations passed
sh model/run-repository-kernel-tests.sh       -> 6 targeted tests and 11 negative identities passed
sh model/verify.sh                            -> 3 cases passed
sh model/run-state-contract-tests.sh          -> 4 state contract checks passed
sh model/run-distributed-repository-tests.sh  -> 6 targeted tests and 8 negative identities passed
all model/self-test-*.sh                      -> 26 run, 0 failed
negative markers                              -> 11 "(output mismatch)", 0 "(SQL execution)"
independent manifest recount                  -> 178 rows total; 4/5/3/4/4/4 = 24; 178-24 = 154
sh -n over every tracked *.sh                 -> clean
git diff --check ; git diff --check HEAD~1 HEAD -> clean
explicit ORDER BY over 35 E25-E30 evaluators  -> 35/35
semantic rowid                                -> absent
CS-MD structural over all changed markdown    -> 11/11 frontmatter, 5/5 keys, 1 H1, References; 0 MUST
```

Every count is identical to the original countersign. The E29 and E30 evaluator changes are **output-invariant**:
all 24 relations still match their untouched expected files byte-for-byte, which is the required property for a
post-review refactor — mechanism strengthened, results unmoved.

### F-F1 — RESOLVED, in the only honest way available.

The finding was never that the squash could be undone; it was that an explicit PLAN clause had been abandoned
**and disclosed nowhere**, regressing a gate E19–E24 passed and audited. All four items of the minimal
correction are taken, and the prohibition is honored.

```text
(1) disclose the deviation           TDD Correction 2: "PLAN l.92の「各EをRED、GREEN、negative、REFACTORで
                                     個別commit」は実行されず、E25–E30の source、GREEN、negative、docsは
                                     単一commit `09457776`へまとめられた。これはE19–E24の到達可能な段階別
                                     履歴と異なる、記録contract上の逸脱である。"              SUPPLIED
(2) satisfy l.95 commit IDs          TDD Correction 2 records run=`09457776`, review=`29d2e543`;
                                     all SIX worklogs now carry `09457776` in a dated
                                     "Commit record correction" entry                         SUPPLIED
(3) E30 RED reproducibility          TDD Correction 2: "RED commitは存在しないが、kind-aware `CASE`
                                     normalizationを外すことでreviewerがbyte-identicalに再現した."
                                     E30 worklog points at TDD Correction 2 for the method.    SUPPLIED
(4) constrain the Exit Audit         TDD Correction 2: "Exit Auditは「段階別commitが到達可能」と主張せず、
                                     この逸脱とdispositionを明記する."                          SUPPLIED

no fabricated history                TDD Correction 2: "後から履歴を書き換えて架空のRED commitsを作らない."
                                     Verified against git: no RED/GREEN commit exists or was invented.  HONORED
```

The disclosure is **substantive, not nominal**. It states which experiments were green on first execution
(E25–E29), names E30 `diagnostics` as the batch's only RED, reproduces the failing output verbatim in the
ledger, and explains how a reviewer regenerates it — which is what makes the claim checkable in the absence of
a RED commit. It also names the deviation as a deviation ("記録contract上の逸脱である") rather than
retroactively relaxing PLAN l.92, which is the recorded decision the finding asked for; the standard is held
and the lapse is owned. RESULTS carries a dated entry recording the adverse verdict and its marker without
deleting the pre-existing "countersign未実施" line, per that line's own instruction.

The historical fact is immutable and remains true: E25–E30's staged evidence is not individually reachable.
That is now a disclosed, attributed, and correctly-scoped limitation carried in the ledger, the six worklogs,
and forward into the Exit Audit — rather than an undisclosed silent regression. That is the whole of what the
finding demanded.

### F-F2 — RESOLVED, and verified by mutation rather than by reading.

`source.sql` gains the relation and all three recursive evaluators seed from it:

```text
+CREATE TABLE e29_current(scope TEXT,root TEXT);
+INSERT INTO e29_current VALUES ('scope-main','e29-r0');

seed (publication-results, final-current, transition-counts), previously 'published' hard-coded:
    SELECT ... CASE WHEN c.root=p.expected_root THEN 'published' ELSE 'stale-expected' END ...
        FROM e29_proposal p CROSS JOIN e29_current c WHERE p.step=1 AND c.scope='scope-main'
```

Step 1 is now derived by the same `expected_root = current_root` comparison as steps 2–4. To prove the
conditional is load-bearing rather than cosmetically rearranged, I mutated the initial Current to a value no
writer expects and re-ran all three evaluators:

```text
fixture mutation: e29_current = ('scope-main','e29-rx')       (nothing else changed)

publication-results  a-first 1 a e29-ra stale-expected e29-rx   <- step 1 FLIPS, was published
                     all 8 rows stale-expected, detail e29-rx
final-current        a-first scope-main e29-rx / b-first scope-main e29-rx   <- Current never advances
transition-counts    a-first 0 4 / b-first 0 4                  <- published_count drops 1 -> 0

same mutated fixture against the OLD (0945777) evaluator, for contrast:
                     a-first 1 a e29-ra published e29-ra        <- still 'published' though
                                                                   Current e29-rx != expected e29-r0
```

The old seed reports a publication that the precondition forbids; the new one does not. The premise Correction 1
pinned in prose is now a relation the evaluator actually reads, and `e29-r0` appears in the E29 evaluators'
semantics rather than only in the fixture's `expected_root` column. Against the unmutated fixture all four E29
relations are byte-identical to their untouched expected files. **The step-1 gap the finding named is closed and
the closure is falsifiable.**

### F-F3 — RESOLVED by the discharge branch, recorded in both required places.

The finding required one of two dispositions and the cheaper, weight-consistent one is taken:

```text
E30 worklog "Commit record and evidence discharge":
    "layout別physical IDs／row countsはfixtureのnon-equality constraintとして意図的にdischargeし、
     expected relation／observable evidenceへ数えない。logical equalityとcomplete-or-unavailableだけを評価する。"
TDD Correction 2:
    "F-F3に従いE30 physical IDs／row countsはfixture constraintとして意図的にdischargeし、
     observable evidenceへ数えない。"
```

This is correct and consistent: the Acceptance already assigns layout equality zero observable weight (l.26;
R1.9), so discharging R1.9's physical-IDs bullet by fixture text rather than by a relation subtracts nothing
that was ever claimed — and it is now a stated decision rather than an unexplained gap. The fixture does still
carry the distinctness (`n-locale`/`n-occ-a`/`n-occ-b` vs `pack-a` ordinals 1–3), so the constraint the
discharge appeals to is real. The accepted oracle's observation 1 is closed.

### F-F4 — RESOLVED as recording, which is all it asked.

E29 worklog: "retained fact countsのtrace CROSS JOINはwinner非依存を定義するDemonstrationで、保持behaviorの
falsifiable weightはwinner-only negativeに置く。" TDD Correction 2 mirrors it. The relation is unchanged — as it
should be, since it implements Correction 1 verbatim — and the note now prevents it from later being read as
evidence that publication preserved facts. The weight is attributed to `e29-negative-winner-only-storage`, which
does join through the winner and does fire.

### F-F5 — RESOLVED, taking the proposed repair verbatim, and proven non-constant.

```text
-  SELECT case_id,... FROM e30_required WHERE 0 ORDER BY ...
+  SELECT p.case_id,'missing-member',p.kind,p.occurrence_id,p.id,p.value
+      FROM e30_present p LEFT JOIN e30_required r ON r.case_id=p.case_id AND r.kind=p.kind
+      AND r.occurrence_id=p.occurrence_id AND r.id=p.id AND r.value=p.value
+      WHERE r.case_id IS NULL ORDER BY p.case_id,p.kind,p.occurrence_id,p.id,p.value;
```

This is exactly the form the finding proposed — "diagnosing only members absent from `e30_required` rather than
from `e30_present`". The mechanism is now a real bug shape: a resolver that checks the **wrong direction** of the
subset test, scanning what is present for unexpected extras and never asking what is required, therefore
reporting nothing for a genuinely missing member — missing silently treated as empty. Emptiness is derived from
the data, not asserted by a constant predicate. Proven:

```text
against the real fixture          -> 0 rows   (present is a subset of required in every case)
                                     -> mismatch vs expected-diagnostics' 1 row, status 1, unique marker
mutation: inject a present row absent from required ('occ-zz alice/role:ghost')
                                  -> normalized  missing-member  occurrence  occ-zz  alice  role:ghost
                                     -> NON-EMPTY. The anti-join really scans data; `WHERE 0` never could.
```

Still an empty-output control against the real fixture — the accepted class, matching the E22 precedent
EXIT-AUDIT-E19-E24 recorded and accepted — but no longer a degenerate one. It remains valid SQL, inner status 1,
unique marker, judged against the real oracle file.

### F-F6 — RESOLVED, and the repair goes further than the finding asked.

```text
JA  -したがってSpannerのtransaction、index、replicaを利用してよい。…
    +Spannerのtransaction、index、replicaをimplementation候補として使えるかは、別のunverified capability note
    +で比較している。E25–E30から実mapping可能性は導出しない。同様にSQLite単一daemonなら同じcontractを一process
    +内で直接実装できる、というのも今回の有限modelの実装形であってproduction適合性の証明ではない。

EN  -Spanner transactions, indexes, and replicas may therefore implement the model. …
    +Whether Spanner transactions, indexes, and replicas can implement the model is compared separately in the
    +unverified capability note. E25–E30 do not establish that mapping. Likewise, the one-process SQLite form is
    +the implementation used by this finite model, not evidence of production suitability.
```

The inferential "したがって/therefore" is gone, the claim is attributed to the unverified capability note, and
PLAN R1.10's downgrade is now stated affirmatively in the design docs themselves ("E25–E30 do not establish that
mapping" — the exact content of "contractが実際にSpannerへmapできたとは主張しない"). The repair also volunteers a
disclaimer the finding did not request: the single-process SQLite sentence, previously an unhedged capability
claim, is now scoped to this finite model and explicitly denied as production evidence. Both languages carry
identical content. The design docs now match RESULTS l.26's register rather than exceeding it.

### F-F7 — RESOLVED as recording.

E28 worklog: "bare role factはaccepted oracleのexperiment-local fixtureであり、他Eのvocabularyへ一般化しない。"
The fixture is unchanged — correctly, since the accepted oracle reviewed the inversion and recorded it "not
charged" — and the cross-experiment mis-copy hazard is now noted where a fixture author would look.

### F-F8 — RESOLVED on the axis it named; see observation 1 for what the finding itself got wrong.

```text
-  ORDER BY r.case_id,r.kind,r.occurrence_id,r.id,r.value
+  ORDER BY r.case_id,2,r.kind,r.occurrence_id,r.id,r.value      (2 = output column `code`)
```

The sort key is now a left-prefix-complete ordering over the declared column list
`case_id,code,member_kind,occurrence_id,id,value`. Output is byte-identical to the untouched expected file.

### Non-blocking observations arising from this commit

Neither gates. Recorded so they are not lost.

1. **F-F8's hazard was unreachable, and my own finding overstated it.** `code` is a **constant literal**
   `'missing-member'` in the evaluator's SELECT, not a data column. Sorting by a constant is a no-op, so the
   original ORDER BY could never have ordered non-deterministically, and the new one cannot change any output —
   both facts verified by running it. Two consequences, both minor: the repair is provably output-invariant
   (good), and the evaluator's ORDER BY now includes `code` while ACCEPTANCE Correction 1 l.348 declares
   `sort=case_id,member_kind,occurrence_id,id,value` **without** it — so the implementation and the pinned
   contract now differ cosmetically where they previously agreed. This cannot bite: the divergence is over a
   constant column at a relation pinned to exactly one row. If strict doc/implementation parity is wanted, an
   ACCEPTANCE Correction 2 adding `code` to the declared key closes it; reverting the ORDER BY is equally
   correct. Charging the author nothing here — the finding as written invited this, and the response took it in
   good faith.
2. **`e29_current`'s `CROSS JOIN` seed is single-row by fixture, not by constraint.** `WHERE p.step=1 AND
   c.scope='scope-main'` selects exactly one Current row because the table holds exactly one; a second row for
   the same scope would fan the seed out and duplicate every trace. The fixture pins one row and Correction 1
   pins one initial Current, so this is sound as authored. Noted only because the relation is new and a later
   multi-scope fixture would need the seed scoped accordingly.

### Ledger, worklog, and RESULTS accuracy

The TDD Correction 2 entry is an accurate account of an adverse review: it names the finding, states the
deviation in the PLAN's own terms, records both commit IDs, distinguishes E25–E29 (green first run) from E30
(the batch's only RED), preserves the reproduction method, refuses history fabrication in writing, and binds the
Exit Audit. All six worklogs append dated commit-record entries beneath their retained predictions and Actuals;
none deletes or rewrites a prior claim; E28's, E29's, and E30's additionally carry the F-F7, F-F2/F-F4, and F-F3
dispositions respectively. RESULTS records the `FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30` verdict and its
cause without deleting the "countersign未実施" line, exactly as that line instructs, and states that a narrow
re-evaluation follows — which is this section. No worklog or ledger entry claims a staged commit that does not
exist. The append-only discipline holds across all nine documents.

### Re-evaluation verdict

**All eight findings resolved.**

The one blocking finding is closed in the only way it could honestly be closed. F-F1 was never a demand for
staged commits that no longer exist; it was a demand that an abandoned PLAN clause stop being invisible. The
deviation is now disclosed in the ledger in the PLAN's own vocabulary, commit `09457776` is recorded against the
run and in all six worklogs per l.95, the batch's single RED is identified and its reproduction method
preserved, the Exit Audit is forbidden from inheriting E19-E24's individually-reachable attestation, and the
refusal to fabricate RED commits is stated in the record and verified against `git`. The standard was held
rather than retroactively relaxed, and the lapse is owned rather than smoothed.

F-F2 and F-F5 are closed substantively rather than nominally, and I verified both by mutating the fixture rather
than by reading the diff: E29's step 1 now flips to `stale-expected` when the initial Current does not match —
where the old evaluator reported `published` regardless — and E30's `missing-as-empty` control now emits a row
under mutation where `WHERE 0` never could. F-F3 takes the discharge branch and records it in both the worklog
and the ledger. F-F6 removes the inferential "therefore", attributes the Spanner claim to the unverified note,
and volunteers a SQLite production-suitability disclaimer the finding did not ask for. F-F4 and F-F7 are
recorded where a later author will find them. F-F8's sort key is prefix-complete and provably output-invariant.

Every gate re-runs at the original counts — 178 main, 6 targeted + 11 negatives, legacy 3, state 4, E19–E24
6 + 8, 26 standalone self-tests, 35/35 explicit `ORDER BY`, CS-MD 0 MUST, whitespace clean, no semantic `rowid`
— and the arithmetic still recounts to 24 additions and 154 + 24 = 178. **No expected file changed in this
commit or in the run commit; all 24 remain byte-stable since `9652214` except the one E29 correction the
accepted oracle approved at `e4be926`.** The evaluator repairs are output-invariant: they strengthen mechanism
without moving a single result, which is the correct shape for a post-review refactor and the direct evidence
that no fitting occurred.

The original verdict on commit `09457776` stands unchanged as recorded above:
`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30`. This section records that the changes were made.

**E25–E30 may proceed to Exit Audit and private push.** The Exit Audit must carry the F-F1 deviation and its
disposition, and must not assert that staged RED/GREEN/negative/REFACTOR commits are individually reachable.

FINAL_COUNTERSIGN_ACCEPTED_E25_E30
