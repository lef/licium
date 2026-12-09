---
Type: REVIEW
Updated: 2026-07-16T10:20:00+09:00
Status: draft
Tags: licium, model, experiment, review, acceptance-review, e19, e20, e21, e22, e23, e24, distributed, expected-output, sort-key, negative-control
Description: ACCEPTANCE-E19-E24.mdと22件の逐語expected TSVに対する、fixture・manifest・evaluator・self-test実装前のindependent review。全expected rowをpinned fixture constraintから手で再導出し、sort key、empty safe-owner、22 manifest-row／154 total／7 negative identity／6 outer script、E20 15-path matrix、E21 pending tombstone＋二control、E22 opaque-signal selection、E23 shared-rm limitation、E24 unique-scope derivationを監査する。reverse-derived／circular／underspecified／inconsistent／unimplementable要件を摘出する。ACCEPTANCE本文とfixtureは編集しない。
---

# E19–E24 Acceptance / Expected-output Independent Review

## Provenance, Intent, Scope

- Author role: independent reviewer at Recording & Review Workflow step 4
  (PLAN-E19-E24 l.109) — after the Acceptance contract and verbatim expected outputs are
  committed (`4b5d9145`), **before** any E19–E24 source, `manifest.tsv`, evaluator, or
  self-test exists. None is authored here. This file, not terminal prose, is the
  authoritative record; the terminal ends only with the required marker.
- No file other than this one is edited. ACCEPTANCE, PLAN, the prior plan review, all 22
  expected TSVs, `schema.sql`, `run-experiments.sh`, and every fixture are treated as
  read-only. No fixture is created.
- Authoritative inputs read in full: [ACCEPTANCE-E19-E24.md](../ACCEPTANCE-E19-E24.md);
  [PLAN-E19-E24.md](../PLAN-E19-E24.md); [E19–E24 Independent Plan Review](e19-e24-plan-review.md);
  all 22 expected TSVs under `experiments/e19-*` … `e24-*` (byte-inspected with `cat -A`);
  the harness (`run-experiments.sh`, `schema.sql`), an existing multi-relation manifest
  (`e12-.../manifest.tsv`), the negative-control mechanism (`self-test-e12-*.sh`,
  `self-test-runner.sh`), `verify.sh`, and `run-state-contract-tests.sh`.
- Harness facts confirmed by execution (not assumed): the current main runner over
  `experiments/*/manifest.tsv` prints **`132 evaluations passed`** across 15 dirs (E1–E15);
  E19–E24 dirs already hold expected TSVs but **no `manifest.tsv`**, so they are not yet
  counted. Each manifest row = `label · source · evaluator · expected`, one source + one
  evaluator, `schema.sql` prepended, single stateless in-memory `sqlite3 -tabs`, stdout
  `diff -u`'d against expected; exit `1` on mismatch, `2` on SQL error / missing fixture,
  `0` all-pass. `LC_ALL=C`; ORDER BY uses sqlite BINARY collation, which for these ASCII
  labels equals `LC_ALL=C` byte order (verified: `r0 < ra < rb < rm`, `occ-new < occ-old`,
  `abc-left < abc-right`).
- Method: for every relation, hand-fold the expected rows from the ACCEPTANCE Fixture
  Constraints alone, independently of the pinned TSV, then compare; audit each declared
  sort key against BINARY byte order; recount the 22/154/15/7/6 targets from first
  principles; and test each relation for reverse-derived / circular / underspecified /
  inconsistent / unimplementable defects. Findings carry `F-<n> / severity / location /
  why / required correction`.

## Overall Assessment

The Acceptance contract is **faithful to the corrected plan and, at the row level,
overwhelmingly sound**. Every one of the 22 expected TSVs matches its ACCEPTANCE code
block **byte-for-byte** (tabs and line count verified with `cat -A`), and 20 of the 22
relations are **uniquely hand-derivable** from the pinned Fixture Constraints with the
declared sort keys reproducing the exact file order under BINARY/`LC_ALL=C`. All seven
plan-review blocking items are **textually addressed** in the Fixture Constraints
(occurrence-tag collision disclaimer at l.70; additive tombstone at l.116/147; E21 pending
tombstone at l.179 and its two negative controls at l.222–228; E22 authority-only
selection at l.239; E23 shared-`rm` premise at l.279; E24 opaque `unique_scope` at l.334).
The structural counts are exact: **22 manifest rows (4/4/4/3/3/4) → 132 + 22 = 154**;
**15 folded paths inside E20's single `path-mismatches` row** (not 15 rows); **7 negative
identities across 6 outer scripts** (E21 alone carries two). The empty `expected-safe-owner.tsv`
is a true 0-byte file that will `diff` clean against a zero-row evaluator output.

The defects are **not row errors and none is fatal**; they are places where the pinned
Fixture Constraints are **insufficient to force the pinned numbers** (so the "hand-derive
every expected row" gate is not fully met), or where a stated anti-circularity constraint
is **enforced only by fiat, not by any falsifiable test**. Concretely:

1. **E23 `receipt-normalization` (2/4/5 counts) is underspecified — F-1, MEDIUM.** The
   counts require an unstated per-observation *receipt multiset* (that `r0` and `rb` are
   delivered to replica-a as distinct receipts). From the stated DAG + "replay doubles
   `rm`" alone, `a-local` could equally derive to `1`, not `2`. Not wrong — consistent
   under one natural reading — but not *uniquely* derivable, which the derivation gate
   requires.
2. **E22 authority-vs-value keying is not test-discriminated — F-2, MEDIUM.** The chosen
   labels (`profile-sales → department:sales`) make the correct authority-keyed evaluator
   and a circular value-keyed evaluator (`value LIKE '%sales%'`) emit **identical** output;
   no expected row and no negative control can tell them apart. The plan's blocking F-E22a
   is satisfied only by the written constraint "read authority, not value bytes," not by a
   falsifiable fixture.

The rest are LOW: a PLAN↔ACCEPTANCE receipt-count divergence for `delivery-a` (F-3),
unpinned case/relation scoping (F-4), and unpinned `ancestor-reduction` observation scope
(F-5). **Verdict: VALID AFTER CHANGES** — the two MEDIUM items should be corrected in
ACCEPTANCE (append-only Correction) before the E23/E22 fixtures are built; the LOW items
are clarifications. No expected TSV needs to change.

## Structural Count Audit

| Target (ACCEPTANCE) | Claimed | Independently recounted | Verdict |
|---|---|---|---|
| Expected TSVs / manifest rows | 22 (4/4/4/3/3/4) | E19 4, E20 4, E21 4, E22 3, E23 3, E24 4 = **22** | ✅ |
| Main runner total | 154 (132 + 22) | measured `132 evaluations passed` today + 22 = **154** | ✅ |
| E20 fold matrix | 15 paths in **one** row | 6 perms × {left,right} = 12 + 3 `idempotent-{a,b,c}` = **15**, all in `path-mismatches` | ✅ |
| Negative identities | 7 in 6 scripts | `e19-…`,`e20-…`,`e21-pair-wide`,`e21-add-must-precede`,`e22-…`,`e23-…`,`e24-…` = **7**; E21 script holds 2 → **6 scripts** | ✅ |
| pre-E19 standalone self-tests | 14 | `ls self-test-*.sh` = **14** (13 E1–E15/harness/selection + E18) | ✅ |
| state-contract suite | 4 checks | `run-state-contract-tests.sh` runs e16+e17+e18 tests + e18 self-test = **4** | ✅ |
| legacy `verify.sh` | 3 cases | (not re-run here; gate retained) | ⏵ retained |

The E18 self-test is counted in **both** the "14 standalone" and the "4 state-contract"
groups; ACCEPTANCE l.394 already discloses this double-count. No hidden inflation. The
15-path fold does **not** expand manifest rows — confirmed against the ACCEPTANCE Harness
Contract ("multi-pathは一evaluator内のpath labelとしてfold", l.34) and the E12 precedent of
several evaluators sharing one `source.sql`.

## Per-relation hand-derivation and sort audit

Legend — **DERIVABLE**: rows and order forced by the pinned constraints; **DERIVABLE\***:
correct but relies on an assumption that should be pinned (see finding); **UNDERSPECIFIED**:
numbers not uniquely forced by the stated constraints.

### E19 — Delivery Replay (l.63–107)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `delivery-normalization` | `case_id,delivery_id` | DERIVABLE\* (F-4) | `delivery-a` 2 receipts→1 `replay-normalized`; `delivery-b` 1→1 `distinct-delivery`. `delivery-a<delivery-b` ✅. `case-collision` correctly absent — but relation-scoping unpinned (F-4). |
| `occurrences` | `case_id,occurrence_id` | DERIVABLE | `occ-a`,`occ-b` both `x y` preserved → **2 rows** (non-vacuity per F-E19b). `occ-a<occ-b` ✅. |
| `semantic-set` | `case_id,id,value` | DERIVABLE | Set View collapses to the single pair `x y` → **1 row**. Contrast with 2-row `occurrences` is the observable. ✅ |
| `collision-diagnostics` | `case_id,delivery_id` | DERIVABLE | `delivery-c` 2 distinct payloads → `collision 2`. ✅ |

### E20 — Finite Merge Algebra (l.109–171)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `path-mismatches` | `path` | DERIVABLE | 12 perm/group paths + `idempotent-{a,b,c}` = 15, each `0`. BINARY order abc<acb<bac<bca<cab<cba, then `idempotent-*`, and `-left<-right` all reproduce the file. ✅ True-by-construction (set-union ACI) exactly as the plan review F-X1/F-E20a discloses; discrimination sits in the negative control. |
| `normalized-state` | `kind,occurrence_id` | DERIVABLE | additive tombstone → `add occ-a`, `add occ-b`, `retract occ-a`. `add<retract`, `occ-a<occ-b` ✅. Confirms retraction is an additive row, not a deletion (F-E20b honored). |
| `active-occurrences` | `occurrence_id` | DERIVABLE | active = adds − retract-targets → only `occ-b`. Targeted retract of `occ-a` leaves the byte-identical `occ-b` active (non-collapse). ✅ |
| `preservation-counts` | `measure` | DERIVABLE | `distinct-occurrences 2` (occ-a,occ-b), `retraction-targets 1` (occ-a), `semantic-pairs 1` (x:y). `d<r<s` ✅. |

### E21 — Pending Targeted Retraction (l.173–229)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `retained-occurrences` | `path,occurrence_id` | DERIVABLE | each of 3 paths → `occ-new active`, `occ-old inactive`. `add-first<duplicate-retract<retract-first`; `occ-new<occ-old` ✅. `retract-first` yields the same rows via the pending tombstone (l.179) — the order-independence observable. |
| `retraction-normalization` | `path,target` | DERIVABLE | `duplicate-retract` 2 receipts→1 target; others 1→1; all target `occ-old`. ✅ |
| `active-occurrences` | `path,occurrence_id` | DERIVABLE | only `occ-new` active per path. ✅ |
| `order-equivalence` | `path` | DERIVABLE | every path → `1 occ-new`; all three agree → order-equivalence. ✅ |

### E22 — Contradictory View Inputs (l.231–270)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `repository-associations` | `id,occurrence_id` | DERIVABLE | both associations kept. `occ-engineering<occ-sales` ✅. |
| `selected-values` | `profile,id,value` | DERIVABLE\* (F-2) | `profile-engineering→authority-b→department:engineering`, `profile-sales→authority-a→department:sales`. Rows/order correct; but a value-keyed evaluator produces the **same** output (F-2). `require-single` correctly absent (no single value). |
| `diagnostics` | `profile,id` | DERIVABLE | `require-single` sees 2 candidate values → `ambiguous 2`, derived from `COUNT(DISTINCT value)>1`, not a declared label. ✅ |

### E23 — Shared-root Frontier (l.272–325)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `frontier-by-observation` | `observation,root` | DERIVABLE | local→`ra`/`rb`; after-merge & replay→`rm`. `a-after-merge<a-local<a-replay` (after<local<replay) then b-* ✅. |
| `ancestor-reduction` | `observation,root` | DERIVABLE\* (F-5) | after-merge: `r0,ra,rb`=ancestor, `rm`=frontier. `r0<ra<rb<rm` ✅. Only the 2 merge observations appear — scope unpinned (F-5). |
| `receipt-normalization` | `observation` | **UNDERSPECIFIED (F-1)** | needs `a-local`={r0,ra}=2, `a-after-merge`+{rb,rm}=4, `a-replay`+{rm}=5, distinct 2/4/4, frontier 1. The 2 and 4 require unstated receipt-delivery of `r0` and `rb`; only the replay-doubling is pinned. |

### E24 — Single-owner Enrollment (l.327–370)

| Relation | Sort | Verdict | Derivation |
|---|---|---|---|
| `merged-associations` | `id,value` | DERIVABLE | union keeps both; `id-a<id-b` ✅. |
| `owner-candidates` | `scope,value,id` | DERIVABLE | value→2 owners under `scope-login`; `id-a<id-b` ✅. |
| `uniqueness-diagnostics` | `scope,value` | DERIVABLE | 2 owners → `uniqueness-conflict`, from `COUNT(DISTINCT id)`, not `login:`/email shape (F-E24b honored via `unique_scope`). ✅ |
| `safe-owner` | (empty) | DERIVABLE | no owner has count 1 → **0 rows / 0 bytes**. `diff` of the 0-byte expected vs a zero-row query is clean; the `MIN(id)` negative control produces one row and mismatches. ✅ Requires an explicit ORDER BY even though empty (ACCEPTANCE l.376 — honored). |

## Findings

### F-1 / MEDIUM / E23 `receipt-normalization` (ACCEPTANCE l.272–316, `expected-receipt-normalization.tsv`)
**The 2/4/5 receipt counts are not uniquely derivable from the pinned Fixture
Constraints.** The E23 constraints pin only: the parent DAG (`ra,rb ← r0`, `rm ← ra,rb`),
that `rm` is a shared handle both replicas receive from one delivery, and that `a-replay`/
`b-replay` include the `rm` receipt twice. They do **not** state which roots are delivered
as distinct *receipts* per observation. The expected requires `a-local`=(2 receipts,
2 distinct) = {`r0`,`ra`} and `a-after-merge`=(4,4) = {`r0`,`ra`,`rb`,`rm`}. A reader
folding by hand could just as defensibly get `a-local`=(1,1)={`ra`} (with `r0` known only
as a parent-pointer ancestor, never received as an object) and `a-after-merge`=(3,3) (if
`rb` is referenced by `rm` but not itself delivered). The pinned numbers are consistent
under a "every root in the closure is delivered as its own receipt" reading, but that
reading is unstated. *Why it matters:* the TDD gate and Handoff (l.13, PLAN l.403) require
every expected row to be hand-folded from pinned constraints; `receipt-normalization` is
the one relation where that fails — its numbers, not just its shape, must be pinned or the
GREEN evaluator can be tuned to the file (circular pass).
**Required correction:** append a Correction to ACCEPTANCE E23 enumerating the per-observation
receipt multiset — e.g. `a-local` receives `{r0, ra}`; `a-after-merge` additionally
`{rb, rm}`; `a-replay` additionally a second `{rm}`; symmetric for b — and define the three
columns explicitly (`receipt_count`, `distinct_root_count`, `frontier_size`).

### F-2 / MEDIUM / E22 `selected-values` (ACCEPTANCE l.239, l.250–255)
**The authority-only selection constraint is enforced only by prose; no expected row or
negative control can falsify a value-keyed (circular) evaluator.** ACCEPTANCE l.239 pins
"Profile predicates read authority signal only, not Value bytes" — the correct repair for
plan-review blocking F-E22a. But the labels are chosen so that authority-keying and
value-keying are **output-identical**: `profile-sales` selecting `WHERE authority='authority-a'`
and `WHERE value LIKE '%sales%'` both yield `department:sales`. The sole E22 negative
control `e22-negative-storage-lww` falsifies *storage collapse*, not *keying*. So an
implementer who selects by the answer passes GREEN and the negative control, and F-E22a is
satisfied textually but never tested. *Why it matters:* derive-not-declare was the
repeatedly-blocking discipline in E6–E15; here it is asserted, not demonstrated.
**Required correction (choose one):** (a) strengthen the fixture so authority-keying is
falsifiable — e.g. give one authority a value that does **not** contain its profile's name,
or add a profile that must pick a value a naive substring match would miss; or (b) if the
value-identical design is intentional, state explicitly in ACCEPTANCE that E22's
authority-only keying is a **constructed constraint, not a falsifiable property**, and that
its discrimination rests on code inspection plus the storage-LWW control — so no reader
reads GREEN as evidence the evaluator keyed on authority.

### F-3 / LOW / E19 `delivery-normalization` — PLAN↔ACCEPTANCE divergence
PLAN l.146–148 frames `delivery-a` as replica-a receiving it **twice** plus replica-b
receiving it **once** (3 receipts, a cross-replica idempotency story); ACCEPTANCE l.67
collapses this to "`delivery-a` … 二receipt" (2), which the expected `2 1 replay-normalized`
matches. The expected is self-consistent with ACCEPTANCE; the divergence only weakens the
cross-replica dedup demonstration the PLAN intended. **Correction:** note the intentional
simplification in the Revision Record so a reader cross-checking PLAN does not expect a
count of 3.

### F-4 / LOW / E19 & E22 — case/relation scoping unpinned
`delivery-normalization` and `occurrences` show only `case-replay` rows (no `case-collision`),
and `selected-values` shows no `profile-require-single` row. Each omission is correct but
relies on an unstated convention that every relation is scoped to the relevant case/profile
(via `WHERE`, or by separating cases into distinct source relations). **Correction:** the
Harness Handoff should state, per relation, which case/profile domain it ranges over, so the
omissions are pinned rather than left to evaluator discretion.

### F-5 / LOW / E23 `ancestor-reduction` — observation scope unpinned
The relation lists only `a-after-merge`/`b-after-merge`; `*-local` and `*-replay` are
omitted. Defensible (reduction is only interesting post-merge) but not stated.
**Correction:** pin that `ancestor-reduction` ranges over the merged observations only.

## Anti-circularity / reverse-derivation audit

- **No expected TSV is reverse-derived from an evaluator** — none exists yet; the review
  order (expected before source) is correct.
- **True-by-construction arms are disclosed.** `path-mismatches` all-`0`,
  `frontier-by-observation`/`ancestor-reduction` convergence, and `order-equivalence` are
  set-algebra tautologies under the stateless harness; ACCEPTANCE inherits the plan-review
  F-X1 framing, and the falsifiable weight sits in the 7 negative controls plus the
  preservation non-vacuities (E19 2-vs-1 rows, E20 `active=occ-b` only, E21 `occ-old inactive`).
  This is honest.
- **One residual circularity survives: F-2** (E22 keying is not output-discriminated).
- **One derivation-gate gap: F-1** (E23 receipt counts not forced by pinned constraints).
- All other 20 relations are non-circular and uniquely hand-derivable.

## Required Corrections (append-only to ACCEPTANCE-E19-E24; no TSV edit)

1. **F-1 (blocking for the E23 fixture):** pin the per-observation receipt multiset and the
   three `receipt-normalization` column definitions.
2. **F-2 (blocking for the E22 fixture):** either make authority-keying falsifiable, or
   explicitly downgrade E22 keying to a constructed (code-inspected) constraint.
3. **F-3/F-4/F-5 (clarifying):** record the `delivery-a` simplification; pin per-relation
   case/profile scope; pin `ancestor-reduction` observation scope.

None of these changes any pinned expected row; all are Corrections/clarifications that
tighten derivability, consistent with the append-only Recording Rule (l.13).

## Per-TSV verdict summary

| # | TSV | Verdict |
|---|---|---|
| 1 | e19 delivery-normalization | DERIVABLE\* (F-4) |
| 2 | e19 occurrences | DERIVABLE |
| 3 | e19 semantic-set | DERIVABLE |
| 4 | e19 collision-diagnostics | DERIVABLE |
| 5 | e20 path-mismatches | DERIVABLE |
| 6 | e20 normalized-state | DERIVABLE |
| 7 | e20 active-occurrences | DERIVABLE |
| 8 | e20 preservation-counts | DERIVABLE |
| 9 | e21 retained-occurrences | DERIVABLE |
| 10 | e21 retraction-normalization | DERIVABLE |
| 11 | e21 active-occurrences | DERIVABLE |
| 12 | e21 order-equivalence | DERIVABLE |
| 13 | e22 repository-associations | DERIVABLE |
| 14 | e22 selected-values | DERIVABLE\* (F-2) |
| 15 | e22 diagnostics | DERIVABLE |
| 16 | e23 frontier-by-observation | DERIVABLE |
| 17 | e23 ancestor-reduction | DERIVABLE\* (F-5) |
| 18 | e23 receipt-normalization | **UNDERSPECIFIED (F-1)** |
| 19 | e24 merged-associations | DERIVABLE |
| 20 | e24 owner-candidates | DERIVABLE |
| 21 | e24 uniqueness-diagnostics | DERIVABLE |
| 22 | e24 safe-owner (empty) | DERIVABLE |

All 22 files match their ACCEPTANCE code blocks byte-for-byte (verified with `cat -A`:
tab-separated, one trailing newline per non-empty file, `expected-safe-owner.tsv` = 0 bytes).

## Verdict

**VALID AFTER CHANGES.** The Acceptance contract is row-accurate, its sort keys reproduce
the pinned files exactly under BINARY/`LC_ALL=C`, its 22/154/15/7/6 counts recount exactly,
the empty `safe-owner` is well-formed, and all seven plan-review blocking items are
textually resolved. It is **not `invalid`**: 20 of 22 relations are uniquely hand-derivable
and non-circular, and no expected row is wrong. It is **not yet `valid`**: two items must be
tightened in ACCEPTANCE before the corresponding fixtures are built — **F-1** (E23
`receipt-normalization` counts are not forced by the pinned constraints, defeating the
hand-derivation gate for that one relation) and **F-2** (E22 authority-only keying is
enforced by prose but not by any falsifiable expected row or negative control, leaving the
prior blocking F-E22a demonstrated only by fiat). The three LOW items are clarifications.
Apply the F-1 and F-2 corrections (append-only), then proceed to the RED step of E19–E24;
the remaining relations and all structural gates are cleared to build against as pinned.

## References

- [ACCEPTANCE-E19-E24.md](../ACCEPTANCE-E19-E24.md)
- [PLAN-E19-E24.md](../PLAN-E19-E24.md)
- [E19–E24 Independent Plan Review](e19-e24-plan-review.md) — F-E19a/F-E20b/F-E21a/b/F-E22a/F-E23b/F-E24a
- Harness: [`run-experiments.sh`](../run-experiments.sh) (one-source-one-evaluator, stateless in-memory eval, `diff -u`), [`schema.sql`](../schema.sql) (`pairs` prepended)
- Negative-control mechanism: `self-test-e12-occurrence-state-merge.sh`, `self-test-runner.sh`
- [E10–E15 Expected-output Review](e10-e15-expected-output-review.md) — derive-not-declare precedent

---

## Correction Re-evaluation — 2026-07-16T11:00:00+09:00 — commit `10bb684c`

Narrow follow-up. The original verdict (**VALID AFTER CHANGES**) and all findings above are
**preserved unedited**; this section only re-evaluates whether Acceptance Correction 1
resolves F-1…F-5 before any fixture exists. Inputs re-read: commit `10bb684c` in full
(`ACCEPTANCE` Correction 1, `PLAN`/`TDD` corrections, both worklog corrections, the changed
`expected-selected-values.tsv`); the on-disk E22/E23 TSVs byte-inspected; the main runner
re-run. State confirmed still pre-fixture — **0 `manifest.tsv` under any E19–E24 dir**,
main runner still `132 evaluations passed`.

### F-1 (E23 receipt-normalization) — RESOLVED

Correction C1.1 pins the three columns as `receipt_count | distinct_root_count |
frontier_size` and fixes a normative per-observation receipt multiset. Re-derived from that
multiset alone (plus the pinned DAG edges `ra,rb←r0`, `rm←ra,rb`), the counts are now
**uniquely forced**, matching the unchanged TSV:

| observation | multiset | receipts | distinct | frontier |
|---|---|---|---|---|
| a-local | {r0, ra} | 2 | 2 | ra → **1** |
| a-after-merge | {r0, ra, rb, rm} | 4 | 4 | rm → **1** |
| a-replay | {r0, ra, rb, rm, rm} | 5 | 4 | rm → **1** |
| b-local | {r0, rb} | 2 | 2 | rb → **1** |
| b-after-merge | {r0, rb, ra, rm} | 4 | 4 | rm → **1** |
| b-replay | {r0, rb, ra, rm, rm} | 5 | 4 | rm → **1** |

`frontier_size` is derivable from the received set + edges (the sole received root with no
received descendant), = 1 throughout. The earlier ambiguity (`a-local` could fold to 1) is
eliminated because "known via parent pointer" vs "received as a receipt" is now stated
explicitly (C1.1). On-disk `expected-receipt-normalization.tsv` is **unchanged** (2/4/5,
2/4/4, 1) and now hand-derives uniquely. ✅

### F-2 (E22 authority-vs-value keying) — RESOLVED

Correction C1.2 supersedes the old `profile-sales`/`profile-engineering` rows with **opaque
labels decoupled from the Value bytes**: `profile-one → authority-b → department:engineering`,
`profile-two → authority-a → department:sales`. On-disk `expected-selected-values.tsv`
matches byte-for-byte; sort `profile-one < profile-two` holds (`o` < `t`). This meets F-2
required-correction option (a) ("a value that does not contain its profile's name"):
`profile-one` shares no bytes with `department:engineering`, so the **natural circular
evaluator** F-2 identified — select the value whose string matches the profile name /
suffix — now finds no match and **diverges**. The only fixture path from `profile-one` to
`department:engineering` runs through `authority-b`, so reproducing the two rows now
**requires reading the authority relation**. A new second negative control
`e22-negative-value-keyed-selection` (inner 1, `output mismatch`) pins this, and
`repository-associations`/`diagnostics` are unchanged and still consistent
(`authority-b→engineering`, `authority-a→sales`, `require-single → ambiguous 2`). ✅

*Non-blocking advisory (does not affect resolution):* the mapping still leaves ordinal order
(`one,two`) aligned with alphabetical value order (`engineering,sales`), so a contrived
*positional-zip* evaluator that reads neither authority nor value-name could coincidentally
match. That is not the value-keyed pattern F-2 was about and is not a natural implementation;
the defined byte/label negative control diverges as required. If the fixture author wants
the discrimination airtight against positional coincidence too, anti-align the two orders
(e.g. `profile-one → authority-a → department:sales`). Optional, not a gate.

### F-3, F-4, F-5 (LOW clarifications) — RESOLVED

- **F-3:** C1.3 records the PLAN three-receipt → Acceptance two-receipt simplification as
  intentional (E19 tests duplicate-receipt vs distinct-delivery representation, not
  cross-replica counts); mirrored in the PLAN Revision Record. ✅
- **F-4:** C1.3 pins per-relation domains — E19 `delivery-normalization`/`occurrences`/
  `semantic-set` = `case-replay`, `collision-diagnostics` = `case-collision`; E22
  `selected-values` = `profile-one/two`, `diagnostics` = `profile-require-single`. ✅
- **F-5:** C1.3 pins `ancestor-reduction` to `a-after-merge`/`b-after-merge` only. ✅

### Count re-audit

- **Negative identities: 7 → 8, still 6 outer scripts.** Added `e22-negative-value-keyed-selection`;
  E22's outer script now checks two inner mismatches (like E21). ACCEPTANCE Harness Contract,
  PLAN gate 7 and exit gate, and TDD ledger all updated 7→8 consistently. ✅
- **Main manifest / total unchanged: 22 / 154.** The new control is a self-test-directory
  evaluator, not a main manifest row; E22 remains 3 manifest rows (the changed
  `selected-values` is still one relation). Main runner re-run = `132`; + 22 = 154. ✅
- **E20 15 paths, E21 two controls:** untouched. ✅

### Append-only discipline note (not a blocker)

The change respects the Recording Rule: the old E22 body block (ACCEPTANCE l.250–255) and
the 7-identity count are **left in place** and superseded by an appended timestamped
Correction rather than silently overwritten; the sole edited fixture byte is the
`selected-values` TSV, which the Correction explicitly declares superseded. A reader must
therefore follow Correction 1 for the authoritative E22 `selected-values` rows and negative
count — consistent with the contract's own append-only rule, so acceptable; noted only so
the stale body block is not mistaken for current.

### Re-evaluation verdict

All of **F-1, F-2, F-3, F-4, F-5 are resolved**; no new defect is introduced; the batch is
now fully hand-derivable and internally consistent at 22 main / 154 total with 8 negative
identities across 6 scripts. The two originally-blocking items (F-1 derivation gap, F-2
circular keying) are closed. **Correction 1 accepted.** The original overall verdict stands
as recorded; with these corrections the Acceptance contract is cleared to proceed to the
E19–E24 RED step.

ACCEPTANCE_CORRECTION_ACCEPTED_E19_E24
