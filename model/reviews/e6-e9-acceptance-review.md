---
Type: REVIEW
Updated: 2026-07-16T02:13:39+09:00
Status: draft
Tags: licium, model, experiment, review, acceptance, e6, red-team, circularity
Description: ACCEPTANCE-E6-E9.mdへの独立red-team review。E6 SAME-SOURCE RED（active-count 2→0）に対するCodex反論を判定し、accept時のappend-only Correction textを固定する。
---

# E6–E9 Acceptance Contract Red-team Review

## Review Record Metadata

- Reviewer: Claude Opus 4.8 (1M context), model id `claude-opus-4-8[1m]`, independent Review role.
- Target: `model/ACCEPTANCE-E6-E9.md`（本reviewが対象とする working copy）。
- Reviewed working-copy state (jj, read-only, unchanged by this review):
  ```text
  Working copy  (@) : lnzvxmnw 3d2b0b7c (no description set)
  Parent commit (@-): utxkkqnv d093aa93 main main@origin
  Working copy changes:
    A model/ACCEPTANCE-E6-E9.md
    A model/PLAN-E6-E9.md
    M model/README.md
    A model/reviews/e6-e9-plan-review.md
  ```
- Mode: read-only. Only file created is this one. No PLAN/ACCEPTANCE/README edit, no stage/commit/push.
- This file is authoritative; terminal or pane output is not. The decision below is made on the PLAN's
  actual Question and method-class discipline, not by deferring to the objecting party.

## The Objection (Codex), restated precisely

The Acceptance contract pins, for E6:

```text
SAME-SOURCE RED (single concrete observable):
    source-a asserts x:y twice; the source-count model expresses retraction only as
    (id,value,source) with no per-occurrence handle, so a single retract clears the
    (pair,source) aggregate: active-count 2 -> 0, x:y disappears.
```

Codex objects:

1. `active-count 2 -> 0` is **not entailed** by a source-count model. A count model can naturally
   `decrement 2 -> 1` and preserve the `x:y` View without any occurrence identity.
2. Therefore `2 -> 0` demonstrates only a **deliberately bad algorithm**, not an information-capacity
   limit of the count representation.
3. The genuine discriminating observation should instead ask, after `retract(op-1)`, whether `op-1`
   is inactive and `op-2` active: a count-only model can report `count=1` but **cannot identify which
   assertion remains**, whereas an operation-target model can.

## Reasoning (against the PLAN Question and method-class discipline)

### The Acceptance defines RED positive outputs as Demonstrations — i.e., they must be entailed

`ACCEPTANCE-E6-E9.md` (Method-class Principle) states RED positive output is a `Demonstration`:
"採用したschema/query/解釈規則から構成的に必ず得られる限界." A Demonstration must therefore follow by
construction, for **any** algorithm over the candidate schema — not from selecting one bad algorithm.

### `2 -> 0` fails that entailment test

The candidate list in `PLAN-E6-E9.md` §E6 separates:
- candidate 1: two-column current-state table, **pair-wide `DELETE`** (keyed on `(id,value)` only);
- candidate 2: **`(ID, Value, source, active-count)`** aggregate.

`active-count 2 -> 0` is the behavior of a *pair-or-source-wide clear*, i.e. candidate-1-style erasure,
not a necessary property of candidate 2. Candidate 2 stores an integer count; a retract expressed as
"remove one assertion of `(x,y,source-a)`" decrements `2 -> 1`. Nothing in the count schema forces
erase-both. So `2 -> 0` is **algorithm-dependent**, which is exactly what a Demonstration may not be.
Pinning it makes the E6 SAME-SOURCE RED a strawman: it would "prove" that a badly-written retract loses
data, not that the count representation lacks a capacity.

### The PLAN's own prediction already says the opposite of `2 -> 0`

`PLAN-E6-E9.md` §E6 Predictions:

> source別countは異なるsource間の独立retractionを保てるが、同一sourceの二assertionを **個別に指定できない**。

"保てる" (can preserve) + "個別に指定できない" (cannot individually designate) is precisely Codex's
reading: the count model keeps the View (cross-source independence intact, `count` survives) but cannot
single out one of two same-source assertions. The PLAN does **not** predict erase-both. My `2 -> 0`
pin contradicts the plan's own entailed prediction and resolves the review's flagged disjunction
("両方を消すか、どちらを消したか表現できない") toward the **non-entailed** horn. The entailed horn is the
second one: cannot identify which remains.

### What E6's Question actually asks

§E6 Question: "一方だけのretractionを他方へ波及させず表現するには何が必要か。entry identityではなく
operation identityで十分な条件はどこまでか." The discriminating axis is **occurrence/operation identity**,
not View survival. The observable that isolates this axis is Codex's: after `retract(op-1)`, produce the
identity of the surviving active assertion. The count-only schema has no assertion-identity column, so —
**for any algorithm** — it cannot return `op-2`; it can only return `count=1`. That inability is entailed
by the schema's information content (missing column), satisfying the Demonstration discipline, and it is
the actual capacity limit E6 is chartered to expose.

### Consistency check against the CROSS-SOURCE RED (why that one is legitimately entailed)

The CROSS-SOURCE RED (pair-wide `DELETE` loses source-b) **is** entailed, because candidate 1 genuinely
has no `source` column — pair-wide `DELETE` cannot key on source under any algorithm. That is the same
"missing-column ⇒ capacity limit" shape I *should* have used for same-source. My error was applying
candidate-1-style erasure to candidate 2, which does have a count and can decrement. The corrected
same-source RED restores the consistent discipline: locate the missing column (here, assertion identity),
and show the relation that column is required to produce.

## Severity and Verdict

- **Severity: high.** Contract-level circularity/strawman in the single discriminating observable for
  E6's core Question. Left unfixed, E6 could "pass" while testing algorithm quality instead of
  representational capacity.
- **Verdict: OBJECTION ACCEPTED.** The `2 -> 0` observable must be superseded. Because
  `ACCEPTANCE-E6-E9.md` is append-only after creation, the fix is an append-only Correction, not an edit
  of the original text. The corrected observable is Codex's occurrence-identity query, hardened below to
  stay a clean Demonstration (fixed, diffable, non-gameable).

## Required append-only Correction for ACCEPTANCE-E6-E9.md

Append the following block verbatim to `ACCEPTANCE-E6-E9.md` (retain the original E6 SAME-SOURCE RED text
above it; do not edit it in place).

```markdown
## Correction 1 — 2026-07-16T02:13:39+09:00 — E6 SAME-SOURCE RED re-pin (supersedes)

Independent red-team review [reviews/e6-e9-acceptance-review.md] accepted a high-severity objection:
the previously pinned SAME-SOURCE RED "active-count 2 -> 0" is not entailed by the source-count model
(candidate 2). A count model naturally decrements 2 -> 1 and preserves the x:y View; erase-both is a
candidate-1-style behavior and algorithm-dependent, so it violated the Demonstration discipline and
contradicted PLAN §E6's own prediction ("countは…同一sourceの二assertionを個別に指定できない"). The
original SAME-SOURCE RED text above is retained but SUPERSEDED by the following.

SAME-SOURCE RED (re-pinned; occurrence-identity capacity, entailed by missing column):
    fixture: source-a asserts x:y twice (assert#1, assert#2); a retract targets assert#1.
    Two output relations are compared for BOTH the source-count model (candidate 2) and the
    operation-target model (candidate 4), using the same query intent:

    (a) same-source-active-count.tsv
        count-only  -> x  y  source-a  1
        op-target   -> x  y  source-a  1
        IDENTICAL. Demonstration: after retracting one assertion the View survives in both; the
        count is CORRECT (2 -> 1), so the count model is NOT wrong about the View. Count alone
        cannot distinguish the two models' capacity.

    (b) same-source-active-occurrence.tsv   (the discriminating relation)
        op-target   -> assert#2            (assert#1 inactive, assert#2 active)
        count-only  -> (empty)             (no assertion-identity column exists to select)
        RED = the count-only occurrence relation cannot produce assert#2 under any algorithm,
        because the (id,value,source,active-count) schema stores no per-assertion identity. This is
        the entailed information-capacity limit that E6's Question targets.

SAME-SOURCE GREEN (unchanged in intent):
    operation-target model returns same-source-active-occurrence.tsv = assert#2 and marks assert#1
    inactive; the View retains x:y.

Fixture constraint to keep (b) a clean, non-gameable Demonstration:
    the count-only fixture MUST NOT carry any per-operation ordering, timestamp, or sequence that
    would let the count evaluator reconstruct which assertion survived. The two same-source
    assertions must be symmetric in the count schema, so that any assert-id the count evaluator
    emitted would be a fabrication, not a derivation. The faithful count-only output for relation
    (b) is empty.

Amends Exit-level requirement 6: replace "SAME-SOURCE RED（active-count 2→0 の pinned observable）"
with "SAME-SOURCE RED（same-source-active-occurrence.tsv: op-target=assert#2, count-only=empty; かつ
same-source-active-count.tsv が両model=1 で一致）".

Amends E6 Rejectable overclaims: remove "SAME-SOURCE REDのdecrement変種を『independent retraction可能』
の証拠として使う" (the decrement-to-1 + correct View is now the honest baseline, not a rejectable trick).
Add instead:
    - count=1（View survival）を同一source内 independent retraction の"capacity"充足の証拠と記す
      （View survivalとoccurrence identificationを混同）。
    - count-only evaluator が assert#2 を出力する（識別できないはずの occurrence を fabricate する）
      fixtureをGREENとして受け入れる。

Amends E6 Expected-output independent-check scope: reviewer independently checks CROSS-SOURCE RED
(x:y absent) and the re-pinned same-source-active-occurrence.tsv (op-target=assert#2 vs count-only=empty).

Amends Implementation handoff checklist E6 item: expected TSVs are the two relations
same-source-active-count.tsv (both models = 1) and same-source-active-occurrence.tsv
(op-target=assert#2, count-only=empty), NOT an active-count 2->0 output.
```

## Required PLAN clarification (implementer applies to PLAN Review-driven Revision Record)

I do not edit the PLAN. The implementer should append the following to
`PLAN-E6-E9.md` §Review-driven Revision Record so the plan text stops carrying the non-entailed horn.

```markdown
### 2026-07-16T02:13:39+09:00 — E6 SAME-SOURCE RED disjunction resolved (post-Acceptance red-team)

Acceptance red-team [reviews/e6-e9-acceptance-review.md] resolved the SAME-SOURCE RED disjunction
("両方を消すか、どちらを消したか表現できない") toward the entailed second horn only. The first horn
(count model erases both / active-count 2 -> 0) is NOT entailed by candidate 2 and is withdrawn as a
RED observable; it would test algorithm quality, not representational capacity. The pinned RED is now the
occurrence-identity relation: count-only returns count=1 (View correct) but cannot name the surviving
assertion, while the operation-target model returns assert#2. See ACCEPTANCE-E6-E9.md Correction 1.
```

## Scan for other contract-level circularity introduced while pinning

I re-checked every pinned RED/GREEN/negative control in `ACCEPTANCE-E6-E9.md` against the entailment test
(does the RED/GREEN follow by construction for any algorithm over the stated schema, and does no output
merely echo an input?). Findings:

- **E6 CROSS-SOURCE RED** — entailed. Candidate 1 has no `source` column; pair-wide `DELETE` cannot
  preserve source-b under any algorithm. Not circular. (This is the correct shape the same-source RED
  now matches.)
- **E6 CROSS-SOURCE / FINAL / SAME-SOURCE GREEN** — constructive demonstrations over the operation-target
  schema, correctly labeled; falsifiable teeth are the `e6-negative-pair-wide` control. Not circular.
- **E7 RED / GREEN / SEPARATION** — RED (current-state-only cannot recover c1) is entailed by absence of
  history in the schema. GREEN fold is a labeled constructive demonstration. SEPARATION guards the E1
  branch via the explicit `Set-collapse` parameter, so View-equality is not smuggled. Not circular.
- **E8 RED / GREEN / CONTENT-SUBSTITUTION** — RED (identity-only/latest drifts to v2) is entailed given
  latest=v2 and is a genuine risky prediction. CONTENT-SUBSTITUTION: a label-only evaluator reads only the
  unchanged identity/version, so its output is unchanged by construction; content-aware differs. Entailed,
  not an echo of a declared answer. Not circular.
- **E9 RED / GREEN / negative control** — safe **only because** the derive-not-declare rule holds:
  `status` is computed from E3 dangling/cutoff and E8 resolution signals, and the three fixtures differ in
  those actual signals, so distinct status is entailed by the signal differences, not by a declared label.
  The `e9-negative-partial-as-complete` control breaks the derivation. No circularity, contingent on
  Exit requirement 9 being enforced (already Exit-level).

No contract-level circularity found other than the E6 SAME-SOURCE RED addressed above.

## Final verdict

**要修正** for `ACCEPTANCE-E6-E9.md` as written: the E6 SAME-SOURCE RED must be superseded by Correction 1
before any E6 fixture is authored.

Smallest condition that changes 要修正 → 妥当: append Correction 1 (above) to `ACCEPTANCE-E6-E9.md`,
re-pinning the SAME-SOURCE RED to `same-source-active-occurrence.tsv` (op-target=assert#2,
count-only=empty) with `same-source-active-count.tsv` equal (=1) for both models, and add the fixture
constraint forbidding any ordering column that would let the count evaluator fabricate an occurrence
identity. No other pinned observation requires change. The PLAN clarification is recommended in the same
step so the plan text no longer carries the withdrawn horn.

## References

- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [E6–E9 Plan Review](e6-e9-plan-review.md)
- [Cheap Semantic Experiments E6–E9](../PLAN-E6-E9.md)

## Re-evaluation — 2026-07-16T02:17:56+09:00 — Correction 1 and PLAN clarification applied

Scope: re-read only the appended `Correction 1` in `ACCEPTANCE-E6-E9.md` (lines 348–405) and the
appended PLAN clarification in `PLAN-E6-E9.md` §Review-driven Revision Record — Continued (lines
642–650). Checked faithfulness to this review's required text and non-alteration of prior text. No file
other than this review record was modified; no stage/commit/push.

### Faithfulness of ACCEPTANCE Correction 1

Every required amendment element is present and faithful:

| Required element (this review) | Applied in Correction 1 | Result |
|---|---|---|
| Header + supersede framing, high-severity, 2→0 not entailed, contradicts PLAN prediction, original retained | lines 348–355 | faithful |
| Relation (a) same-source-active-count.tsv: count-only = op-target = `1`, View survives, count correct 2→1, count NOT wrong about View | lines 363–368 | faithful |
| Relation (b) same-source-active-occurrence.tsv: op-target=assert#2, count-only=(empty), RED = cannot produce assert#2 under any algorithm (no identity column) | lines 370–375 | faithful |
| SAME-SOURCE GREEN unchanged in intent (op-target=assert#2, assert#1 inactive) | lines 377–379 | faithful |
| Fixture constraint: no per-op ordering/timestamp; symmetric; fabrication≠derivation; count-only output empty | lines 381–386 | faithful |
| Amend Exit req 6 wording | lines 389–391 | faithful |
| Amend E6 rejectable overclaims (drop decrement-rejection; add conflation + fabrication bullets) | lines 393–397 | faithful |
| Amend independent-check scope | lines 399–401 | faithful |
| Amend handoff checklist E6 (two relations, not 2→0) | lines 403–405 | faithful |

Two places where the implementer improved on my literal instruction without deviating in substance,
both correct under append-only:

- I wrote "remove the decrement-variant rejection." Deleting the original bullet (line 109) would
  violate append-only. The Correction instead declares it **superseded** (lines 393–394) and leaves
  line 109 intact. This is the correct append-only realization of the intent.
- The Exit req 6 / rejectable-overclaims / checklist amendments are stated as prose in the Correction
  rather than edits to the original lines (74–82, 109, Exit list, checklist), which are preserved.
  This is exactly the append-only behavior this review asked for.

### Non-alteration of prior text

Confirmed: the original `SAME-SOURCE RED` block (lines 74–82, `active-count 2 -> 0`) and the original E6
rejectable-overclaim bullet (line 109) remain unchanged; Correction 1 is appended after the References
section. No prior line was edited or deleted.

### Faithfulness of PLAN clarification

`PLAN-E6-E9.md` lines 642–650 carry the required entry: disjunction resolved to the entailed second horn
only; first horn (erase-both / 2→0) declared not entailed by candidate 2 and withdrawn as a RED
observable; pinned RED is the occurrence-identity relation (count-only count=1 View-correct but cannot
name the survivor; op-target=assert#2); cross-links Correction 1. Faithful. Prior Revision-Record entries
(transport correction, re-evaluation) are intact; the new entry is under a "— Continued" heading appended
after References.

### Mismatches

None found (no issue-format entries required).

### Low, non-blocking observations (not mismatches, no correction required)

- Both appends land after their document's References section (append-only artifact), leaving References
  mid-document in each file. Content-faithful; cosmetic only.
- Because Exit req 6 is amended by prose in Correction 1 rather than in place, `EXIT-AUDIT-E6-E9.md` and
  any reader must read Exit req 6 together with Correction 1 to get the current requirement. Inherent to
  append-only; flagged so the future Exit Audit reconciles them.

### Verdict

**妥当.** Correction 1 and the PLAN clarification faithfully resolve this authoritative acceptance review
(the high-severity E6 SAME-SOURCE RED re-pin) without altering prior text, and introduce no new
circularity.

Smallest remaining condition: none against the contract. The only forward condition is downstream —
when E6 fixtures are authored they must implement the re-pinned occurrence relations
(`same-source-active-occurrence.tsv`: op-target=assert#2, count-only=empty; `same-source-active-count.tsv`
= 1 for both) under the no-ordering fixture constraint, not the superseded `2 -> 0` output, and the Exit
Audit must check Exit req 6 as amended by Correction 1.
