---
Type: REVIEW
Updated: 2026-07-16T02:23:06+09:00
Status: draft
Tags: licium, model, experiment, review, expected-output, prediction, e6, e7, e8, e9
Description: fixture実装前に、PLAN-E6-E9.mdとACCEPTANCE-E6-E9.md（Correction 1含む）から独立に導いたE6–E9のexpected-output matrix。後の独立比較用のdurable prediction record。
---

# E6–E9 Independent Expected-output Review

## Provenance and Intent

- Author role: independent prediction author (Staged Workflow step 6 の分離担当).
- **These expected outputs were derived PRE-EXECUTION**, before any `model/experiments/e6..e9/`
  fixture, evaluator, or self-test exists, from `PLAN-E6-E9.md` predictions and
  `ACCEPTANCE-E6-E9.md` invariants including `Correction 1` (E6 SAME-SOURCE RED re-pin).
- No E6–E9 evaluator was run. No file other than this review record was created or modified.
- Purpose: later, the implementation role's `expected-*.tsv` and observed outputs are diffed against
  this record. Divergence between an implementer expected file and this pre-execution prediction is a
  circularity signal (expected reverse-derived from evaluator output), to be recorded as RED per
  `Expected-output Authorship`.

### Notation

- `∅` = zero rows (empty relation).
- Rows are shown as `col | col`; actual harness output is TAB-separated (`sqlite3 -noheader -tabs`,
  `LC_ALL=C`). **Column order and the `ORDER BY` sort key are fixture-defined**; this record pins the
  row-SET and semantic content, not byte order, except where an equality/identity invariant is the point
  (then byte-identity is asserted after the fixture fixes column order + sort key). See Flags §.
- Fixture value names (`x`, `y`, `op-1`, `assert#1`, `start`, `middle`, `target`, `sensitive-value`)
  are taken verbatim from PLAN/ACCEPTANCE; E9 selected-pair bytes are not given by PLAN (Flag F1).

---

## E6 — Independent Assertion and Retraction

### Fixture A (cross-source), ops from PLAN §E6: op-1..op-5, pair `x:y`, sources a/b

`op-1 a assert x:y` · `op-2 b assert x:y` · `op-3 a retract op-1` · `op-4 b retract op-2` · `op-5 a assert x:y`

Checkpoint **after op-3** (a-retraction applied, b still active):

| model | relation | expected |
|---|---|---|
| pair-wide DELETE (cand.1) | `view(id,value)` | `∅` ← **CROSS-SOURCE RED** (no source column ⇒ b lost) |
| operation-target (cand.4) | `view(id,value)` | `x \| y` ← **CROSS-SOURCE GREEN** |
| operation-target | `active-assertions(op)` | `op-2` |

Checkpoint **after op-4** (both retracted):

| model | relation | expected |
|---|---|---|
| operation-target | `view` | `∅` ← **FINAL GREEN** |
| operation-target | `active-assertions` | `∅` |

### Fixture B (same-source), per Correction 1: `assert#1`,`assert#2` both active, retract `assert#1`

| relation | count-only (cand.2) | operation-target (cand.4) |
|---|---|---|
| `same-source-active-count(id,value,source,count)` | `x \| y \| source-a \| 1` | `x \| y \| source-a \| 1` |
| `same-source-active-occurrence(occurrence-id)` | `∅` | `assert#2` |

- Relation (a) is **IDENTICAL** across both models: after retracting one of two, count is CORRECT
  (`2 -> 1`); the View survives; the count model is **not** wrong about the View.
- Relation (b) is the **SAME-SOURCE RED discriminator**: count-only yields `∅` (no assertion-identity
  column exists to select `assert#2`); operation-target yields `assert#2`. This is the entailed
  capacity limit, not an algorithm artifact.

### Special attention — E6 `count=1` versus occurrence identity

The two facts must be read separately and both hold simultaneously:

1. `same-source-active-count` = `1` for **both** models ⇒ View survival and cross-source independence are
   preserved by the count model. Predicting `2 -> 0` here would be WRONG (that was the withdrawn horn).
2. `same-source-active-occurrence` = `∅` for count-only vs `assert#2` for operation-target ⇒ only the
   occurrence/operation-target model can name which assertion survived.

Independent GREEN acceptance requires BOTH: (1) count identical at `1`, AND (2) occurrence relation
differs (`assert#2` vs `∅`). An implementer output where count-only emits `assert#2` in relation (b) is
a fabrication and must be RED (see Flag F3).

### E6 negative-control failure identity

| self-test | inner status | required marker | corrupted vs expected |
|---|---|---|---|
| `self-test-e6-independent-retraction.sh` | `1` | `not ok e6-negative-pair-wide (output mismatch)` | pair-wide removal injected into operation-target GREEN ⇒ `view=∅` vs GREEN `x\|y` |

---

## E7 — Operation, View, and Snapshot

### Operation-target checkpoints (active-assertion granularity is the discriminating relation)

| checkpoint | `active-assertions(op)` | `pair-view(id,value)` |
|---|---|---|
| c0 (empty) | `∅` | `∅` |
| c1 (after op-1) | `op-1` | `x \| y` |
| c2 (after op-2) | `op-1` ; `op-2` | `x \| y` |
| c3 (after op-3) | `op-2` | `x \| y` |
| c4 (after op-4) | `∅` | `∅` |
| c5 (after op-5) | `op-5` | `x \| y` |

- **GREEN**: reconstruct all six checkpoints. Non-trivial reconstruction is visible only in the
  `active-assertions` column; the `pair-view` column is identical (`x|y`) for c1,c2,c3,c5 (Flag F4).
- **RED** (current-state-only asked for a past checkpoint): current-state basis = c5. Returning current
  for a past request must diverge from the expected checkpoint. At pair-view granularity this diverges
  only for c0/c4 (`∅`) vs current (`x|y`); for c1/c2/c3 pair-view equals current (Flag F4). Expected RED
  form: explicit `unavailable` diagnostic row, OR active-assertion divergence (e.g. c1 `op-1` vs current
  `op-5`).

### SEPARATION (history-a vs history-b, under declared Set-collapse)

- history-a ops: `assert x:y`. history-b ops: `assert x:y ; retract ; assert x:y`.

| relation | expected |
|---|---|
| `current-view-equal` | `true` (both views = `x\|y`) |
| `history-equal` | `false` (1 op vs 3 ops) |

### E7 negative-control failure identity

| self-test | inner status | required marker | corrupted vs expected |
|---|---|---|---|
| `self-test-e7-snapshot-replay.sh` | `1` | `not ok e7-negative-current-for-historical (output mismatch)` | current View returned for a historical request ⇒ diverges from expected checkpoint **only if the control targets c0/c4 or the active-assertion relation** (Flag F4) |

---

## E8 — Profile Identity, Version, and Replay

### Fixture: `start:middle`, `middle:target`, `target:sensitive-value`; profile `v1`=Ref, `v2`=Literal

Traversal-from-`start` selected pairs:

| version | `selected(id,value)` |
|---|---|
| v1 (middle→target is Ref) | `start \| middle` ; `middle \| target` ; `target \| sensitive-value` |
| v2 (middle→target is Literal) | `start \| middle` ; `middle \| target` |

- **RED** (identity-only/latest replay, latest=v2): replay of a v1-recorded result yields the **v2** set
  (no `target|sensitive-value`) ⇒ ≠ v1 recorded. Expected replayed `selected` = v2 rows above.
- **GREEN** (recorded identity/version = v1): reproduces the **v1** set (includes
  `target|sensitive-value`).
- **CONTENT-SUBSTITUTION COMPARISON** (same identity/version label, content swapped v1→v2):
  - `label-only` evaluator: output **invariant** across the swap ⇒ `before == after` (byte-identical).
  - `content-aware` evaluator: `before` = v1 set, `after` = v2 set ⇒ `before != after`.
  - The pinned observation is the invariance/difference pair, not a third literal value.

### E8 negative-control failure identity

| self-test | inner status | required marker | corrupted vs expected |
|---|---|---|---|
| `self-test-e8-profile-replay.sh` | `1` | `not ok e8-negative-silent-fallback (output mismatch)` | missing/conflict Profile silently falls back to byte-equality rule ⇒ selects `target\|sensitive-value` vs expected explicit `profile-missing`/`conflict` diagnostic (no silent selection) |

---

## E9 — Result Envelope and Completeness

### Three fixtures returning the same selected pairs

`selected.tsv` is **byte-identical** across complete/partial/invalid (exact pair bytes fixture-defined —
Flag F1). The discrimination is in derived `status` + `diagnostics`.

### status derived from signals (derive-not-declare) — status = f(has_dangling_or_cutoff, profile_resolves)

| fixture | signals (dangling/cutoff , profile) | derived `status` | `diagnostics` |
|---|---|---|---|
| complete | (no , resolves) | `complete` | `∅` |
| partial | (yes , resolves) | `partial` | dangling/cutoff diagnostic row |
| invalid | (any , missing/conflict) | `invalid` | profile-missing/conflict diagnostic row |

- **RED** (selected-only shape): the three `selected.tsv` are byte-identical ⇒ complete/partial/invalid
  indistinguishable.
- **GREEN**: derived `status` + `diagnostics` distinguish the three classes exactly as tabled.

### Special attention — E9 derive-not-declare

- The TSV expectation I can pin is the **derived** status values (`complete`/`partial`/`invalid`) as a
  function of the E3/E8 signals above.
- The derive-**not**-declare property itself is **not fully representable as a TSV** (Flag F2): identical
  status bytes would result whether the evaluator *derives* the status or *echoes* a fixture label. The
  property is verified by (a) the negative control firing when derivation is broken, and (b) inspecting
  fixture inputs to confirm no `complete|partial|invalid` label column is supplied to the evaluator.
  My independent expectation therefore includes: **fixture inputs for E9 contain no status-label
  column**; if one is present, RED regardless of matching output.

### E9 negative-control failure identity

| self-test | inner status | required marker | corrupted vs expected |
|---|---|---|---|
| `self-test-e9-result-envelope.sh` | `1` | `not ok e9-negative-partial-as-complete (output mismatch)` | status derivation broken to ignore dangling/cutoff ⇒ partial fixture emits `status=complete` vs expected `partial` |

---

## Flags — acceptance items not yet representable as a concrete TSV expectation

- **F1 (E9 selected bytes).** PLAN gives no concrete E9 selected-pair values. Only the *equality
  invariant* (three `selected.tsv` byte-identical) is pinnable now; exact bytes await the fixture.
- **F2 (E9 derive-not-declare).** Output TSV cannot distinguish derived vs echoed status. Requires the
  negative control plus a structural check that fixture inputs carry no status label. Exit-level per
  ACCEPTANCE req 9; recorded here as a non-TSV expectation.
- **F3 (E6 no-fabrication under any algorithm).** `same-source-active-occurrence` = `∅` for count-only is
  a concrete TSV, but the "under any algorithm" guarantee rests on the Correction-1 fixture constraint
  (no per-op ordering/timestamp/sequence column). That constraint is structural, not a TSV.
- **F4 (E7 checkpoint discrimination & RED granularity).** `pair-view` collapses c1/c2/c3/c5 to `x|y`,
  identical to the current (c5) view. A concrete distinguishing TSV — and a firing E7 negative control —
  require the **active-assertion** relation, or checkpoints c0/c4. ACCEPTANCE's E7 independent-check
  names "c3 expected View"; c3's pair-view alone does not differ from current, so the c3 check must be at
  active-assertion granularity to have discriminating power. Recommend the fixture define checkpoint View
  to include active assertions, and target the negative control at c0/c4 or the active-assertion relation.
- **F5 (byte-level layout).** Row-sets are pinned; exact byte order (needed for any byte-identity
  assertion: E6 relation (a) equality, E8 label-only invariance, E9 selected-only equality) requires the
  fixture to fix column order and an explicit `ORDER BY` sort key. Until then those equalities are pinned
  at row-set level, promoted to byte-identity once the sort key is fixed.
- **F6 (E8 representation).** Whether E8 selected output is pairs or values, and the exact content-aware
  rows, are fixture choices; the pinned invariants are `target|sensitive-value` present under v1 / absent
  under v2, and label-only invariance across content substitution.

---

## Readiness note

Every required RED / GREEN / Comparison and all four negative-control failure identities have a
pre-execution expectation above, concrete at row-set level except where Flagged. Two flags carry
discriminating weight and should be resolved when fixtures are authored: **F4** (E7 must use
active-assertion granularity or c0/c4, else its RED and negative control cannot fire) and **F2/F3**
(derive-not-declare and no-fabrication need structural fixture-input checks beyond the TSV). This record
is durable and is the independent baseline for later comparison; it is not itself a pass/fail verdict.

## References

- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [E6–E9 Acceptance Contract Review](e6-e9-acceptance-review.md)
- [E6–E9 Plan Review](e6-e9-plan-review.md)
- [Cheap Semantic Experiments E6–E9](../PLAN-E6-E9.md)
