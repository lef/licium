---
Type: REVIEW
Updated: 2026-07-16T09:10:00+09:00
Status: draft
Tags: licium, model, experiment, review, plan-review, e19, e20, e21, e22, e23, e24, distributed, idempotency, merge, retraction, frontier, uniqueness
Description: PLAN-E19-E24.mdに対する、fixture・Acceptance実装前のindependent critical plan review。delivery replayとindependent equal-byte inputの識別力、有限ACI/targeted retraction/View/frontier/uniquenessの循環性、隠れた前提（occurrence tag衝突、tombstone単調性、opaque handle収束、select-on-signal）、layer boundaryとrejectable overclaimの健全性、最小反例の欠落、最終verdictを固定する。PLANは編集しない。
---

# E19–E24 Independent Plan Review

## Provenance, Intent, Scope

- Author role: independent reviewer, pre-fixture / pre-Acceptance (Recording & Review Workflow step 2,
  PLAN-E19-E24 l.102). No fixture, evaluator, self-test, Acceptance contract, expected TSV, or manifest
  for E19–E24 exists yet; none is authored here. This file, not terminal prose, is the authoritative
  record of the review. No file other than this one is edited.
- Authoritative inputs read: commit `d356acf9` (draft distributed-repository model + this PLAN);
  [PLAN-E19-E24.md](../PLAN-E19-E24.md); [distributed-attribute-repository.en.md](../../docs/distributed-attribute-repository.en.md)
  and its `.ja.md` twin; the E1/E6/E10/E12/E16–E18 chain
  ([RESULTS-E6-E9](../RESULTS-E6-E9.md), [RESULTS-E10-E15](../RESULTS-E10-E15.md),
  [RESULTS-E16-E18](../RESULTS-E16-E18.md), [EXIT-AUDIT-E16-E18](../EXIT-AUDIT-E16-E18.md),
  [semantic-experiments-e1-e15.en.md](../../docs/semantic-experiments-e1-e15.en.md)); the two prior
  plan/expected reviews ([e10-e15-plan-review](e10-e15-plan-review.md),
  [e10-e15-expected-output-review](e10-e15-expected-output-review.md)); and the harness itself
  (`run-experiments.sh`, `schema.sql`).
- Harness facts used (from existing files, not re-derived): `run-experiments.sh` is a **4-column manifest**
  (`label · source · evaluator · expected`), **one source + one evaluator per row**, with `schema.sql`
  (which defines `CREATE TABLE pairs(id,value)`) **prepended to every evaluation**; the whole evaluation is
  a **single, stateless, in-memory `sqlite3` run** whose stdout is `diff -u`'d against an explicit expected
  TSV; runner exits `1` on mismatch, `2` on SQL error, `0` on all-pass; `LC_ALL=C`. Current retained totals:
  E1–E15 main runner = **132**, legacy `verify.sh` = **3**, existing negative-control self-tests = **13**,
  state-contract suite (E16–E18, separate `run-state-contract-tests.sh`) = **4**.
- Method: for each experiment assess whether it (a) isolates the intended [SC]/[RC]/Interpretation/[PO] layer
  without smuggling richer metadata into Core, (b) labels its method class honestly, (c) has a
  **discriminating** minimum counterexample and cannot pass **circularly** (true-by-construction /
  select-by-the-answer / reverse-derived expected), (d) names the assumptions it relies on rather than
  assuming its conclusion. Findings carry `F-E<n><x> / severity / location / why-it-matters / minimal repair`.

## Overall Assessment (summary before detail)

The plan is **methodologically mature and largely faithful** to the corrected E1–E18 layering. It keeps the
ISO-Identity / handle distinction (`Identity` reserved for Digital Identity, l.62), tags four layers
`[SC]/[RC]/Interpretation/[PO]` and explicitly refuses to promote an [RC] column to Core because a fixture
carries it (l.62), disclaims general ACI even on green (l.85), pins a strict tool/publication boundary
(l.89–95), and — the batch's best structural feature — deliberately includes **E24 as a self-inflicted
counterexample** to the "everything unions" overclaim (l.127, l.323–358). Its per-E `Rejectable Overclaims`,
the seven `Cross-experiment Questions` (l.360–368), and the `Completion Criterion` non-adoption list
(l.397–410) actively resist smuggling. Five of the six negative controls are genuinely falsifiable.

The defects are concentrated, not systemic, and cluster on **one structural fact the plan under-states** and
**one hidden precondition inherited straight from E12**:

1. The harness is a *single stateless SQL evaluation over a static fixture*. Every notion this batch is
   named for — "replay", "receive order", "two parenthesizations", "observation step", "frontier
   evolution" — is modeled as **static columns folded by a set operator**, not as real sequencing. Under
   set-algebra, idempotency / commutativity / associativity are **true by construction**. The genuine,
   falsifiable content therefore lives almost entirely in (i) *preservation of independent occurrence and
   retraction information under the same normalization* and (ii) the six negative controls. The plan states
   this for E20 (l.85, l.203–206) but **not** for E21 or E23, where the same tautology risk is sharper.

2. E19's discrimination between *delivery replay* and *independent equal-byte input* is **given by
   fixture-supplied identity labels**, exactly as E12's tag distinction was pre-minted (prior review
   F-E12a). The plan correctly scopes *delivery-id* generation out (l.147) but never extends the same
   disclaimer to **occurrence tags**, and its only collision test catches *delivery-id + differing payload*,
   never *occurrence-tag collision with identical bytes* — the one silent-loss case E1/E12 already flagged.

None of the findings is fatal; every repair lands in `ACCEPTANCE-E19-E24` and fixture construction, which the
PLAN defers by design. **Verdict: VALID AFTER CHANGES** (detail at end). The blocking items are F-E19a,
F-E20b/F-E21b (tombstone monotonicity), F-E21a (missing order-axis negative control), F-E22a
(select-on-signal), F-E23b (opaque-handle convergence), and F-E24a (claim precision).

## Method-class Audit

| E | GREEN is | Falsifiable element (negative control) | Genuine NC? | Discrimination lives in… |
|---|---|---|---|---|
| E19 | Finite conformance + Comparison | `bytes-only collapse loses occ-b` (l.163) | **yes** | representation carrying delivery+occurrence identity; NC ≈ E10 collapse. **Circular if read as content-derived** (F-E19a) |
| E20 | Finite conformance (**ACI true by construction**) | order-sensitive concat / bytes-only grouping (l.200) | **yes** | preservation-under-normalization + NC; ACI itself is trivial in set-SQL (l.85 honest) |
| E21 | Falsifiable behavioral test | `pair-wide deletion removes occ-new` (l.239) | **yes, but wrong axis** | NC tests target-granularity, **not** the before/after **order** axis the E is named for (F-E21a) |
| E22 | Demonstration + Comparison + selection test | `storage-LWW loses a Profile input` (l.270) | **yes** | Profile selection **must key on opaque authority signal**, not the value string, or circular (F-E22a) |
| E23 | Demonstration + Finite conformance | `naive append-only keeps 3 heads` (l.308) | **yes** | ancestor reduction is graph-definitional; NC carries the weight; convergence assumes a shared `rm` handle (F-E23b) |
| E24 | Counterexample + diagnostic test | `LWW/MIN(id) hides the conflict` (l.345) | **yes** | strongest E; genuinely non-circular boundary. Title over-scopes "non-union" (F-E24a) |

Reading: as in E10–E15, falsifiable weight is concentrated in the six negative controls; the GREEN arms are
constructive. This is honest, but it bounds how much *new* knowledge the batch produces and makes the exact
framing of each NC (and of the assumption each GREEN rests on) the whole game.

---

## Findings by experiment

### E19 — Delivery Replay Is Not Association Equality (l.129–168)

**F-E19a / HIGH / l.135–137, l.154, l.164–168 (question; collision prediction; rejectable overclaims).**
**Occurrence-tag collision is assumed away; only delivery-id/payload collision is detected.** The whole
distinction "replay → dedup; independent equal bytes → preserve" is carried by the fixture's supplied
`delivery-*` and `occ-*` labels: `delivery-a/occ-a` (replayed) vs `delivery-b/occ-b` (independent) have
identical bytes and differ *only* in the labels the fixture hands the evaluator. That is legitimate as a
**representation-expressiveness Demonstration** ("given delivery+occurrence identity, the normalization
respects both"), but the plan's collision arm (l.154) only flags *same delivery-id + different payload*. It
cannot detect the symmetric, more dangerous case the design's own §3 and E1/E12 name: **two independent
occurrences that accidentally share one occurrence tag with identical bytes → silently merged to one, an
occurrence lost.** This is prior-review F-E12a resurfacing one layer down. *Why it matters:* without stating
it, E19 GREEN over-reads as "delivery identity + occurrence identity **suffice** to separate replay from
independence," when they suffice *only given a collision-free occurrence-minting scheme this fixture does not
model and cannot check.* *Minimal repair:* (a) add to Rejectable Overclaims: "occurrence-tag minting is
collision-free" and "the distinction is derivable from bytes/content alone" (it is not — it is
representation-given); (b) extend the l.147 out-of-scope note from delivery-id to **occurrence-tag**
generation; (c) state in predictions that occ-tag collision with identical bytes is an *undetectable* fault
of this fixture, symmetric to the intentional-reuse case, exactly as E12 could not distinguish reuse from
collision.

**F-E19b / low / l.150–162 (predictions; required evidence).** Good that the plan separates *semantic Set
View* (collapses to one pair) from *occurrence-preserving relation* (keeps two). Pin as a **required
non-vacuity**: the occurrence-preserving output must contain **two** rows for `x→y` *by construction* (occ-a,
occ-b) and the Set View exactly **one**, else the "collapse but not to occurrence" claim is unobservable.
Mirrors prior F-E10b.

### E20 — Finite ACI Merge Cases (l.170–206)

**F-E20a / medium / l.85, l.189–194, l.203–206 (tautology framing).** The plan is honest that finite ACI
green ≠ general proof (l.85, and Rejectable Overclaims l.204–206 reject "general ACI", "CRDT", "global
convergence"). The residual gap: it does not say *why* the finite green is nonetheless non-trivial.
Order-independence and replay-idempotency of a `SELECT DISTINCT … ORDER BY` over a union are **definitional**
in SQL; a fixture could pass every permutation while **collapsing** occurrences. The real, discriminating
claim of E20 is the **tension**: the *same* normalization that is order-independent must *also* preserve
distinct occurrences (l.184) and retraction targets (l.185). *Minimal repair:* state explicitly that
set-union ACI is true-by-construction and that E20's content is "an order-independent normalization that
*simultaneously* preserves independent occurrence and retraction information"; require the fixture to force
this tension (a naive order-independent operator — `DISTINCT (id,value)` — must **fail** preservation while
passing order-independence). The bytes-only-grouping NC (l.200) already gestures at this; make it explicit.

**F-E20b / HIGH / l.185, l.192–194, l.200 (retraction in the merge; predictions; NC).** **Order-independent
merge of a retraction requires the retraction to be a monotone tombstone row, not a deletion — the plan does
not pin this.** C carries "a targeted retraction of a known occurrence" (l.185) and E20 predicts occurrence /
retraction independent information is not lost across all permutations (l.194). But if the fixture models
retraction as *row removal* (absence of the add), then `merge(A-with-add, C-with-retract)` is
**order-sensitive and resurrects** the retracted occurrence when A is folded after C — a wrong result that
looks green against a naively hand-authored expected TSV (circular pass). This is exactly prior-review
F-E12b, and it is *the* mechanism by which E20's associativity claim silently fails. *Minimal repair:* the
E20 state must carry retraction as an **additive `status=tombstoned` / retract-target row** (OR-Set–shaped,
the [RC] `status` from E12 Correction 1); Acceptance must pin that the active View is computed as
`adds WHERE target NOT IN retract_targets` over the *unioned* rows so that order genuinely cannot matter, and
must include a permutation in which a retract is folded **before** its add. Cross-references F-E21b.

**F-E20c / low / l.186, l.196–199 (case matrix + manifest granularity).** "6 permutations and two groupings"
(l.186) is ambiguous: 3! = 6 orderings cover commutativity, ×2 parenthesizations cover associativity, plus
`merge(S,S)` for idempotency — is the matrix 6, 8, or 12 derivations? And each "canonical row relation per
evaluation path" (l.197) is either (i) a separate `source+evaluator+expected` manifest row — a large surface
under the one-source-one-evaluator harness — or (ii) internal sub-selects inside one evaluator emitting a
single `mismatch-count` relation. The plan specifies neither. *Repair:* Acceptance must enumerate the exact
case matrix and state whether paths are separate manifest rows or internal folds compared by a
`mismatch-count = 0` relation (recommended: internal folds, one diffed comparison relation, so the 0-mismatch
claim is itself the observable). Mirrors prior F-X2.

### E21 — Retraction Before or After Add (l.208–245)

**F-E21a / HIGH / l.215–216, l.234–239 (question; negative control).** **The only negative control tests the
wrong axis.** E21 is named for delivery *order* (retract-before-add vs add-before-retract), but its sole NC
is `pair-wide deletion` (l.239), which falsifies **target granularity** (occ-old vs the whole pair), not
**order sensitivity**. Under the stateless harness both "paths" are the same union of rows, so "path 1 = path
2" (l.238 delivery-order equivalence) is **true by construction** and nothing in the plan can catch an
evaluator that is genuinely order-sensitive. *Why it matters:* the headline claim ("retract before add still
deactivates the right occurrence") is currently unfalsifiable — no broken evaluator in the plan can violate
it. *Minimal repair:* add a **second negative control: an order-sensitive / add-must-precede-retract
evaluator** — one that only tombstones an add already present and *drops a retraction whose target it has not
yet seen* — so that path 2 (retract-before-add) wrongly leaves `occ-old` **active** and diverges from path 1.
That NC is what makes "order does not matter" falsifiable; the pair-wide NC stays as the orthogonal
granularity control.

**F-E21b / HIGH / l.220–224, l.230 (fixture; predictions).** **Orphan (pending) tombstone must be storable
before its target.** Prediction l.230 ("retraction-before-add loses no target information") requires the
retraction to be retained even when its target add is absent in that replica — a pending tombstone. The
fixture must **actually place a replica that holds the retraction while NOT holding the add** (l.220–221
splits them across replica-a / replica-b, which is right, but Acceptance must pin that the retract survives
normalization with an absent local target and later matches the arriving add). This is the same monotone-
tombstone requirement as F-E20b and is Cross-experiment Question 3 (l.363, "when may targeted retraction
state be collected") — do not let the fixture quietly require add-before-retract. *Repair:* pin an
orphan-retraction row and its later reconciliation as a required observation.

**F-E21c / low / l.242–244 (rejectable overclaims).** Good that it rejects adopting add-wins/remove-wins and
deciding unknown-target / forged-target / authorization policy (l.243–244). Add the reciprocal: E21 does
**not** show tombstones may ever be collected (it needs them retained for the whole test), so it says nothing
about tombstone GC's own resurrection hazard — name it, as prior review required for E12.

### E22 — Contradictory Attributes Are View Inputs (l.247–282)

**F-E22a / HIGH / l.258–262, l.264–270 (fixture; predictions).** **Profile selection must key on an opaque
authority/source signal, not the value string, or E22 is circular.** "Profile sales returns
`department:sales`" is trivially true if the Profile selects the row whose *value* is `sales` — that is
selecting by the answer, the derive-not-declare violation prior review made blocking (F-E10a / expected-
output-review §derive-not-declare). The plan mentions "a conditional source/authority fixture in a separate
relation" (l.260) but never pins that the Profile predicate consumes **only** that opaque authority/source/
context signal. *Minimal repair:* Acceptance must require Profile-sales / Profile-engineering to select via
an opaque `authority`/`source` label (e.g. `authority-a`/`authority-b`), never via the value bytes; the
`department:sales`/`engineering` strings are opaque payload, not selection keys. Then "each Profile returns
one value" is *derived*, not declared.

**F-E22b / low / l.267–270 (require-single diagnostic).** The `require-single → ambiguous diagnostic` arm
(l.267) and the `storage-LWW loses ≥1 Profile input` NC (l.270) are sound and genuinely falsifiable, but the
diagnostic is the *same* structural-signal derivation as E9's complete/partial/invalid. State the reuse so
the ambiguity status is derived from `COUNT(DISTINCT value) > 1 under require-single`, not from a declared
`ambiguous` label. Good rejectable overclaims (l.279–282: no department business semantics, no authority
ranking language, "contradictory values are not always safe to serve") — keep prominent.

### E23 — Replica Frontier Normalization (l.284–321)

**F-E23a / medium / l.291–292, l.303–308 (question; predictions).** **Ancestor reduction is graph-
definitional; convergence is demonstrated only for a *shared, already-agreed* merge Root.** Frontier =
`roots with no known descendant` = `roots NOT IN (SELECT parent FROM known_edges)`; given the fixture edges
`rm→ra`, `rm→rb` (l.298), "after `rm`, `ra`/`rb` drop and both replicas → `{rm}`" is definitional, and
"`rm` re-receipt does not grow the frontier" is set-insert idempotency. The falsifiable content is entirely
the `naive append-only keeps 3 heads` NC (l.308), which is genuine. *Repair:* state that ancestor reduction
is definitional and that E23's observable weight is the NC; frame the GREEN as a Demonstration (the plan
already lists Demonstration, l.287 — make the definitional nature explicit as it did for E20).

**F-E23b / HIGH / l.294–300, l.303–308 (fixture; predictions) vs Cross-exp Q4 l.362 and l.300 "Root ID not
from content").** **Opaque (non-content) Root handles + independent local merge-root creation ⇒
non-convergence; the plan hides this by delivering one shared `rm` to both replicas.** E23 rejects content
addressing (l.94, l.319) and states "Root ID is not generated from content" (l.300). But then two replicas
that each independently form "the merge of `ra` and `rb`" would mint **different opaque handles**, and their
frontiers would **not** converge — convergence in the fixture holds *only because the fixture hands the same
`rm` token to both* (l.298), which silently presupposes the E19 delivery/replay machinery for the Root handle
itself and excludes the real hazard: **divergent merge Roots `rm` vs `rm'`.** *Why it matters:* the batch's
convergence story quietly depends on either content-addressed Roots (explicitly rejected) *or* coordinated
delivery of one agreed merge-Root handle (not modeled) — the very coordination E24 shows is sometimes
unavoidable. *Minimal repair:* state as an explicit assumption that E23 demonstrates frontier normalization
**only after both replicas receive the same `rm` handle**; declare divergent/independent merge-root creation
out of scope; and note the tension with l.300 — an opaque handle that both replicas agree on requires either
a shared content-derived identity or a delivery/agreement step, not local computation. This is the sharpest
hidden assumption in the batch and directly bears on Cross-exp Q4 (l.362) and Q5 (l.366).

### E24 — External Uniqueness Is a Non-union Boundary (l.323–358)

**F-E24a / medium / l.323 title, l.330–331, l.340–345 (framing; predictions).** **Sharpen the claim: the
repository union stays valid; the boundary is a single-owner *enrollment/issuance invariant*, not a
merge-algebra failure.** This is the strongest, most genuinely non-circular experiment in the batch, but the
title "non-union boundary" mis-locates the boundary. The predictions are internally correct — "repository
merge loses neither association" (l.341) *and* "no safe single-owner result" (l.343) — which together say:
**union at the repository layer remains commutative/idempotent and correct; it is the derived
single-owner View that is unsatisfiable.** So union is *not* the thing that breaks; the non-commutative
object is *issuance of one externally-unique identifier* (design §7, l.174), which needs a coordination/trust
gate **outside** the merge algebra (Cross-exp Q7, l.368). *Why it matters:* as titled, E24 can be misread as
"union fails here," contradicting the batch thesis that union is the merge primitive; correctly stated, E24
*confirms* the thesis and localizes the exception to enrollment. *Minimal repair:* reframe as "a single-owner
enrollment invariant is not a union-derivable property of independently-accepted inputs"; keep the title but
add one line that repository union is preserved and only the uniqueness *View/issuance* is non-serveable.

**F-E24b / medium / l.334–338 (fixture) — derive-not-declare.** The uniqueness View must know THIS value is
single-owner-scoped from a **declared opaque constraint marker**, not by recognizing `login:`/email shape —
otherwise E24 smuggles "emails are unique" business semantics into Core (the very thing l.356 rejects).
*Repair:* Acceptance must carry an explicit `unique_scope` structural attribute the View reads;
`login:shared@example.test` is opaque payload. Then "owner count 2 + diagnostic" (l.342) is derived. The
`LWW/MIN(id) hides the diagnostic` NC (l.345) is genuine and well-chosen; keep it.

---

## Cross-cutting findings

**F-X1 / HIGH (structural) / harness vs whole batch.** **Statelessness makes replay/order/parenthesization/
observation-step true-by-construction; the plan must say so batch-wide.** Every E19–E24 "sequence" is a
static fixture folded by one SQL evaluation (as E7 replay, E12 merge, E15 fold already were). Under
set-algebra, idempotency/commutativity/associativity/monotone-frontier are definitional, so **all** genuine
falsification lives in the six NCs plus preservation-non-vacuity. The plan states this only for E20 (l.85,
l.203–206). *Repair:* add one batch-level paragraph (or a Cross-exp note) making explicit that "order" and
"replay" are fixture-encoded, that convergence green is expected-by-construction, and that each E's real
content is its NC + its preservation requirement — so no reader treats a green ACI/frontier arm as an
emergent distributed property.

**F-X2 / medium (structural) / l.196–197, l.311, harness granularity.** Multi-path experiments (E20 12-ish
paths, E21 3 paths, E23 per-observation-step frontiers) must each decide **manifest granularity**: one
source+evaluator+expected per path (large surface, but each path independently diffed) vs internal folds
emitting a single comparison/`mismatch-count`/`frontier-by-step` relation. Recommend internal folds with the
**comparison relation itself as the observable** so the "0 mismatch" / "3-heads vs 1-head" claim is what
`diff` checks. Also: no E19–E24 source may `CREATE TABLE pairs` (schema.sql always prepends it), and new
table names must not collide. Acceptance's handoff checklist should enumerate per-relation rows with explicit
`ORDER BY`.

**F-X3 / medium / l.370–385 (regression gates) — no new-count target.** Prior batches pinned exact
evaluation counts (E1–E9 = 101; E10–E15 = +31 → 132) and had them independently recounted by `awk`. The gate
list (l.374–385) requires "E1–E15 … 132 retained" and "existing E1–E18 self-tests and state-contract suite
retained" (good, and correctly separates the E16–E18 state-contract suite from the 132), but pins **no
expected E19–E24 manifest-row count** and no independent recount of the new rows. *Repair:* Acceptance must
fix the E19–E24 additions (per-E row counts + subtotal) and require an independent recount, as E6–E9 / E10–E15
did.

**F-X4 / low / l.372, Selection Exclusion.** E22 (`department:*`, authority labels) and E24
(`login:shared@example.test`) introduce new payloads. Unlike the E4/E13 secret sentinels, these values are
**legitimately present** in E22/E24 outputs, so the E4 exclusion invariant does **not** transfer unchanged.
*Repair:* Acceptance should state that no new "must-not-leak" sentinel is introduced (or, if any authority/
source fixture carries one, add the sentinel + a marker and a scan), and explicitly note that E24's shared
login value appearing in owner-candidate output is intended, not an exclusion violation.

**F-X5 / low / l.44–62 (layer table) vs Cross-exp Q5 (l.366).** The terminology table files "committed state
/ root / **frontier**" under `[RC] Conditional repository information` (l.51–52), while Cross-exp Q5 asks
whether the frontier is a Repository Contract or an exchangeable implementation detail (l.366). Listing it
under [RC] mildly pre-judges Q5. *Repair:* mark the frontier's layer as **undecided pending E23**, consistent
with Q5; do not let the table settle a question the experiment is meant to open.

**Positive controls worth crediting:** dedicated CS-MD plan review before fixtures (l.102–104); the
append-only Revision Record for findings + adoption (l.104); opaque-token discipline for Root/delivery/
occurrence (l.94); explicit `Identity`-reserved terminology (l.62); per-E Rejectable Overclaims; the
Cross-experiment Questions (l.360–368); the Completion-Criterion non-adoption list (l.397–410); and
**E24 as a built-in counterexample** to the batch's own union thesis (l.127). These materially reduce
smuggling risk and are the reason the verdict is "after changes," not "invalid."

## Does the batch genuinely distinguish delivery replay from independent equal-byte inputs?

**Yes, at the representation level; no, at the discovery level — and the plan should say which.** E19 (with
E20's preservation arm) demonstrates that a representation *carrying both delivery identity and occurrence
identity* can normalize replays to one while keeping independent equal-byte occurrences as two. It does **not**
show the distinction is recoverable from bytes/content alone (it is not — it is label-given), nor that the
identities can be assigned without coordination or minted collision-free (F-E19a). The honest one-line claim
is: *"delivery-sameness and semantic-sameness are separable dimensions in a representation that records both,
conditional on collision-free identity assignment that this fixture supplies and cannot verify."* With
F-E19a's disclaimers added, the distinction is discriminating and non-circular; without them, E19's title
over-reads.

## Rejectable Overclaims (batch-level; Acceptance must pin)

- GREEN convergence/ACI/frontier arms **falsify** the distributed hypothesis. (They are true-by-construction
  under set-SQL; only the six NCs + preservation-non-vacuity carry falsifiable weight — F-X1.)
- The replay-vs-independence distinction is **derivable from bytes/content**. (It is representation-given;
  occurrence-tag collision with identical bytes is undetectable here — F-E19a.)
- E20 **proves** commutativity/associativity/idempotency, or that retraction merges order-independently
  **without** monotone tombstones (F-E20b).
- E21 shows order-independence of retraction **is tested**, when only target-granularity is (F-E21a).
- E22 Profiles select **correctly** by anything other than an opaque authority signal (selecting by the value
  is circular — F-E22a); or that department/authority semantics enter Core.
- E23 shows **frontier convergence** for independently-created merge Roots, or reconciles opaque non-content
  handles **without** a shared-handle delivery/agreement step (F-E23b).
- E24 shows repository **union fails**; it shows only that a single-owner **enrollment/issuance** invariant is
  not union-derivable and needs a gate outside merge (F-E24a). Email/login shape is **not** a Core identifier
  format (l.356) and uniqueness scope is a declared marker, not value recognition (F-E24b).
- Any of delivery-id / occurrence-tag / Root handle / frontier is promoted to **Core primitive** or to
  **Digital Identity**; opaque tokens are treated as adopted encodings (l.62, l.94 — keep enforced).

## Required Acceptance Gates (before any fixture)

1. Per-E pinned RED positive outputs plus the six negative-control identities (inner status **1** **and** the
   E-specific `output mismatch` marker), as E10–E15 did. **Additionally**, E21 must carry a **second NC** — an
   order-sensitive / add-must-precede-retract evaluator that diverges between the two orders (F-E21a).
2. **E19:** extend the out-of-scope note from delivery-id to **occurrence-tag** minting; add rejectable
   overclaims "occ-tags collision-free" and "distinction is content-derivable"; require the occurrence-
   preserving relation to be **2 rows by construction** and the Set View **1** (F-E19a/b).
3. **E20/E21:** state retraction is carried as **monotone `status=tombstoned` / retract-target rows**, not
   deletions; active View = `adds WHERE target NOT IN retract_targets` over the union; include a permutation
   and a replica that fold a retract **before** its add (orphan/pending tombstone); name tombstone-GC
   resurrection as out of scope (F-E20b/F-E21b/c).
4. **E20:** declare set-SQL ACI true-by-construction; enumerate the exact case matrix (orderings ×
   parenthesizations × `merge(S,S)`); require a naive order-independent operator to **fail** preservation
   (F-E20a/c).
5. **E22:** Profile selection keys **only** on an opaque authority/source signal, never the value string;
   `department:*` is opaque payload; require-single ambiguity is **derived** from `COUNT(DISTINCT value)`
   (F-E22a/b).
6. **E23:** declare ancestor reduction definitional and the NC as the observable; state that convergence is
   demonstrated **only** for a shared, fixture-delivered `rm` handle; declare divergent/independent merge-root
   creation out of scope; reconcile with l.300 "Root ID not from content" (F-E23a/b).
7. **E24:** reframe the boundary as a single-owner **enrollment/issuance** invariant (repository union
   preserved); carry a declared `unique_scope` marker rather than recognizing login/email shape (F-E24a/b).
8. **Batch structural:** one batch-level statement that replay/order/parenthesization/observation-step are
   fixture-encoded and convergence green is expected-by-construction (F-X1); fix manifest granularity and per-
   relation `ORDER BY`, no `CREATE TABLE pairs` collision (F-X2); pin the **E19–E24 evaluation-count
   additions** + independent recount, keeping E1–E15 = 132 and the E16–E18 suite separate (F-X3); clarify the
   Selection-Exclusion re-scope for E22/E24 legitimate payloads (F-X4); mark the frontier's layer undecided
   pending E23 (F-X5).
9. Independent **expected-output derivation** file authored **before** fixtures, hand-folding every merge /
   active-View / frontier / owner-count relation, with no copy-from-evaluator — the mechanism that has
   repeatedly caught circular passes in E6–E9 / E10–E15 (l.104, l.110).

## Verdict

**VALID AFTER CHANGES.** The plan's layer discipline, method-class honesty, tool boundary, opaque-token
handling, and — notably — its built-in E24 counterexample are sound, and it correctly defers detail to
Acceptance. It is **not** `invalid`: no experiment is inherently circular beyond repair; each defect is a
missing disclaimer, a missing negative control, or an unpinned fixture constraint, all curable in
`ACCEPTANCE-E19-E24`. It is **not yet** `valid`: six items, left unaddressed, would let an experiment pass
while assuming or mis-stating its conclusion —
**F-E19a** (occurrence-tag collision assumed away, distinction read as content-derived),
**F-E20b / F-E21b** (order-independent retraction merge silently requires monotone tombstones),
**F-E21a** (the named order axis has no negative control),
**F-E22a** (Profile selecting by the answer is circular),
**F-E23b** (opaque-handle frontier convergence presupposes a shared delivered merge Root), and
**F-E24a** (the boundary is issuance, not union).
Proceed to author `ACCEPTANCE-E19-E24` only after Required Gates 1–7 fix those, with F-E19a, F-E20b/F-E21b,
and F-E21a as **blocking**. No PLAN edit is strictly required; the corrections belong in Acceptance and
fixture construction, appended (not overwritten) to the Revision Record per l.104.

The single change to make the verdict `valid` rather than `valid after changes`: the Acceptance contract must
pin gates 1–7 (per-experiment repairs) and gate 8 (batch structural), with **E21's order-axis negative
control**, **E20/E21 monotone tombstones**, and **E19's occurrence-collision disclaimer** as the blocking
items.

## References

- [PLAN-E19-E24.md](../PLAN-E19-E24.md)
- [Distributed Attribute and Relation Repository](../../docs/distributed-attribute-repository.en.md) · [ja](../../docs/distributed-attribute-repository.ja.md)
- [E1–E15 Consolidated Results](../../docs/semantic-experiments-e1-e15.en.md) — E1 occurrence/Bag-Set, E12 tag-minting open question
- [RESULTS-E6-E9](../RESULTS-E6-E9.md) — E6 independent retraction (Correction 1: count=1 vs empty occurrence)
- [RESULTS-E10-E15](../RESULTS-E10-E15.md) — E10 dedup non-collapse, E12 occurrence-tag state merge + tombstone
- [RESULTS-E16-E18](../RESULTS-E16-E18.md) · [EXIT-AUDIT-E16-E18](../EXIT-AUDIT-E16-E18.md) — one-root read binding, opaque handle, atomic publication
- [E10–E15 Plan Review](e10-e15-plan-review.md) — prior F-E10a (layer smuggling), F-E12a (tag minting), F-E12b (tombstones/resurrection), F-X2 (manifest granularity)
- [E10–E15 Expected-output Review](e10-e15-expected-output-review.md) — derive-not-declare discipline
- Harness: `../run-experiments.sh` (one-source-one-evaluator, stateless in-memory eval), `../schema.sql` (`pairs` prepended)
