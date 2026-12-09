---
Type: REVIEW
Updated: 2026-07-16T03:45:00+09:00
Status: draft
Tags: licium, model, experiment, review, plan-review, e10, e11, e12, e13, e14, e15, content-addressing, dedup, snapshot, gc, history
Description: PLAN-E10-E15.mdに対する、fixture・Acceptance実装前のindependent critical plan review。method class精度、循環・トートロジー、最小反例の識別力、layer smuggling、E10–E15各実験の欠陥と最小修正、regression/manifest granularity/tool boundary、dependency order、batch-levelのrejectable overclaimと必須acceptance gate、最終verdictを固定する。PLANは編集しない。
---

# E10–E15 Independent Plan Review

## Provenance, Intent, Scope

- Author role: independent reviewer, pre-fixture / pre-Acceptance (Staged Workflow step 2). No fixture,
  evaluator, self-test, Acceptance, or expected TSV exists yet; none is authored here.
- Authoritative inputs read: [PLAN-E10-E15.md](../PLAN-E10-E15.md); the two current design reviews
  ([content-addressed state & history](content-addressed-state-and-history-evaluation.md), incl. its
  Correction 1, and [operation & history](operation-history-design-evaluation.md)); E1–E9
  `PLAN*/ACCEPTANCE*/RESULTS*/EXIT-AUDIT*`; and `docs/licium-minimal-data-model.md` (§2, §3, §5, §7, §8,
  §22), `docs/DESIGN.md`, `docs/identity-generation-hypothesis.md`.
- Harness facts used (from existing files, not re-derived here): `run-experiments.sh` is a **4-column
  manifest** (`label · source · evaluator · expected`), **one source + one evaluator per row**, with
  `model/schema.sql` (which defines `CREATE TABLE pairs(id,value)`) **prepended to every evaluation**;
  `diff -u` against an explicit expected TSV; E1–E9 = **101** evaluations; legacy `verify.sh` = **3**;
  **7** existing negative-control self-tests (runner, selection-exclusion, determinism, e6–e9).
- Method: assess whether each experiment (a) isolates the intended layer without smuggling richer metadata
  into Core, (b) labels its method class honestly, (c) has a discriminating minimum counterexample and
  cannot pass circularly, (d) disclaims what it cannot show. Findings carry `E<n> / severity /
  location / why-it-matters / minimal repair`.
- This file, not terminal prose, is authoritative. PLAN is not edited.

## Overall Assessment (summary before detail)

The plan is **well-constructed and faithful** to the corrected design reviews: it preserves the ISO
Digital-Identity / ID-handle distinction (§ terminology, l.30–47), separates *occurrence-tag-in-state*
from *retained operation history* (E12, Cross-exp invariant 4), forbids promoting dedup to association
identity (E10) and pinning to audit (E11), and keeps a strict tool/publication boundary. Its per-E
`Rejectable Overclaims` and `Cross-experiment Invariants` actively resist smuggling. Method-class
discipline (Demonstration / Comparison / Falsifiable-negative-control, l.19) is applied throughout, and 4
of 6 negative controls are genuinely falsifiable.

The defects are concentrated, not systemic, and cluster where a fixture **assumes the thing it purports to
show**: E11 assumes root self-containedness; E12 assumes collision-free tag minting and (worse) needs
tombstones its "observed-remove" arm does not name; E14's core demonstration is **true by construction**;
E15 risks tautology and conflates "minimum *requirement*" with "minimum *retention*". E10 blurs three
different metadata layers into one flat table. E13 dresses a Comparison as a negative control. None is
fatal; all repairs land in `ACCEPTANCE-E10-E15` and fixture construction, and the PLAN itself defers these
by design. **Verdict: valid after changes** (detail at end).

## Method-class Audit

| E | GREEN is | Falsifiable element (negative control) | Genuine NC? | Notes |
|---|---|---|---|---|
| E10 | constructive Demonstration | `e10-negative-association-collapse` (inject content-key keying) | **yes** | discriminating iff fixture carries ≥2 associations differing in id/source/occ/intent over shared bytes |
| E11 | constructive Demonstration | `e11-negative-prune-pinned-object` (pruner ignores pin) | **yes** | but tests pruner-bug, **not** root-incompleteness (F-E11a) |
| E12 | Demonstration + Comparison | `e12-negative-content-key-merge` (collapse multiplicity) | **yes** | NC falsifies "content-key suffices," **not** "tags suffice"; observed-remove arm under-specified (F-E12b) |
| E13 | Comparison | `e13-negative-cross-tenant-dedup` | **weak** | protected invariant undecided; NC ≈ the Comparison arm relabeled (F-E13) |
| E14 | Demonstration (**tautological**) | `e14-negative-storage-id-as-logical-id` | **yes** | the NC is the *only* falsifiable content; GREEN true by construction (F-E14a) |
| E15 | Demonstration | `e15-negative-current-for-unpinned` (silent current/nearest) | **yes** | GREEN near-tautological unless it isolates *which* history suffices (F-E15a) |

Reading: falsifiable weight lives almost entirely in the six negative controls; the GREEN arms are
constructive and (correctly) not claimed as falsifications (l.19). This is honest — but it also bounds how
much *new* knowledge the batch can produce (see "Strongest argument against").

---

## Findings by experiment

### E10 — Deduplicate Bytes, Not Associations

**F-E10a / medium / l.156, l.150, l.163 (`associations` relation; predictions; rejectable overclaims).**
The plan flattens **four heterogeneous distinctions** — `id`, `source`, `occurrence`, `Literal/Ref
intent` — into one `associations` table, implying they share a status. They do not, per the design
reviews' own classification: `id` (the `(id,value)` edge) is **unconditional semantic core [SC]**;
`source` and `occurrence` are **conditional repository metadata [RC]** (present only when
provenance/retraction/Bag-merge is required); `Literal/Ref intent` is a **Profile interpretation** (E2/E3),
**not** an association-intrinsic column and not derivable from bytes. *Why it matters:* presenting them
uniformly is exactly the "smuggle richer metadata into Core" risk the batch exists to prevent — a reader
concludes E10 shows Core must carry source/occurrence/intent. *Minimal repair:* in E10 predictions and the
`collapse-loss` relation, tag each distinction with its layer (`id`=[SC], `source`/`occurrence`=[RC]-
conditional, `intent`=Profile-derived); state that carrying intent in the fixture is a modeling
convenience, not a claim that intent is association-level state.

**F-E10b / low / l.142–146 (fixtures).** The discriminating power depends on the fixture actually
containing byte-identical values that differ in ≥1 distinction; the plan lists this but does not pin it as
a *required minimum*. *Repair:* Acceptance must require the `collapse-loss` output to be non-empty by
construction (at least one occurrence pair and one source pair collapsed by content-key-only), else the
Demonstration is vacuous.

### E11 — Pinned Snapshot Survives History GC

**F-E11a / medium-high / l.170, l.180, l.193 (method class; reachability fixtures; negative control).**
**Hidden self-containedness assumption.** E11's negative control tests a *broken pruner* (deletes an object
reachable from a pinned root). It does **not** test the more dangerous case: a **correct pruner over a root
whose declared closure is incomplete** — e.g., the pinned root references a shared content object also held
by unpinned `r2`, or a Profile bundle needed to interpret a `Ref`, and reachability-from-pin fails to mark
it. Then state reproduction fails *even with a correct pruner*, because "the root is self-contained" was
assumed, not verified. *Why it matters:* the whole E11 claim ("pinned state survives GC") is true **only
if** roots are self-contained; the fixture makes them self-contained by fiat, so the interesting failure is
untested and the Demonstration silently assumes its conclusion. *Minimal repair:* add a Comparison arm with
an **under-specified root** (closure omits a shared content object and/or a referenced Profile bundle),
showing state reproduction fails; make "self-containedness" a *checked property of the root closure*, not a
fixture axiom.

**F-E11b / low-medium / l.188, l.192 (byte-vs-semantic reproducibility).** The plan *predicts* the
byte-vs-semantic reproducibility split but gives it **no output relation**; `Required Outputs` are
`retained-objects / checkpoint-state / lost-history / provenance-boundary`. *Why it matters:* a predicted
distinction with no observable is unfalsifiable and easy to drop. *Repair:* either add a
`reproducibility-boundary` relation (semantic-repro row present, byte-repro row `unavailable` unless
encoding-version pinned), or record it explicitly as a non-TSV structural flag (as E6–E9 did with Flags).

**F-E11c / low / l.187 (provenance boundary).** Good that it separates in-association vs in-operation
provenance; ensure the fixture actually stores *some* provenance only in operations (so its loss is
observable), else `provenance-boundary` is vacuous. *Repair:* Acceptance pins one operation-only provenance
field that disappears after GC.

### E12 — Occurrence-tagged State Merge Without Retained History

This is the batch's crux (it operationalizes Correction 1). The core Demonstration is sound; two gaps
threaten a passing-but-wrong result.

**F-E12a / high / l.215, l.221 (idempotent case; predictions).** **Tag-minting is assumed away, and the
idempotency arm masks tag collision.** The fixture pre-supplies distinct tags `occ-a`, `occ-b`. But the
entire "tags-in-state suffice" claim depends on independent writers minting **collision-free** tags
**without coordination** — a problem the plan defers everywhere else (UUID/writer-id schemes undecided).
The "same tag → converges to 1" case is presented as *correct idempotency*, but it is byte-for-byte the
*failure mode* of a tag **collision** (two different occurrences accidentally sharing a tag → silently
merged to 1, an occurrence lost). The fixture cannot distinguish intended reuse from collision. *Why it
matters:* without stating tag-minting as an out-of-scope precondition, E12 GREEN over-reads as "tags in
state are sufficient," when it is sufficient *only given* a collision-free minting scheme it does not
model. *Minimal repair:* state explicitly (predictions + Rejectable Overclaims) that **collision-free tag
minting is a precondition, not a result**; the idempotent arm assumes *intentional* reuse; a real collision
would be an undetected fault this fixture cannot catch.

**F-E12b / high / l.217, l.228 (observed-remove comparison; `targeted-remove`).** **Observed-remove needs
tombstones, which "current state = active tags" cannot express.** To distinguish "branch B *never saw*
`occ-a`" (add wins on merge) from "branch B *saw and removed* `occ-a`" (remove wins), the state must carry a
**per-occurrence tombstone / `status=retracted`** (OR-Set semantics), not merely presence/absence of active
tags. If the fixture models removal as tag-absence, the three-way merge with base `r0` will **resurrect**
removed occurrences — a wrong result that *looks* correct against a naively-authored expected TSV
(circular pass). *Why it matters:* this is a correctness bug in the fixture design that can produce a green
that means the opposite of what it claims. *Minimal repair:* the E12 state must carry retract-tombstones
(the [RC] `status` field from Correction 1); the plan must acknowledge (i) tombstones are additional
*state* metadata (still not history) and (ii) tombstone GC has its own resurrection hazard left out of
scope.

**F-E12c / low-medium / l.213–224 (non-generalization).** The plan disclaims general proof and
revert/audit/unpinned (good, l.224) but omits three limits it should name: no **real concurrency** (branches
are built sequentially in SQLite, one fixed interleaving), no **causal ordering** (no vector clocks), and
no **convergence under arbitrary interleavings**. *Repair:* add these to the non-generalization note and to
Rejectable Overclaims (already lists CRDT-as-product, l.233 — extend to "convergence proven in general").

### E13 — Dedup Domain and Tenant Boundary

**F-E13 / medium / l.240, l.257 (method class; negative control).** The "negative control"
`e13-negative-cross-tenant-dedup` is really the **global-key Comparison arm relabeled**, because the plan
deliberately refuses to decide the key scheme (l.252, l.263) — so there is no fixed GREEN invariant for a
broken evaluator to violate. A genuine negative control needs a protected invariant. *Why it matters:*
without a stated invariant, E13's "sensitivity" is illusory; it demonstrates a structural difference
(object-count 1 vs 2), not harness sensitivity to a broken guarantee. *Minimal repair:* pin the E13
invariant precisely — *"in the tenant-scoped arm, no physical object ID is shared across a declared tenant
boundary"* — and frame the negative control as detecting a scoped evaluator that leaks a cross-boundary
shared object ID. Label the whole experiment **structural observability only** (it already disclaims
security/oracle/Tenant-ontology, l.261–263 — keep that prominent). Consider reclassifying E13 primarily as
a **Comparison** (see dependency-order note).

### E14 — Stable Logical Reference Across Storage Rotation

**F-E14a / medium (would be high without its NC) / l.269, l.277, l.280 (method class; fixtures;
predictions).** **The core demonstration is a tautology.** The fixture *defines* `logical-a` as the stable
mapping and `storage-vN` as the changing one; concluding "logical reference is stable, storage reference
is not" is true by construction and cannot fail. The real question — whether a stable logical reference
(a `canonical_hash`) is *constructible* such that it survives rotation while `storage_hash` changes — is
exactly what opaque labels **assume rather than show**. *Why it matters:* a tautological GREEN adds no
knowledge and invites the overclaim that E14 "shows canonical/storage separation works." *Minimal repair:*
state explicitly that the stable logical reference is **assumed by fixture construction**; reframe E14 as a
*consequence* demonstration ("binding a checkpoint reference to storage identity breaks under rotation;
binding to a logical identity — **if one exists** — does not"), with existence/constructibility of that
logical identity declared out of scope and undecided (§22 Q12). The negative control
(`e14-negative-storage-id-as-logical-id`) is the **only** falsifiable content and must be named as such.

**F-E14b / low / l.291 (rejectable overclaims).** Good that it rejects adopting plaintext/ciphertext/keyed
hash; add the reciprocal: E14 does **not** show that a *content-stable* logical identity is achievable at
all (only what follows if it is).

### E15 — Unpinned Intermediate Requires Retained History

**F-E15a / medium-high / l.298, l.308, l.316 (method class; datasets; predictions).** **Two problems:
tautology risk and a missing discriminator.** (i) "A state you deleted and did not pin is unrecoverable
from what remains unless you kept the transitions that rebuild it" is near-tautological — the fixture
defines `r1`,`r3` as GC'd. Its non-trivial content is not *that* history is needed but **which** retained
information is the minimum sufficient one. (ii) The plan compares only `root-only` vs `retained-history`;
it omits the **checkpoint-labels-only** arm — showing that retaining pinned-root *labels* (or even all
pinned roots) still cannot interpolate the unpinned `r3`, whereas retained **ordered transitions** can.
Without that arm, E15 does not isolate *transition order* as the minimum, and does not distinguish it from
checkpoint labels or from wall-clock as-of. *Why it matters:* as written, E15 reads as "deleted state is
gone" (trivial); its intended contribution is "the minimum history-shaped information that answers an
unpinned as-of query is *ordered transitions*, not labels and not timestamps." *Minimal repair:* add a
`checkpoint-labels-only` comparison arm that also returns `unavailable` for `r3`; keep wall-clock explicitly
out of scope (l.316) and show transition-order alone suffices.

**F-E15b / medium / l.302, l.376 ("minimum" language; revision record).** **"Minimum requirement" is
conflated with "minimum retention."** The plan (and, candidly, my own content-addressed review) calls
unpinned reconstruction the *smallest* history-shaped requirement. It is the smallest requirement that
state+roots **cannot** satisfy at all (a qualitative threshold), but reconstructing an *arbitrary* unpinned
instant demands retaining *enough transitions to rebuild any point* — potentially the **entire** ordered
log, i.e. the **largest** retention burden, not the least. H2 (attribute the current value to the act that
set it) may need far less retained data. *Why it matters:* calling H3 "minimal" invites the reading that
retained history is cheap; it is qualitatively-forcing but quantitatively-heavy. *Minimal repair:*
distinguish "minimum *capability* that forces retained history (state+roots provably insufficient)" from
"minimum *quantity* of history to retain (large for arbitrary unpinned reconstruction)"; do not describe H3
as the cheapest history.

**F-E15c / low / l.314 (expected `history-replayed-state`).** The reconstructed `r3` state must be
hand-folded from `t1..t3` **independently** of any evaluator output, or the expected TSV is reverse-derived
(circularity). E15 is especially prone because folding is error-prone. *Repair:* Acceptance/expected-output
review must record the hand-derivation of `r3` with its inputs, per the recording rule (l.64).

---

## Cross-cutting findings

**F-X1 / medium / l.361, l.329–337 (Selection Exclusion not extended to new sensitive bytes).** E13 introduces
"opaque secret bytes" and E10 a "shared-value"; the plan mentions Selection Exclusion is "maintained"
(gate 8) but does not **extend the E4 narrow invariant to the new sensitive bytes** as E6–E9 did (no
secret/sentinel bytes in any E10–E15 output relation, including `collapse-loss`, `shared-object-observation`,
diagnostics). *Repair:* Acceptance must require a scan that the E13 secret and any sentinel do not appear in
any E10–E15 expected output, and add a fixed marker if a control injects one.

**F-X2 / low / l.97, l.343–344 (manifest granularity + schema.sql prepend).** Each dataset variant that
differs in *source data* (E11 full/pruned, E12 branch-A/B/merged/idempotent/observed-remove, E13
global/scoped, E14 pre/post-rotation, E15 root-only/retained-history) must be a **separate source file +
manifest row**, and each output relation a **separate evaluator+expected row** (the harness is one-source-
one-evaluator). Also, `schema.sql` **always prepends `CREATE TABLE pairs`**: no E10–E15 source may
`CREATE TABLE pairs` (would error "already exists"); new table names must not collide. *Why it matters:*
under-planning granularity produces malformed manifests or accidental table collisions; it also means
E10–E15 will add many rows — the independent recount (below) must expect that. *Repair:* Acceptance's
handoff checklist should enumerate per-relation manifest rows with explicit `ORDER BY`, and note the
always-present `pairs` table.

**F-X3 / low / l.344, l.360 (regression recount).** Good that the plan requires E1–E9 (101) + legacy (3) +
7 existing negative controls to not regress. *Repair:* require an **independent `awk` recount** of E1–E9
subset (still 101) and confirmation that the 7 existing self-tests stay green, as the E6–E9 Acceptance did.

**F-X4 / info / l.345 (self-test condition).** The plan says "inner status 1 と固有 marker"; ensure
Acceptance pins the **conjunction** (outer green *iff* inner exit 1 **and** the specific marker matched),
matching E6–E9. Currently adequate at plan level.

**Positive controls worth crediting:** dedicated `e10-e15-expected-output-review.md` before fixtures
(l.80, l.105) — the strongest anti-circularity mechanism from E6–E9 is carried forward; opaque-label
discipline (l.55); explicit ISO Identity/handle terminology (l.30–47); per-E Rejectable Overclaims;
Cross-experiment invariants 1–7 (l.331–337). These materially reduce smuggling risk.

## Dependency Order, and whether E13/E14 should be postponed or sharpened

The order (l.116–128) is **sound**: E1/E6→E10→E12 (occurrence separation before occurrence-merge),
E7→E11→E15 (snapshot/pin before unpinned reconstruction), E10→E13 and E10→E14 (dedup boundary before
domain/rotation). No ordering error.

**E13 and E14 are the weakest and should be sharpened or postponed.** Both are structural Comparisons over
undecided areas (dedup key scheme; canonical/storage hash) the plan explicitly will not decide; E13's
negative control is a relabeled Comparison arm (F-E13) and E14's demonstration is tautological (F-E14a).
Their falsifiable content reduces to two narrow markers (cross-boundary sharing; storage-id-as-logical-id).
*Recommendation:* **keep but sharpen** per F-E13/F-E14 (state the protected invariant; declare the stable
logical reference assumed-by-construction), OR **postpone** E13/E14 to a later batch once the dedup-domain
and canonical/storage questions are nearer decision. Do **not** run them as-is with security/crypto-adjacent
framing. E10, E11, E12, E15 carry the batch's real falsifiable weight and should not wait on E13/E14.

## Strongest argument AGAINST running this batch

Most E10–E15 GREEN arms are **constructive Demonstrations of definitions the two design reviews already
reached**: separate tables trivially keep bytes and associations distinct (E10); a self-contained root by
construction survives GC (E11); pre-minted distinct tags trivially merge (E12); a label defined as stable
is stable (E14); a deleted-unpinned state is unrecoverable (E15). Their outputs are **true by construction**;
falsifiable weight lives in six negative controls, two of which (E13, E14) are weak or tautology-adjacent.
So the batch largely **re-encodes the reviews as SQL** at the cost of a large fixture/manifest surface,
adding modest new falsifiable knowledge. A leaner batch — **E10, E11, E12, E15 sharpened; E13/E14
deferred** — would capture the genuinely discriminating negative controls (association-collapse,
prune-pinned/root-incompleteness, content-key-merge, current-for-unpinned) with less ceremony.

*Rebuttal (why running a sharpened batch is still worth it):* the value is not new theory but (a) turning
the corrections into **regression-guarded negative controls** the harness re-runs forever, (b) forcing the
**independent expected-output derivation** that has repeatedly caught circular reasoning in E1–E9, and (c)
making the **occurrence-tag-vs-history** and **pin-vs-audit** boundaries executable rather than prose. That
justifies E10/E11/E12/E15; it does **not** by itself justify E13/E14 as currently framed.

## Rejectable Overclaims (batch-level; Acceptance must pin)

- GREEN Demonstrations falsify the hypothesis. (Only the negative controls carry falsifiable weight.)
- E12 proves retained history is unnecessary **in general**. (It shows only: for *merge*, on this fixture,
  given collision-free pre-minted tags **and** tombstoned state.)
- E13/E14 establish any **security, cryptographic, canonical-encoding, key-rotation-safety, or Tenant/Realm-
  ontology** property.
- E14 shows a content-stable logical identity is **constructible** (it assumes one exists).
- E15 establishes **time semantics**, or that reconstructing unpinned state is **cheap**.
- Any of content hash / occurrence tag / snapshot root / manifest is promoted to **Core primitive** or to
  **Digital Identity**. Opaque labels (`content-*`, `storage-*`, `occ-*`, `root-*`) are treated as adopted
  encodings.
- source / occurrence / status / Profile-version are recorded as **unconditional Core columns** (they are
  conditional [RC] / selection inputs — F-E10a).

## Required Acceptance Gates (before any fixture)

1. Per-E pinned RED positive outputs, plus the six negative-control identities (inner status **1** **and**
   the specific marker: `e10-negative-association-collapse`, `e11-negative-prune-pinned-object`,
   `e12-negative-content-key-merge`, `e13-negative-cross-tenant-dedup`, `e14-negative-storage-id-as-logical-id`,
   `e15-negative-current-for-unpinned`).
2. **E10:** layer-tag id[SC] / source·occurrence[RC-conditional] / intent[Profile-derived]; require
   `collapse-loss` non-empty by construction (F-E10a/b).
3. **E11:** add a **root-incompleteness** arm distinct from the prune-pinned NC; give byte-vs-semantic
   reproducibility a relation or a declared flag; ensure operation-only provenance exists to be lost
   (F-E11a/b/c).
4. **E12:** carry **per-occurrence tombstones/`status`** in state for observed-remove; declare
   **collision-free tag minting** out of scope; name idempotency-vs-collision ambiguity and
   no-real-concurrency/causality limits (F-E12a/b/c).
5. **E13:** state the scoped-arm invariant (no cross-boundary shared object ID) and label the experiment
   **structural observability only**; reclassify toward Comparison (F-E13).
6. **E14:** declare the stable logical reference **assumed by construction**; reframe as a consequence
   demonstration with the NC as its falsifiable core (F-E14a/b).
7. **E15:** add a **checkpoint-labels-only** insufficiency arm; distinguish transition-order (sufficient)
   from wall-clock (out of scope); separate "minimum capability" from "minimum retention"; hand-derive
   replayed `r3` independently (F-E15a/b/c).
8. Extend **Selection Exclusion**: no secret/sentinel bytes in any E10–E15 output relation (F-X1).
9. **Regression:** E1–E9 = 101 + legacy 3 + 7 existing negative controls unchanged; independent `awk`
   recount; note the always-prepended `pairs` table and per-relation manifest granularity with explicit
   `ORDER BY` (F-X2/X3).
10. Independent **expected-output derivation** file authored before fixtures; no copy-from-evaluator
    (l.64–65).

## Verdict

**VALID AFTER CHANGES.** The plan's judgment power, method-class discipline, terminology, tool boundary, and
fidelity to the corrected design reviews are sound, and it correctly defers detail to Acceptance. It is not
`invalid`: no finding shows an experiment that cannot be repaired or that is inherently circular beyond
repair. It is not yet `valid`: four findings (**F-E11a** hidden self-containedness, **F-E12a/b** tag-minting
and missing tombstones, **F-E14a** tautology, **F-E15a/b** tautology + minimum-conflation) would, if left
unaddressed, let an experiment pass while assuming or mis-stating its conclusion. Proceed to author
`ACCEPTANCE-E10-E15` **only after** the Required Acceptance Gates fix those, and reconsider E13/E14 scope
(sharpen or postpone) per the dependency-order note. No PLAN edit is strictly required; the corrections
belong in Acceptance and fixture construction.

The single change to make my verdict `valid` rather than `valid after changes`: the Acceptance contract
must pin gates 2–7 (the per-experiment repairs) and gate 8 (Selection Exclusion), with E11 root-
incompleteness and E12 tombstones as blocking items.

## References

- [PLAN-E10-E15.md](../PLAN-E10-E15.md)
- [Content-addressed State and History Evaluation](content-addressed-state-and-history-evaluation.md) — incl. Correction 1 (layer classification; occurrence-ID-in-state vs retained history; H1–H3)
- [Operation, History, and the ID/Identity Terminology](operation-history-design-evaluation.md)
- [Licium Minimal Data Model](../../docs/licium-minimal-data-model.md) — §2, §3, §5, §7, §8, §22
- [Licium Design Documentation](../../docs/DESIGN.md)
- [E6–E9 Plan](../PLAN-E6-E9.md) · [E6–E9 Acceptance (incl. Correction 1)](../ACCEPTANCE-E6-E9.md) · [E6–E9 Exit Audit](../EXIT-AUDIT-E6-E9.md)
- [E1–E5 Plan](../PLAN.md) · [E1–E5 Exit Audit](../EXIT-AUDIT.md)
