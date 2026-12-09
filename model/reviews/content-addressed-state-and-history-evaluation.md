---
Type: REVIEW
Updated: 2026-07-16T03:20:00+09:00
Status: draft
Tags: licium, design, content-addressing, restic, rustic, jj, snapshot, operation-history, occurrence-identity, dedup, gc, identity, evaluation, correction
Description: 「より原始的な模型は content-addressed KVS + snapshot/root manifest + rebuildable indexes であり、jj的 operation history は分離可能な optional/upper concern だ」という新仮説の独立critical評価。層の分解、dedupが潰してよい情報と潰してはならない情報、GC後のcheckpoint semantics、root-onlyでmerge/restore/rewriteが定義できるかの最小反例、restic/rustic対jjの直交軸、Identity/View/manifestの用語監査、content-addressingの未決hazards、層ごとの分類(semantic core / repository contract / optional physical / derived cache)、最強論拠と最小反例、暫定architecture、user-value問い、次の安価なfalsifiable実験。
---

# Content-addressed State, Snapshot Roots, and Optional History: An Independent Evaluation

## Provenance, Intent, Scope

- Author role: independent design evaluator. This is a durable review, **not** a specification or a
  decision. It decides nothing on the User's behalf and adopts no branch.
- Authoritative local inputs read: `docs/DESIGN.md`; `docs/licium-minimal-data-model.md` (esp. §2, §4.1,
  §5, §7, §8, §9, §10, §11, §15, §20, §22); `docs/identity-generation-hypothesis.md`;
  `docs/references/identity-authorization-systems.md` (esp. the restic/jj analogy note, lines 68–70);
  the archived discussion package `docs/idp-discussion-package/` (02 user-intent, 03 concept-evolution,
  04 convergence, 05 open-questions, 06 rejected, 07 poc-boundary); E1–E9 evidence
  (`model/PLAN*.md`, `ACCEPTANCE*.md`, `RESULTS*.md`, `EXIT-AUDIT*.md`); and the prior review
  `model/reviews/operation-history-design-evaluation.md`.
- jj mechanics used below are those already verified against local `jj 0.43` in the prior review:
  **commit graph ≠ operation graph**; `op restore`/`revert` create *new* operations (append-mostly);
  `op abandon` discards operation history; **multiple workspaces, each with its own `@`**. No new shell
  verification was run for this file.
- Discipline: the archived `idp-discussion-package/*` files are `Status: archived` **provenance**, not
  current normative decisions. The current normative docs are `DESIGN.md` /
  `licium-minimal-data-model.md` / `identity-generation-hypothesis.md`, which are deliberately *smaller
  and more cautious* than the archived convergence. Where the two disagree, I treat the current docs as
  binding and the archive as recorded intent.
- This file, not terminal prose, is authoritative.
- **Correction 1 (2026-07-16, applied in place; rationale in the final section)** repairs two overclaims in
  the first draft: (a) the semantic-core layer wrongly included `source/occurrence/status/profile-version`;
  (b) the C1 merge case was wrongly read as making a *retained operation history* mandatory. §§1, 4, 9, 10,
  12 below carry the corrected classification and boundary; the original claims are quoted in Correction 1
  so the re-evaluation rationale stays visible. Prior E1–E9 evidence and the dedup/checkpoint findings are
  unchanged.

## The hypothesis under evaluation (stated fairly)

> Licium may be **overfit to jj**. The more primitive model is a **content-addressed KVS + a
> snapshot/root manifest + rebuildable indexes**; **jj-like operation history is a separate, optional,
> upper-layer concern**, not part of the primitive.

This is a real, non-trivial claim, and it is *partly supported by local evidence*: the reference note
already treats restic (physical retention/pruning) and jj (operation log/snapshot) as **orthogonal
analogies that are "not identity models"** (`identity-authorization-systems.md:68`), and the minimal
model already demotes Directory/indexes to **rebuildable projections** (§8, §11) and keeps Operation/View
as a *borrowing* (§10) rather than a Core commitment. The evaluation below does **not** merely agree: it
locates the exact boundary where the hypothesis holds and where it breaks.

---

## 1. Layer decomposition and classification (points 2 and 10)

Each layer is tagged: **[SC] semantic core** · **[RC] repository contract** · **[PO] optional physical
optimization** · **[DC] derived cache (rebuildable, untrusted)**.

| # | Layer | What it is | Class | Justification (local) |
|---|---|---|---|---|
| 1 | **Minimal ID:Value / Relation association** `(id, value-ref)` — a value optionally interpreted as a `Ref` to another id | the unconditional fact that id x is associated with value y (and, under a Profile, y may denote a relation) | **[SC]** | this is the *only* unconditional meaning-bearing layer; §3 `ID→Bag<Value>`, §5 Graph-is-a-View. It carries **no** source/occurrence/status/Profile column — those are not part of the minimal core |
| 1b | **Association metadata** `source`, `occurrence-tag`, `status(active/retracted)` | per-association provenance / per-occurrence identity / logical-retraction state, *in current state* | **[RC], conditional** | present **only when** the deployment requires independent retraction (E6), provenance, or Bag/occurrence merge. E6 *refuses to promote* occurrence/operation ID to a Core primitive — so this is a **repository contract enabled on demand**, not [SC]. Occurrence-tag is a *state tag*, not an operation record (see §4) |
| 1c | **Profile-version reference** | which Profile/version an assertion was interpreted under | **[RC]/selection input, not per-source** | Profile-version is normally an **input to selection / View reproduction** (E8), attached to the *Select/View*, **not** stamped on every source association. Only a **derived** assertion (one produced *by* evaluating a Profile) may carry a *derivation-Profile* ref. Do not put it on raw source facts |
| 2 | **Value bytes / content object** | the actual bytes of a value | **[RC]/[PO]** | *that* a value has bytes is [RC]; representing them as a dedup-able immutable object is [PO] (restic blob). Byte-object identity is **not** association identity (§2) |
| 3 | **Storage ID / content hash** | hash naming an immutable content object | **[PO]** | §7 separates Logical ID from Content/Storage ID; content hash is *not* semantic identity (E6/terminology). Integrity is a Merkle-*optional* choice (rejected #4 → Integrity Profile) |
| 4 | **Storage index** `hash → pack/offset/location` | where an object physically lives | **[DC]** | pure physical, rebuildable from the pack set (restic index); losing it loses nothing semantic |
| 5 | **Semantic/projection indexes** `ID/Relation/Profile → associations` | reverse/relation/Profile lookup | **[DC]** | §8 Directory = rebuildable materialized view; §11 "index を正本にしない" |
| 6 | **Snapshot manifest / root** | a self-contained, pinnable set of active associations + referenced Bundles at a checkpoint | **[RC]** | the *boundary object*; the checkpoint contract (E7) and GC-root live here; a *specific* root object is [PO], but the *notion* is [RC] |
| 7 | **Identity View / View manifest** | the selected value/relation set for a purpose; a manifest is its pinned representation | **View = [DC]/semantic-product; manifest = [DC]** | §6.1 View = the selected set; a manifest listing its chunks is a *representation/handle*, not the Identity (see §8 of this review) |
| 8 | **Operation history / DAG** | the meta-history of state transitions (who did what, undo/merge) | **optional [RC] Capability, not [SC]** | E7 proves *insufficiency of current-state for history*, **not** authority-of-operations; §10 borrows jj as concept; Gate 14 refuses event-sourcing adoption |

**Reading of the classification.** The unconditional **[SC]** is *only* layer 1 (minimal ID:Value/Relation).
Everything that made the first draft's layer-1 look rich — `source`, `occurrence`, `status`,
`profile-version` — is **conditional repository contract (1b/1c)**, added *only* when a deployment needs
retraction/provenance/Bag-merge or View reproduction. This matches E6's explicit refusal to promote
occurrence/operation ID to a Core primitive, and it keeps the semantic core at `ID→Bag<Value>` exactly as
the hypothesis under test proposes. The two requirements the operation log *seemed* to imply — independent
retraction and replay — are re-expressible as properties of the **conditional association metadata (1b)**
plus the **snapshot-root contract (6)**, *without a persisted operation DAG*. The prior review reached the
narrower version: *logical operation semantics are information-recoverability requirements, not a storage
layout.* This review sharpens it with a four-way distinction (§4): **occurrence-ID-in-state (1b, [RC]) ≠
operation-ID ≠ transition-delta ≠ retained operation DAG (8, [opt-RC]).** The first lives in current state
and survives history GC; only the last is the "operation history" the hypothesis calls optional — and it
*remains* optional except for the narrow retained-history cases established in §4/§9.

---

## 2. What may deduplicate, and what must never collapse (point 3)

**Safe to deduplicate (physical, [PO]):** immutable **content objects** — Value bytes and Bundle bodies
(Schema/Profile/large blobs). Byte-identical content objects may share one stored blob with many
references. This is restic's exact win and it is *semantically inert* if and only if the reference layer
above stays distinct.

**Must NOT collapse (would destroy meaning):**

1. **The association edge `(id, value)`.** `x:y` and `z:y` share the byte-object `y` but are different
   associations. Dedup the bytes; never dedup the edges.
2. **Occurrence identity.** Two independent assertions of `x:y` (E1 multiplicity, E6 same-source) must stay
   distinguishable *even though the value bytes are identical*. Content-addressing the *value* is fine;
   content-addressing the *association-occurrence* is fatal.
3. **Source / provenance.** `x:y` from `source-a` vs `source-b` (E6 cross-source) must stay distinct or
   independent retraction fails (pair-wide collapse = the CROSS-SOURCE RED).
4. **Relation vs literal / reference target.** E2/E3's finding, raised to the storage layer: **hash
   equality ⇏ semantic equality.** Two byte-identical values, one a `Ref` and one a `Literal`, must not be
   merged into "the same reference," or the spurious-edge / sensitive-value-selection failure (E2×E3)
   reappears as a *storage-level* defect.
5. **Profile/version context and status** under which the association is asserted or retracted.

**Precise invariant to pin:** *dedup is permitted strictly over immutable content-object bytes; it is
forbidden over `(id, value-ref, source, occurrence, profile-version, status)` association tuples, and
`hash(v_a) == hash(v_b)` must never be promoted to "same association / same reference target / same
occurrence / same provenance / same relation."* The content hash addresses **bytes**, never **facts**.

---

## 3. Checkpoint semantics after GC: four reproducibilities (point 4)

Separate the four; they degrade differently under `forget`/`prune`/`op abandon`/`gc`:

| kind | survives pre-checkpoint GC? | condition |
|---|---|---|
| **State reproducibility** (reconstruct the View/associations *as of* the checkpoint) | **YES** | the snapshot root is **self-contained** and is a **GC root**: its transitive closure of association tuples + content objects + referenced Schema/Profile Bundles is retained through prune (restic: a kept snapshot keeps its blobs) |
| **History reproducibility** (reconstruct *how* that state was reached — the transition sequence) | **NO** | pre-checkpoint operations/intermediate roots are exactly what `op abandon` + `gc` discard; the checkpoint is a *flattened* state, like a squashed commit |
| **Provenance reproducibility** | **PARTIAL** | provenance stored *inside associations* (source, occurrence, issuer, Profile-version) survives; provenance stored only *in operation records* (actor, wall-clock, transition order) is lost with the operations |
| **Byte vs semantic reproducibility** | **byte: only if pinned; semantic: cheaper** | *semantic* repro (same selected value/relation set) needs associations + Profile-version; *byte* repro (identical canonical bytes of the past View) additionally needs the **canonicalization-rule version** and exact content objects (§22 Q12 open; E5/E8 left byte-vs-semantic undecided) |

**What pinning MUST retain to preserve state restore after pre-checkpoint GC:** (a) the snapshot root
object; (b) the transitive closure of referenced content objects, marked reachable-from-pin so prune
spares them; (c) association tuples with sufficient occurrence/source/Profile-version to *re-derive the
View deterministically*; (d) the referenced Schema/Profile Bundles (they are content-addressed Bundles per
convergence #2/#4); (e) **iff** byte-reproducibility is required, the canonicalization-rule version.

**What is irrecoverably lost after forget/prune/GC of pre-checkpoint ops:** the operation DAG; unpinned
intermediate checkpoints; transition-level provenance (who/when performed each act); and the ability to
`op revert` an individual pre-checkpoint act. **A pinned self-contained root therefore preserves state and
in-association provenance, but not history or transition-provenance.** This directly answers point 4: a
snapshot root *can* preserve state restore across GC; it *cannot* preserve history or per-transition audit
unless those were pinned as data too.

---

## 4. Do merge/restore/rewrite require an operation DAG? (point 5)

**Restore-to-earlier-state:** does **not** need a DAG. `set head := root_k` (a mutable head over
content-addressed roots) is exactly `jj op restore`'s *effect* without its *log* — restore is a snapshot
selection. [Confirmed against the semantics: `op restore` "restores the repo to the state at the specified
operation."]

**Simple rewrite (produce a corrected current state):** does **not** need a DAG — it is a new root plus a
head advance.

**Four distinct things that the first draft conflated (the crux of Correction 1):**

1. **Occurrence-ID in current snapshot state** — a stable tag on an association tuple *present in the root*
   (layer 1b). It is part of *state*, not of any log. It survives GC of all prior operations because it
   lives in the current root.
2. **Operation-ID** — an identifier for a *transition act* (the asserting/retracting event). Distinct from
   an occurrence: an occurrence is a thing that exists in state; an operation is the act that put it there.
3. **Transition delta** — the diff between two roots. *Computable* whenever both roots are retained; it is
   not itself a stored artifact and needs no log.
4. **Retained operation DAG / history** — the *persisted* graph of operations, their IDs, ordering, and
   transition metadata (actor, time). This is the only one that is "operation history."

**Re-analysis of C1 (corrected).** Concurrent independent add of byte-identical `x:y`: writer A → `RA`,
writer B → `RB`, base `R0`; the three-way merge must decide multiplicity **1** vs **2**. Content-addressed
*bytes* cannot decide it (dedup collapses the objects). **But a snapshot root that carries per-occurrence
tags (layer 1b) can:** `RA` holds `x:y#a`, `RB` holds `x:y#b`; an OR-Set / observed-remove-style merge
converges to `{#a, #b}` (multiplicity 2), or to `{#a}` if both branches carried the *same* tag
(idempotent). This works **while every prior operation transition is GCed** — the tags are in *current
state*, not in a log. Therefore **C1 proves that occurrence identity must live in repository state (1b), it
does NOT prove a retained operation DAG (4) is required.** The first draft's claim that C1 "is the
operation/history concept" was wrong; C1 is squarely a *state/root* property, i.e. *within* the hypothesis.

**C2 (qualified).** Selectively reverting/attributing one past act while keeping later ones needs
per-operation identity (2) — and needs the **retained DAG (4)** *only if* the act's effect has already been
**compacted/flattened** into a later root so it is no longer separately addressable in state. If the
occurrence tag is still present in the current root, the "revert" is a state operation (drop-by-tag), no
history required. So C2 requires retained history precisely when *act-addressed undo is demanded after the
act's state footprint has been compacted away.*

**Corrected conclusion (honest boundary).** There is **no** pure state-function counterexample forcing a
retained operation DAG merely from "Bag/occurrence + multi-writer": occurrence-preserving merge, restore,
and non-selective rewrite are all definable as **root transformations + a mutable head + occurrence tags in
state (1b)**, with prior transitions freely GCed. A **retained operation history (4)** is required only for
the three genuinely history-shaped needs:

- **(H1) act-addressed revert** — invert a *named individual past act* after its state footprint has been
  compacted (C2's qualified case);
- **(H2) transition audit / provenance-of-act** — audit *who/when performed each transition*, when that
  metadata was not (or cannot be) folded into state;
- **(H3) reconstruction of an unpinned intermediate** — reproduce the View as of an arbitrary past point
  **not chosen for pinning in advance** (you cannot pre-pin unboundedly many checkpoints; E7's replay need).

So the hypothesis's "operation history optional" is **substantially correct**: history is optional for
merge/restore/occurrence-preserving convergence, and becomes **required only for H1–H3**. Whether the IdP
needs H1–H3 is the design-value question (§7, §9). This is a *weaker and more accurate* boundary than the
first draft's "Bag/occurrence + multi-writer ⇒ history mandatory," which is withdrawn.

---

## 5. restic/rustic vs jj as orthogonal axes (point 6)

The local reference already frames them as orthogonal and *"not identity models."* Made precise:

| axis | restic/rustic — **physical content repository** | jj — **state-transition / repository-operation semantics** |
|---|---|---|
| primitive | blobs/packs, content-addressing, index, snapshots; **logical retention (`forget`) separated from physical deletion (`prune`)** | operation log, workspace `@`, undo/`restore`/`revert`, conflict-as-first-class, merge of divergent operations |
| silent about | *how state changes over time* — a restic snapshot is an immutable set; no "retract", no "merge two snapshots" | *how bytes are stored/deduped/pruned* — jj delegates that to a backend |
| what the hypothesis takes | **the primitive** (content store + roots + rebuildable indexes) | pushes to an **optional upper** layer |

They are genuinely independent: restic-style storage with **no** operation semantics = a pure snapshot
store (option-A-like); jj-style operations over **any** storage. The hypothesis exploits precisely this
orthogonality.

**Where each analogy fails for Identity data:**

- **restic fails:** whole-tree opaque file blobs; **no selective disclosure** (E4 non-leakage), **no
  Ref/relation semantics** (E2/E3), **no Profile/Context-scoped View**; and restic dedups by content hash
  with *no semantic layer*, so applying it naively to associations collapses occurrence/source/relation
  (§2). It assumes a **single trust domain / locked repo** and models neither **PII/secret dedup side
  channels** nor **online multi-writer GC** (§9).
- **jj fails:** single trust domain; **commit-graph rewrite is a feature** (antithetical to audit *if*
  adopted); **no Selector/Profile-version axis** (E8 has no jj analogue); conflicts are **advisory,
  human-resolved** vs a security-relevant **deterministic** merge; human-scale vs NHI-scale retention; and
  its **operation graph is abandon/GC-bounded**, so it is not a permanent authoritative audit ledger —
  citing jj for permanent audit is a misread (prior review).

**Net:** both deliver *mechanism* on orthogonal axes; **neither delivers Identity semantics**
(non-leakage, relation-awareness, Profile-scoping, occurrence/provenance distinction, multi-trust merge).
Those are exactly what Licium must add and what the analogies cannot supply. This *supports* the
hypothesis's separation while denying that either analogy is a model of the thing itself.

---

## 6. Revisiting the latest convergence (point 7)

- **Identity = a selected set of values/relations from a specified snapshot under Profile/Context.**
  Consistent with `identity-generation-hypothesis` §2 and minimal-model §6. Keep. This makes the *snapshot
  a parameter of Identity*, which is why the snapshot-root layer (§1 layer 6) is a repository contract, not
  an afterthought.
- **Context vs Tenant/Realm.** The archive records the User's refusal to reify "Context" (02-user-intent;
  03/06 rejected #2: Context and Principal both reduce to AttributeSets). Keep that: **Context is an
  *evaluation parameter* of `Select`** (purpose/audience/time/relying-party — the `parameters` of
  `GenerateIdentity`), **not** a reified entity. **Tenant/Realm is different**: it is an *isolation /
  administrative partition* over the substrate — whose data, which trust domain, which GC-root set, which
  dedup domain. Anti-Keycloak §20 forbids Realm as Core ontology, so Tenant/Realm should be **a scope over
  roots + Guarantee Profiles**, not a Core entity. **Concrete consequence:** the **dedup domain must not
  cross the Tenant boundary** — byte-identical secrets in tenants A and B must not share a content object,
  or content-addressing becomes a cross-tenant existence oracle (§9 hazard 2). So Context ⟂ Tenant, and
  Tenant constrains the [PO] dedup layer.
- **Convergence-first canonical head + shorter-lived branches.** Expressible on **roots + a mutable head**:
  one canonical head root serves most reads; writers create short-lived branch roots that merge back fast.
  *Strongest argument:* bounded divergence bounds both the merge problem (§4 C1) and stale-authorization
  risk, matching the IdP's "current authoritative View" need and hot/cold split (convergence #5).
  *Smallest counter:* BYOK/**BCP** and offline edge writers (02-user-intent) may need *long* branches; then
  C1's occurrence-preserving merge is unavoidable — but, per §4, that requires **occurrence tags in state
  (1b)**, *not* a retained operation history, so "convergence-first" fails to keep branches short without
  yet forcing layer 8.
- **IdP benefit from merge/restore/rewrite** — split, because they are not one thing:
  - *restore* (roll back a bad bulk import / mis-provisioning): high value, cheap (root + head), **no DAG
    needed**.
  - *merge* (multi-master / BCP / offline convergence): valuable; it is the C1 case, needing **occurrence
    identity in state (1b)** — *not* a retained operation history (§4).
  - *rewrite* bifurcates: **(a) redaction/erasure** (GDPR, secret rotation) is a *required* first-class
    prune/`storage_hash`-rewrite + envelope operation (convergence #4/#6) — and it is where content-address
    immutability genuinely breaks (bytes must leave the past); **(b) casual history editing** (jj-style) is
    likely *forbidden* if an audit requirement is adopted. Keep (a) and (b) distinct; conflating them (as a
    naive "jj rewrite" analogy would) is an error.

---

## 7. Terminology audit: "Identity can be a manifest referring to selected chunks" (point 8)

Under ISO / Digital Identity terminology (minimal-model §2: *Identity ≠ Identifier*; Identity = a set of
attributes related to an Entity), the phrase conflates three distinct things:

1. **The Identity (Digital Identity)** — the *semantic selected set of values/relations*, abstractly
   `Select(snapshot, Profile, Context)`. It is **not** a manifest, not bytes, not a handle.
2. **An Identity View representation** — a concrete serialization of that set (a canonical encoding, a
   credential). *This* is what "a manifest referring to selected chunks" actually describes: a materialized
   representation of a View (§6.1 View = the selected attribute set; a manifest listing its chunks is a
   serialization of that View).
3. **A View handle** — an *identifier/reference* (a Storage ID / root ref) that *retrieves or pins* the
   representation. Per the prior review's Part 1, handles are **IDs, not Identities**.

**Verdict (provisional):** the phrase is acceptable **only** read as *"a View manifest is a **pinned
representation of / handle to** an Identity View"* — **never** as *"the manifest **is** the Identity."*
The manifest-of-chunks is at best an **Identity View representation** (layer-7 [DC]); the Identity is the
**selected value/relation set it denotes**. Recommended wording: *"a View manifest is a pinned
representation/handle of an Identity View; the Identity is the selected set it denotes."* Preserve the
chain **Identity ≠ Identifier ≠ representation**; do not let a content-addressed manifest quietly *become*
the Identity, or the ISO distinction the whole design rests on collapses at the storage layer.

---

## 8. Hazards — content-addressing / canonical serialization are NOT decided (point 9)

`§22 Q12` (canonical bytes) is open; convergence #3 *wants* canonicalization as an internal TCB but the
current docs do not fix it; the PoC boundary explicitly **mocks** canonicalization ("just hash raw
bytes"). So content-identity must be treated as undecided. Hazards:

1. **Hash equality vs semantic equality.** E2/E3 at storage scale: equal bytes ⇏ equal meaning/reference/
   occurrence. Never promote hash-eq to semantic-eq (§2). This is the master hazard.
2. **Secret/PII dedup side channel.** Content-addressed dedup is an *existence oracle*: if `hash(secret)`
   already exists, a writer learns the secret is already stored — a cross-user/cross-tenant confirmation
   attack. Mitigation: keyed/encrypted content hashing (envelope, convergence #6), **per-tenant dedup
   domains**, or *no dedup* for secret-classed values. The naive restic analogy ignores this entirely.
3. **Encryption / key rotation.** If content objects are encrypted, the **`storage_hash` changes on
   rotation**, breaking dedup and content-identity. Hence convergence #6's **`canonical_hash`** (over
   plaintext canonical form, stable across rotation) vs **`storage_hash`** (over ciphertext, changes) is
   **required the moment encryption exists**, not optional. Corollary: content objects are *not eternally
   immutable at the storage layer* — a subtle but real break of "immutable content object."
4. **Small-value chunking overhead.** restic chunking targets *large files*; Identity values are tiny (an
   email, a key, a flag). Per-object hash+index cost can dwarf a small high-entropy value, and dedup
   savings are negligible. Content-addressing may be a **pessimization** for the ID:Value substrate →
   content-address **Bundles** (Schema/Profile/large blobs) but **inline small values**. "Everything is a
   content object" is likely wrong.
5. **Canonicalization is a TCB.** Where XML/ASN.1 died (user-intent). A canonical form is required for
   stable hashing but is security-critical; undecided canonicalization ⇒ **content-identity is undecided**.
   Do not assume it.
6. **Mutable facts.** Some associations are inherently current/mutable (e.g., account status). Forcing them
   into immutable content objects means every flip = new object + new root, and "current value" becomes a
   projection over a growing set. Mutable-fact-heavy workloads fit **current-state (option A)** better than
   a content-addressed history.
7. **GC races (online, no world-stop).** Open-question #2: a writer adds a reference concurrently with a
   prune that judged the object unreachable (add-during-sweep). restic assumes locked/single-writer repos;
   jj's op graph is bounded, not an online multi-writer GC. Needs **epochs/generations or reference
   barriers** — an unsolved problem the analogies do not carry.
8. **Index rebuild cost.** "Indexes are rebuildable" (§8, §11) is clean but **"rebuildable" ≠ "cheap."** At
   Spanner scale a full rebuild can be enormous (open-question #1, read amplification / materialize lag).
   Must bound rebuild time or keep durable incremental indexes.
9. **Distributed consistency SQLite→Spanner.** Content-addressed *objects* are consistency-**easy**
   (immutable ⇒ trivially replicable/cacheable). The **mutable head** (canonical root pointer) and the **GC
   epoch** are consistency-**hard**: advancing the head is a linearizable op Spanner does natively
   (TrueTime, open-question #4) and SQLite can only do single-node. So the Guarantee Profile boundary is
   *the head advance and GC epoch*, not the object store. Crisp: **immutable = portable; the head = the
   consistency bottleneck.**

---

## 9. Strongest argument for, smallest counterexample against (point 10)

**Strongest argument FOR the hypothesis.** It cleanly matches the local evidence's own structure: restic
and jj are *orthogonal analogies, not identity models* (`identity-authorization-systems.md:68`); indexes
and Directory are *rebuildable projections* (§8, §11); Merkle/integrity is *optional* (rejected #4 →
Integrity Profile); operation-log adoption is *refused as Core* (Gate 14); NHI *resists forced lifecycle*
(§7). Putting the primitive on the **content-addressed store + snapshot roots + rebuildable indexes** axis,
tagging storage/dedup/index as **[PO]/[DC]**, and making operation history an **opt-in Capability**,
yields the *smallest trusted core* (semantic associations + a snapshot-root contract) and correctly
predicts E6/E7: independent retraction and replay are **state/snapshot** properties (occurrence identity in
associations + pinned roots), not intrinsic operation-log properties. It is parsimonious, falsifiable, and
aligned with Guarantee Profiles (§9) and hot/cold split (convergence #5).

**Smallest counterexample AGAINST (corrected).** Not C1. C1 (byte-identical multi-writer merge) is
*satisfied within the hypothesis* by occurrence tags in the snapshot root (§4), so it does **not** count
against "history optional." The genuine counterexamples are the three history-shaped needs **H1–H3** (§4):
act-addressed revert after compaction, transition-provenance audit, and reconstruction of an *unpinned*
intermediate. The **smallest** of these is **H3**: *"reproduce the View as of an arbitrary past instant not
selected for pinning in advance."* Current state + any finite set of pinned roots cannot satisfy it in
general (you cannot pre-pin unboundedly many checkpoints), whereas a retained operation history can. So the
hypothesis is **bounded, but far less than the first draft claimed**: *content-addressed store + snapshot
roots + occurrence-tagged state + rebuildable indexes is sufficient for merge, restore, occurrence-preserving
convergence, and reproduction of **pinned** checkpoints — for both Set and Bag/occurrence, single- and
multi-writer. A retained operation history is required **only** for H1–H3 (act-addressed revert, transition
audit, unpinned-intermediate reconstruction).* The boundary is "do you need H1–H3?", not "Set vs Bag" and
not "single vs multi-writer." The earlier Set-or-single-writer boundary is withdrawn as too strong.

---

## 10. Provisional architecture (justified, boundary-conditioned)

Offered **provisionally**, valid only until the boundary condition in §9 is resolved by a User value
decision (§11 Q1/Q2). It adopts no branch as final.

```text
[SC] Semantic core (unconditional, minimal)
     minimal association: (id, value-ref), value optionally interpreted as Ref (Relation-is-a-View).
     — the ONLY unconditional trusted layer. No source/occurrence/status/profile column here.
     Value bytes referenced by hash OR inlined (size-based); byte identity != association identity.

[RC] Repository contract (conditional; enabled per Guarantee/Integrity Profile)
     association metadata (1b): source, occurrence-tag, status(active/retracted)
         — added when independent retraction / provenance / Bag-occurrence merge is required.
     Profile-version (1c): input to selection/View reproduction; on derived assertions only, not raw facts.
     snapshot root = self-contained, pinnable manifest over the active (occurrence-tagged) association set
         + referenced Schema/Profile Bundles, with a reachability contract for GC.
     mutable canonical head -> current root; short-lived branch roots merge back (convergence-first).
     occurrence-preserving merge (OR-Set-style) runs over root tags — prior transitions may be GCed.

[PO] Optional physical optimization
     content-addressed object store; dedup ONLY over immutable content objects, ONLY within a
     tenant/dedup-domain; canonical_hash vs storage_hash split; encryption envelope; small values inlined.
     Dedup NEVER over association tuples; hash-eq NEVER promoted to semantic-eq.

[DC] Derived caches (rebuildable, untrusted)
     storage index (hash->pack); semantic/projection indexes (ID/Relation/Profile->associations);
     Directory; materialized Identity Views.

[opt-RC] Optional upper Capability (NOT core)
     retained operation history / DAG — enabled ONLY for H1-H3: act-addressed revert after compaction,
     transition audit/provenance-of-act, or reconstruction of UNPINNED intermediates. Off by default.
     NOTE: occurrence-preserving multi-writer merge does NOT need this — it is served by occurrence
     tags in [RC] state above.

Identity View = semantic product of Select(root, Profile, Context).
A "View manifest" is a pinned representation/handle of that View — never "the Identity."
```

**Guard (corrected).** "Operation history optional" is sound across Set **and** Bag/occurrence, single-
**and** multi-writer, because occurrence identity lives in `[RC]` *state* (occurrence tags), not in the
`[opt-RC]` history. What genuinely turns on a design decision is **occurrence tags themselves**: they move
from absent into `[RC]` the moment independent retraction / provenance / Bag-merge is required (Q1/Q2). The
retained history `[opt-RC]` turns on **only** for H1–H3 (Q3/Q4). Do **not** smuggle occurrence/source/status
into `[SC]`, and do **not** treat occurrence-preserving merge as needing `[opt-RC]`.

---

## 11. Questions requiring the User's design values (not another SQL experiment)

1. **Multi-writer / offline / BCP convergence per identity partition — required, or is single-writer-per-
   partition acceptable?** (Decides whether **occurrence tags [RC]** must exist in state; per §4 this needs
   occurrence identity *in state*, **not** a retained operation history.)
2. **Set, or Bag/occurrence, semantics for ID:Value?** (E1 still open; decides whether occurrence tags are
   needed to keep *merge* of associations correct — again a state contract, not history.)
3. **Do you need any of H1–H3 — act-addressed revert after compaction, transition-provenance audit, or
   reconstruction of *unpinned* past instants?** (This — not Set-vs-Bag or single-vs-multi-writer — is the
   sole trigger for the retained-history Capability `[opt-RC]`; if "no", operation history stays off.)
4. **Is a tamper-evident audit trail a product requirement** (an instance of H2 → history + Integrity
   Profile) **or an optional Integrity Profile** (rejected #4)?
5. **Is physical erasure/redaction (GDPR, secret rotation) an obligation?** (Forces prune + `canonical_hash`
   / `storage_hash` split + envelope from day one, and forbids treating content objects as eternally
   immutable.)
6. **Do you accept: Context = a `Select` parameter (not a reified entity); Tenant/Realm = a substrate / GC
   / dedup partition; and dedup domains must not cross the Tenant boundary?**
7. **Byte-level or only semantic reproducibility of past Views?** (Decides whether the checkpoint contract
   must pin the canonicalization-rule version — §3.)

## 12. Next cheap falsifiable experiments (E10+, SQLite/POSIX, E1–E9 style)

- **E10 — dedup non-collapse.** A content-object table dedups equal Value bytes while a separate
  association table keeps `(id, value-ref, source, occurrence)` distinct. RED: a naive evaluator keying
  associations by content hash collapses two occurrences/sources (View / provenance wrong). GREEN:
  value-bytes dedup with association identity preserved. Falsifies "content-address everything."
- **E11 — checkpoint survives GC.** Build roots `c_k`; `prune` pre-checkpoint operations + unpinned
  intermediate roots (delete rows). RED: state query at a pinned root returns a wrong/empty View because a
  needed content object was GCed (reachability ignored the pin). GREEN: pinned root's reachable closure
  retained, state reproduces; a *separate* relation shows transition-history/provenance is **gone**
  (expected loss) — operationalizing §3's state-vs-history split.
- **E12 — occurrence tags in state, not history, carry merge (corrected).** Two branch roots from a base,
  each independently asserting byte-identical `x:y`, **and all prior operation rows deleted (history GCed)**.
  RED: a merge keyed on the content hash of `y` yields wrong multiplicity (collapses to 1). GREEN: each root
  carries an occurrence tag (`#a`, `#b`); an OR-Set merge over the *tagged current state* converges to
  multiplicity 2 **with no operation log present**. This falsifies "content-addressed *bytes* alone
  suffice" while **confirming** the hypothesis that a retained operation history is *not* needed for
  occurrence-preserving merge — the corrected §4/§9 finding, made runnable.
- **E15 — the true retained-history counterexample (H3).** Build roots at several points but **pin only
  some**; delete the operations and the *unpinned* intermediate roots (GC). RED: a query for the View as of
  an *unpinned* past instant cannot be answered from current state + the pinned roots (it never existed as a
  retained object). GREEN (history-Capability on): the same query is answered by replaying retained ordered
  operations to that instant. This isolates exactly what `[opt-RC]` history buys that occurrence-tagged
  state cannot — reconstruction of an arbitrary *unpinned* intermediate — and falsifies any claim that
  state+roots reconstruct *arbitrary* history.
- **E13 — secret dedup side channel.** Two tenants store a byte-identical secret. RED: a shared
  content-addressed store dedups → cross-tenant existence oracle. GREEN: per-tenant dedup domain (or keyed
  hash) prevents the collision. Cheap: a `tenant` column + a dedup-domain key.
- **E14 — `canonical_hash` vs `storage_hash` under rotation.** Re-encrypt a content object (new storage
  bytes). RED: content-identity keyed on `storage_hash` breaks dedup/replay after rotation. GREEN:
  `canonical_hash` stable across rotation preserves logical identity while `storage_hash` changes.

Each is falsifiable with the existing harness discipline (explicit `ORDER BY`, `LC_ALL=C`, RED positive
output + a negative control), and none requires deciding a branch.

## Correction 1 — 2026-07-16 — semantic-core over-inclusion and the C1 mis-read

Applied in place across §§1, 4, 6, 9, 10, 11, 12. Prior E1–E9 evidence, the dedup invariant (§2), the
checkpoint/GC analysis (§3), the restic⟂jj axes (§5), the terminology audit (§7), and the hazards (§8) are
**unchanged**. Two claims were wrong and are corrected; the originals are quoted so the re-evaluation
rationale is auditable.

**Error A — semantic-core over-inclusion.** The first draft's layer 1 read:

> *"Semantic ID:Value association `(id, value-ref, source, occurrence, profile-version-ref, status)` … **[SC]** … the only layer that carries meaning."*

This contradicts (i) the current minimal core `ID→Bag<Value>` (minimal-model §3), (ii) E6's explicit
refusal to promote occurrence/operation ID to a Core primitive, and (iii) the very hypothesis under test.
Corrected: unconditional **[SC]** is only the minimal `(id, value-ref)`/Relation association (layer 1);
`source`/`occurrence`/`status` are a **conditional repository contract (1b, [RC])** enabled only when
independent retraction/provenance/Bag-merge is required; `profile-version` is a **selection/View-reproduction
input (1c)** attached to the Select/View or to *derived* assertions, never stamped on raw source facts.

**Error B — C1 read as forcing a retained operation history.** The first draft wrote:

> *"Recovering the answer requires stable per-occurrence logical identity across branches … which **is** the operation/history concept"*, and concluded the hypothesis is *"insufficient for Bag/occurrence + multi-writer merge, where occurrence/operation identity must be in the contract, not optional."*

This conflated four different things. Corrected via the §4 distinction — **occurrence-ID-in-state (1b) ≠
operation-ID ≠ transition-delta ≠ retained operation DAG**. A snapshot root carrying per-occurrence tags
supports OR-Set/CRDT-style occurrence-preserving three-way merge **while all prior operation transitions are
GCed**; therefore C1 proves *stable occurrence identity in repository **state***, **not** a retained
operation history. The boundary "Bag/occurrence + multi-writer ⇒ history mandatory" is **withdrawn as too
strong**.

**Net corrected finding.** Merge, restore, non-selective rewrite, and reproduction of *pinned* checkpoints
are all expressible over **roots + a mutable head + occurrence-tagged state**, for Set and Bag, single- and
multi-writer, with history freely GCed. A retained operation history (`[opt-RC]`) is required **only** for
**H1** act-addressed revert after compaction, **H2** transition-provenance audit, and **H3** reconstruction
of an *unpinned* intermediate — the smallest being H3. The hypothesis ("content-addressed store + snapshot
roots + rebuildable indexes primitive; operation history optional/upper") is therefore **more strongly
supported** than the first draft allowed: the optional-history claim survives across Set/Bag and
single/multi-writer, and turns only on whether the deployment needs H1–H3. What genuinely turns on a design
decision is the *occurrence-tag repository contract (1b)*, not the operation log.

## References

- [Licium Minimal Data Model](../../docs/licium-minimal-data-model.md) — §2, §7, §8, §9, §10, §11, §20, §22
- [Identity Generation Hypothesis](../../docs/identity-generation-hypothesis.md)
- [Licium Design Documentation](../../docs/DESIGN.md)
- [Identity and authorization systems: references](../../docs/references/identity-authorization-systems.md) — restic/jj analogy note (l.68–70)
- [Discussion package: convergence](../../docs/idp-discussion-package/04-current-convergence.md), [concept evolution](../../docs/idp-discussion-package/03-concept-evolution.md), [rejected/superseded](../../docs/idp-discussion-package/06-rejected-or-superseded.md), [open questions](../../docs/idp-discussion-package/05-open-questions.md), [PoC boundary](../../docs/idp-discussion-package/07-poc-boundary.md), [user intent](../../docs/idp-discussion-package/02-user-intent.md)
- [Prior review: Operation, History, and the ID/Identity Terminology](operation-history-design-evaluation.md)
- [E6–E9 Plan](../PLAN-E6-E9.md) · [E6–E9 Acceptance (incl. Correction 1)](../ACCEPTANCE-E6-E9.md) · [E6–E9 Exit Audit](../EXIT-AUDIT-E6-E9.md) · [E1–E5 Exit Audit](../EXIT-AUDIT.md)
