---
Type: REVIEW
Updated: 2026-07-16T16:10:00+09:00
Status: draft
Tags: licium, model, experiment, review, plan-review, e25, e26, e27, e28, e29, e30, repository, root, publication, backend, spanner
Description: PLAN-E25-E30.mdとRepository Kernel design hypothesisに対する、fixture・Acceptance実装前のindependent critical plan review。narrow repository kernelとplain KVSの識別力、canonical bytes／content addressingの先取り回避が成功しているか、RootMember member_keyの未定義、E26 linear chainのmerge parent欠落、E28とE19の重複、E29 retry result contractの矛盾、E30 member inventory、Spanner mappingの評価不能性、最小反例の欠落と循環性、最終verdictを固定する。PLANおよび既存fileは編集しない。
---

# E25–E30 Independent Plan Review

## Provenance, Intent, Scope

- Author role: independent reviewer, pre-fixture / pre-Acceptance (Recording and review workflow step 2,
  [PLAN-E25-E30.md](../PLAN-E25-E30.md) l.88). No E25–E30 fixture, source, manifest row, evaluator, expected
  TSV, self-test, or Acceptance contract exists; none is authored here. This file, not terminal prose, is the
  authoritative record of the review. No file other than this one is created or edited. Nothing is committed.
- Object under review: commit `3cb35f5a` "Draft repository kernel and E25-E30 plan" (12 files, 780
  insertions, all documentation).
- Authoritative inputs read in full: [PLAN-E25-E30.md](../PLAN-E25-E30.md);
  [repository-kernel-and-backend-contract.en.md](../../docs/repository-kernel-and-backend-contract.en.md) and
  its [.ja.md](../../docs/repository-kernel-and-backend-contract.ja.md) twin;
  [TDD-E25-E30.md](../TDD-E25-E30.md); all six pre-execution worklogs
  ([e25](../worklogs/e25-conditional-semantic-identity.md), [e26](../worklogs/e26-root-materialization.md),
  [e27](../worklogs/e27-root-handle-state-equivalence.md), [e28](../worklogs/e28-immutable-put-contract.md),
  [e29](../worklogs/e29-conditional-publication.md), [e30](../worklogs/e30-layout-completeness.md));
  [PLAN-E19-E24.md](../PLAN-E19-E24.md), [ACCEPTANCE-E19-E24.md](../ACCEPTANCE-E19-E24.md),
  [RESULTS-E19-E24.md](../RESULTS-E19-E24.md), [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md); the prior
  [E19–E24 plan review](e19-e24-plan-review.md); and the E10–E18 evidence chain
  ([RESULTS-E10-E15](../RESULTS-E10-E15.md), [RESULTS-E16-E18](../RESULTS-E16-E18.md),
  [semantic-experiments-e1-e15.en.md](../../docs/semantic-experiments-e1-e15.en.md)).
- Method: for each experiment assess whether it (a) isolates the intended Semantic Core / Repository Kernel /
  Physical Backend layer without smuggling a deferred decision into Core, (b) declares an honest method class,
  (c) carries a **discriminating** minimal counterexample and cannot pass **circularly** (true-by-construction
  / select-by-the-answer / reverse-derived expected), (d) names the assumption it rests on instead of assuming
  its conclusion, and (e) adds observation not already carried by E10–E24. Findings carry
  `F-<id> / severity / location / why-it-matters / minimal repair`.

## Commands and evidence

Fixture absence verified against the tracked tree, not the working directory (`find` over the repo root is
polluted by `.git/objects` blob names and must not be used for this check):

```text
git show --stat 3cb35f5a
    -> 12 files changed, 780 insertions(+), 0 deletions(-); documentation only

git ls-files | grep -iE 'e2[5-9]|e30'
    -> model/PLAN-E25-E30.md
       model/TDD-E25-E30.md
       model/worklogs/e25-conditional-semantic-identity.md
       model/worklogs/e26-root-materialization.md
       model/worklogs/e27-root-handle-state-equivalence.md
       model/worklogs/e28-immutable-put-contract.md
       model/worklogs/e29-conditional-publication.md
       model/worklogs/e30-layout-completeness.md
    -> no source.sql, manifest.tsv, evaluate-*.sql, expected-*.tsv, self-test-*.sh, ACCEPTANCE, RESULTS

ls model/experiments/
    -> e1..e15, e19..e24 only; no e25..e30 directory

ls model/reviews/
    -> no e25-e30 review prior to this file
```

Confirmed: the batch is at the intended pre-fixture gate. The TDD ledger's declaration
([TDD-E25-E30.md](../TDD-E25-E30.md) l.20–25: `source.sql: absent`, `manifest.tsv: absent`, `evaluate-*.sql:
absent`, `expected-*.tsv: absent`, `self-test: absent`) matches the tree exactly. All six worklogs record
`Not executed. Fixture and expected output do not exist.` — accurate.

Cross-batch exit gate counts in the PLAN (l.283–291) were checked against
[EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md) l.17–24 and are **correct**:

```text
PLAN claim                                  Exit Audit E19-E24            verdict
pre-E25 main evaluations: 154               154 evaluations passed        match
legacy cases: 3                             3 cases passed                match
standalone pre-E25 self-test scripts: 20    20 outer scripts passed       match
state-contract checks: 4                    4 state contract checks       match
E19-E24: 6 targeted + 8 negative            6 targeted + 8 negative       match
```

Section-template audit (per-experiment `###` headings actually present):

```text
E    Question  Fixture  Predictions  Required evidence  Rejectable overclaims  Method class
E25    yes       yes        yes            yes                  yes                no
E26    yes       yes        yes            yes                  yes                no
E27    yes       yes        yes            NO                   yes                no
E28    yes       yes        yes            NO                   NO                 no
E29    yes       yes        yes            NO                   NO                 no
E30    yes       yes        yes            NO                   yes                no

PLAN-E19-E24: '### Method Class' per experiment = 6
PLAN-E25-E30: '### Method' per experiment       = 0
```

## Overall assessment (summary before detail)

The design hypothesis is the strongest document in the commit. Its three-way split of *canonical semantics* /
*canonical bytes* / *canonical Root identity*
([design](../../docs/repository-kernel-and-backend-contract.en.md) §2, l.38–51) is a genuinely useful
distinction, and the Non-goals list (PLAN l.30–36) refuses content-derived Roots, hashes, canonical encoding,
and UUIDv7 pinning explicitly rather than by silence. E27's instruction to compute state difference by
bidirectional `EXCEPT` and to generate **no** content-derived ID or state fingerprint (l.188) is exactly the
right instinct and keeps the batch off the canonical-Root path. Workflow step 5 (l.91, fresh process
hand-derives expected without reading source) correctly carries forward the prior review's Required Gate 9,
and the refusal to promise manifest counts in the PLAN draft (l.293) is precisely the repair prior F-X3 asked
for. The tool boundary honestly pre-labels the two things most likely to be over-read: the packed layout "is
only SQL-table modelling of physical indirection, not a real pack format" and the Spanner mapping "is a
contract comparison against official docs, not a Spanner test" (l.81–82).

The defects cluster in three places.

1. **The batch does not escape the canonical-bytes decision; it renames it.** Two load-bearing tokens are
   declared "fixture tokens" and thereby exempted from scrutiny — `member_key` (l.54) and E28's `payload
   label` (l.225). But `member_key` has **no defined value for a bare association** (F-E25a), and payload-label
   stability across re-encoding **is** the canonical-bytes question (F-E28a). Calling them fixture tokens
   defers the decision in the prose while the fixture's token choice silently decides E26, E28, and E30.

2. **The two properties that actually separate a repository kernel from a KVS are the two not tested.** A
   linear chain (E26, l.155–157) is a log, and a log over a KVS is not Git/jj; the **merge parent** is what a
   plain KVS cannot express, and E26 excludes it (F-E26a) even though E23 already put two-parent merge Roots
   in the model and E29 manufactures the competing Roots that would need one. And E29's winner is selected by
   a fixture-given serialization, so no compare-and-swap is exercised (F-E29b) — a KVS with a compare-and-set
   primitive satisfies E29 as specified.

3. **Prior-batch gates were dropped, not carried forward.** Per-experiment method classes (6 → 0), the
   batch-level F-X1 statelessness statement that E19–E24 adopted, `Required evidence` for four of six
   experiments, and `Rejectable overclaims` for E28 and E29 — the two experiments making the strongest claims
   — are all absent. E29 additionally **contradicts the design contract it cites** (F-E29a).

None of this is fatal. Every repair lands in `ACCEPTANCE-E25-E30` and fixture construction, which the PLAN
defers by design (l.90, l.293) — except F-E29a, which is a design/PLAN contradiction that must be resolved in
one of the two documents before Acceptance can be authored. **Verdict: VALID AFTER CHANGES** (detail at end).
Blocking: F-E25a, F-E26a, F-E28a, F-E29a, F-E29b.

## Method-class audit

The PLAN lists five method classes (l.58–73) and assigns **none** of them to any experiment (F-X2). This
table is the reviewer's reconstruction, not the plan's claim — which is itself the finding.

| E | What GREEN actually is | Falsifiable element (negative) | Genuine? | Discrimination lives in… |
|---|---|---|---|---|
| E25 | Demonstration; bare/occurrence coexistence is representation-given | storage-ID promoted to occurrence ID (l.133) | yes | coexistence of three fact kinds; storage arm restates E14/E10 (F-E25b) |
| E26 | **True by construction** — full and delta are two writings of one fact set folded by union (F-E26b) | delta resolver reads one parent level, loses r0 (l.164) | yes, but chain-only | the negative; **merge-parent case absent** (F-E26a) |
| E27 | **Definitional** — handles differ because the fixture named them differently; diff = 0 because the author wrote equal facts | handle-equality-only mis-reports ra/rb (l.195) | yes | rc (diff ≥ 1) + the negative; **provenance-collapse direction has no control** (F-E27a) |
| E28 | Comparison of two fixture-supplied labels | last-write-wins hides collision (l.221) | yes | ≈ nothing new over E19's `case-collision` (F-E28a) |
| E29 | **True by construction** — `MIN(seq)` over a fixture-given serialization (F-E29b) | unconditional LWW loses loser/stale diagnostic (l.249) | yes | the negative only; no CAS executes |
| E30 | **True by construction** — one extra join through `pack-a` cannot change the relation (F-E30b) | missing-member → Unavailable; partial-success control (l.272–273) | yes | the two negatives; needs pinned member inventory (F-E30a) |

Reading: as in E10–E15 and E19–E24, falsifiable weight is concentrated almost entirely in the negative
controls; four of six GREEN arms are constructive or definitional. This is the same structure the prior
review's F-X1 forced E19–E24 to state batch-wide, and **PLAN-E25-E30 does not state it at all**. The
regression matters most at E29, where "two serializations" reads as concurrency testing and is not.

---

## Findings by severity

### Blocking

#### F-E25a / BLOCKING / PLAN l.48, l.54, l.119–137; design §3 l.53–68, §4 l.70–83

**`RootMember.member_key` has no defined value for a bare association, and every available answer violates a
stated non-goal.** This is the central unresolved tension of the batch and the prompt's first attack lands
squarely.

The design refuses to force semantic ID onto every fact (§3, l.53–66): a bare association is `(id, value)`
with no identity column. But the Model vocabulary declares `RootMember(root, member_kind, member_key)` (l.48),
and a Root must name its members to be resolvable at all. For an occurrence-bearing fact, `member_key =
occurrence_id` — fine. For a **bare** fact there is no such column, so `member_key` must be one of:

```text
(a) a projection of (id, value)   -> bare-fact identity IS its content.
                                     Non-goal l.32 rejects content-derived Root; this is not the Root
                                     handle, but it does make Root membership content-derived for
                                     bare facts, and it is the canonical-bytes decision (design §2)
                                     arriving through the back door.
(b) a storage row ID              -> design §3 l.68 forbids storage identity becoming semantic identity,
                                     and E25's own fixture (l.126) deliberately gives ONE bare pair TWO
                                     storage row IDs. Under (b) that fixture yields two RootMembers for
                                     one semantic pair, and E30's layout independence fails by construction.
(c) an opaque fixture token       -> PLAN l.54's stated position. Defers nothing: the fixture author
                                     picks one token per bare pair, which IS choice (a) performed by hand
                                     and hidden from the evaluator.
```

*Why it matters:* E25 is the one experiment that could surface this, and it does not — E25's fixture shape
(l.123–126) and predictions (l.130–133) never touch `RootParent`/`RootMember` at all. The tension is invisible
in E25 and detonates in E26 (which resolves Roots to facts) and E30 (whose completeness check is
`RootMember`-driven). A reader finishing E25 GREEN concludes "bare facts need no ID" while E26/E30 have
quietly assigned every bare fact a key.

*Minimal repair:* Acceptance must (i) pin `member_kind ∈ {bare, occurrence, retract}` and state the
`member_key` rule **per kind**; (ii) if bare members are keyed by `(id, value)`, say so plainly and add a
Rejectable overclaim: "bare-member keying is content-determined *within this fixture*; this is a consequence
of bare facts having set semantics, is **not** Root content addressing, and is exactly the canonical-bytes
decision surfaced-but-deferred"; (iii) alternatively, exclude bare facts from `RootMember` entirely and let
Roots reference only occurrence-bearing members, which keeps §3 clean at the cost of E26's `r0` case; and
(iv) require E25 itself to carry at least one `RootMember` row over both the bare and the occurrence fact, so
the choice is observable in the experiment that is named for it.

#### F-E26a / BLOCKING / PLAN l.153–157, l.163–165, l.169

**The fixture is a linear chain, so the resolver's only hard case — the merge parent — is never exercised.**

```text
r0: bare locale:ja
r1 parent r0: add occ-a role:operator
r2 parent r1: add retract occ-a, add occ-b role:operator
```

`r0 → r1 → r2` is a chain. A chain-shaped ancestry is a log, and a log layered over a key-value store is not
yet Git/jj — the property a plain KVS cannot express is **multi-parent ancestry**, and it is precisely what is
excluded. This is not a hypothetical gap: [PLAN-E19-E24](../PLAN-E19-E24.md) l.298 already placed a merge Root
`rm` with parents `ra` and `rb` into the model and E23 tested frontier reduction over it; and E29 (l.237–239)
manufactures exactly two competing Roots from one base whose eventual reconciliation is a merge. E26 is the
only place a delta/checkpoint resolver over a DAG could be checked, and it checks a line.

A delta resolver over a diamond must union ancestor facts **without double-counting the shared ancestor** and
must terminate on re-convergence. The stated negative (a resolver reading one parent level loses `r0`,
l.164) is caught by the chain, but a resolver that is correct on chains and wrong on diamonds — taking only
the first parent, or counting `r0`'s facts twice through both arms — **passes E26 entirely**. Under set-union
normalization double-counting happens to be absorbed, which makes it worse: the fixture cannot distinguish a
resolver that deduplicates deliberately from one that does so accidentally, and a `COUNT`-bearing or
multiplicity-bearing relation would diverge.

*Minimal repair:* either (i) add a merge case — e.g. `r2'` parent `r1` carrying an independent fact, and `r3`
with parents `r2` and `r2'` — and pin that both layouts resolve `r3` to the same fact set with `r0`'s facts
appearing exactly once, plus a first-parent-only negative; or (ii) explicitly declare multi-parent resolution
out of scope for E26, remove "parent ancestry" from the equivalence claim (l.163), add a Rejectable overclaim
"E26 shows delta resolution over a merge DAG", and record in Cross-batch gates that E29's competing Roots have
**no modeled merge path** in this batch. Option (i) is strongly preferred: without it the batch's Git/jj claim
rests on a structure a linked list satisfies.

#### F-E28a / BLOCKING / PLAN l.203–225; ACCEPTANCE-E19-E24 l.68–70

**E28 restates E19's collision arm with `delivery` renamed to `object`, and its collision detection
presupposes the canonical-bytes decision the batch defers.**

The overlap is near-total. [ACCEPTANCE-E19-E24](../ACCEPTANCE-E19-E24.md) already pinned:

```text
l.68  - `case-collision`: 同じ`delivery-c`に異なる二payload label。
l.69  - payload labelはopaque comparison tokenであり、hashまたはcanonical bytesではない。
l.94  `collision-diagnostics`、sort=`case_id,delivery_id`:
l.97  case-collision<TAB>delivery-c<TAB>collision<TAB>2
```

E28's fixture (l.211–214: `object-c/payload-c1` then `object-c/payload-c2` → `id-payload-mismatch`) is that
fixture with one noun changed, and E28's Boundary note (l.225, "payload label is a representation-given token,
not a hash") is E19's l.69 restated. The claimed delta — "sharpens E19's delivery observation into a backend
`PutObject` contract" (l.225) — is a relabelling, not an observation. E19 already carries the same three
outcomes (dedup / independent / collision) over the same comparison of two fixture-supplied labels.

The deeper defect is that the **missing counterexample is the one that would make E28 non-trivial**: same
object ID, same *logical* payload, **two different labels** — i.e. repack or re-encoding, which design §3 l.68
explicitly says must not change the semantic relation. A label-equality comparator reports
`id-payload-mismatch` on that case: a **false collision** on a legitimate re-encoding. Conversely, two
distinct payloads that the fixture happens to label identically are silently accepted as `already-present-same`
— silent corruption of an immutable store. Both directions are invisible to this fixture, and both are decided
by whether payload labels are stable across encodings, which **is** the canonical-bytes question (design §2,
l.42–45). E28 therefore does not show that immutable put collision detection is representation-given and
hash-free; it shows that *if* you already have a stable canonical label — i.e. if canonical bytes are already
chosen — then comparing labels works, which is trivially true.

*Minimal repair:* (i) add the re-encoding counterexample (`object-a` with `payload-a` and `payload-a'`
declared logically equal by the fixture) and pin whether the contract must return `already-present-same` or
`id-payload-mismatch` — this is a real decision the batch should surface, not resolve; (ii) add the
Rejectable overclaims E28 currently lacks entirely: "immutable-put collision detection needs no canonical
bytes or hash" (it needs a *stable* label, which is the same requirement wearing a fixture token), "E28
observed something E19 did not", "payload labels are minted collision-free"; (iii) state the net delta over
E19 honestly in the Boundary, citing `ACCEPTANCE-E19-E24` l.68–70; or (iv) fold E28's setup into E29's
preconditions and drop it as a standalone experiment, since E29 is where retry classification actually earns
its keep.

#### F-E29a / BLOCKING / PLAN l.246–248 vs design §5 l.92–96

**The retry result is left undecided in the PLAN, contradicts the design contract's signature, and is wrong as
predicted for one of the two serializations.**

Three separate defects in one prediction block.

**(1) The contract has two result variants; E29 predicts a third.** The design
([en](../../docs/repository-kernel-and-backend-contract.en.md) §5 l.92–96, and the `.ja.md` twin l.94–97)
fixes the signature:

```text
Publish(scope, expected_root, new_root)
    -> Published(new_root)
     | StaleExpected(actual_root)
```

PLAN l.247 predicts writer-a's retry yields `AlreadyCurrent` — a variant that does not exist in the contract.
Under the stated two-variant signature, `Publish(scope-main, r0, ra)` with `Current = ra` is
**`StaleExpected(ra)`**: `expected_root = r0 ≠ actual = ra`. Returning `AlreadyCurrent` requires an
**additional rule** — compare `new_root` to `actual` and not merely `expected_root` to `actual` — which is a
genuine design decision (it changes the contract's arity and gives `Publish` a second comparison), and the
batch would make it silently inside a fixture. The design doc and the PLAN cannot both be right.

**(2) The prediction is false in the b-first serialization.** The fixture (l.235–240) fixes one step
sequence and then says it has two serializations (l.242). Working both out:

```text
a-first:  a: Publish(r0->ra) -> Published(ra)          Current: r0 -> ra
          b: Publish(r0->rb) -> StaleExpected(ra)      Current: ra
          a retry: Publish(r0->ra)                     Current: ra
                   -> StaleExpected(ra) under the design contract
                   -> AlreadyCurrent   only under the extra new_root=actual rule

b-first:  b: Publish(r0->rb) -> Published(rb)          Current: r0 -> rb
          a: Publish(r0->ra) -> StaleExpected(rb)      Current: rb
          a retry: Publish(r0->ra)                     Current: rb
                   -> StaleExpected(rb) in BOTH readings
```

PLAN l.247 says "the **first publisher's** retry is `AlreadyCurrent` or an explicit equivalent result". In
b-first, writer-a is **not** the first publisher, and its retry is an ordinary second stale. So the same
labelled step (`writer-a retry`) yields different results in the two serializations, and the prediction as
written only describes a-first. The PLAN gives no per-serialization expected result vector, and l.246's "the
first proposal is `Published`, the next is `StaleExpected(actual)`" covers only steps 1–2 of 3.

**(3) "`AlreadyCurrent` または明示的equivalent result" (l.247) is an unresolved disjunction in a prediction.**
A pre-execution prediction that admits two different observable outputs cannot be falsified by a diff, and
cannot be hand-derived by the workflow step-5 reviewer (l.91). This is the exact failure mode the RED/expected
discipline exists to prevent.

*Minimal repair, required before Acceptance:* (i) resolve the PLAN/design contradiction in **one** of the two
documents — either add `AlreadyCurrent` to design §5 (both `.en` and `.ja`) with its comparison rule stated,
or drop it from E29 and predict `StaleExpected(ra)`; (ii) pin the **exact ordered result triple per
serialization** as verbatim expected rows, with the serialization label as a column; (iii) add the Rejectable
overclaims E29 currently lacks: "retry is result-idempotent" — it is **not**; a retry after success returns a
*different* result than the original call, so `Publish` is **effect-idempotent only**, and that distinction is
E29's genuine content and is currently unstated; (iv) state that `AlreadyCurrent` (if adopted) is not
observationally equivalent to `Published` and that a client cannot distinguish "my retry succeeded" from
"someone else published my exact root" — which is a real contract property worth recording.

#### F-E29b / BLOCKING / PLAN l.235–242, l.246–249; prior review F-X1 and Required Gate 8

**The winner is declared by the fixture, not computed; and the batch-level statelessness disclaimer that
E19–E24 adopted has been dropped.**

The prior review's F-X1 was HIGH and its Required Gate 8 forced E19–E24 to state batch-wide that "replay,
order, parenthesization, observation-step are fixture-encoded and convergence green is expected-by-
construction". [PLAN-E19-E24](../PLAN-E19-E24.md) l.90 duly carries that paragraph, and
[ACCEPTANCE-E19-E24](../ACCEPTANCE-E19-E24.md) l.27 repeats it. **PLAN-E25-E30 contains no equivalent
statement.** Its Tool boundary (l.79–80) forbids promoting `rowid`, insertion order, and dynamic type
coercion to semantics — necessary but not sufficient, and it is not the same claim.

E29 is exactly where the omission bites. A "serialization" in a static single-pass SQL fixture is an ordered
proposal relation with a fixture-given step column; "only the first proposal is `Published`" is then `MIN(seq)`
or an equivalent window over that column. **No compare-and-swap executes. No transaction is contended. No
scheduling is modelled** — the PLAN says as much (l.242, "DB scheduling and real concurrency are not
modelled") but then predicts results (l.246–249) in language that reads as concurrency testing, and the
document's own Question (l.231) asks what happens "when two writers propose" as if the fixture answered it.
The GREEN arm is a tautology: the fixture states who is first, and the evaluator reports who is first.

*Why it matters:* two ways. First, the discrimination claim — a plain KVS exposing a single compare-and-set
primitive satisfies everything E29 as specified observes, so E29 does **not** separate a repository kernel
from a KVS. Second, [E18](../RESULTS-E16-E18.md) already demonstrated atomic publication inside one SQLite
transaction, including a partial-publication negative; E29 adds *result classification* on top, not atomicity,
and must not be read as strengthening E18's atomicity result to the multi-writer case.

*Minimal repair:* (i) restore an F-X1-equivalent batch-level paragraph covering E26 (union associativity),
E27 (handle inequality), E29 (serialization order), and E30 (join indirection) as true-by-construction, with
the falsifiable weight named as the negatives plus preservation non-vacuity; (ii) restate E29's claim as "a
result classification `Published | StaleExpected(actual)` is expressible as a function of `(expected_root,
Current)` over a fixture-given order, and the loser Root and its facts survive that classification" — which is
true, useful, and honest; (iii) add Rejectable overclaims: "E29 tested concurrency / contention / transaction
atomicity", "E29 extends E18's atomicity to multiple writers", "the observable contract requires a database
CAS primitive"; (iv) keep the loser-retention arm (l.248) prominent — *that* is E29's one genuinely
non-definitional observation, because it is a property a naive CAS implementation would violate.

### Required before Acceptance (non-blocking)

#### F-E26b / HIGH / PLAN l.155–159, l.163–165, l.169

**Full-vs-delta equality is definitional, and "full manifest" as specified is not a snapshot but the
materialized fact log — which the PLAN never says.**

For l.163's claim (full and delta agree on normalized facts, active View, **and** parent ancestry) to hold at
`r2`, the full layout must enumerate `locale:ja`, `occ-a add`, `retract(occ-a)`, **and** `occ-b` — i.e. every
ancestor fact **including tombstones**, not the active state. The PLAN gestures at this (l.159, "retract
remains as a fact, not a physical deletion") but never states the consequence: a "full manifest" that carries
retracted facts and their tombstones is a *materialized closure of the ancestor fact set*, not a state
snapshot. And once both layouts are the same fact set — one written out, one reached by union over the chain —
their equality is **set-union associativity, true by construction**. There is no compression, no
checkpoint-interval decision, no encoding difference; the two "physical representations" are two spellings of
one relation.

Second, a circularity hazard specific to this pair: if the expected TSV for the full layout is produced by
running the delta resolver (or the delta layout is authored by expanding the full manifest), the equivalence
is **reverse-derived** and the diff proves only that the author was self-consistent. This is the failure the
workflow's step-5 hand-derivation exists to catch, but step 5 (l.91) says only "hand-derive expected without
source" — it does not forbid deriving one layout's expected from the other layout's expected.

*Minimal repair:* Acceptance must (i) define "full manifest" as the materialized ancestor-fact closure
including tombstones, and add a Rejectable overclaim "the full layout is a state snapshot"; (ii) state that
full≡delta equality is definitional under set union and that the observable weight is the missing-ancestor
negative (l.164); (iii) require step-5 to derive **both** layouts' expected independently from the fixture
text, never one from the other, and to record that it did; (iv) note that "checkpoint" is currently a word
without a referent — the fixture has an `r0` checkpoint (l.159) but no checkpoint *interval*, *policy*, or
*rebuild*, so the Rejectable overclaim at l.174 ("decided a checkpoint interval") should be joined by
"modelled checkpointing at all".

#### F-E27a / MEDIUM / PLAN l.185–195, l.199–201

**The provenance-collapse direction — the one the design explicitly warns about — has no negative control.**

E27 predicts that state-equivalent Roots keep both provenance/parent row sets (l.194) and rejects the
overclaim "if state is equal, Root provenance can be deleted" (l.201). But the **only** stated negative
(l.195) is the handle-equality-only evaluator, which errs in the *opposite* direction (mis-reporting `ra`/`rb`
as different-state). The symmetric broken evaluator — one that observes symmetric difference 0 and therefore
**deduplicates `ra` and `rb` into one Root**, dropping one parent/provenance row set — is exactly the failure
§2 (l.51) and l.201 name, and nothing in the plan can catch it. As specified, E27's headline anti-claim is
unfalsifiable.

*Minimal repair:* add a second E27 negative identity — a state-equality-keyed evaluator that collapses
state-equivalent Roots and loses one provenance/parent row — with inner status 1 and a distinct marker. This
mirrors the prior review's F-E21a repair exactly (E21 also had one negative on the wrong axis and gained a
second), and it makes E27 a two-negative experiment, which the batch's negative-count gate must reflect.

#### F-E30a / MEDIUM / PLAN l.263–273; design §4 l.85

**Complete-or-unavailable needs a pinned expected member inventory, and E30's fixture shape never names one.**

"The corrupt packed case is missing one member the Root requires" (l.266) presupposes that the Root carries a
list of required members. That list is `RootMember` (l.48) — but E30's Fixture shape (l.263–266) never
mentions `RootMember`, and neither do its Predictions. Without a pinned inventory relation, **"missing" is
indistinguishable from "empty"**: a resolver returning 0 rows because a member is absent and one returning 0
rows because it scanned nothing produce identical output, and the `Unavailable` result is unfalsifiable.
Completeness must be defined as a set containment — `required members ⊆ present objects` — and the diagnostic
derived from the difference, not declared.

Non-vacuity, mirroring prior F-E10b/F-E19b: the corrupt case must have **at least one member present**, so
that partial success is a live temptation and "0 semantic rows" is a real choice rather than a vacuous empty
scan. If the corrupt layout has one required member and zero present, the partial-success negative (l.273) has
nothing to partially succeed *with* and degrades to the empty-output control that
[EXIT-AUDIT-E19-E24](../EXIT-AUDIT-E19-E24.md) l.60 already flagged as a "light counterexample" in E22.

*Minimal repair:* Acceptance must pin (i) `RootMember` as the inventory relation and completeness as
`required ⊆ present`; (ii) explicit counts for the corrupt case — e.g. 3 required, 2 present, 1 missing — so
the partial-success control has 2 rows it could wrongly emit as `complete`; (iii) expected output as exactly
0 semantic rows **and** exactly 1 `unavailable/missing-member` diagnostic row naming the missing
`member_key`; (iv) resolution of F-E25a first — the diagnostic must name the missing member, and for a bare
member there is currently no defined name to print.

#### F-S1 / MEDIUM / PLAN l.15, l.82, l.251–253

**The Spanner capability mapping has no method class, no evaluator, and no expected output; it cannot be an
experiment or a gate, and several claims must be downgraded.**

The PLAN is honest twice — "this batch does not execute Spanner" (l.15) and "the Spanner capability mapping is
a contract comparison against official docs, not a Spanner test" (l.82). Good. But E29 then embeds it as a
`###` subsection (l.251–253) inside an experiment, giving it the appearance of an arm. It cannot be one: all
five method classes (l.58–73) are classes of *fixture output*, and a documentation comparison produces none.
The closest, `Comparison` (l.63, "place two candidates side by side and do not choose"), is defined over
candidate representations evaluated by the harness, not over vendor documentation.

**What can be evaluated without a Spanner instance:** whether the *observable contract* — `Published |
StaleExpected(actual)` — is expressible in terms each system's published documentation describes. That is a
design-time reading exercise over documents, and its output is a table.

**What must be downgraded** (currently unstated anywhere):

```text
Not claimable without an instance:
  - that the contract "maps to" Spanner. Only: published documentation describes capabilities
    that appear sufficient at design time, unverified.
  - anything about external consistency in practice, commit ordering under contention,
    abort/retry behaviour, retry-loop semantics, or transaction size / mutation limits.
  - that SQLite and Spanner are behaviorally interchangeable for this contract.
    E18 demonstrated atomic publication in SQLite ONLY; nothing in E16-E30 has executed
    against any Spanner-like system.
  - that a read-write transaction is NECESSARY for the contract, or that a short SQLite
    transaction is SUFFICIENT under concurrency (F-E29b: no concurrency is modelled).
  - Spanner schema, interleaving, index design, latency, or multi-region behaviour
    (already correctly listed as non-goals, l.33, and design §8 l.140).
```

*Minimal repair:* (i) move the mapping out of E29 into a separate non-executable design note (`Type: DESIGN`)
or a clearly marked PLAN appendix; (ii) label it "design-time capability mapping from vendor documentation,
unverified — not an experiment, not a method class, produces no fixture output"; (iii) exclude it from
evaluation counts, negative-identity counts, and Cross-batch exit gates; (iv) record the downgrade list above
verbatim; (v) state that a Spanner adapter conformance run is the *only* thing that could upgrade any of it,
consistent with l.15.

#### F-X1 / MEDIUM / PLAN l.40–54

**The Model vocabulary is insufficient for five of six experiments, and every relation it omits is one where
a layer decision hides.**

The vocabulary (l.42–52) lists `Bare`, `Occurrence`, `Retract`, `RootParent`, `RootMember`, `Current`,
`Object`, prefaced by "fixtures use only those of the following logical relations that they need" (l.40) —
which licenses **subsetting**, not extension. But the experiments require relations that are not listed:

```text
E25  storage row IDs; the storage-to-semantic projection (l.126, l.137)
E27  delivery / parent provenance rows (l.185, l.194)
E28  receipts; put results (already-present-same / id-payload-mismatch) (l.211-220)
E29  proposals (writer, expected_root, new_root, serialization, step); result envelope (l.235-249)
E30  pack-a and ordinals; result envelope; diagnostics (l.263-272)
```

*Why it matters:* these are precisely the smuggling surfaces. E29's proposal relation needs an ordering column,
and that column **is** the thing that decides the winner (F-E29b). E25's storage relation is where storage
identity could leak into semantics. E30's pack/ordinal relation is `[PO]` scaffolding that must not be read as
`[RC]`. Furthermore, PLAN-E19-E24 carried an explicit four-layer terminology table
(`[SC]` / `[RC]` / Interpretation / `[PO]`, l.44–65) with the standing rule "do not adopt an `[RC]` column into
the Semantic Core merely because a fixture carries it" (l.65). **PLAN-E25-E30 has no layer table and no such
rule** — a regression, given that this batch introduces more `[PO]`-flavoured relations (packs, ordinals,
storage rows) than any previous one.

*Minimal repair:* Acceptance must enumerate every relation and column the batch uses, tagged by layer, and
restore the "a fixture column is not a Core primitive" rule. Result tokens (`Published`, `StaleExpected`,
`AlreadyCurrent`, `already-present-same`, `id-payload-mismatch`, `unavailable/missing-member`) should be
unified into one result-envelope relation shape, reusing E9's envelope rather than inventing six ad-hoc
spellings (F-D3).

#### F-X2 / MEDIUM / PLAN l.58–73 vs PLAN-E19-E24 per-experiment `### Method Class`

**Per-experiment method-class declarations were dropped: 6 in the prior plan, 0 here.** The five classes are
defined (l.58–73) and never applied. Combined with the missing F-X1 statelessness paragraph (F-E29b), a
reader has no way to tell which arms are Demonstration/definitional and which are Falsifiable — which is the
single most important thing the prior two reviews forced these plans to make explicit, and the reason the
method-class audit table above had to be reconstructed by the reviewer rather than read off the document.
*Repair:* restore `### Method class` to each of E25–E30, and mark E26/E27/E29/E30's GREEN arms as
Demonstration explicitly.

#### F-X3 / MEDIUM / PLAN l.177–253 (E27, E28, E29, E30 section templates)

**`Required evidence` is missing from E27, E28, E29, and E30; `Rejectable overclaims` is missing from E28 and
E29.** See the template audit under Commands and evidence. The distribution is the worst possible one: **E28
and E29 — the only two experiments with no Rejectable overclaims — are the two making the strongest claims**
(collision detection without hashes; a CAS contract that maps to Spanner). E25/E26/E30, which are more modest,
have theirs. `Required evidence` exists only where the evidence is most obvious (E25, E26).

*Repair:* give every experiment both sections. E28's and E29's Rejectable overclaims are drafted in F-E28a
and F-E29a/b above and should be adopted substantially as written.

### Optional sharpening

#### F-E25b / LOW / PLAN l.126, l.130–133, l.137

**The storage-migration arm restates E14 and E10 one layer down; the PLAN should state its delta.**
[E14](../../docs/semantic-experiments-e1-e15.en.md) already supported "stable logical reference, rotatable
storage ID, and exact-byte pinning can be separate", and [E10](../../docs/semantic-experiments-e1-e15.en.md)
already supported "physical byte deduplication can be separated from association identity". E25's l.132
("two storage row IDs, one bare semantic pair") and its storage-ID-promotion negative (l.133) are those two
boundaries restated in terms of *multiplicity* rather than *resolvability*. That is a real but small delta.
What is genuinely new in E25 is the **three-way coexistence** — bare, occurrence-bearing, and retract facts in
one normalized state (E12 had occurrences only). *Repair:* say so, cite E14/E10 in Required evidence, and add
a Rejectable overclaim "E25 newly established that storage identity is separable from semantic identity" — it
did not; E14 did.

#### F-E25c / LOW / PLAN l.130–133, l.137

**Pin non-vacuity counts by construction**, mirroring prior F-E10b/F-E19b: bare relation exactly **1** row
(`locale:ja`); occurrence relation exactly **2** rows (`occ-a`, `occ-b` on `role:operator`); active occurrences
exactly **1** (`occ-b`); storage-to-semantic projection **2** storage rows → **1** semantic pair. Without
pinned counts the "no semantic multiplicity increase" claim (l.132) is unobservable.

#### F-E27b / LOW / PLAN l.192–195

**E27's GREEN is definitional and its evidence must be counted rows, not annotation.** "`ra == rb` handle
comparison is false" is true because the fixture named them differently; "symmetric difference 0" is true
because the author wrote equal facts into both. Only `rc` (l.193) and the negatives carry weight. On the
prompt's concern: the handle-equality negative **is** executable and not annotation-driven (it is a valid SQL
evaluator with a wrong predicate, producing wrong output at inner status 1) — that is acceptable and matches
the E19–E24 pattern. But the *positive* provenance-survival evidence (l.194) risks being an annotation:
[RESULTS-E10-E15](../RESULTS-E10-E15.md) records the standing rule "annotation rows are scope declarations and
are not counted as observational evidence". *Repair:* Acceptance must require provenance survival to be
**counted `RootParent`/provenance rows per Root** (e.g. `ra: 1, rb: 1` with distinct parents), not a declared
line; and E27 needs the `### Required evidence` section it currently lacks (F-X3).

#### F-E30b / LOW / PLAN l.255, l.263–273, l.277–279

**Two SQL layouts are a self-fulfilling equivalence, and "layout independence" over-claims.** Both layouts are
authored to hold the same facts; packed adds one join through `pack-a` and an ordinal. The equality of a
relation and the same relation reached through one extra join is definitional — no byte offsets, chunking,
compression, encoding, or encryption differs. The Tool boundary is honest about this (l.81), but the
Predictions (l.270–271) read as a finding and the section title says "Layout Independence". *Repair:* state
the equivalence is true-by-construction; name the observable weight as the missing-member and partial-success
negatives; downgrade the claim to "one level of physical indirection does not change the resolved relation,
given both layouts are authored to carry the same members"; and add a Rejectable overclaim "E30 showed a Root
handle survives physical layout change" — design §4 l.83 explicitly leaves that undecided, and E30's fixture
uses the same Root across both layouts by construction rather than testing it.

#### F-D1 / LOW / PLAN l.99–113

**Dependency error: E30 is drawn as depending only on E25, but it resolves a Root through two layouts.** E30
needs `Root`/`RootMember` resolution and the completeness envelope, which E26 establishes — not E25, which
never touches Root relations at all (F-E25a). The graph should read `E25 → E26 → E30`. Related: E27's
"provenance" (l.185) leans on E19's delivery notion, a cross-batch dependency the graph does not show.

#### F-D2 / LOW / PLAN l.281–293

**Two prior-batch gates were not carried forward.** The counts themselves are correct (verified above), and
deferring the E25–E30 totals to Acceptance (l.293) is exactly prior F-X3's repair — credit that. Missing:
(i) the **independent recount** of new manifest rows that prior F-X3 established and E6–E9 / E10–E15 / E19–E24
all performed; (ii) a **Selection Exclusion scope note** for the batch's new payloads (`locale:ja`,
`role:operator`, `payload-a/b/c1/c2`) — prior F-X4 established that legitimately-output payloads are not
exclusion violations and that any new must-not-leak sentinel must be pre-declared. Neither appears.

#### F-D3 / LOW / PLAN l.220, l.246–248, l.272; design §4 l.85

**Six result tokens, no result-envelope relation.** `Published`, `StaleExpected(actual)`, `AlreadyCurrent`,
`already-present-same`, `id-payload-mismatch`, `unavailable/missing-member` are introduced ad hoc across E28,
E29, and E30. E9 already established a result envelope and design §4 l.85 requires "a separate explicit result
envelope" for intentionally partial results. *Repair:* unify into one envelope shape in Acceptance, and pin
whether `Unavailable` and `StaleExpected` are the same envelope's variants or different relations.

---

## Does the batch discriminate a narrow repository kernel from a plain KVS?

**Partially, and less than it claims — and the shortfall is concentrated in the two experiments that carry the
Git/jj claim.**

What genuinely separates a repository kernel from a key-value store is a short list: multi-parent ancestry;
retraction as a retained fact rather than a delete; conditional publication against an expected root;
complete-or-unavailable resolution against a declared member inventory. Measured against that list:

```text
retraction-as-fact         E25/E26 carry it        genuinely present, though E12/E21 already established it
multi-parent ancestry      E26                     ABSENT - linear chain only (F-E26a)
conditional publication    E29                     winner is fixture-declared; a KVS with compare-and-set
                                                   satisfies E29 as specified (F-E29b)
complete-or-unavailable    E30                     the strongest arm, but its inventory is unpinned (F-E30a)
                                                   and its member_key is undefined for bare facts (F-E25a)
```

So the honest position is: **the batch discriminates at the representation level, not at the behavioural
level.** A relation set carrying parents, tombstones, expected-root conditions, and a member inventory *can
express* repository semantics a bare KVS cannot — that is worth establishing and E25/E26/E30 largely establish
it. But the batch does not *test* the two properties that separate a repository kernel from "a KVS with
compare-and-set and an append-only log": merge-parent resolution (excluded) and an atomic conditional swap
(not executed). A chain plus a CAS is not Git/jj. With F-E26a's merge case added and F-E29b's claim restated,
the discrimination becomes defensible-but-narrow; without them, E26 and E29 GREEN over-read.

On the second half of the question — **does it avoid prematurely selecting canonical bytes / content
addressing?** In prose, yes, and carefully: the Non-goals (l.30–36), design §2's three-way split, and E27's
`EXCEPT`-instead-of-fingerprint rule (l.188) are real discipline, and E27 in particular is a model of how to
compare states without minting an identity. In the fixture, **no — the decision is renamed, not deferred**,
in exactly two places:

```text
member_key for bare facts (F-E25a)   every available answer is content-derived, storage-derived,
                                     or a hand-picked token that IS the content-derived answer
                                     performed by the author and hidden from the evaluator

payload label stability (F-E28a)     "same ID + same payload -> no-op" requires labels stable across
                                     re-encoding; label stability IS canonical bytes. E28 shows that
                                     IF canonical bytes are already chosen, comparing labels works.
```

These two are not reasons to reject the batch — they are its most valuable findings, and they are findings the
batch is well positioned to *surface*. The required change is that the PLAN say so: these are the
canonical-bytes decision **surfaced and deferred**, not **avoided**. As currently written, both are dismissed
in a single clause ("`member_key` is a fixture token, not canonical bytes", l.54) that reads as a disclaimer
and functions as a decision.

## Rejectable overclaims (batch level; Acceptance must pin)

- GREEN arms **falsify** anything. E26 (union associativity), E27 (handle inequality by naming), E29 (`MIN(seq)`
  over a fixture-given order), and E30 (one join) are true-by-construction; falsifiable weight is the negatives
  plus preservation non-vacuity (F-E29b, F-E26b, F-E27b, F-E30b).
- The batch **avoided** the canonical-bytes decision. It surfaced it twice and deferred it by naming
  (F-E25a, F-E28a).
- **Bare facts need no identity.** They need no *occurrence* identity; `RootMember` still requires a key for
  them, and this batch does not say what it is (F-E25a).
- **E26 showed delta resolution over a merge DAG.** It showed it over a linear chain (F-E26a).
- **The full manifest is a state snapshot.** It must be the materialized ancestor-fact closure including
  tombstones, or full≢delta (F-E26b).
- **E27 showed provenance survives state-equivalence collapse.** No negative control tests that direction
  (F-E27a).
- **E28 observed something E19 did not**, or **collision detection needs no canonical bytes** (F-E28a).
- **E29 tested concurrency, contention, or transaction atomicity**, or **extended E18's atomicity to multiple
  writers** (F-E29b). **Retry is result-idempotent** — it is effect-idempotent only (F-E29a).
- **The contract maps to Spanner.** Vendor documentation describes capabilities that appear sufficient at
  design time; nothing has executed against Spanner (F-S1).
- **E30 showed a Root handle survives physical layout change** — design §4 l.83 leaves it undecided; the
  fixture reuses one Root across layouts by construction (F-E30b).
- Any of `member_key`, `payload label`, storage row ID, pack ordinal, or proposal `seq` is promoted to a Core
  primitive because a fixture column carries it — the `[RC]`/`[PO]` rule PLAN-E19-E24 l.65 carried and this
  plan dropped (F-X1).

## Required corrections

Before `ACCEPTANCE-E25-E30` is authored:

1. **F-E29a (design/PLAN contradiction, resolve first).** Reconcile `AlreadyCurrent` with design §5's
   two-variant `Publish` signature in **one** document (`.en` and `.ja` together if the design changes). Pin
   the exact ordered result triple **per serialization** as verbatim expected rows. Remove the "or an explicit
   equivalent result" disjunction (l.247). State that `Publish` retry is effect-idempotent, **not**
   result-idempotent.
2. **F-E25a.** Pin `member_kind` and the `member_key` rule **per kind**. For bare members, either state
   plainly that keying is content-determined within the fixture and add the "surfaced-but-deferred, not
   avoided" Rejectable overclaim, or exclude bare facts from `RootMember`. Require E25 to carry `RootMember`
   rows so the choice is observable where it is named.
3. **F-E26a.** Add a merge/diamond case (`r3` with two parents, shared ancestor `r0` appearing exactly once)
   plus a first-parent-only negative; or declare multi-parent resolution out of scope, drop "parent ancestry"
   from l.163's equivalence claim, and record that E29's competing Roots have no modeled merge path.
4. **F-E28a.** Add the re-encoding counterexample (same object ID, same logical payload, two labels) and pin
   its required result; add E28's missing Rejectable overclaims; state the net delta over
   `ACCEPTANCE-E19-E24` l.68–70 honestly — or fold E28 into E29 and drop it as a standalone experiment.
5. **F-E29b.** Restore an F-X1-equivalent batch-level statelessness paragraph covering E26/E27/E29/E30.
   Restate E29 as result-classification plus loser-retention, not concurrency.
6. **F-E26b.** Define "full manifest" as the materialized ancestor-fact closure including tombstones. Declare
   the equality definitional. Require step-5 to derive **both** layouts' expected independently from fixture
   text, never one from the other, and to record that it did.
7. **F-E27a.** Add the second E27 negative: a state-equality-keyed evaluator that collapses `ra`/`rb` and
   loses a provenance/parent row set (inner status 1 + distinct marker).
8. **F-E30a.** Pin `RootMember` as the inventory relation, completeness as `required ⊆ present`, explicit
   present/missing counts (≥1 member present in the corrupt case), and expected output as exactly 0 semantic
   rows + 1 diagnostic row naming the missing `member_key`. Depends on correction 2.
9. **F-S1.** Move the Spanner mapping out of E29 into a separate non-executable design note; label it
   "design-time capability mapping from vendor documentation, unverified"; exclude it from all counts and
   gates; record the downgrade list verbatim.
10. **F-X1/X2/X3.** Enumerate every relation and column with layer tags; restore the "a fixture column is not
    a Core primitive" rule; restore `### Method class` to all six experiments; give E27/E28/E29/E30 the
    `Required evidence` and `Rejectable overclaims` sections they lack.
11. **F-D1/D2.** Fix the dependency graph (`E25 → E26 → E30`). Restore the independent recount requirement
    and the Selection Exclusion scope note for the new payloads.

Optional sharpening (F-E25b/c, F-E27b, F-E30b, F-D3) improves honesty and reuse but does not gate Acceptance.

## Positive controls worth crediting

The design hypothesis's three-way canonical split (§2) is the most useful conceptual contribution in the
commit and should survive into the Acceptance vocabulary. E27's refusal to mint a state fingerprint, using
bidirectional `EXCEPT` instead (l.188), is the right way to compare states without deciding Root identity —
it is the batch's best single design decision. The Non-goals list (l.30–36) names what it refuses rather than
staying silent. Workflow step 5 (l.91) carries forward the prior review's Required Gate 9, the mechanism that
has repeatedly caught circular passes. Refusing to promise manifest counts in the draft (l.293) is exactly
prior F-X3's repair applied unprompted. The tool boundary pre-labels the packed layout and the Spanner mapping
as non-claims (l.81–82) *before* a reviewer asked. And the TDD ledger and all six worklogs state
`Not executed. Fixture and expected output do not exist.` accurately — the pre-fixture gate is real, not
nominal. These are the reasons the verdict is "after changes" rather than "invalid".

## Verdict

**VALID AFTER CHANGES.**

Not `invalid`: no experiment is circular beyond repair. The three-way canonical split is sound, the
non-goals hold, the pre-fixture gate is honestly observed, and every defect is a missing disclaimer, a missing
negative control, an unpinned fixture constraint, or one document contradicting another — all curable in
`ACCEPTANCE-E25-E30` and fixture construction, which the PLAN defers by design (l.90, l.293).

Not yet `valid`: five items, left unaddressed, would let an experiment pass while assuming its conclusion,
contradicting its own cited contract, or claiming an observation a prior batch already made —

- **F-E25a** — `RootMember.member_key` is undefined for bare associations; every available answer violates a
  stated non-goal, and E25 never touches the relation it is named for.
- **F-E26a** — the ancestry fixture is a linear chain, so multi-parent resolution, the one property a plain
  KVS cannot express, is never tested.
- **F-E28a** — E28 restates E19's collision arm with a noun changed, and its collision detection presupposes
  the canonical-bytes decision the batch defers; the re-encoding counterexample is missing.
- **F-E29a** — E29 predicts an `AlreadyCurrent` result the design's `Publish` signature does not have, the
  prediction is false in the b-first serialization, and it admits an unfalsifiable disjunction.
- **F-E29b** — E29's winner is declared by a fixture-given order, no CAS executes, and the batch-level
  statelessness disclaimer E19–E24 adopted has been dropped.

The single change that would make the verdict `valid` rather than `valid after changes`: Acceptance must pin
required corrections 1–10, with **F-E29a** (resolve the PLAN/design contract contradiction), **F-E25a**
(`member_key` for bare members), **F-E26a** (a merge parent), **F-E28a** (E19 overlap and the re-encoding
case), and **F-E29b** (fixture-declared winner) as **blocking**. No PLAN edit is strictly required — the
corrections belong in Acceptance and fixture construction, appended (not overwritten) to the Revision Record
per l.89 — **except F-E29a**, which is a contradiction between PLAN l.247 and design §5 l.92–96 and must be
resolved in one of those two documents, not in Acceptance.

PLAN_REVIEW_VALID_AFTER_CHANGES_E25_E30

## References

- [PLAN-E25-E30.md](../PLAN-E25-E30.md) — object under review, commit `3cb35f5a`
- [Repository Kernel and Backend Contract](../../docs/repository-kernel-and-backend-contract.en.md) ·
  [ja](../../docs/repository-kernel-and-backend-contract.ja.md) — §2 three canonicals, §3 storage identity,
  §4 Root contract, §5 Publish signature (F-E29a)
- [TDD-E25-E30.md](../TDD-E25-E30.md) — pre-fixture absence declaration, verified
- Worklogs: [e25](../worklogs/e25-conditional-semantic-identity.md) ·
  [e26](../worklogs/e26-root-materialization.md) · [e27](../worklogs/e27-root-handle-state-equivalence.md) ·
  [e28](../worklogs/e28-immutable-put-contract.md) · [e29](../worklogs/e29-conditional-publication.md) ·
  [e30](../worklogs/e30-layout-completeness.md)
- [PLAN-E19-E24.md](../PLAN-E19-E24.md) — layer table l.44–65, F-X1 statelessness paragraph l.90,
  per-E method classes, merge Root `rm` l.298 (F-E26a)
- [ACCEPTANCE-E19-E24.md](../ACCEPTANCE-E19-E24.md) — l.68–70 `case-collision` and opaque payload label
  (F-E28a)
- [RESULTS-E19-E24.md](../RESULTS-E19-E24.md) · [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md) — exit gate
  counts 154/3/20/4/6+8, verified; l.60 empty-output control caveat (F-E30a)
- [E19–E24 Plan Review](e19-e24-plan-review.md) — prior F-X1 (statelessness), F-X3 (counts + recount),
  F-X4 (Selection Exclusion scope), F-E21a (negative on the wrong axis, the F-E27a precedent)
- [RESULTS-E16-E18.md](../RESULTS-E16-E18.md) — E17 opaque handle, E18 atomic publication in SQLite only
  (F-E29b, F-S1)
- [RESULTS-E10-E15.md](../RESULTS-E10-E15.md) — annotation rows are not observational evidence (F-E27b)
- [semantic-experiments-e1-e15.en.md](../../docs/semantic-experiments-e1-e15.en.md) — E10 dedup non-collapse,
  E14 storage identity rotation (F-E25b)

PLAN_REVIEW_VALID_AFTER_CHANGES_E25_E30

---

## Revision 1 Re-evaluation — 2026-07-16T17:05:00+09:00

Narrow re-evaluation of commit `15969dab` "Revise E25-E30 plan from independent review" against every finding
recorded above. Same reviewer role, same read-only constraint. Nothing above this heading is altered: the
original verdict `VALID AFTER CHANGES` and all twenty findings stand as the record of what commit `3cb35f5a`
was. This section records only whether the revision resolves them.

### Scope and evidence re-verified

```text
git show --stat 15969dab
    -> 13 files changed, 467 insertions(+), 0 deletions(-)

git show 15969dab --numstat
    -> every file: N added, 0 deleted. No deletions anywhere in the commit.

git diff 3cb35f5a 15969dab -- model/PLAN-E25-E30.md | grep -c '^-[^-]'
    -> 0        (original PLAN body byte-unchanged; Revision 1 supersedes by appending)

git ls-files | grep -iE 'e2[5-9]|e30'
    -> PLAN, TDD, six worklogs, and this review file only
ls model/experiments/ | grep -iE 'e2[5-9]|e30'
    -> no e25-e30 experiment directories
    -> no source.sql, manifest.tsv, evaluate-*.sql, expected-*.tsv, self-test-*.sh,
       ACCEPTANCE-E25-E30, or RESULTS-E25-E30
```

**Fixture absence re-confirmed.** The batch is still at the pre-fixture gate; the revision is documentation
only. The TDD ledger's second entry ("fixture、Acceptance、expected、manifest、evaluator、self-testは依然存在
しない") matches the tree. One tree change since the original review: this review file is now tracked, committed
by the author as `81b5ae5c` "Record independent E25-E30 plan review" — not committed by the reviewer, and
consistent with workflow step 2 (l.89).

**Append-only discipline verified mechanically, not assumed.** Zero deletions across all thirteen files. The
PLAN's original draft body is byte-identical and Revision 1 supersedes by appending, exactly as l.89 requires
("訂正は元記録を残してCorrectionとして追加する"). All six worklogs retain their original pre-execution
prediction and add a `Correction 1` beneath it. Documents read in full for this re-evaluation: PLAN Revision 1
(R1.1–R1.11); design Correction 1 in
[both](../../docs/repository-kernel-and-backend-contract.en.md)
[twins](../../docs/repository-kernel-and-backend-contract.ja.md) (C1.1–C1.3); both new Spanner notes
([en](../../docs/spanner-backend-capability-mapping.en.md) ·
[ja](../../docs/spanner-backend-capability-mapping.ja.md)); [TDD-E25-E30](../TDD-E25-E30.md) entries at 16:15
and 16:45; all six worklog corrections; [DESIGN.md](../../docs/DESIGN.md) item 11.

### Blocking findings

| Finding | Status | Where resolved |
|---|---|---|
| F-E25a `member_key` undefined for bare facts | **RESOLVED** | R1.1 + C1.1 typed inventory; R1.4 |
| F-E26a linear chain, no merge parent | **RESOLVED** | R1.5 diamond fixture |
| F-E28a E19 restatement, missing re-encoding case | **RESOLVED** | R1.7 + C1.2 |
| F-E29a `AlreadyCurrent` contradicts `Publish` signature | **RESOLVED** | R1.8 + C1.3 (both twins) |
| F-E29b fixture-declared winner, F-X1 dropped | **RESOLVED** | R1.2 + R1.8 |

**F-E25a — resolved, and the typed inventory genuinely avoids a hidden universal member ID.** This was the
review's central finding and warrants the closest scrutiny. The generic
`RootMember(root, member_kind, member_key)` is superseded by three typed relations (R1.1, C1.1):

```text
RootBare(root, id, value)              membership by logical tuple equality
RootOccurrence(root, occurrence_id)    membership by occurrence_id
RootRetraction(root, target_occurrence_id)
```

The test is whether a universal scalar has merely been renamed. It has not, for a structural reason: **there is
no column, anywhere, that names a member across kinds.** Each kind is keyed by its own natural key, and the
required-vs-present subset check for E30 is performed *per kind* — `RootBare` joins the physical projection on
`(id, value)`, `RootOccurrence` joins on `occurrence_id` — so no cross-kind comparison ever needs a common key,
and no `(id,value)` tuple is ever encoded into a scalar. That is the difference between a **tagged union** and
a **universal ID**, and this is the former.

E30 still gets a derivable inventory and a derivable diagnostic from it. The inventory is the per-kind union of
the three relations; the `[RO] Diagnostic(case_id, code, member_kind, occurrence_id, id, value)` relation is a
tagged union with nullable columns, which is exactly what a typed inventory needs to report a miss without a
common key — R1.9's pinned diagnostic (`member_kind: occurrence`, `occurrence_id: occ-b`, `id/value: empty`)
demonstrates the shape, and a missing *bare* member would symmetrically populate `id`/`value` and leave
`occurrence_id` empty. So the typed design satisfies both halves of the requirement that the generic version
could not: no universal key, and a derivable inventory plus diagnostic.

On canonical encoding, the revision takes repair option (ii) from F-E25a rather than dodging: bare membership
*is* tuple equality, tuple equality *is* content-determined, and R1.1 says so plainly — "tupleをcanonical
bytesへencodingする方法はsurfaceされた未決事項であり、回避または決定したとは書かない", reinforced by C1.1
("How that tuple becomes a hash or canonical bytes remains undecided") and the new Rejectable overclaim "tuple
equalityのcanonical binary encodingを決めた". The corrected overclaim "bare factはidentityを一切必要としない —
正しくはoccurrence identityを必須とせず、Root membershipはtuple equalityを用いる" (R1.4) is the precise
statement the original draft lacked. R1.4 also adopts repair (iv): E25's fixture now carries `RootBare(r1,
alice, locale:ja)`, two `RootOccurrence` rows, and `RootRetraction(r1, occ-a)` with pinned counts, so the
membership choice is observable **in the experiment named for it** rather than detonating downstream.

**F-E26a — resolved.** The linear chain is superseded by a diamond (R1.5):

```text
r0: bare alice -> locale:ja
ra parent r0: add occ-a
rb parent r0: add occ-b
rm parents ra, rb: add retract(occ-a)
```

This is the shape the finding asked for, and the required evidence closes the specific hazards named: "shared
ancestor `r0`のbare factがexactly 1" is the double-count check; "parents of `rm`が`ra`,`rb`の二rows" is the
multi-parent check; a **first-parent-only** negative is added alongside the original one-level negative — the
first-parent resolver drops `occ-b`, which the chain fixture could not have caught. Active View resolves to
`occ-b` alone, correctly. A pleasing incidental: E26's diamond now supplies precisely the merge path that
F-E26a noted E29's competing Roots lacked, so the batch no longer manufactures competing Roots with no modeled
reconciliation. New overclaim "arbitrary merge DAG resolutionを証明した" correctly bounds the result to one
diamond.

**F-E28a — resolved, and E28 now honestly surfaces canonical encoding rather than solving it.** The second
finding warranting close scrutiny. The revision does not defend the E19 restatement; it replaces the
experiment's axis (R1.7, C1.2). The missing re-encoding counterexample is added **and decided**:

```text
object-a  / encoding-v1  -> S     first put
object-a  / encoding-v1  -> S     retry            -> already-present-same
object-a  / encoding-v2  -> S     same semantics!  -> id-representation-mismatch
object-a2 / encoding-v2  -> S     new object ID    -> retained; projects to same S
object-c  / encoding-c   -> T                      -> distinct
```

The genuine new content over E19 is the **intersection** of two equalities that E19 never crossed: exact
representation equality and semantic projection equality. E19 only ever had "same delivery / different
payload"; the cell "same semantics / different representation" is new, and it is the cell where the
canonical-encoding question actually lives. The contract's answer — collide under the same immutable ID, retain
under a different one — is a real design commitment, and the required evidence pins both directions
(`object-a`/`object-a2` semantic symmetric difference 0; a negative that collapses them into one storage object
on semantic equality alone).

Does it surface or solve canonical encoding? **Surface.** The decisive text is the Rejectable overclaim
"immutable put collision detectionにstable exact-representation comparisonが不要である" — the revision *admits*
that a stable exact-representation comparison **is** required, which is the concession F-E28a demanded, rather
than claiming hash-free collision detection. Paired with "exact representation labelがhash、canonical bytes、
collision-free identityである" (rejected) and C1.2's "The implementation may later use raw byte comparison, a
digest, or another representation identity", E28's claim is now bounded to: *given* a stable exact-
representation label the fixture supplies and cannot verify, retry and collision are distinguishable, and
semantic sameness across representations is a separate projection. That is honest. The overclaim "E28はE19と
同じcollision observationを新規発見した" closes the overlap finding directly.

This also reconciles with design §3 ("Repacking, re-encryption, or table migration may change physical identity
without changing the semantic relation"): under the new contract a repack does not mutate an object in place —
it mints a new object ID whose semantic projection is unchanged. Consistent, and C1.2 states it.

**F-E29a — resolved, and both traces are internally correct.** `AlreadyCurrent` is withdrawn in the PLAN
(R1.8) *and* in the design contract (C1.3, both twins), so the two documents no longer contradict. The
design's two variants remain authoritative and C1.3 states the consequence explicitly: "Retrying a successful
request with the same `expected_root` leaves Current unchanged and returns `StaleExpected(current)`. The
initial and retry results differ, so publication is not result-idempotent." That is the exact property F-E29a
said was E29's genuine unstated content.

Both traces re-derived independently against the two-variant signature (`Published` iff
`expected_root = Current` at the step; otherwise `StaleExpected(Current)`):

```text
a-first                                 Current   expected  actual  derived            plan says      ok
1 a Publish(r0 -> ra)                   r0        r0        r0      Published(ra)      Published(ra)   y
2 b Publish(r0 -> rb)                   ra        r0        ra      StaleExpected(ra)  StaleExpected(ra) y
3 a retry(r0 -> ra)                     ra        r0        ra      StaleExpected(ra)  StaleExpected(ra) y
4 b retry(r0 -> rb)                     ra        r0        ra      StaleExpected(ra)  StaleExpected(ra) y

b-first                                 Current   expected  actual  derived            plan says      ok
1 b Publish(r0 -> rb)                   r0        r0        r0      Published(rb)      Published(rb)   y
2 a Publish(r0 -> ra)                   rb        r0        rb      StaleExpected(rb)  StaleExpected(rb) y
3 b retry(r0 -> rb)                     rb        r0        rb      StaleExpected(rb)  StaleExpected(rb) y
4 a retry(r0 -> ra)                     rb        r0        rb      StaleExpected(rb)  StaleExpected(rb) y

final Current: a-first = ra; b-first = rb. Exactly one transition per trace.
```

All eight rows check. The traces are symmetric (both writers now retry in both traces, where the original
fixture had only writer-a retry), which removes the asymmetry that made the original prediction false in
b-first. Step 3 of a-first is the notable row: writer-a's retry of its **own successful** publish returns
`StaleExpected(ra)` where `actual` equals its own `new_root` — the honest, slightly counter-intuitive
consequence of the two-variant contract, and the reason "effect-idempotent, not result-idempotent" had to be
stated. The disjunction "`AlreadyCurrent` または明示的equivalent result" is gone; every step has one verbatim
expected result.

**F-E29b — resolved.** R1.2 restores the batch-level statelessness disclaimer that E19–E24 carried and this
batch had dropped, and it is broader than the original: it names E26 set-union, E27 handle-inequality/state-
equality, E29 winner classification, and E30 layout equality as Demonstration/true-by-construction, places
falsifiable weight on the negatives plus non-empty preservation counts, and adds "GREENだけからdistributed
behaviorを推論しない". R1.8 opens with "E29はconcurrency／CAS executionではない" and restates the claim as
result-classification plus loser retention over a fixture-given order — the restatement the finding proposed.
The four new overclaims (concurrency/contention/atomicity/CAS; extending E18; result-idempotence; fixture-given
winner proving multi-writer safety) are precisely the four the finding drafted. Loser retention survives as the
one non-definitional arm, with a dedicated "winner-only storage negative deletes loser Root／facts".

### Required findings

| Finding | Status | Where resolved |
|---|---|---|
| F-E26b full manifest circular / not a snapshot | **RESOLVED** | R1.5, R1.10 |
| F-E27a no provenance-collapse control | **RESOLVED** | R1.6 |
| F-E30a inventory unpinned, vacuity | **RESOLVED** | R1.9 |
| F-S1 Spanner mapping has no method class | **RESOLVED** | R1.8, separate notes, DESIGN.md 11 |
| F-X1 vocabulary insufficient, no layer table | **RESOLVED** | R1.1 |
| F-X2 per-E method classes dropped | **RESOLVED** | R1.4–R1.9, all six |
| F-X3 missing Required evidence / overclaims | **RESOLVED** | R1.4–R1.9 |
| F-D1 dependency error (E30 → E26) | **RESOLVED** | R1.3 |
| F-D2 recount + Selection Exclusion not carried | **RESOLVED** | R1.10 |

**F-E26b.** All four repairs land: full manifest redefined as "active snapshotではなく、tombstonesを含む
materialized ancestor-fact closure"; equality declared definitional under set union; the reverse-derivation
hazard closed explicitly ("fullとdeltaのexpectedを一方から他方へcopyせず、このfixture textから独立に
hand-deriveして記録する", reinforced in R1.10); and the checkpoint-without-a-referent gap closed by the new
overclaim "checkpoint interval／policy／rebuildをmodel化した" alongside "full manifestはactive state snapshot
である".

**F-E27a.** The batch's negative identities for E27 go from one to two, with the second being exactly the
missing direction: "state difference 0だけでRootsをcollapseし、片方のparent／provenance rowsを失う". E27's
headline anti-claim is now falsifiable in both directions.

**F-E30a.** Every element pinned: inventory is R1.1's typed relations; completeness derived as subset of
present physical projections; counts fixed at required 3 / present 3 (complete) and required 3 / present 2 /
missing 1 (corrupt), with ≥2 present so partial success is a live temptation rather than a vacuous empty scan;
the missing member fixed as `RootOccurrence(root, occ-b)`; the diagnostic returns typed columns, not a generic
scalar key; expected output exactly 0 semantic rows and exactly 1 diagnostic row. The additional negative
"missing memberをempty Rootと混同するnegative" — a control distinguishing *missing* from *empty* — is
beyond what the finding asked for and closes the vacuity gap at its root.

**F-S1.** The mapping is removed from E29 and relocated to standalone `Type: DESIGN` notes in both languages,
whose Status section states it "is not an experiment or adapter conformance run and contributes no fixture
output, evaluation count, negative count, or Exit Gate". The mapping table marks every row "appears
sufficient; unverified". The "Claims explicitly not made" list covers all five downgrades this review
required, and closes with "Only an actual Spanner adapter conformance run can upgrade these claims" — the
upgrade path the finding specified. R1.10 repeats the downgrade list in the PLAN, and DESIGN.md item 11 records
the boundary in the document graph.

**F-X1.** R1.1 enumerates every relation the batch uses under four layer tags — `[SC]`, `[RK]`, `[PO]`, `[RO]`
— including all six relations the original vocabulary omitted (`StorageBare`, `StoredObject`, `PackMember`,
`Proposal`, `Result`, `Diagnostic`). The `[RC]`-rule is restored verbatim in spirit: "fixture columnが存在する
だけでCore primitiveへ採用しない". `Proposal(trace, step, writer, expected_root, new_root)` correctly exposes
the ordering column that F-E29b identified as the winner-deciding surface, rather than leaving it implicit.

**F-X2 / F-X3.** Method class declared for all six experiments (R1.4–R1.9); `Required evidence` added to E26,
E27, E28, E29, E30 and `Required non-vacuity` to E25; `Rejectable overclaims` added to E28 and E29, which
previously had none. The distribution flaw is corrected at its worst point.

**F-D1 / F-D2.** The graph now reads `E25 → E26 → {E27, E29, E30}` with "E30はE25だけでなくE26のRoot inventory
／resolutionへ依存する" stated, and cross-batch dependencies are made visible (`E19 delivery collision + E14
storage rotation → E28 → E29`) — an improvement beyond the finding. R1.10 restores the independent recount with
arithmetic-and-label reconciliation, and the Selection Exclusion note names the batch's legitimate payloads,
declines to introduce a new sentinel, regresses the existing E4 exclusion self-test, and pre-commits to fixing
Value bytes before Acceptance should a sentinel ever be added.

### Optional findings

All five adopted (R1.11 states this, and each is substantively implemented, not merely acknowledged):
**F-E25b** — R1.4 names E25's delta as the bare/occurrence/retract/typed-inventory coexistence and credits E14
and E10 for the separation and non-collapse boundaries, with the overclaim "E25がstorage identity分離を初めて
示した" rejected. **F-E25c** — R1.4's non-vacuity block pins all eight counts. **F-E27b** — R1.6 requires
provenance counts aggregated "annotationでなくrelationから". **F-E30b** — R1.9 declares the layout equality
true-by-construction from authoring and rejects "Root handleがphysical layout changeを跨ぐことを証明した",
which design §4 leaves undecided. **F-D3** — the `[RO] Result`/`Diagnostic` relations unify the six ad-hoc
status tokens, reusing the E9 envelope precedent.

### Non-blocking observations for Acceptance

New, minor, and none of them gates Acceptance authoring. Recorded so they are not lost.

1. **`Result.detail_kind` / `detail_key` is a generic scalar pair (R1.1, `[RO]`).** It is the one place a
   universal key could creep back in. `Diagnostic` is correctly typed, but if `detail_key` were ever used to
   name a *bare* member it would reintroduce F-E25a's scalar through the result envelope. Acceptance should
   pin that bare facts are named only via `Diagnostic`'s typed `id`/`value`, and state what `detail_key` may
   hold (object IDs, occurrence IDs — not encoded tuples).
2. **`Object` is `[RK]` while `StoredObject` is `[PO]`, and E28's `object-a2` is not assigned to a layer.**
   R1.7 calls it "different object ID"; C1.2's English says "a different **storage** object ID". If a repack
   mints a new `[RK]` `Object` ID, then Kernel object identity is representation-derived and repacking is
   Kernel-visible; if it mints only a new `[PO]` `StoredObject` ID, it is not. Both are defensible; Acceptance
   must pin which, since E28's "different object IDs / both retained" arm reads differently under each.
3. **E30's three required members are not enumerated by kind.** R1.9 fixes required 3 / present 2 / missing 1
   and names the missing one, but not the other two. Acceptance should list all three (presumably one
   `RootBare` and two `RootOccurrence`), since a required `RootBare` member exercises the tuple-join path of
   the completeness check and is the more interesting of the two.
4. **`ra` / `rb` now carry three different meanings across the batch** — E26's diamond children of `r0`, E27's
   state-equivalent handles with distinct provenance, E29's competing proposals from `r0`. Distinct fixtures,
   so not an error, but Acceptance should disambiguate the labels per experiment to keep the hand-derivation
   readable.
5. **C1.2 en/ja divergence (mild).** The English asserts a differently-encoded representation "may decode to
   the same semantic facts and still collide"; the Japanese frames it as a candidate to be verified
   ("collisionとして扱う候補を検証する"). The Japanese is the more accurate pre-fixture stance; the English
   reads as settled. Worth aligning at Acceptance.
6. **Spanner note, "immutable object insert and collision → read-write transaction and key uniqueness".** Key
   uniqueness alone yields insert *rejection*, not the same/different *classification* E28 requires; the
   read-write transaction covers it via read-then-compare, so "appears sufficient; unverified" holds. Noted
   only so the mapping is not later read as "a unique index implements E28".

### Re-evaluation verdict

Every blocking finding (F-E25a, F-E26a, F-E28a, F-E29a, F-E29b) is **resolved**. Every required finding
(F-E26b, F-E27a, F-E30a, F-S1, F-X1, F-X2, F-X3, F-D1, F-D2) is **resolved**. Every optional finding
(F-E25b, F-E25c, F-E27b, F-E30b, F-D3) is **adopted and implemented**. The three items the re-evaluation was
asked to scrutinize hardest all hold: the typed `RootBare`/`RootOccurrence`/`RootRetraction` inventory
genuinely avoids a universal member ID — no column names a member across kinds, the subset check is per-kind,
and E30 still derives both inventory and typed diagnostic from it; E28's exact-representation collision crossed
with a separate-object semantic projection honestly **surfaces** canonical encoding by conceding that a stable
exact-representation comparison is required, rather than claiming hash-free detection; and E29's two four-step
traces are internally correct in all eight rows against the two-variant signature, with the design contract
corrected to match in both language twins.

The revision is also procedurally clean: strictly append-only across all thirteen files with zero deletions,
the original PLAN body byte-unchanged, every worklog retaining its superseded prediction beneath a Correction,
and no fixture, Acceptance, expected TSV, evaluator, manifest, or self-test brought forward ahead of the gate.

The corrected plan no longer permits an experiment to pass while assuming its conclusion, contradicting its
own cited contract, or reclaiming a prior batch's observation. Two experiments changed shape substantively and
for the better — E26 now tests a merge DAG, and E28 now tests an axis E19 never had. Where the batch cannot
escape a deferred decision, it now says so in the document rather than in a disclaiming clause. The six
observations above belong to Acceptance authoring, not to the plan's validity.

**`ACCEPTANCE-E25-E30` may be authored.** The gates it must satisfy are those enumerated in R1.1–R1.11 plus
the six observations above; workflow step 5's independent expected-output derivation (hand-derived from fixture
text, with E26's two layouts derived independently of each other) remains the decisive downstream check, and
nothing in this re-evaluation substitutes for it.

The original verdict on commit `3cb35f5a` stands unchanged as recorded above: `VALID AFTER CHANGES`. This
section records that the changes were made.

PLAN_REVISION_ACCEPTED_E25_E30
