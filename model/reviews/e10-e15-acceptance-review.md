---
Type: REVIEW
Updated: 2026-07-16T03:58:00+09:00
Status: draft
Tags: licium, model, experiment, review, acceptance-review, e10, e11, e12, e13, e14, e15, derive-not-declare, method-class
Description: ACCEPTANCE-E10-E15.mdを、PLAN-E10-E15.mdと独立plan reviewのRequired Acceptance Gatesに照らして、fixture実装前に監査する。各gateの具体的固定、矛盾・曖昧なexpected relation・循環gate・harness不可能要件を検出し、severity/location/最小修正を与え、ACCEPT/ACCEPT AFTER CHANGES/REJECTとfixture-authoring handoff checklistを固定する。PLAN/Acceptanceは編集しない。
---

# E10–E15 Acceptance Contract Review

## Provenance, Intent, Scope

- Author role: independent reviewer, pre-fixture (Staged Workflow step 4 review). No fixture, evaluator,
  self-test, or expected TSV exists or is authored here.
- Inputs: [ACCEPTANCE-E10-E15.md](../ACCEPTANCE-E10-E15.md) (working copy, `Updated: 03:52:00`),
  [PLAN-E10-E15.md](../PLAN-E10-E15.md), and my [E10–E15 Plan Review](e10-e15-plan-review.md) (whose
  Required Acceptance Gates are the checklist here). Cross-checked against the E9 derive-not-declare lesson
  ([E6–E9 Acceptance Correction](../ACCEPTANCE-E6-E9.md); [RESULTS-E6-E9 E9 Correction](../RESULTS-E6-E9.md))
  and the two design reviews.
- Harness facts (from existing files): 4-column manifest (`label·source·evaluator·expected`), one source +
  one evaluator per row, `schema.sql` prepends `CREATE TABLE pairs`, `diff -u` vs explicit expected,
  runner exits `1` on mismatch / `2` on SQL error / `0` on all-pass; E1–E9 = 101, legacy = 3, 7 existing
  negative-control self-tests.
- This file is authoritative; terminal output is not. PLAN and Acceptance are not edited.

## Overall Assessment

The Acceptance contract is **strong and faithful**: it converts the plan review's ten Required Acceptance
Gates into concrete, per-relation, per-marker commitments, and it correctly grades E13/E14 as narrower than
E10/E11/E12/E15 (Method-class Contract, l.32). Every one of my blocking plan-review findings — E11
under-specified-root distinct from the broken-pruner NC (l.105, l.126), E12 tombstones + collision-free
minting as untested precondition (l.132–139, l.149–150), E14 stable logical label assumed-by-construction
with the NC as the only falsifiable core (l.185–187, l.32), E15 checkpoint-labels-only arm + hand-derived
`r3` + qualitative-minimum-vs-maximal-retention (l.211–217, l.225) — is **concretely pinned**. The global
gates (inner status 1 **and** exact marker; 101+3+7 regression; 4-column per-relation manifests; `pairs`
prepend; Selection Exclusion scan; opaque-labels-only) are all present.

The remaining defects are **not fatal** but include **one blocking gap**: the contract never states the E9
**derive-not-declare** rule, so the discriminating verdicts (`root-completeness`, `shared-object-observation`,
`merged-multiplicity`, `collapse-loss`) could be read from a source answer-label and pass **circularly** —
exactly the failure E9 already suffered. Two further medium issues: several `-boundary`/`-precondition`
relations are **fixture-authored constants** that pass tautologically and lack a method-class category; and
several **cross-dataset comparison relations** are ambiguous against the one-source-per-relation harness.

**Verdict: ACCEPT AFTER CHANGES.** Apply A1 (derive-not-declare, blocking), A2 (annotation classification),
A3 (cross-dataset mapping) before authoring fixtures; A4–A7 are minor. Detail and handoff checklist below.

## Gate coverage (plan-review gate → Acceptance location → status)

| Plan-review gate | Acceptance location | Status |
|---|---|---|
| G1 six NC identities, inner status 1 **and** marker | Global Gate 4 (l.39); per-E NC blocks (l.92, 119, 154, 176, 199, 229) | **pinned** |
| G2 E10 layer tags; non-empty collapse-loss | l.82–86 (SC/RC-conditional/Profile-derived relations); l.86 collapse-loss non-empty; l.75–78 required distinctions | **pinned** (see A4 residue) |
| G3 E11 under-specified-root ≠ broken-pruner; reproducibility relation; operation-only provenance loss | l.105 under-specified-root arm; l.126 "separate from NC, correct pruner still fails"; l.115 reproducibility-boundary; l.114 provenance-boundary | **pinned** (see A5, A7) |
| G4 E12 collision-free minting untested; same-tag ambiguity; tombstones in state; no concurrency/causality | l.132 precondition; l.133 ambiguity→diagnostic; l.134 no concurrency/causal/interleaving; l.139 tombstone in state; l.149–150 tag-precondition/tombstone-boundary | **pinned** |
| G5 E13 narrow scoped invariant; structural-only | l.163–165 scoped invariant; l.172 claim-boundary not-tested; Method-class l.32 | **pinned** |
| G6 E14 assumed-by-construction; NC only falsifiable | l.185–187 assumption; l.195 constructibility-boundary; l.32 | **pinned** |
| G7 E15 checkpoint-labels-only; transition-order vs wall-clock; qual-min vs max-retention; hand-derive r3 | l.211 labels-only arm; l.213 wall-clock excluded; l.222 transition-order-not-retained; l.225 retention-boundary; l.215–217 hand derivation | **pinned** |
| G8 Selection Exclusion for new secret bytes | Global Gate 8 (l.43); Selection Exclusion Gate (l.236–241) | **pinned** (see A6) |
| G9 101+3+7 regression; recount; pairs prepend; per-relation manifest | Global Gates 1–7 (l.36–42); Exit Evidence (l.269–273) | **pinned** |
| G10 independent expected-output derivation before fixtures | Global Gate 10 (l.45); Independent Expected-output Review Scope (l.243–252) | **pinned** |
| (implicit) derive-not-declare of discriminating verdicts | — | **MISSING → A1** |

Ten of ten explicit gates are concretely pinned. The single structural principle the plan review assumed
but did not itemize — E9's derive-not-declare — is absent, and it is load-bearing for four relations.

## Findings

### A1 / HIGH (blocking) / whole contract; esp. l.86, l.112, l.145–146, l.171 — no derive-not-declare rule

`root-completeness` (E11, l.112: complete=`true`/under-specified=`false`+missing kind),
`shared-object-observation` (E13, l.171: global=`shared`/scoped=`not-shared`), `merged-multiplicity`
(E12, l.146), and `collapse-loss` (E10, l.86) are the **discriminating verdicts** of the batch. The
contract never requires them to be **computed from structural signals**, nor forbids the source from
carrying the answer as an input label. This is precisely the E9 failure (source `case_id` = `complete`/
`partial`/`invalid` echoed by the evaluator), which E9 had to correct to opaque `case-a/b/c`. *Why it
matters:* a fixture that stores `root(id, complete_flag)`, `object(..., shared_flag)`, or a `lost` table
and `SELECT`s it back passes **circularly** — a green that proves nothing. *Minimal repair:* add a Global
Gate:

> Discriminating verdicts (`collapse-loss`, `root-completeness`, `shared-object-observation`,
> `merged-multiplicity`, `targeted-remove` active/inactive, `storage-only-replay` availability,
> `root-only-historical`/`checkpoint-labels-only` unavailability) MUST be **derived** by the evaluator from
> structural signals — dangling storage reference (E11), tenant-key scope (E13), content-key grouping
> (E10), occurrence-tag set + tombstones (E12), object-prune reachability (E14), presence/absence of
> pinned root vs retained transition (E15). No source table may supply the verdict label
> (`complete`/`shared`/`lost`/`unavailable`/count) as evaluator input. Annotation relations (A2) are
> exempt but are non-falsifiable.

### A2 / MEDIUM / l.20–30 (Method-class Contract); l.149–150, 172, 195, 225, 115, 150 — annotation relations untyped and tautological

Several relations are **fixture-authored constants** that the evaluator merely echoes: `tag-precondition`
(`collision-free minting = assumed-not-tested`, l.149), `tombstone-boundary` (l.150), `claim-boundary`
(`security = not-tested`, l.172), `constructibility-boundary` (`assumed-not-proven`, l.195),
`retention-boundary` (`H3 = qualitatively-forces-history & retention-cost-not-minimal`, l.225), and the
declarative parts of `reproducibility-boundary` (l.115). They pass tautologically (constant in, same
constant out) and are useful only as durable, version-controlled **scope annotations** — not as evidence.
The Method-class Contract has only Demonstration / Comparison / Falsifiable-NC; it has **no category** for
these. *Why it matters:* without a category and a label, a reader (or the Exit Audit) may count
`constructibility-boundary = assumed-not-proven` as an *observation*, or the independent-derivation scope
(l.251) may waste effort "independently deriving" a constant one simply asserts. *Minimal repair:* add a
fourth method class —

> Declared scope annotation: a constant row that records a limit or precondition. Non-falsifiable, not a
> Demonstration; MUST NOT be counted as GREEN evidence, and is excluded from independent-derivation-as-
> evidence.

— and tag each `-boundary`/`-precondition` relation as such. (Independent derivation, l.251, should then
target `storage-only-replay`/`logical-reference-replay`, not `constructibility-boundary`.)

### A3 / MEDIUM / l.40 (Gate 5) vs l.112, l.145, l.224 — cross-dataset comparison relations ambiguous against one-source harness

Gate 5 fixes one source per relation and separate sources for different datasets. But several relations
name **two or three datasets in one relation**: `root-completeness` (l.112: complete **and**
under-specified in one relation), `merged-occurrences`/`merged-multiplicity` (l.145–146: distinct-tag
**and** same-tag cases in one relation), and `retained-inputs` (l.224: root-only **and** labels-only
**and** history in one relation). A single evaluator over a single source cannot span genuinely separate
sources. Two are resolvable by putting the compared items **in one source** (both roots for
`root-completeness`; both facts P/Q for `merged-*`); `retained-inputs` spanning three history *models* is
either an **impossible** single-source computation or a **declarative annotation** (A2). *Why it matters:*
left unstated, an implementer faces an impossible manifest row or silently makes it a stored constant
(circular, A1). *Minimal repair:* for each cross-dataset relation, state the arm→source mapping: (i)
`root-completeness` and `merged-occurrences`/`merged-multiplicity` are computed from a **single source
containing all compared items**; (ii) `retained-inputs` is reclassified as a **Declared scope annotation**
(A2), not a computed relation; (iii) the three E15 as-of results (`root-only-historical`,
`checkpoint-labels-only`, `history-replayed-state`) stay **three relations over three sources**.

### A4 / LOW-MEDIUM / l.78, l.85 — E10 intent still readable as an association-intrinsic derived column

`profile-interpretation` carries `Literal/Ref intent` tagged `layer=Profile-derived` (l.85). If the source
stores an `intent` column on the association and the evaluator reads it, intent is being modeled as stored
association state, contradicting E2/E3 (intent is a **Profile interpretation of context**, not intrinsic).
The layer tag mitigates but does not preclude the smuggle. *Minimal repair:* add a note (as my plan-review
F-E10a required): the E10 fixture stores an intent label as a **modeling convenience**; it is a Profile
output, not an association-intrinsic column, and E10 does not adopt an intent column into Core or into
`[RC]` state. (Ideally the intent is derived by a small Profile-style rule over the same bytes + a
declared context, mirroring E2, rather than stored — but a labeled convenience is acceptable if named.)

### A5 / LOW-MEDIUM / l.86, l.115, l.224 — under-specified relation schemas

Row shape is unpinned for `collapse-loss` (l.86: what is a row — `(distinction-kind, collapsed-example)`?),
`reproducibility-boundary` (l.115: `(repro-kind, status, condition)`?), and `retained-inputs` (l.224).
*Why it matters:* an unpinned column shape makes the expected TSV non-derivable-in-advance and invites
reverse-derivation from evaluator output (circular on the expected side, undercutting Gate 10). *Minimal
repair:* pin the column tuple and the meaning of a row for each, in the Independent Expected-output Review
Scope (l.243–252).

### A6 / LOW / l.236–241 — Selection Exclusion injection self-test left unresolved

The static literal scan (l.240: no secret/`sentinel:unselected` bytes in any expected TSV) is **adequate**
for the narrow E4-style invariant. But l.241 defers whether a dedicated **injection** self-test exists
("実装時に必要性をreviewerが再判定する"), leaving an open gate. *Minimal repair:* decide now — the static
scan satisfies the narrow invariant; an injection self-test is **optional** and, if built, must carry a
**distinct** marker (e.g., `e-selection-exclusion-e1x`) and MUST NOT reuse `e13-negative-cross-tenant-dedup`.
State this rather than deferring.

### A7 / LOW / l.101–106 — E11 has no "Required source distinctions" clause

E10 pins required source distinctions (l.75–78); E11 does not, yet its `provenance-boundary` (l.114) and
`pruned-history` arm (l.106) require the source to carry **at least one operation-only provenance field**
(actor/time) so its loss is observable, and at least one **shared content object** across a pinned and an
unpinned root so the under-specified/prune interaction is real. *Minimal repair:* add an E11 "Required
source distinctions": ≥1 operation-only provenance field; ≥1 content object shared between a pinned root
and `r2`/under-specified root; ≥1 `Ref` requiring a Profile bundle in the closure (so an omitted bundle
makes the root under-specified).

## Contradictions / ambiguous / circular / impossible — consolidated

- **Circular gate:** A1 (missing derive-not-declare) is the one that can produce a circular green; A3(iii)
  `retained-inputs` and the A2 annotation relations are tautological-by-design and must be *labeled* so,
  not *counted*.
- **Ambiguous expected relations:** A3 (cross-dataset), A5 (row schemas), A4 (intent layer).
- **Impossible harness requirement:** none absolute; A3’s `retained-inputs`-in-one-relation is impossible
  *as a computed relation over three sources* and must be reclassified, not attempted.
- **No contradictions found** between Acceptance gates and the plan, or internally, beyond the above. Gate
  4’s status-1-**and**-marker correctly excludes SQL-error status 2; marker strings match the harness’s
  `not ok <label> (output mismatch)` format; the 101/3/7 counts are internally consistent (E1–E9 subset
  stays 101 while the total grows). Rejectable Batch Conclusions (l.254–265) and Exit Evidence
  (l.267–276) fully mirror the plan-review batch-level overclaims and countersign structure.

## Verdict

**ACCEPT AFTER CHANGES.** The contract concretely pins all ten explicit Required Acceptance Gates and every
blocking plan-review finding, grades the weak experiments honestly, and carries a faithful layer boundary,
NC-identity set, Selection Exclusion, regression, and rejectable-overclaim list. It is **not REJECT**: no
gate is unrepairable and no experiment is forced to pass without observing its point once A1 is added. It
is **not yet ACCEPT**: without A1 the four discriminating relations can pass circularly (the E9 failure),
A2’s untyped annotation relations can be mistaken for evidence, and A3’s cross-dataset relations are
ambiguous or impossible as written.

Blocking before fixtures: **A1** (derive-not-declare Global Gate) and **A3** (arm→source mapping /
`retained-inputs` reclassification). Strongly recommended: **A2** (annotation method class). Minor: A4–A7.
Apply as timestamped Corrections to the Acceptance (it is still pre-lock, l.15), then re-lock to
append-only.

## Fixture-authoring handoff checklist (author fixtures only after A1/A3 land)

Do **not** author fixtures or expected outputs from this file; this is the contract the implementer must
satisfy.

- [ ] **Global — derive-not-declare (A1):** no source table carries `complete`/`shared`/`lost`/multiplicity/
  `unavailable` as an evaluator input; every discriminating verdict is computed from a structural signal.
- [ ] **Global — manifest:** 4-column rows, one source + one evaluator per relation; explicit `ORDER BY`;
  `LC_ALL=C`; no `rowid`/insertion order; no source redefines `pairs`.
- [ ] **Global — self-tests:** six new markers exactly `e10-negative-association-collapse`,
  `e11-negative-prune-pinned-object`, `e12-negative-content-key-merge`, `e13-negative-cross-tenant-dedup`,
  `e14-negative-storage-id-as-logical-id`, `e15-negative-current-for-unpinned`; each outer green **iff**
  inner exit `1` **and** marker matched (reject status 2 / arbitrary diff).
- [ ] **E10:** sources per l.75–78; relations `content-objects`(1), `semantic-associations`[SC],
  `conditional-metadata`[RC-conditional], `profile-interpretation`[Profile-derived, intent as labeled
  convenience per A4], `collapse-loss`(non-empty, pinned row schema per A5).
- [ ] **E11:** single source holding complete-root + under-specified-root (A3), plus a pruned source;
  operation-only provenance + shared content object + `Ref`-needing-bundle present (A7); relations
  `retained-objects`, `checkpoint-state`, `root-completeness`(computed), `lost-history`,
  `provenance-boundary`, `reproducibility-boundary`(schema per A5); under-specified arm is a Comparison,
  distinct from the prune-pinned NC.
- [ ] **E12:** branch state carries active tags **and** tombstones; operation table empty at merge input;
  one source holding both distinct-tag and same-tag facts (A3); relations `merged-occurrences`,
  `merged-multiplicity`(computed), `history-absence`, `targeted-remove`; annotations `tag-precondition`,
  `tombstone-boundary` labeled Declared scope annotation (A2).
- [ ] **E13:** scoped-arm invariant (no cross-boundary shared object label); secret bytes never emitted
  (opaque labels only); `shared-object-observation` computed from key scope (A1); `claim-boundary`
  annotation (A2); NC = scoped evaluator leaking a cross-tenant shared label.
- [ ] **E14:** stable logical label assumed by construction; relations `rotation-mapping`,
  `storage-only-replay`(computed unavailable after prune), `logical-reference-replay`, `byte-replay-boundary`;
  `constructibility-boundary` annotation (A2); NC = storage-ID-as-logical-ID.
- [ ] **E15:** three sources (root-only, checkpoint-labels-only, ordered-history); `root-only-historical`
  and `checkpoint-labels-only` computed unavailable; `history-replayed-state` = **hand-derived** `r3` fold
  of `t1..t3` recorded in the expected-output review before running (l.215–217); `retained-inputs`
  reclassified as annotation (A3/A2); `retention-boundary` annotation (A2); NC = current/nearest for
  unpinned.
- [ ] **Selection Exclusion:** literal scan that no secret/`sentinel:unselected` bytes appear in any
  E10–E15 expected TSV; injection self-test optional with a distinct marker (A6).
- [ ] **Regression:** one `run-experiments.sh` runs E1–E15; independent `awk` recount of E1–E9 subset = 101;
  legacy `verify.sh` = 3; 7 existing self-tests green; record total + per-E row counts.
- [ ] **Expected-output independence:** ≥1 computed relation per E derived from PLAN/Acceptance and fixed in
  `e10-e15-expected-output-review.md` before any evaluator runs; annotations excluded from that scope (A2).

## References

- [ACCEPTANCE-E10-E15.md](../ACCEPTANCE-E10-E15.md)
- [PLAN-E10-E15.md](../PLAN-E10-E15.md)
- [E10–E15 Plan Review](e10-e15-plan-review.md) — Required Acceptance Gates
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md) — derive-not-declare precedent (Correction 1; E9)
- [E6–E9 Results Ledger](../RESULTS-E6-E9.md) — E9 declared-label Correction
- [Content-addressed State and History Evaluation](content-addressed-state-and-history-evaluation.md) — layer classification, occurrence-tag vs history, H1–H3
- [Operation, History, and the ID/Identity Terminology](operation-history-design-evaluation.md)
- [Licium Minimal Data Model](../../docs/licium-minimal-data-model.md) — §2, §7, §22

---

## Re-review 1 — 2026-07-16T04:08:00+09:00 — after Acceptance Correction 1

Scope: re-audit of `ACCEPTANCE-E10-E15.md` **Correction 1** (`2026-07-16T04:02:00+09:00`, l.278–388),
which responds to the first review's `ACCEPT AFTER CHANGES`. The first review (above) is preserved
unchanged. This section checks A1–A7 + the E15 exact hand-fold, records one new finding in the pinned E15
example, and issues a final verdict. Authoritative file; not a terminal-only verdict.

### A1–A7 resolution

| # | First-review issue | Correction 1 location | Resolved? |
|---|---|---|---|
| A1 | derive-not-declare missing (HIGH, blocking) | "Global derive-not-declare gate" l.291–315: names each discriminating verdict and its structural-signal derivation; source carries no `complete`/`shared`/`lost`/`unavailable`/multiplicity/status label; opaque case IDs | **RESOLVED** |
| A2 | annotation relations untyped / tautological | "Fourth method class: Declared scope annotation" l.282–289: names the six annotation relations; non-falsifiable; not GREEN evidence; excluded from independent derivation; Exit Audit must not cite as observation | **RESOLVED** |
| A3 | cross-dataset relations ambiguous / impossible | "Cross-arm source mapping" l.317–324: single-source for E10/E11 root-completeness/E12/E13/E14; E15 three separate sources; **`retained-inputs` reclassified to Declared scope annotation** (the impossible computed relation removed) | **RESOLVED** |
| A4 | E10 intent readable as intrinsic column | "E10 intent-layer clarification" l.353–355: intent is a Profile-interpretation-mimicking convenience, not association-intrinsic/Core/[RC]; prefer deriving Literal/Ref from bytes+context; output marked `Profile-derived` | **RESOLVED** |
| A5 | under-specified row schemas | "Pinned row schemas" l.326–349: `collapse-loss`, `reproducibility-boundary`, `provenance-boundary`, and the annotation relations all get explicit column tuples; computed detail rows deferred to the expected-output review | **RESOLVED** |
| A6 | Selection Exclusion injection self-test deferred | "Selection Exclusion decision" l.364–366: static literal scan is the mandatory narrow gate; injection self-test optional, **not** an acceptance condition for the six NCs; must not reuse the E13 marker | **RESOLVED** |
| A7 | E11 no required source distinctions | "E11 required source distinctions" l.357–362: ≥1 operation-only provenance field; ≥1 shared content object across pinned/under-specified roots; ≥1 `Ref` needing a Profile bundle omitted only by the under-specified root; NC ≠ under-specified Comparison | **RESOLVED** |

All seven are resolved concretely and, for A1/A3, essentially verbatim to the proposed repairs. The
derive-not-declare gate correctly draws the boundary between legitimate **[RC] state input** (occurrence
tags, tombstones, declared root edges, tenant/object mappings) and forbidden **answer labels** (the
verdicts), which was the load-bearing gap.

### E15 exact hand-fold check (task item)

Correction 1 l.368–384 pins the transitions and the hand-derived `r3`:

```text
r0:{}  t1 add x:a→r1{x:a}  t2 add x:b→r2{x:a,x:b}  t3 remove x:a→r3{x:b}  t4 add x:c→r4{x:b,x:c}
pinned r0,r2,r4 ; requested r3 ; hand-derived r3 = x:b
```

The fold is arithmetically correct (`r3 = r2 − {x:a} = {x:b}`), Set-semantic (no occurrence tags imported
from E12 — appropriate), and the derive-not-declare instruction (l.384: `r3`/availability/expected pair not
stored as source labels) is present. **But the chosen values make the `checkpoint-labels-only` arm
non-discriminating** — see R1.

### New findings in Correction 1

**R1 / MEDIUM (blocking for lock) / l.372–381 — the pinned E15 example lets pinned states recover `r3`, defeating the `checkpoint-labels-only` arm.**
With `r2 = {x:a, x:b}` and `r4 = {x:b, x:c}`, the requested intermediate `r3 = {x:b}` **equals**
`r2 ∩ r4` (and also `r2 − (r2 ∖ r4)`). So the pinned bracketing root *states* already determine `r3`: an
objector can reconstruct `r3` from labels-only by intersection, with no transitions. The
`checkpoint-labels-only` arm — added expressly (first review A5/F-E15a) to show that pinned root
labels/states are **insufficient** and that *transition order* is the minimum sufficient information — then
returns `r3 unavailable transition-order-not-retained` only because the evaluator does not attempt
interpolation, not because the information is absent. That weakens the arm from an information-theoretic
demonstration to an evaluator-fiat one, and undercuts the `retention-boundary` claim
`H3 = qualitatively-forces-history`. *Why it matters:* it re-opens exactly the objection the arm exists to
close ("you just didn't try intersecting the pins"), on a value the contract now pins. *Minimal repair
(blocking):* choose an unpinned state that is **not** a function of the pinned bracketing roots — concretely
a **transient** present only at `r3` (added and removed strictly between two consecutive pinned roots).
E.g.:

```text
r0:{}  t1 add x:a→r1{x:a}  t2 add x:b→r2{x:a,x:b}(pinned)
t3 add x:d→r3{x:a,x:b,x:d}(requested, unpinned)  t4 remove x:d→r4{x:a,x:b}(pinned)  [t5 add x:c→r5{x:a,x:b,x:c}(pinned)]
```

Here `x:d ∈ r3` but `x:d ∉ r2` and `x:d ∉ r4` (nor any pinned root), so no state-only combination of pinned
roots yields `r3`; only the retained ordered transitions (`t1..t3`) fold to `r3`. Record the exact fold in
the expected-output review. This is a one-line change to the pinned transitions in a Correction 2.

**R2 / LOW (non-blocking) / l.332–333 — `reproducibility-boundary` byte row is partly declarative.**
`reproducibility_kind=byte, status=?, condition=needs-encoding+object-pin` cannot be *computed* as a
success/failure without real bytes or encoding (Gate 9 forbids real hash/bytes). Its semantic-repro and
history-repro rows are computable (from the pruned closure); the **byte** row is closer to a Declared scope
annotation. *Minimal repair:* either mark the byte row of `reproducibility-boundary` as a Declared scope
annotation (A2 class), or compute its `status` strictly from an object-pin **presence** relation
(`available` iff the exact object is pinned, else `unavailable`) so it is derived, not asserted.

### Verdict

**ACCEPT AFTER CHANGES.** Correction 1 resolves all of A1–A7 concretely, and the derive-not-declare gate,
Declared-scope-annotation class, arm→source mapping, pinned row schemas, E10 intent clarification, E11
source distinctions, and Selection Exclusion decision are each sound. The contract is one narrow change
away from ACCEPT: **R1** — the pinned E15 hand-fold must be replaced so the requested unpinned state is not
recoverable from the pinned bracketing roots (add a transient present only at `r3`). R2 is a low,
non-blocking clarification. Because the contract *pins* the weak E15 example and its Lock transition
(l.386–388) ties append-only lock to a re-review `ACCEPT`, R1 must land as a Correction 2 before the lock;
it does not require re-opening A1–A7.

### Path to ACCEPT — the exact minimum the independent expected-output review must pin (once R1 lands)

After Correction 2 fixes R1, the expected-output review must pin, before any fixture runs, the following
**computed** relations (Declared scope annotations are excluded per A2 and need no independent derivation):

- **E10** — `content-objects`: exactly one object row for the shared bytes. `collapse-loss`
  (`distinction_kind, content_label, input_count, content_only_count`): one row each for `id`, `source`,
  `occurrence`, `intent`, every row with `input_count > content_only_count`.
- **E11** — `root-completeness`: `complete-root = true` (no missing kind), `under-specified-root = false`
  with the exact missing kind (the omitted Profile bundle). `provenance-boundary`: association-carried
  provenance `retained`, operation-only actor/time `lost`. `reproducibility-boundary`: `semantic = available`,
  `history = unavailable`, `byte = available-iff-pinned` (per R2). `lost-history`: the unpinned root and
  transitions `unavailable`.
- **E12** — `merged-multiplicity`: distinct-tag case `= 2`, intentional-same-tag case `= 1`.
  `targeted-remove`: removed tag `inactive`/tombstoned, surviving tag `active`. `history-absence`: retained
  operations `= 0`.
- **E13** — `shared-object-observation`: `global = shared`, `scoped = not-shared`, derived from
  `COUNT(DISTINCT object_id)` per domain; **no secret bytes in any row** (opaque object labels only).
- **E14** — `storage-only-replay`: `unavailable` after old-object prune. `logical-reference-replay`:
  `available` via logical mapping. `byte-replay-boundary`: v1 exact bytes `unavailable` without an old-object
  pin.
- **E15** (with R1's transient) — the verbatim fold `t1..t3 → r3` and its exact `r3` contents;
  `root-only-historical` and `checkpoint-labels-only` both `r3 unavailable` with their distinct reasons
  (`unpinned-state-and-history-not-retained`; `transition-order-not-retained`), now robust because `r3` is
  not recoverable from the pinned roots; `history-replayed-state = r3`.
- **All six negative controls** — exact marker strings and the requirement that each outer self-test is
  green **iff** inner runner exit `1` **and** the marker matched (SQL-error status `2` and arbitrary diffs
  rejected).

Once these are fixed and R1 is corrected, the contract is ACCEPT and may take the append-only lock; fixture
authoring may then begin.

---

## Re-review 2 — 2026-07-16T04:16:00+09:00 — after Acceptance Correction 2

Scope: **Correction 2 only** (`2026-07-16T04:12:00+09:00`, l.390–418), which adopts Re-review 1's R1 and
R2. Re-review 1 and the first review above are preserved. A1–A7 were already RESOLVED in Correction 1 and
are not re-opened. This section verifies R1 and R2 and issues the final verdict.

### R1 — E15 transient not reconstructible from pinned roots

Correction 2 replaces the E15 fold with (l.394–405):

```text
r0:{}  t1 add x:a→r1{x:a}  t2 add x:b→r2{x:a,x:b}(pinned)
t3 add x:d→r3{x:a,x:b,x:d}(requested, unpinned)  t4 remove x:d→r4{x:a,x:b}(pinned)  t5 add x:c→r5{x:a,x:b,x:c}(pinned/current)
pinned: r0,r2,r4,r5 ; requested r3 ; hand-derived r3 = {x:a,x:b,x:d}
```

- **Non-reconstructibility (verified).** `x:d ∈ r3` and `x:d ∉ r0,r2,r4,r5` — it is present in **no** pinned
  root. Any set operation (∩, ∪, ∖, any composition) over sets none of which contain `x:d` cannot yield a
  set containing `x:d`. Concretely `r2∩r4 = {x:a,x:b}`, `r2∪r4 = {x:a,x:b}`, `r2∩r5 = r4∩r5 = {x:a,x:b}`,
  `r2∪r5 = {x:a,x:b,x:c}` — none equals `r3`. So `r3` is provably **not a function of the pinned root
  states**. R1's objection ("intersect the pins") is closed. ✓
- **Fold correctness (verified).** `{} →+x:a {x:a} →+x:b {x:a,x:b} →+x:d {x:a,x:b,x:d}` = hand-derived `r3`.
  ✓ The removed value `x:d` (t4) makes `r2 = r4 = {x:a,x:b}` — a clean transient; that two pinned roots share
  a View while the unpinned `r3` between them differs is exactly the point and also re-affirms E7 (View
  equality ≠ snapshot identity). ✓
- **Information-theoretic, not evaluator-fiat (verified).** Correction 2 (l.407) states the root-only and
  checkpoint-labels-only datasets retain **no** `x:d` bytes/association/answer-label; only ordered-history
  holds `t3`/`t4`. So `r3` is unavailable to labels-only because the information is **absent**, not because
  the evaluator declines to interpolate — the derive-not-declare-compliant, discriminating form the
  `checkpoint-labels-only` arm was added to provide. The scope disclaimer (l.407: does not prove arbitrary
  history compaction in general; fixes this fixture's information difference) is correct and matches the
  qualitative-minimum framing. ✓

### R2 — reproducibility-boundary byte row now derived

Correction 2 (l.409–416) makes the byte row derived from exact-object-and-encoding **pin presence**, with
both cases in the fixture:

```text
byte  available    exact-object-and-encoding-pinned
byte  unavailable  exact-object-or-encoding-not-pinned
```

This removes the declarative constant: `status` is computed from a pin-presence relation (available iff the
exact object **and** encoding-version are pinned), and it explicitly does not verify real canonicalization/
hash correctness (Gate 9 preserved). This matches R2's minimal repair and is faithful to E11's byte-vs-
semantic prediction. ✓

### New issues

None. Correction 2 is a surgical replacement of the two flagged items; it introduces no new relation,
source label, or harness requirement, and does not disturb A1–A7 or the derive-not-declare gate. The old
E15 fixture is retained as an error record and explicitly excluded from fixture authoring (l.418).

### Final verdict

**ACCEPT.** All findings across both reviews are resolved: A1–A7 (Correction 1), R1 and R2 (Correction 2).
The contract now pins a discriminating, derive-not-declare-compliant, harness-feasible experiment set with
honest method-class grading and no circular, ambiguous, or impossible relation.

### Lock and authorization

- **Append-only lock: IN EFFECT.** Per the contract's Lock transition (l.386–388, reaffirmed l.418), this
  re-review's `ACCEPT` moves `ACCEPTANCE-E10-E15.md` to append-only. Further changes may only be timestamped
  Corrections; the body and Corrections 1–2 are frozen.
- **Authorized now: the independent expected-output review.** Proceed to author
  `e10-e15-expected-output-review.md`, pinning — **before any evaluator runs** — the exact computed relations
  listed in Re-review 1 ("Path to ACCEPT"), with the E15 rows using **Correction 2's** values: the verbatim
  `t1..t3` fold to `r3 = {x:a, x:b, x:d}`; `root-only-historical` and `checkpoint-labels-only` both
  `r3 unavailable` with their distinct reasons; `history-replayed-state = r3`; and the E11
  `reproducibility-boundary` byte rows per the pin-presence derivation above. Declared scope annotations are
  excluded from that derivation (A2).
- **NOT yet authorized: fixture authoring.** Fixtures, evaluators, self-tests, and manifests begin **only
  after** the expected-output review pins the computed relations independently (expected outputs are derived
  before fixtures, per the recording rule and Staged Workflow). Do not create fixtures or expected TSVs from
  this review.

This file is authoritative; the verdict is not a terminal-only statement.
