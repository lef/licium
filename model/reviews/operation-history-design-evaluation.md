---
Type: REVIEW
Updated: 2026-07-16T02:56:48+09:00
Status: draft
Tags: licium, design, terminology, operation, history, event-sourcing, jj, replay, identity, evaluation
Description: E1–E9の記録と設計docsから独立に評価する二問と、独立したjj比較節。(1) ID対Identityの用語監査（「作用や履歴にidentityを与える」は誤りでIDが正しいか）。(2) E7が露呈させた current-state対operation-history対hybrid の設計哲学の分岐。加えてjjを主要比較対象として構造的同型と破綻点を対応づける（event sourcingへの類推短絡を禁じる）。E7が証明することと決められないことを分離し、provisionalな推奨と、SQL実験ではなくユーザーの設計価値を要する問いで締める。
---

# Operation, History, and the ID/Identity Terminology: A Design Evaluation

## Provenance and Intent

- Author role: independent design evaluator. This document is a durable evaluation, **not** a
  specification, a decision, or a new experiment. It decides nothing on the User's behalf.
- Inputs read: `PLAN.md` / `ACCEPTANCE.md` / `RESULTS.md` / `EXIT-AUDIT.md` (E1–E5);
  `PLAN-E6-E9.md` / `ACCEPTANCE-E6-E9.md` (incl. Correction 1) / `RESULTS-E6-E9.md` /
  `EXIT-AUDIT-E6-E9.md`; `reviews/e6-e9-expected-output-review.md`;
  `docs/DESIGN.md`, `docs/licium-minimal-data-model.md`, `docs/identity-generation-hypothesis.md`.
- Method: quote the established terminology and the experiment evidence verbatim where a claim rests on
  it; separate what the experiments *entail* from what they merely *illustrate*; give each option its
  strongest argument and its smallest counterexample; label every recommendation provisional.
- Scope limit: E1–E9 are disposable SQLite/POSIX models on narrow fixtures. Nothing here approves Licium
  Core, a Rust type, a backend schema, event sourcing, or publication. The evidence bounds *information
  requirements*, not storage or architecture.
- This file is authoritative; terminal output is not.

---

## Part 1 — Terminology Audit: `ID` versus `Identity`

### The claim under audit

> `ID` は identifier / reference handle を意味し、`Identity` は selected values と relations から構成される
> Digital Identity / Identity View を意味する。したがって「必要な作用や履歴に **identity** を与える」は
> 誤りであり、「必要な作用や履歴に **ID** を与える」であるべきだ。

The exact phrase `必要な作用や履歴にidentityを与える` does **not** appear in the repository (`grep` clean);
it is audited as a proposed wording, not an existing line. The nearest in-repo uses are
`assertion occurrence に **identity** を与える fixture` (`PLAN-E6-E9.md:206`) and
`Selector result へ永続 **ID** を与える条件` (`licium-minimal-data-model.md:669`).

### What the established terminology actually fixes

The distinction the claim asserts is **already normative** in the design docs, and it is precisely the
ISO/IEC 24760 distinction:

- `licium-minimal-data-model.md` §2: *"Identifier と Identity は異なる。Identifier は Identity を指し示す
  ための属性または属性集合であり、Identity 本体ではない。"* Identity is *"ある Entity に関連する特定の属性
  の集合"* — a **selected set of values/relations**, produced by a Selector (§6:
  `IdentityView = Select(StoreSnapshot, Selector, Context)`).
- §4.1: `ID` は *"一つの識別系の中で一意であるべき内部識別子"* — an internal **handle**.
- §7 is decisive and on-point: it separates `Logical ID` (*"Value 集合を参照するための識別子"*) and
  `Content/Storage ID` (a hash), then states outright: **"Storage ID があることは、すべての entry が
  意味上の Identity を持つことを意味しない。"** Giving a thing an ID is explicitly *not* giving it an Identity.
- `DESIGN.md`: *"Identity emerges from values and relations"*; Directory and projections are **consumers**,
  not identities.

So in Licium's reserved vocabulary, `Identity` is a **composed product** (a View); `ID` is a **handle**.

### What operations and history actually need

E6 and E7 tell us exactly what role operations/history play, and it is the handle role:

- E6's independent retraction works only when a retract can **target** a specific prior operation
  (`op-3 retract op-1`; source `same_source_operations.target_op = 'assert-1'`). What that requires is a
  *reference handle* on the operation — an **ID**. E6's own Question frames it as
  *"entry identity ではなく operation identity で十分な条件"* and the Acceptance **rejectable overclaim** is:
  *"operation ID / occurrence ID を Core 第三列または Core primitive 採用と記す"* — i.e., the op handle is
  explicitly forbidden from being promoted to a Core Identity.
- E7's replay indexes checkpoints by **label** (`c0..c5`) and reconstructs Views by folding ordered
  operations. Checkpoints and operations are addressed by handles; the *Views* they reconstruct are the
  identity-bearing artifacts.

An operation or a checkpoint is not *"a specific attribute set selected for a purpose."* It is a thing you
**name so you can reference, target, replay, or merge it.** That is definitionally an `ID`, not an `Identity`.

### Verdict (provisional): the wording is wrong within Licium's vocabulary — `IDを与える` is correct

Under the terminology the docs already fix, **`identityを与える` is a category error and should be
`IDを与える`** (most precisely `識別子(ID)を与える`). Assigning a handle to an operation/history entry is
the ID operation; calling it "giving it an identity" collides with the reserved Digital-Identity sense and,
worse, **silently prejudges Part 2's fork** — it frames operations as first-class identities/truth
(option B), which no experiment has decided. Using `ID` keeps operations as neutral handles and leaves the
architecture question open. The terminology fix and the architectural neutrality are the same fix.

### Steelman and smallest counterexample against my own verdict

There is a legitimate word-sense where `identity` is not wrong: **"operation identity" as individuation** —
the identity *conditions* of an operation ("when are two operations the same one?"). E6/E7 use this sense
in English ("operation identity," "action identity," "history equality"), and E7's `history-equality`
relation is literally about identity-conditions over operation sequences. Under that reading,
*"作用や履歴に同一性(identity conditions)を与える"* is coherent.

Smallest counterexample to my verdict, therefore: if the author demonstrably means *individuation* (giving
operations distinguishable identity-conditions so `op-1 ≠ op-2`), the sentence is not conceptually wrong —
only ambiguous. But even then the Licium-consistent repair is **not** the katakana `identity` (reserved for
Digital Identity); it is either `ID`/`識別子` for the handle, or an explicit `同一性/identity conditions` if
individuation is truly meant. In both branches, bare `identityを与える` should be rewritten. The verdict
survives; it downgrades from "conceptual error" to "at best reserved-term collision, at worst category
error," and the corrective wording is the same.

**Confidence:** high that `identityを与える` is at least a reserved-term violation; medium on which repair
(`ID` vs `identity conditions`) fits, because that depends on the author's intent, which is a Part-2
design-value question, not a lexical one.

---

## Part 2 — The Design-Philosophy Fork Exposed by E7

### What E7 *proves* (entailed by the fixtures)

1. **Current-state alone cannot answer historical questions.** A two-column `current_pairs` table asked for
   `c3` cannot reconstruct it; the honest output is an explicit `unavailable` diagnostic, and silently
   returning current-for-historical is a *detected* fault (negative control fires at the discriminating
   empty checkpoint `c4`). This is a `Demonstration` (constructive information-loss), not a mere preference.
2. **Ordered operations suffice to reconstruct each checkpoint** (`c0..c5` active-assertion sets and
   Set-collapsed Views all rebuild) — again a `Demonstration`: it follows constructively from folding an
   explicit order. Its *falsifiable* weight lives only in the negative control, not in the GREEN fold.
3. **View equality, history equality, and snapshot-reference equality are three different relations.**
   `history-a` (`assert`) and `history-b` (`assert; retract; assert`) yield an **equal current View**
   (`x|y`, under declared Set-collapse) but **unequal histories** (1 op vs 3 ops). Same View ⇏ same history
   ⇏ same snapshot reference.
4. **Replayability is an information property, not a storage layout.** The fixtures encode operations as
   ordinary rows with an explicit `seq` column and never rely on `rowid` or insertion order. The
   reconstruction depends on *recoverable ordered operation information*, however stored.

Paired with E6: **independent retraction requires per-operation (or per-occurrence) targetable handles**;
a pair-wide current-state `DELETE` erases a co-asserted value from another source (cross-source RED = View
empties), and a count-only schema cannot even *name* which of two same-source assertions survived
(`same-source-active-occurrence` = ∅ vs op-target `assert-2`, while both correctly show `count=1`).

### What E7 *cannot* decide (out of the fixtures' reach — and the records say so)

- **Whether operations are the source of truth.** E7 shows current-state is *insufficient for history*; it
  does **not** show operations must be *authoritative*. `EXIT-AUDIT-E6-E9` Gate 14 explicitly refuses to
  read acceptance as *"event sourcing"* or *"operation identity … adoption."*
- **Snapshot identity, freshness, transaction, concurrency.** Acceptance E7 rejectable overclaim: these are
  *not* decided. `snapshot-reference-equality` is only a comparison of **fixture checkpoint labels**.
- **Retention, physical deletion, GC, compaction.** Cross-experiment invariant: *"logical retraction は
  pair の物理削除や GC を意味しない."* Replayability and byte-retention duration are separate questions
  (`PLAN-E6-E9` E7 prediction 5).
- **Generalization beyond Set-collapse.** The View-equality result is pinned *under declared Set-collapse*
  and must not be extended to occurrence/multiplicity branches (still open from E1).
- **Byte-level vs semantic reproducibility of past Views** (open since E5; `licium-minimal-data-model` §7,
  candidate-invariant note).

### The load-bearing separation: logical operation semantics ≠ physical append-only storage

This is the crux, and the evidence answers it cleanly. E6/E7 impose **information-recoverability
requirements**:

- *R1 (retraction):* it must be recoverable which prior assertion a retraction targets, per source and per
  occurrence, so one can be withdrawn without collapsing another.
- *R2 (replay):* the ordered set of operations (or an equivalent) up to a labelled checkpoint must be
  recoverable to reconstruct that checkpoint's View.
- *R3 (equality):* View-equality, history-equality, and reference-equality must be separately computable.

None of R1–R3 names a physical layout. Each is satisfiable by **multiple** storage strategies: (a) an
append-only operation log; (b) current-state rows plus tombstones plus `source`/`occurrence` columns; (c)
periodic materialized checkpoints plus forward deltas; (d) a CRDT of add/remove sets. `DESIGN.md` already
lists this as a kept-separate question (*"Logical operations and immutable/replayable views versus physical
deletion and garbage collection"*), and `licium-minimal-data-model` §8/§10 already treats Directory and
current View as **rebuildable projections**, not as the ledger.

**Provisional answer to the posed sub-question:** *logical operation semantics do **not** require physical
append-only storage.* Append-only is **one** implementation that buys tamper-evidence, trivial merge, and
cheap audit; the semantics can also be met by tombstoned current-state or checkpoint+delta. What the
semantics forbid is a representation that **destroys** R1–R3 (e.g., pair-wide current-state with no source
or occurrence information). The `jj` borrowing (`§10`) is for *"operation log, undo/restore, conflict as
first-class"* as a **conceptual** source; it is an analogy, and — per the task's own caution — it is not
evidence that Licium must be event-sourced.

### The three options

**Option A — Current-state authoritative, history optional.** The `ID:Value` current View is the truth;
operations are a discardable convenience log.
- *Strongest argument:* it is the minimal core (`ID → Bag<Value>`, three ops) and the natural fit for NHI —
  millions of seconds-lived identities whose history no one will ever query (`§7` warns against forcing
  entry lifecycle onto ephemeral occurrences). Cheapest storage, simplest single-writer SQLite embed, no
  synchronization invariant.
- *Smallest counterexample:* **E6 cross-source independent retraction.** Two sources assert `x:y`; `source-a`
  retracts. Current-state-only (pair-wide) loses `source-b`'s live assertion (View → ∅). A cannot express
  this without smuggling operation/occurrence information back in — at which point it is no longer "history
  optional." One retraction breaks it.

**Option B — Operation-history authoritative / event-sourced.** Operations are the source of truth; every
View (including current) is a projection of the log.
- *Strongest argument:* it is the **only** option that natively gives audit/provenance ("who asserted what,
  when, what was independently retracted"), principled **merge of concurrent add/remove** across distributed
  backends (SQLite→Spanner; `§9` Guarantee Profiles, `§10` merge, open Q10), and `jj`-style undo/restore —
  none reconstructable from current state alone.
- *Smallest counterexample:* **E7 SEPARATION + NHI.** `history-a` and `history-b` produce the *same* current
  View; if a consumer only needs the current Identity View (the common NHI case), B forces retaining and
  replaying 3 operations where the product needs 0 history. An authoritative, ever-growing log for values
  nobody audits contradicts `§7` (no forced lifecycle) and collides head-on with **retention/erasure**: if
  a retracted secret or PII must be *physically* erased, an authoritative append-only log cannot be the
  truth without compaction/crypto-shredding — i.e., B cannot be *both* authoritative *and* erasable without
  extra machinery.

**Option C — Hybrid: current View authoritative-for-reads + retained operations/checkpoints for
lineage.** The current Identity View / Directory is the primary, rebuildable read model; operations and
labelled checkpoints are retained (bounded by retention/GC) as the lineage/merge substrate.
- *Strongest argument:* it is the *only* option that simultaneously satisfies E6 (retraction needs
  targetable operation handles), E7 (replay needs retained ordered operations), and the **existing** design
  (`§8` Directory-as-rebuildable-projection, `§15` L0 data / L1 Repository State as distinct layers). It
  matches the two sub-questions the docs already separate (logical ops vs physical GC; composition vs
  deletion).
- *Smallest counterexample:* **operational complexity / drift.** C introduces a synchronization invariant —
  *current View must equal the fold of retained operations* — that can drift and creates a new bug class
  (View ≠ replay), plus roughly double storage and a compaction policy. For a single-writer SQLite library
  embed with no audit requirement, that is pure overhead over A; the invariant is a liability that A never
  has.

### Dimension-by-dimension

| Dimension | A (current-state) | B (event-sourced) | C (hybrid) |
|---|---|---|---|
| **Replay to checkpoint** | impossible (E7 RED) | native | native, bounded by retention |
| **Independent retraction (E6)** | fails cross-source unless it re-adds op/occurrence info | native | native (op handles retained) |
| **Audit / provenance** | none beyond "now" | strongest | present while retained; policy-bounded |
| **NHI / ephemeral** | best fit; zero overhead | worst fit; forced log growth | fit **iff** retention/GC aggressively drops ephemeral logs |
| **Merge / distributed (SQLite→Spanner)** | needs single-writer-per-key or loses updates | natural (ops/CRDT converge) | natural; read model rebuilt per backend Profile |
| **Retention / GC** | trivial (state only) | conflicts with authoritative log; needs compaction/shred | **the** hard part; GC must respect reachability/holds (`§10`) |
| **Compaction** | n/a | mandatory, and it *rewrites truth* | compaction folds to checkpoints; truth = View, so safer |
| **Operational complexity** | lowest | high (projections, log infra, replay tooling) | highest coupling (two stores + sync invariant) |
| **Logical vs physical** | may under-serve logical R1–R3 | conflates logical truth with physical append-only | cleanest separation: logical R1–R3 as recoverability, physical layout per Profile |

### Selection criteria (which facts decide the fork)

1. **Do consumers ever need historical/as-of Views or an audit trail?** No → A is sufficient and preferred.
   Yes → A is out.
2. **Is independent per-source/per-occurrence retraction a product requirement?** Yes → operation/occurrence
   handles must be recoverable → not plain A.
3. **Is concurrent multi-writer merge required (distributed backend)?** Yes → operation/CRDT semantics
   needed → B or C. No (single-writer-per-identity) → current-state merge may suffice.
4. **Is there a physical erasure/retention obligation** (secret rotation, right-to-erasure) on a bounded
   schedule? Strong obligation → an *authoritative* append-only log (B) is disfavored; C or A with tombstone
   compaction.
5. **Is reproducibility required at byte level or only semantic level?** (open since E5) Byte-level pushes
   toward retaining source bytes/checkpoints; semantic-level relaxes it.
6. **What is the operational-complexity budget and the deployment target?** Library-grade SQLite embed →
   simplicity-first (A, or C with a *thin* op log). Spanner-scale audited service → lineage-first (C, or B
   where audit is the product).
7. **Need this be one global answer?** Per `§9` Guarantee/Capability Profiles, the fork can be resolved
   **per deployment**: the logical contract (R1–R3) is fixed; the physical option (A/B/C-style storage) is a
   backend Capability. This is the most Licium-consistent framing and may dissolve the "pick one" pressure.

### Provisional recommendation (clearly provisional)

**Provisional:** adopt the **logical contract of C without committing to event sourcing (B) as storage.**
Concretely:

- Fix the **logical requirements** R1–R3 (targetable retraction, checkpoint replay, three separate
  equalities) as the semantic contract that *every* backend must satisfy — this is what E6/E7 actually
  earned.
- Keep the **current Identity View / Directory as the authoritative-for-reads, rebuildable projection** the
  design already commits to (`§8`, `§15`), **not** demoted to a mere fold of an authoritative log.
- Treat **operation/checkpoint retention as a Capability Profile**, not a Core mandate: a minimal SQLite
  embed with no audit need may retain little (A-like) and still satisfy R1–R3 via source/occurrence columns
  + tombstones; an audited or multi-writer deployment retains an operation log and checkpoints (C/B-like).
- Do **not** promote operation ID / occurrence ID to a Core third column or Core primitive (E6 rejectable
  overclaim), and — closing the loop with Part 1 — **name these handles `ID`, never `Identity`**, so the
  storage choice stays open.

Rationale for provisional-C-as-logical-contract over B: B's "operations are truth" over-reads E7 (which
proved insufficiency-of-current-state, not authority-of-operations), fights NHI and erasure, and imports an
undecided architecture. Rationale over A: A is falsified for any deployment that needs cross-source
independent retraction, replay, audit, or multi-writer merge — which the NHI/workload and Zanzibar/Macaroon
consumers (`§12`, `§13`) plausibly do. The honest evidentiary status: **E1–E9 justify the logical contract;
they do not justify a storage architecture.** That gap is a values question, below — not another SQL run.

**Confidence:** medium on "logical C-contract," because it rests on likely-but-unconfirmed consumer needs
(audit, multi-writer). Low on any specific *physical* layout — deliberately, since no experiment addressed
storage, retention math, or concurrency.

---

## jj (Jujutsu) as the Primary Comparison Object

`jj` appears in `licium-minimal-data-model.md` §10 as the borrowed source of *"operation log, repository
view, undo/restore, conflict as first-class."* It is the most load-bearing analogy in the design, so it
deserves a critical, independent mapping — and an explicit firewall against the fallacy the task names:
**"jj も履歴を持つから Licium も event sourcing"** is invalid, and, as shown below, it also *misreads jj*.
(Factual basis for the jj mechanics below: local `jj` 0.43 `help`; a 2026-07-16 correction fixed three
errors in an earlier draft — single-working-copy, "operations are rewritable," and conflation of the two
graphs.)

### Two distinct graphs (do not conflate)

jj maintains **two** separate DAGs, and the analogy fails the instant they are merged into one:

- The **commit graph** — the content history of changes. `rebase` / `squash` / `abandon` **rewrite** it:
  they produce **new commit objects** (new commit IDs) while preserving stable **change IDs**. Content
  history *as presented* is freely mutable here; rewriting is a first-class feature.
- The **operation graph** — the meta-history of repo *states* (`jj op log`). `jj op restore` and
  `jj op revert` / `undo` do **not** overwrite an earlier operation; they **append a new operation** whose
  effect reconstructs or inverts an earlier state. The operation graph is itself a **DAG that branches**
  (concurrent commands, multiple workspaces) **and merges**, and `jj op abandon` + reachability GC can
  **drop** operations from it.

So "jj rewrites history" is true of the **commit graph** and **false** of the **operation graph** (which is
append-mostly but abandon/GC-bounded). Every row below states which graph it means; the earlier draft's
blanket "operations are rewritable" was wrong.

### Concept-by-concept mapping

| jj concept | Licium counterpart | structurally homomorphic? | where the analogy breaks (Identity-domain) |
|---|---|---|---|
| **global repo view** vs **workspace-local `@`** working-copy commits (jj supports **multiple workspaces, each with its own `@`**), auto-snapshotted | shared snapshot vs **N** purpose-specific Identity Views per snapshot (`§8`) | **closer than it first looks** — jj already separates a global repo view from *plural* workspace-local currents, echoing Licium's many-Views-per-snapshot | jj workspaces are still **whole-repo** views; Licium Views are **Selector-scoped** and carry a **non-leakage** invariant (E4) and a purpose/Profile axis jj has no concept of. (Correction: the earlier "jj has one linear working copy" was wrong.) |
| operation log (`jj op log`, `undo`, `op restore`) | retained operation history (E6/E7) | **strong** as a *mechanism* | jj can retain liberally (small, private, single-trust repo); NHI generates high-cardinality ephemeral operations → **retention/GC and erasure** pressure voids the "keep every op for undo" affordance (`§7`). |
| **change ID (stable) vs commit ID (content hash)** | **Logical ID vs Content/Storage ID (`§7`)** | **near-isomorphic — the cleanest mapping** | jj's change ID names a *mutable line of development*; Licium's Logical ID names a *Value-set reference*. Per Part 1, **both are `ID`s, not `Identity`s** — jj's change ID is emphatically not a "digital identity." |
| per-operation repo view / snapshot | checkpoint View `c0..c5` (E7) | **structural** — fold operations → view at a point | a jj view is one **global** repo state; a Licium checkpoint is **per-Selector** and must satisfy selective disclosure. jj never asks "which values must this view exclude." |
| **commit-graph** rewrite / rebase / squash / **abandon** (distinct from **operation-graph** restore/revert/abandon) | logical retraction (E6) | **weak/misleading** if the two graphs are conflated | commit-graph rewrite mutates *content-history presentation* (a jj feature); it is **not** the operation log. E6 models Licium retraction as an **append** (`retract` op targeting a prior op). Whether Licium *permits* commit-style history rewrite or *requires* append-only, provenance-preserving retraction is **undecided / requirement-dependent** — it would follow from an audit/authorization requirement Licium has not yet adopted. Do not assert it as fixed. |
| reachability + GC of unreachable objects | retention / Epoch / reachability / purge (`§10`) | **strong** structurally | jj GC serves **disk economy** in a trusting repo; Licium GC must reconcile **erasure obligations** (right-to-erasure, secret rotation) *against* **retention/audit holds** simultaneously — a policy engine, not a cleaner. |
| immutable objects (blob/tree/commit) under mutable refs (bookmarks, op head) | **candidate** immutable/content-addressed `ID:Value` bytes under a mutable current View/Directory projection (`§8`, restic/rustic `§11`) | **strong isomorphism** *if* Licium adopts content-addressed immutable bytes | whether Core commits to **immutable ID:Value bytes / canonical encoding is undecided** (`§7` leans that way but does not fix it; `§22` Q12 open) — stated here as provisional, not settled. Separately, jj refs live in **one** trust domain and backend; Licium projections span backends (SQLite→Spanner) under different **Guarantee Profiles** and **multi-writer** concurrency. |
| **operation-graph** merge (the op DAG branches across concurrent commands / multiple workspaces and is merged) | concurrent add/remove merge (`§10`, open Q10) | **structural** — both merge divergent operation DAGs | jj operation/commit conflicts are **advisory, human-resolved**, within **one trust domain**; a Licium "conflict" can be a **security-relevant** divergence between issuers of differing trust, needing **deterministic policy**, not a human. |
| past reproducibility (`op restore` — which **appends a new operation**, it does not overwrite the past op) | replay to checkpoint (E7) | **strong** — the borrowed core idea | jj reproduces **repo state**; Licium must reproduce a **Selector-scoped View under a pinned Profile identity/version** (E8). The **Profile-version axis has no jj analogue at all** — a whole dimension of Licium replay is outside the comparison. |

### Where jj is genuinely homomorphic (borrow the mechanism)

The sound, transferable structure is exactly what `§10`/`§11` already claim: **content-addressed immutable
objects under mutable references**, a **stable-logical-handle vs content-hash split** (change ID vs commit
ID ≈ Logical ID vs Storage ID — the strongest single correspondence), an **operation log with undo**, and
**reachability-based GC**. These are *implementation patterns*, and adopting them commits Licium to no
identity semantics.

### Where the analogy breaks (Identity-domain requirements jj never faces)

1. **Non-leakage (E4).** A jj view is the whole repo; a Licium View is a *filtered projection with an
   exclusion invariant*. jj offers zero help with selective disclosure.
2. **Retention / erasure.** jj keeps history for undo; Licium must *physically erase* on obligation while
   *preserving* on audit hold. GC becomes policy, not economy.
3. **NHI / ephemeral scale.** jj is human-scale and long-lived; NHI is machine-scale, seconds-lived,
   high-cardinality. A jj-style full op-log is economically and semantically wrong here (`§7`).
4. **Profile (E8).** jj reproducibility = same objects. Licium reproducibility = same snapshot + **same
   Profile identity/version** + parameters. jj has no Selector/Profile-version dimension.
5. **Authorization / audit / multi-trust.** jj is single-trust-domain, and **commit-graph rewrite is a
   feature**. Licium spans issuers of differing trust; **if** it adopts an audit/authorization requirement,
   that would forbid silent rewrite and force append-only, provenance-preserving retraction — but that
   requirement is **not yet decided**, so this is requirement-dependent, not a settled Licium property.

### Implication for A / B / C — and the anti-fallacy

The decisive, easily-missed point: **jj is not an event-sourcing system** — but the precise reason needs the
two-graph distinction, not the earlier draft's blanket "operations are rewritable":

- Its **commit graph** is freely **rewritten** (rebase / squash / abandon produce new commit objects), so
  content history *as presented* is mutable — the opposite of an immutable event ledger.
- Its **operation graph** is **append-mostly** — `op restore` / `revert` / `undo` **append new operations**
  rather than overwriting past ones — yet it is **not** a permanent immutable authoritative ledger either:
  it is a **DAG that branches and merges** (concurrent commands, multiple workspaces), and `op abandon` +
  reachability **GC** can drop operations. Its purpose is **reconstruction and undo within a bounded
  retention window**, not a forever-replayable source of truth.

The naive event-sourcing picture — a single **linear, immutable, permanently-retained** authoritative event
stream replayed from the beginning — matches **neither** jj graph. Therefore:

- **Against B.** Citing jj to justify B (operations as immutable, permanently authoritative truth)
  **misreads jj**: the operation log is abandon/GC-bounded and DAG-shaped (branch/merge), and the commit
  history is rewritable. jj is evidence *against* naive event sourcing, not for it.
- **Toward C.** jj's actual shape — immutable object store **+** *plural* mutable current references
  (workspace-local working copies over a shared repo view) **+** an append-mostly but abandon/GC-**bounded**
  operation DAG **+** a separately-rewritable commit graph **+** reachability GC — is the closest existing
  analogue to **C (hybrid)**. If jj is the model at all, it argues for C's *mechanism set*, while the five
  breaks above show what C must add that jj lacks (non-leakage, Profile-version replay, erasure/retention
  policy, multi-trust merge, per-Selector views).
- **On A.** jj deliberately rejects "history optional" (its whole value is the retained op log + undo), so
  it does not endorse A. But jj's affordances are *out of domain* for A's strongest case (ephemeral NHI),
  so jj neither refutes nor rescues A there; A must be judged on the NHI/erasure economics, not on jj.

**Net:** jj is a strong source of *mechanism* (content-addressing, change/commit-ID split, op-log-with-undo,
reachability GC) and, by structural shape, leans toward **C over B**. It is **not** a warrant for event
sourcing, and every identity-specific requirement — non-leakage, retention/erasure, NHI scale,
Profile-version replay, authorization/audit — lies outside what "jj also has history" can settle.

---

## Questions That Require the User's Design Values (not another SQL experiment)

1. **Is a historical / as-of View or audit trail a first-class Licium product surface, or is the current
   Identity View the only surface consumers ever see?** (Decides A-vs-rest; no experiment can answer it.)
2. **Is the unit of authority the *operation* (who did what, individually retractable and mergeable) or the
   *current fact* (`x:y` holds now)?** i.e., is lineage/provenance a Core guarantee or an optional
   projection?
3. **Is there a binding physical-erasure/retention obligation** (secret rotation, right-to-erasure) that an
   authoritative append-only log would violate — and if so, is compaction/crypto-shredding an acceptable
   cost, or must truth be erasable by construction?
4. **Does Licium require conflict-free convergence of concurrent add/remove across distributed backends
   (SQLite→Spanner), or is single-writer-per-identity an acceptable constraint?** (Sets whether operation/
   CRDT semantics are mandatory.)
5. **May the fork be resolved per-deployment as a Capability Profile (one logical contract, several storage
   options), or does Licium need a single global storage philosophy?**
6. **Should "operation identity" live in Core, or remain Repository/metadata that Core never names — and do
   you accept the Part 1 ruling that operations/history take an `ID`, never an `Identity`?**

## References

- [Licium Minimal Data Model](../../docs/licium-minimal-data-model.md) — §2, §4.1, §7, §8, §9, §10, §15
- [Identity Generation Hypothesis](../../docs/identity-generation-hypothesis.md)
- [Licium Design Documentation](../../docs/DESIGN.md)
- [Cheap Semantic Experiments E6–E9](../PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md) — incl. Correction 1
- [E6–E9 Results Ledger](../RESULTS-E6-E9.md)
- [E6–E9 Exit Audit](../EXIT-AUDIT-E6-E9.md)
- [E6–E9 Pre-execution Expected-output Review](e6-e9-expected-output-review.md)
- [Cheap Semantic Experiments E1–E5](../PLAN.md)
- [E1–E5 Exit Audit](../EXIT-AUDIT.md)
