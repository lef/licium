---
Type: REVIEW
Updated: 2026-07-16T23:55:00+09:00
Status: draft
Tags: licium, model, experiment, review, acceptance-review, expected-review, e25, e26, e27, e28, e29, e30, repository, root, publication, oracle, circularity
Description: commit 9652214dのACCEPTANCE-E25-E30.mdと24 expected TSVに対する、fixture・source・evaluator実装前のindependent oracle review。24 filesをAcceptance fixture constraintsからhand-deriveし、E26 fullとdeltaを互いからでなくdiamond DAGから独立導出し、循環oracle、underspecified fixture、true-by-construction demonstrationのempirical evidenceとしてのoverclaim、E28 object-a2のRK/PO layer、E29の逐語二trace・effect idempotence、E30の三inventory members・complete-or-unavailable、Result.detail_keyのbare tuple scalar encoding、experiment-prefixed Root labels、Spanner notes除外、24/178/11 countsを検査し、最終verdictを固定する。既存fileは編集せず、fixture、SQL、manifest、evaluatorも作成しない。
---

# E25–E30 Acceptance and Expected-Output Independent Review

## Provenance, Intent, Scope

- Author role: independent reviewer at workflow step 5
  ([PLAN-E25-E30.md](../PLAN-E25-E30.md) l.91: "Fresh Opusがexpectedをsourceなしでhand-deriveし、circularityと
  欠落counterexampleを評価する"). No E25–E30 `source.sql`, `manifest.tsv`, `evaluate-*.sql`, or self-test
  exists, none was read, and none is authored here.
- Object under review: commit `9652214d` "Define E25-E30 acceptance and expected outputs" — 32 files, 434
  insertions, 0 deletions. Under review: [ACCEPTANCE-E25-E30.md](../ACCEPTANCE-E25-E30.md) and all 24
  `expected-*.tsv` files.
- Context, not authority: the [independent plan review](e25-e30-plan-review.md) and its Revision 1
  re-evaluation were read in full. Its findings are treated as *claims to re-test*, not as settled. Where this
  review's derivation disagrees with it, this review states so (see F-A1, F-A3, F-A4).
- Also read in full: [PLAN-E25-E30.md](../PLAN-E25-E30.md) including Revision 1 (R1.1–R1.11);
  [TDD-E25-E30.md](../TDD-E25-E30.md); all six worklogs;
  [repository-kernel-and-backend-contract.en.md](../../docs/repository-kernel-and-backend-contract.en.md) §2–§5
  and Correction 1 (C1.1–C1.3); both [Spanner capability notes](../../docs/spanner-backend-capability-mapping.en.md);
  [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md).
- Method: for each of the 24 relations, derive every row **from the Acceptance's fixture-constraint text
  alone**, then compare to the committed TSV. E26 `full` and E26 `delta` were derived separately from the
  diamond DAG text, neither from the other and neither from the committed file. Findings carry
  `F-<id> / severity / location / why-it-matters / minimal correction`.
- This file is the authoritative record of the review; terminal prose is not. It is the only filesystem change
  made. Nothing is committed.

## Commands and checks performed

```text
git show --stat 9652214d
    -> 32 files changed, 434 insertions(+), 0 deletions(-); Acceptance + 24 TSV + TDD + 6 worklogs

git ls-files | grep -E 'e2[5-9]|e30' | grep -E 'source\.sql|manifest\.tsv|evaluate-.*\.sql|self-test'
    -> (empty)   source.sql / manifest.tsv / evaluate-*.sql / self-test-*.sh all ABSENT

ls model/experiments/e2{5,6,7,8,9}-* model/experiments/e30-*
    -> each directory contains expected-*.tsv ONLY; no other file of any kind

per-experiment expected-*.tsv count
    -> e25: 4   e26: 5   e27: 3   e28: 4   e29: 4   e30: 4      total 24        MATCHES 4/5/3/4/4/4 = 24

cat -A on all 24 files
    -> field separator ^I (0x09) throughout; every line terminated $ (0x0A);
       no CR, no space, no trailing blank line, no BOM

for f in <24 files>; do LC_ALL=C sort -c "$f"; done
    -> all 24 sorted; every declared sort key is a left-prefix of the line, so whole-line
       LC_ALL=C sortedness is consistent with each declared key (see the per-key checks below)

git diff --check
    -> clean

grep -oE '`e(2[5-9]|30)-negative-[a-z-]+`' model/ACCEPTANCE-E25-E30.md | sort -u | wc -l
    -> 11 distinct negative identities, no duplicate name

arithmetic recount (independent of the Acceptance's own statement)
    -> 4+5+3+4+4+4 = 24        matches "main additions ... = 24"
    -> 154 + 24    = 178       matches "expected main total: 178"
    -> 1+2+2+2+2+2 = 11        matches "negative identities: 11 in 6 outer scripts"

grep -n '154 evaluations' model/EXIT-AUDIT-E19-E24.md
    -> l.18 "sh model/run-experiments.sh -> 154 evaluations passed"    pre-batch 154 CONFIRMED
    -> l.21 4 state contract checks; l.23 20 outer scripts             gate line CONFIRMED

git ls-files | grep -i spanner
    -> docs/spanner-backend-capability-mapping.{en,ja}.md only; no Spanner file among the 24;
       Acceptance gate "Spanner notesはcountsへ含めない" holds

grep -c 'Fixture constraints' within each '## E** Acceptance' section
    -> E25 yes, E26 yes, E27 yes, E28 yes, E29 NO (F-A4), E30 partial ("Required inventory" only, F-A4)
```

## Independent derivations

Each derivation below was performed from the Acceptance fixture text before the corresponding TSV was opened.

### E25 — from l.40–44 (bare `storage-locale-a/b` both `alice/locale:ja`; `occ-a`/`occ-b` both `alice/role:operator`; `retract(occ-a)`; Root `e25-r1` inventory = bare 1 tuple, occurrences 2, retract 1)

```text
normalized-bare        2 storage rows -> set-normalize on (id,value) -> 1 row: alice locale:ja      MATCH
retained-occurrences   occ-a retracted -> inactive; occ-b -> active; both retained                  MATCH
                       sort=occurrence_id, LC_ALL=C: occ-a < occ-b                                  MATCH
root-inventory         typed union: bare/-/alice/locale:ja, occurrence/occ-a, occurrence/occ-b,
                       retract/occ-a/-/-;  sort=kind: bare(0x62) < occurrence(0x6f) < retract(0x72) MATCH
preservation-counts    active-occurrences 1 | normalized-bare 1 | root-bare 1 | root-occurrences 2
                       root-retractions 1 | semantic-bare-pairs 1 | storage-bare-rows 2
                       stored-occurrences 2                                                          MATCH
                       sort=measure LC_ALL=C spot-checks: "root-bare"<"root-occurrences" (b<o);
                       "root-occurrences"<"root-retractions" (o<r); "semantic-"<"storage-" (e<t);
                       "storage-bare-rows"<"stored-occurrences" ("stora" vs "store", a<e)            MATCH
```

All eight R1.4 non-vacuity counts are present and non-zero. The 2→1 storage-to-semantic projection and the
1/2/1 typed inventory are both observable in E25 itself, which is what R1.4 repair (iv) demanded.

### E26 — full and delta derived INDEPENDENTLY from the diamond DAG (l.86–91)

Fixture text only:

```text
e26-r0: bare alice/locale:ja
e26-ra parent e26-r0: occurrence occ-a alice/role:operator
e26-rb parent e26-r0: occurrence occ-b alice/role:operator
e26-rm parents e26-ra,e26-rb: retract occ-a
```

**Derivation 1 — `full`, from the Acceptance's own definition of full manifest** ("上記ancestor-fact closure",
l.93; R1.5 "active snapshotではなく、tombstonesを含むmaterialized ancestor-fact closure"). Enumerate the
ancestor-fact closure of `e26-rm` directly, without reference to any resolver:

```text
ancestors(e26-rm) = {e26-rm, e26-ra, e26-rb, e26-r0}
closure facts     = retract occ-a            (from rm, retained as a fact, not a deletion)
                  U occurrence occ-a         (from ra)
                  U occurrence occ-b         (from rb)
                  U bare alice/locale:ja     (from r0)
                  = 4 facts; tombstone retained; occ-a NOT removed by the retract
```

**Derivation 2 — `delta`, from local additions plus parent traversal** (l.93 "deltaは各Rootのlocal additions
からresolve"). Performed without looking at Derivation 1's result:

```text
local(e26-r0) = {bare alice/locale:ja}
local(e26-ra) = {occurrence occ-a}
local(e26-rb) = {occurrence occ-b}
local(e26-rm) = {retract occ-a}
resolve(e26-rm) = local(rm) U resolve(ra) U resolve(rb)
                = local(rm) U (local(ra) U resolve(r0)) U (local(rb) U resolve(r0))
r0 is reached by TWO distinct paths (via ra and via rb). Under set union the shared ancestor's
bare fact is absorbed to multiplicity 1 -> 4 facts, r0's bare fact appearing exactly once.
```

Both derivations independently yield the same 4 facts. Committed `expected-resolved-facts.tsv` = 8 rows
(4 delta + 4 full): **MATCH**. Sort `layout,kind,occurrence_id,id,value`: delta<full; bare<occurrence<retract;
occ-a<occ-b — **MATCH**.

```text
layout-difference   bidirectional symmetric difference of two identical 4-sets = 0        MATCH
merge-parents       parents(e26-rm) = {e26-ra, e26-rb}, 2 rows, sort root,parent          MATCH
active-view         occurrences {occ-a, occ-b} minus retracted {occ-a} = {occ-b}, per layout
                    -> delta occ-b, full occ-b                                            MATCH
resolution-counts   fact_count 4, bare 1, occurrence 2, retract 1; 1+2+1 = 4 consistent   MATCH
```

The `r0`-appears-exactly-once check that F-E26a called for is genuinely live in the derivation: the diamond
reaches `r0` twice, and `bare_count = 1` in `resolution-counts` is what would break if a resolver
double-counted. **No circular oracle detected in E26.** The Acceptance correctly labels the full≡delta
equality as Demonstration/true-by-construction (l.26) rather than presenting it as an empirical result.

### E27 — from l.143–144

```text
state-comparison    ra/rb: handles differ by construction -> handle_equal 0                MATCH
                    ra/rb: "同じ二semantic facts" -> state_difference 0                    MATCH
                    ra/rc: handle_equal 0                                                  MATCH
                    ra/rc: "一fact異なる" -> state_difference ???                          NOT DERIVABLE (F-A1)
retained-roots      ra, rb, rc all retained, sort=root                                     MATCH (but see F-A10)
provenance-counts   1 per Root                                                             PARTIAL (F-A10)
```

### E28 — from l.177–180

```text
put-results        1 object-a accepted -                     first put, no prior object        MATCH
                   2 object-a already-present-same object-a  same ID + same exact representation MATCH
                   3 object-a id-representation-mismatch object-a  same ID, encoding-v2         MATCH
                   4 object-a2 accepted -                    different [RK] Object ID           MATCH
                   5 object-c accepted -                     new ID, semantic T                 MATCH
                   sort=step: 1..5, single digit, LC_ALL=C string order == numeric order        MATCH
accepted-objects   3 rows; object-a not overwritten by encoding-v2 (step 3 rejected) so it
                   retains encoding-v1                                                          MATCH
                   sort=object_id: "object-a" < "object-a2" (prefix) < "object-c" ('a'<'c')     MATCH
collision-diagnostics  exactly 1 row: object-a, encoding-v1 (existing), encoding-v2 (offered),
                   id-representation-mismatch                                                   MATCH
semantic-comparison  object-a/object-a2 -> both project to S -> 0                               MATCH
                   object-a/object-c -> S vs T -> ???                                           NOT DERIVABLE (F-A2)
```

`object-a` retaining `encoding-v1` in `accepted-objects` is the load-bearing cross-check that step 3 did not
overwrite, and it is correctly present.

### E29 — derived from design §5 l.92–94 + C1.3, against the two-variant signature

Rule applied: `Published(new_root)` iff `expected_root = Current` at that step, else `StaleExpected(Current)`.
Initial `Current(scope-main) = e29-r0`; every step proposes `expected_root = e29-r0`; writer a proposes
`e29-ra`, writer b proposes `e29-rb`. (These four premises are **not** in the Acceptance — see F-A4.)

```text
a-first                        Current before   expected   derived result        committed        ok
1 a Publish(r0 -> ra)          e29-r0           e29-r0     published, ra         published ra     y
2 b Publish(r0 -> rb)          e29-ra           e29-r0     stale-expected, ra    stale ra         y
3 a retry (r0 -> ra)           e29-ra           e29-r0     stale-expected, ra    stale ra         y
4 b retry (r0 -> rb)           e29-ra           e29-r0     stale-expected, ra    stale ra         y

b-first                        Current before   expected   derived result        committed        ok
1 b Publish(r0 -> rb)          e29-r0           e29-r0     published, rb         published rb     y
2 a Publish(r0 -> ra)          e29-rb           e29-r0     stale-expected, rb    stale rb         y
3 b retry (r0 -> rb)           e29-rb           e29-r0     stale-expected, rb    stale rb         y
4 a retry (r0 -> ra)           e29-rb           e29-r0     stale-expected, rb    stale rb         y
```

All 8 rows **MATCH**. Sort `trace,step`: a-first<b-first, steps 1..4 — **MATCH**.

```text
final-current       a-first e29-ra; b-first e29-rb                                        MATCH
transition-counts   published_count 1, stale_count 3 per trace; 1+3 = 4 steps             MATCH
retained-roots      r0, ra, rb per trace = 6 rows; loser Root retained in both traces     MATCH (Root half only, F-A3)
```

**Effect idempotence is correctly pinned and is genuinely checkable.** `transition-counts.published_count = 1`
per trace is exactly the "retry causes no second Current transition" requirement (R1.8), and it is expressed as
a counted relation rather than an annotation. Step 3 of `a-first` — writer-a's retry of its own successful
publish returning `stale-expected e29-ra`, where the actual Root equals its own proposed Root — is the
counter-intuitive row the two-variant contract forces, and the Acceptance carries it verbatim rather than
softening it. `AlreadyCurrent` appears nowhere in the Acceptance or the 24 files; design C1.3 l.183 ("This
contract does not add `AlreadyCurrent`") and the Acceptance agree. **F-E29a is resolved in the Acceptance, not
merely in the plan.**

### E30 — from l.259–265

```text
Required inventory (all cases), all three members ENUMERATED:
    bare alice/locale:ja           -> [RK] RootBare        joins physical projection on (id,value)
    occurrence occ-a alice/role:operator -> [RK] RootOccurrence  joins on occurrence_id
    occurrence occ-b alice/role:operator -> [RK] RootOccurrence
    = 1 RootBare + 2 RootOccurrence = required 3

resolution-results  normalized      complete    3 3 0     required = present, missing 0        MATCH
                    packed          complete    3 3 0                                          MATCH
                    corrupt-packed  unavailable 3 2 1     required !subset present -> unavail  MATCH
                    sort=case_id LC_ALL=C: corrupt-packed < normalized < packed                MATCH
resolved-facts      normalized 3 + packed 3 = 6 rows; corrupt-packed ABSENT -> exactly 0
                    semantic rows for the unavailable case                                     MATCH
layout-difference   normalized-vs-packed 0 (complete layouts only; corrupt not compared)       MATCH
diagnostics         exactly 1 row: corrupt-packed missing-member occurrence occ-b - -          MATCH
```

**All three inventory members are enumerated by kind**, closing re-evaluation observation 3 in full — and the
required `RootBare` member means the tuple-join path of the completeness check is exercised, not just the
`occurrence_id` path. Present = 2 in the corrupt case, so partial success is a live temptation and
`e30-negative-partial-as-complete` has two real rows it could wrongly emit; "0 semantic rows" is a genuine
choice, not a vacuous empty scan. Complete-or-unavailable is derived as `required ⊆ present` per kind, and the
`e30-negative-missing-as-empty` control distinguishes *missing* from *empty*. **F-E30a is fully discharged.**

## Targeted checks the review was asked to make

### Result.detail_key never scalar-encodes a bare tuple — CONFIRMED

Acceptance l.30 restricts `detail_key` to opaque object ID, occurrence ID, or Root ID, and routes bare missing
members to typed `Diagnostic.id,value`. Every committed row obeys it:

```text
e28 put-results   detail column holds "object-a" (object ID) or "-"          -> object ID / null
e29 publication-results  actual_root holds "e29-ra"/"e29-rb"                 -> Root ID
e30 diagnostics   member named via typed member_kind/occurrence_id/id/value  -> NOT via detail_key
```

No `(id,value)` pair is concatenated into any scalar anywhere in the 24 files. The `[RO] Result` envelope's
generic `detail_key` — the one place re-evaluation observation 1 said a universal key could creep back — is
pinned closed and the pinning holds in the data. E30's missing member is an occurrence and correctly uses
`Diagnostic.occurrence_id`, exactly as l.30 requires.

### E28 `object-a2`'s RK-vs-PO layer — CONFIRMED PINNED

Acceptance l.32 resolves re-evaluation observation 2 in the required direction and states the consequence:
`object-a2` is `[RK] Object` (a second Kernel object holding `encoding-v2`), a bare physical repack changes
`[PO] StoredObject` only and does not increase Kernel objects, and this fixture does not model repack. This is
consistent with `accepted-objects` carrying `object-a2` as a first-class object row and with design §3's
"repacking may change physical identity without changing the semantic relation". The choice is stated rather
than left to the fixture author.

### Experiment-prefixed Root labels — CONFIRMED IN DATA, RULE UNDER-ENUMERATES (F-A7)

Every Root label in all 24 files is experiment-prefixed: `e25-r1`; `e26-r0/ra/rb/rm`; `e27-ra/rb/rc`;
`e29-r0/ra/rb`. No unprefixed `ra`/`rb`/`r0` appears anywhere, so re-evaluation observation 4 (the `ra`/`rb`
triple meaning) is discharged in the data. The rule text at l.34 names only E26/E27/E29 — see F-A7.

### Unverified Spanner notes excluded — CONFIRMED

The two Spanner notes are tracked as standalone `docs/spanner-backend-capability-mapping.{en,ja}.md`, none of
the 24 expected files concerns Spanner, no Spanner relation appears in any TSV, and the Acceptance gate (l.305)
states "Spanner notesはcountsへ含めない". The 24/178/11 arithmetic contains no Spanner contribution.

### Overclaiming true-by-construction demonstrations as empirical evidence — LARGELY AVOIDED

Acceptance l.26 states plainly that E26 set union, E27 fixture-given equality, E29 trace order, and E30
physical indirection are Demonstration/true-by-construction, and places falsifiable weight on non-empty
preservation relations plus the 11 negative controls. All six worklogs' "Acceptance authored" entries say
"未実行であり観測結果ではない" / "fixture orderの分類であって並行CASの実測ではない". The TDD ledger's entry
calls this "GREENではなくRED前のoracle固定". This is honest and I found no place where a constructive result is
dressed as an empirical one. One gap: E28 is absent from the l.26 classification (F-A8).

## Findings by severity

### Blocking

#### F-A1 / BLOCKING / ACCEPTANCE l.144, l.149–153; `e27-root-handle-state-equivalence/expected-state-comparison.tsv`

**`e27-ra e27-rc 0 1` is not derivable from the fixture text, and the text's most natural reading yields 2, not
1.** This is the review's central finding.

The fixture gives exactly two constraints (l.143–144): `e27-ra`/`e27-rb` have different handles/parents but
"同じ二semantic facts"; `e27-rc`は"一fact異なる". The declared numeric column is `state_difference_count`
(l.153), and R1.6 defines the measure as a **bidirectional** difference computed by `EXCEPT` in both directions
(PLAN l.188, l.436). Neither the two facts of `ra`/`rb` nor the fact content of `rc` is ever named. Working the
readings:

```text
ra = {f1, f2}   (contents never stated)

Reading A  "rc has two facts, one of which differs":  rc = {f1, f3}
           ra EXCEPT rc = {f2} = 1 ;  rc EXCEPT ra = {f3} = 1 ;  bidirectional total = 2
           -> committed expected 1 is WRONG under this reading

Reading B  "rc differs by exactly one fact, by omission or addition":  rc = {f1}  or  {f1, f2, f3}
           ra EXCEPT rc = 1, rc EXCEPT ra = 0   (or 0 and 1)          bidirectional total = 1
           -> committed expected 1 is right under this reading

Reading C  state_difference_count is one direction only (|ra EXCEPT rc|)
           -> 1 under Reading A too, but the measure is then NOT bidirectional, contradicting
              R1.6/PLAN l.188, and rb/rc asymmetry becomes unobservable
```

"一fact異なる" — "differs by one fact" — reads most naturally as Reading A, a two-fact `rc` with one fact
substituted, which is also the shape that keeps `rc` parallel to `ra`/`rb`. Under Reading A the committed value
is off by one.

*Why it matters:* this is precisely the reverse-derivation hazard workflow step 5 exists to catch, and it is
the one place in the batch where it is live. The fixture author has not yet written `rc`. Faced with an
expected value of `1` and no pinned fact set, the author will choose whichever `rc` makes the evaluator emit
`1` — i.e. the expected output will select the fixture rather than the fixture determining the expected output.
The Acceptance's own recording rule (l.13, "actual outputへexpectedを黙って合わせない") forbids the mirror of
this, but the loophole here is upstream of `actual`: the *fixture* gets fitted to `expected`. E27's entire
observable content is this one integer — `handle_equal` is 0 by naming and `ra/rb`'s 0 is 0 under every reading
— so the only cell in E27 that could ever falsify anything is the cell that is unpinned. The plan review's
re-evaluation asserted F-E27a "RESOLVED"; that is true of the *negative controls* but says nothing about this
value, which did not exist at plan time.

*Minimal correction:* in the E27 fixture constraints, name the fact sets verbatim and define the measure. For
example:

```text
- `e27-ra`と`e27-rb`は異なるhandles／parentsだが同じ二facts
  `bare alice/locale:ja`と`occurrence occ-a alice/role:operator`を持つ。
- `e27-rc`は`e27-ra`の二factsに`occurrence occ-b alice/role:operator`を加えた三factsを持つ。
- `state_difference_count` = |left EXCEPT right| + |right EXCEPT left|。
```

That fixes `ra/rc = 1` by derivation (`0 + 1`). Any other pinned `rc` is equally acceptable provided the
Acceptance states it and the committed integer follows from it rather than the reverse.

#### F-A2 / BLOCKING / ACCEPTANCE l.178–180, l.200–205; `e28-immutable-put-contract/expected-semantic-comparison.tsv`

**`object-a object-c 1` is not derivable: semantic `S` and `T` have no pinned content anywhere in the batch,
and the third column has no declared type.**

The fixture names `semantic S` and `semantic T` as opaque letters (l.178–180). No relation, in the Acceptance
or in the PLAN's R1.7, ever says what facts `S` or `T` contain. `semantic-comparison` is one of the relations
for which the Acceptance declares **no** `numeric columns=` line (contrast l.135 and l.153), so even the
column's meaning is unfixed:

```text
If column 3 is a symmetric-difference COUNT (R1.7's "semantic symmetric difference 0" implies a count):
    S = {s1}, T = {t1}, disjoint  -> |S\T| + |T\S| = 2, not 1
    S and T overlapping in all but one fact -> 1
    -> the committed 1 pins a specific, unstated relationship between S and T

If column 3 is a boolean differs-flag:
    -> 1 is correct for any S != T, and object-a/object-a2 = 0 is correct for any S = S
```

Both readings are defensible and the file cannot distinguish them. Under the count reading the value is
arbitrary; under the flag reading the relation is weaker than R1.7's "symmetric difference" language claims.
`object-a/object-a2 = 0` is safe either way (identical projections give 0 under both), which is why the defect
hides — the falsifiable half of the relation is the `object-c` row, and that is the underivable one.

*Why it matters:* the same fixture-fitting loophole as F-A1, in the experiment whose honest new content is the
*intersection* of exact-representation equality and semantic-projection equality. If `S` and `T` are not fixed
facts, "same semantics across representations" is an assertion the fixture makes rather than a projection the
evaluator computes, and E28's `object-a`/`object-a2` symmetric-difference-0 arm — R1.7's required evidence —
becomes a tautology over two labels the author declared equal.

*Minimal correction:* pin the projections as fact sets and declare the column. For example:

```text
- `object-a/encoding-v1`と`object-a2/encoding-v2`はsemantic S = {`alice/role:operator`}へprojectする。
- `object-c/encoding-c`はsemantic T = {`alice/role:operator`, `alice/locale:ja`}へprojectする。
numeric columns=`semantic_difference_count`、= |left EXCEPT right| + |right EXCEPT left|。
```

That derives `object-a/object-a2 = 0` and `object-a/object-c = 1` from the fixture. Alternatively declare the
column a boolean `semantic_differs` and drop R1.7's "symmetric difference" wording; the count form is
preferable because it is what a collapse negative would perturb.

### Required before fixture authoring (non-blocking)

#### F-A3 / HIGH / ACCEPTANCE l.237–246; `e29-conditional-publication/expected-retained-roots.tsv`

**E29's loser-retention arm — the batch's one genuinely non-definitional observation — is pinned only at Root
granularity; the "and their facts" half has no expected relation.**

R1.8's required evidence reads "both proposal Roots **and their facts** remain retained regardless of winner",
and the plan review names loser retention "E29's one genuinely non-definitional observation, because it is a
property a naive CAS implementation would violate". E29's four relations are `publication-results`,
`final-current`, `retained-roots`, `transition-counts`. `retained-roots` carries Root IDs only:

```text
a-first  e29-r0 / e29-ra / e29-rb          <- Root handles survive
b-first  e29-r0 / e29-ra / e29-rb
                                            <- nothing anywhere counts the loser's FACTS
```

`e29-negative-winner-only-storage` is specified to delete "loser Root／facts", so as drafted it trips
`retained-roots` on the Root half and the negative will fire. But the positive contract is under-observed: an
implementation that retains the loser's Root row while dropping its facts satisfies all four E29 relations.
Since E29's other three relations are all classification over a fixture-given order — true-by-construction per
l.26 — this leaves E29 with **no** falsifiable positive evidence at fact granularity. Relatedly, the facts of
`e29-r0`/`ra`/`rb` are never stated (see F-A4), so no relation in E29 mentions a fact at all.

*Minimal correction, preserving 24/178:* extend `retained-roots` to carry a per-Root fact count sourced from
the relation, not an annotation, and pin the fixture's facts so the counts derive. E.g. with `e29-r0` = 1 bare
fact and each proposal adding one occurrence:

```text
a-first<TAB>e29-r0<TAB>1
a-first<TAB>e29-ra<TAB>2
a-first<TAB>e29-rb<TAB>2
... (b-first identical)
numeric columns=`retained_fact_count`
```

Adding a 25th relation instead is also correct but moves the counts to 25 additions / 179 total and would need
the batch contract, the TDD ledger entry, and the E29 worklog updated together.

#### F-A4 / HIGH / ACCEPTANCE l.215–228 (E29), l.257–265 (E30)

**E29 has no `Fixture constraints` block at all, and E30's covers only the inventory — so the hand-derivation
gate cannot be executed from the Acceptance for those two experiments.**

E25 (l.38), E26 (l.84), E27 (l.141), and E28 (l.176) each open with `Fixture constraints:`. E29 opens directly
with `publication-results` expected rows. To derive those 8 rows I needed four premises that appear nowhere in
the Acceptance:

```text
initial Current(scope-main) = e29-r0
every step proposes expected_root = e29-r0
writer a proposes e29-ra; writer b proposes e29-rb
step order per trace is 1..4 as labelled
```

All four are available only in PLAN R1.8's trace block (l.490–502) — which also lists the results. So an
Acceptance-only derivation of E29 is impossible, and a PLAN-based derivation reads the answers alongside the
premises. That is a *procedural* circularity: the derivation is sound (I verified all 8 rows against design §5
independently of R1.8's right-hand column, and they hold), but the gate at l.302 — "Acceptance reviewerは24
filesをfixture textからhand-deriveし" — is not satisfiable as written for E29.

E30 is a milder instance: `Required inventory for all cases` (l.259) pins the three members, but the
`normalized` / `packed` / `corrupt-packed` cases themselves, the `pack-a` indirection and ordinals, the
differing storage IDs across layouts (PLAN l.264–266), and the mechanism by which `corrupt-packed` loses
`occ-b` are not in the Acceptance. `required 3 / present 2 / missing 1` therefore derives from the inventory
plus a corruption the Acceptance asserts rather than describes.

*Minimal correction:* add to E29, before the expected rows:

```text
Fixture constraints:

- `Current(scope-main)`初期値は`e29-r0`。
- `e29-r0`はbare `alice/locale:ja`一件。`e29-ra`は`e29-r0`にocc-a、`e29-rb`は`e29-r0`にocc-bを加える。
- 全四stepの`expected_root`は`e29-r0`。writer aは`e29-ra`、writer bは`e29-rb`を提案する。
- traceは`a-first`と`b-first`の二serializationsで、step順序はfixture-givenでありscheduling ではない。
```

and to E30, a matching block naming the three cases, the `pack-a`/ordinal indirection, the layout-distinct
storage IDs, and the single dropped `PackMember` that realizes the corruption.

#### F-A10 / MEDIUM / ACCEPTANCE l.143; `e27-*/expected-retained-roots.tsv`, `expected-provenance-counts.tsv`

**E27's parents are asserted to exist and to differ, but are never named — so `retained-roots = 3` and
`provenance-counts = 1` rest on an unstated scoping rule.**

l.143 says `e27-ra` and `e27-rb` have 異なるparents. Those parent handles are never given labels. Two
consequences:

```text
retained-roots     lists exactly e27-ra, e27-rb, e27-rc. If ra's and rb's distinct parents are
                   themselves Roots in the fixture, the Root relation holds >= 5 handles and this
                   relation must be explicitly scoped to "the three compared Roots" -- which the
                   Acceptance never says. If the parents are NOT Roots, then RootParent rows point
                   at handles absent from the Root relation, which needs stating.

provenance-counts  1 per Root is consistent with "one parent row each", but e27-rc's parent is never
                   mentioned in the fixture at all, so rc's 1 is asserted rather than derived.
```

*Why it matters:* `provenance-counts` is the relation F-E27b required be "counted rows, not annotation", and
it is the only positive evidence that `e27-negative-state-collapse-provenance` has something to destroy. An
unpinned provenance shape lets the fixture author satisfy the count trivially.

*Minimal correction:* name the parents and scope the relation, e.g. "`e27-ra` parent `e27-pa`、`e27-rb` parent
`e27-pb`、`e27-rc` parent `e27-pc`、三parentsは相異なる。`retained-roots`は比較対象の三Rootsのみを出力し、
parent handlesを含めない。`provenance-counts`は`RootParent` rowsをRootごとに数える。"

#### F-A5 / MEDIUM / ACCEPTANCE l.24, l.108, l.207, l.230, l.248, l.286, l.292 vs gate l.308

**Six of 24 relations declare no sort key, contradicting the Acceptance's own two statements that every
comparison uses explicit sort keys.**

l.24 states "全expectedは`LC_ALL=C`、明示的sort keysで比較する" and the gate at l.308 requires "全query明示的
sort". The relations with a bare `` `name`: `` header and no `sort=`:

```text
e26 layout-difference        1 row   trivially ordered, but the rule is stated without exception
e28 collision-diagnostics    1 row
e29 final-current            2 rows  <- genuinely needs one
e29 transition-counts        2 rows  <- genuinely needs one
e30 layout-difference        1 row
e30 diagnostics              1 row
```

The two 2-row relations are the live cases: `final-current` and `transition-counts` are both keyed by `trace`
and their committed row order (a-first, b-first) is only *incidentally* the LC_ALL=C order. A future evaluator
emitting them in insertion order would pass today and break later — and "SQLite `rowid`、insertion orderを
意味論にしない" (PLAN l.79) is a standing rule this omission quietly depends on.

*Minimal correction:* add `sort=` to all six: `final-current` and `transition-counts` → `` sort=`trace` ``;
`e26`/`e30 layout-difference` → `` sort=`comparison` ``; `e28 collision-diagnostics` → `` sort=`object_id` ``;
`e30 diagnostics` → `` sort=`case_id,member_kind,occurrence_id,id,value` ``.

#### F-A6 / MEDIUM / ACCEPTANCE, ten relations

**Column schemas are declared for only three relations, so most files' column meanings are inferred.**

`numeric columns=` appears exactly three times: e26 `resolution-counts` (l.135), e27 `state-comparison`
(l.153), e29 `transition-counts` (l.255). Undeclared elsewhere, including where it changes the derivation:

```text
e25 retained-occurrences   col 4 holds active/inactive; the column is never named or its domain fixed
e26 active-view            sort key names layout,occurrence_id but the rows carry id,value too
e28 put-results            4 cols (step, object_id, status, detail_key?) never enumerated
e28 semantic-comparison    col 3 undeclared -- this one is load-bearing (F-A2)
e28 collision-diagnostics  4 cols never enumerated
e29 publication-results    6 cols never enumerated; is col 4 new_root or expected_root?
e29 final-current          3 cols (trace, scope, root) never enumerated
e30 resolution-results     cols 3-5 are required/present/missing only by inference from R1.9
e30 layout-difference      2 cols never enumerated
e30 diagnostics            6 cols -- these DO match [RK]/[RO] Diagnostic exactly, so inference is safe
```

`e29 publication-results` column 4 is the sharpest instance: `a-first 1 a e29-ra published e29-ra` is
consistent with column 4 = `new_root` (a proposes ra) and with column 4 = `expected_root` **only** if one
misreads step 1; steps 2–4 disambiguate it to `new_root`, but only after the reader has reconstructed the
trace. Given F-A4, that reconstruction has no Acceptance-side source.

*Minimal correction:* give every one of the 24 relations an explicit column list in the form already used at
l.135/l.153/l.255, and tag each column with its R1.1 layer where ambiguous.

### Optional sharpening

#### F-A7 / LOW / ACCEPTANCE l.34

**The Root-label prefix rule under-enumerates its own usage.** l.34 reads "Root labelsはexperimentごとに
prefixを付け、E26=`e26-*`、E27=`e27-*`、E29=`e29-*`とする" — but `expected-root-inventory.tsv` uses `e25-r1`,
which the rule does not license, and E30's Root is never labelled at all (E30 identifies cases by `case_id`).
The data is fully compliant; the rule text is simply narrower than the practice, which invites a fixture author
to read E25's prefix as optional. *Correction:* "E25=`e25-*`、E26=`e26-*`、E27=`e27-*`、E29=`e29-*`。E30は
`case_id`で識別しRoot labelをoutputへ出さない。"

#### F-A8 / LOW / ACCEPTANCE l.26

**E28 is absent from the true-by-construction classification.** l.26 names E26, E27, E29, and E30. R1.7 assigns
E28 the classes "Comparison、Finite conformance check、Negative control", and E28's `put-results` is a
classification over two fixture-supplied labels the harness cannot verify — closer to E29's trace order than to
anything falsifiable. E25 is defensibly excluded because l.26 places falsifiable weight on "non-empty
preservation relations", which is E25's `preservation-counts`. E28 has no such counterpart and no
classification. *Correction:* add a clause placing E28's `already-present-same` / `id-representation-mismatch`
classification alongside E29's as fixture-label comparison, with E28's weight on its two negatives and on
`accepted-objects` showing `object-a` still holding `encoding-v1` after the rejected step 3.

#### F-A9 / LOW / ACCEPTANCE l.80, l.137, l.171, l.213, l.255, l.298

**Negative-marker specificity varies without stated reason.** E25 pins its marker verbatim ("marker `not ok
e25-negative-storage-id-as-occurrence (output mismatch)`"); E26 says "各inner 1／固有`output mismatch`
marker"; E27 says "各inner 1／固有marker"; E28, E29, and E30 give bare names with neither inner status nor
marker. The global gate at l.305 ("11 negative identitiesはvalid SQLのinner status 1と固有markerを要求する")
does cover all eleven, so no negative escapes the requirement and this is not a hole — only an unexplained
gradient that reads as though E25's negative were held to a stricter standard. *Correction:* either pin all
eleven markers verbatim as E25's is, or state once that l.305 governs and E25's verbatim marker is the
template.

## Circularity assessment

```text
E25   no circularity. Every count derives from the fixture text; the 2 storage rows -> 1 bare pair
      projection is the observable, and it is stated before the answer.
E26   no circularity, and the gate worked. full and delta were derived by two different procedures
      (ancestor-fact closure enumeration vs local-additions union with re-convergence) and agreed at
      4 facts with r0's bare fact at multiplicity 1. Neither was copied from the other or from the
      committed file. The equality is correctly labelled true-by-construction at l.26 rather than
      presented as a result.
E27   CIRCULARITY HAZARD LIVE (F-A1). The one falsifiable integer in the experiment is unpinned;
      the fixture will be fitted to it.
E28   CIRCULARITY HAZARD LIVE (F-A2). S and T are opaque letters; the semantic-projection arm is an
      authorial assertion until their fact content is fixed.
E29   procedurally circular against the Acceptance alone (F-A4): the only text carrying the premises
      also carries the results. The derivation nonetheless checks out against design §5 independently.
E30   no circularity in the inventory arm. required/present/missing derive from three enumerated
      members and one asserted corruption; the corruption mechanism is unstated (F-A4) but the counts
      are not reverse-derived.
```

## What the batch gets right

Recording these so the required changes are not mistaken for a negative verdict on the whole.

- **The pre-fixture gate is real.** `source.sql`, `manifest.tsv`, `evaluate-*.sql`, and self-tests are absent
  from the tracked tree; the six experiment directories contain expected TSVs and nothing else; the TDD ledger
  and all six worklogs say so accurately and call this "GREENではなくRED前のoracle固定". The oracle genuinely
  precedes the implementation, which is the whole point of the workflow.
- **E26's diamond derivation is clean and the double-count check is live.** `bare_count = 1` in
  `resolution-counts` is exactly what breaks if a resolver reaches `r0` twice and counts it twice — the hazard
  F-E26a raised, now observable.
- **E29's eight rows are correct against the two-variant contract**, including the counter-intuitive
  `a-first` step 3, and `AlreadyCurrent` is gone from every document. Effect-idempotence is expressed as a
  counted transition (1 per trace), not an annotation.
- **E30 enumerates all three inventory members by kind**, including a `RootBare` member that exercises the
  tuple-join path, with present = 2 in the corrupt case so partial success is a live temptation.
- **`detail_key` discipline holds in the data**, and E28's `object-a2` layer question is answered in the
  document rather than left to the fixture.
- **The honesty statements are load-bearing and specific** (l.13, l.24, l.26, l.30–34), and the `-` placeholder
  is declared as a fixture visualization rather than a Core Value, with no collision against any real payload.
- **Every arithmetic claim recounts correctly** and 154 was verified against EXIT-AUDIT-E19-E24 l.18 rather
  than accepted from the Acceptance.

## Verdict

**CHANGES REQUIRED.**

Twenty-two of the twenty-four expected relations hand-derive cleanly from the Acceptance's fixture constraints,
including both E26 layouts derived independently of each other and all eight E29 rows derived independently
against design §5. The file count is 4/5/3/4/4/4 = 24, the manifest arithmetic recounts to 24 additions and 178
total against an independently verified pre-batch 154, the eleven negative identities are distinct and
correctly distributed across six outer scripts, `source.sql` / manifests / evaluators / self-tests are absent,
the Spanner notes are excluded from every count, no `detail_key` scalar-encodes a bare tuple, every Root label
is experiment-prefixed, and the true-by-construction disclosures are present and specific.

Two relations cannot be derived, and both fail the same way — the expected value pins a quantity the fixture
text never fixes, so the not-yet-written fixture will be chosen to produce the committed number instead of the
number following from the fixture:

- **F-A1** — `e27-ra e27-rc 0 1`. "一fact異なる" most naturally means a two-fact `rc` with one fact
  substituted, which gives a bidirectional difference of **2**. The committed `1` requires an unstated ±1
  `rc`. E27's only falsifiable cell is the unpinned one.
- **F-A2** — `object-a object-c 1`. `S` and `T` are opaque letters with no fact content anywhere in the batch,
  and `semantic-comparison`'s third column has no declared type, so `1` is correct under a boolean reading and
  arbitrary under the symmetric-difference-count reading that R1.7's own wording implies.

Both are cheap to fix: name the fact sets and declare the measures. Neither implies any expected file is
*wrong* — F-A1's committed value may well be right under the author's intended `rc` — only that neither can be
*checked*, which is precisely what this gate exists to establish.

Also required before fixture authoring, in descending order: **F-A3** (E29's loser-*fact* retention, the
batch's one non-definitional arm, is unobserved), **F-A4** (E29 has no fixture-constraints block and E30's is
partial, so the l.302 hand-derivation gate is not satisfiable from the Acceptance for those two), **F-A10**
(E27's parents are asserted but never named), **F-A5** (six relations lack the explicit sort key the Acceptance
twice requires), and **F-A6** (column schemas declared for only three of twenty-four relations). F-A7, F-A8,
and F-A9 sharpen but do not gate.

The corrections belong in `ACCEPTANCE-E25-E30.md`, appended as timestamped Corrections per its own recording
rule (l.13), together with the two expected TSVs any re-derivation revises. No fixture, source, manifest, or
evaluator should be authored until F-A1 and F-A2 are pinned, because both are decisions the fixture would
otherwise make silently.

ACCEPTANCE_EXPECTED_REVIEW_CHANGES_REQUIRED_E25_E30

## References

- [ACCEPTANCE-E25-E30.md](../ACCEPTANCE-E25-E30.md) — object under review, commit `9652214d`
- 24 expected relations under `model/experiments/e25-conditional-semantic-identity/`,
  `e26-root-materialization/`, `e27-root-handle-state-equivalence/`, `e28-immutable-put-contract/`,
  `e29-conditional-publication/`, `e30-layout-completeness/`
- [PLAN-E25-E30.md](../PLAN-E25-E30.md) — Revision 1 R1.1 layer tags, R1.4–R1.9 per-experiment contracts,
  R1.10 review gates
- [E25–E30 Independent Plan Review](e25-e30-plan-review.md) — read as context; F-E27a/F-E27b (F-A1, F-A10),
  F-E29b loser retention (F-A3), re-evaluation observations 1–4 (detail_key, object-a2, E30 inventory,
  ra/rb labels)
- [repository-kernel-and-backend-contract.en.md](../../docs/repository-kernel-and-backend-contract.en.md) —
  §5 l.92–94 `Publish` two-variant signature, C1.3 l.174–183 effect-idempotence (E29 derivation basis)
- [TDD-E25-E30.md](../TDD-E25-E30.md) — 23:40:36 entry, pre-fixture oracle declaration, verified against tree
- [EXIT-AUDIT-E19-E24.md](../EXIT-AUDIT-E19-E24.md) — l.18 pre-batch 154, l.21 4 state checks, l.23 20 outer
  scripts; verified, not assumed
- [spanner-backend-capability-mapping.en.md](../../docs/spanner-backend-capability-mapping.en.md) ·
  [ja](../../docs/spanner-backend-capability-mapping.ja.md) — confirmed excluded from all counts

ACCEPTANCE_EXPECTED_REVIEW_CHANGES_REQUIRED_E25_E30

---

## Correction 1 Re-evaluation — 2026-07-16T23:58:00+09:00

Narrow re-evaluation of commit `e4be926e` "Revise E25-E30 acceptance from independent review" against every
finding F-A1 through F-A10 recorded above. Same reviewer role, same read-only constraint, same derive-from-
fixture-text method. **Nothing above this heading is altered**: the original verdict
`ACCEPTANCE_EXPECTED_REVIEW_CHANGES_REQUIRED_E25_E30` and all ten findings stand as the record of what commit
`9652214d` was. This section records only whether the Correction resolves them.

### Scope and evidence re-verified

```text
git show --stat e4be926e
    -> 7 files changed, 114 insertions(+), 6 deletions(-)

git show e4be926e --numstat --format=""
    -> 86  0  model/ACCEPTANCE-E25-E30.md          <- append-only, body byte-unchanged
       6   0  model/TDD-E25-E30.md
       6   6  model/experiments/e29-conditional-publication/expected-retained-roots.tsv
       4   0  model/worklogs/e27-...  e28-...  e29-...  e30-...
    -> the ONLY deletions in the commit are the six replaced rows of E29 retained-roots (F-A3)

sed -n '237,247p' model/ACCEPTANCE-E25-E30.md
    -> the original two-column retained-roots block is still present, verbatim, in the body

git ls-files | grep -E 'e(2[5-9]|30)' | grep -E 'source\.sql|manifest\.tsv|evaluate-.*\.sql|self-test'
    -> (empty)   source.sql / manifest.tsv / evaluate-*.sql / self-test-*.sh STILL ABSENT

per-experiment expected-*.tsv count
    -> e25: 4  e26: 5  e27: 3  e28: 4  e29: 4  e30: 4   total 24    UNCHANGED, 4/5/3/4/4/4

schema block in Correction 1: grep -c 'sort=' over the relation list
    -> 24        one line per relation, no relation omitted, no relation duplicated

declared column count vs head -1 field count, all 24 files
    -> 24/24 OK, zero mismatches (table reproduced below)

for f in <24 files>; do LC_ALL=C sort -c "$f"; done   -> all 24 sorted
git diff --check                                      -> clean
grep -lP '\r| ' <24 files>                            -> no CR, no space
arithmetic recount                                    -> 4+5+3+4+4+4 = 24; 154+24 = 178; 1+2+2+2+2+2 = 11
```

**Append-only discipline holds, and the expected-file correction is handled correctly.** The one edited TSV is
the F-A3 repair, and it is not a silent fit-to-actual — the recording rule at l.13 forbids ("actual outputへ
expectedを黙って合わせない"), and there *is no actual*: no fixture, source, or evaluator exists, which the
absence check re-confirms. The superseded two-column oracle survives in three places: the Acceptance body
(byte-unchanged), Correction 1's explicit restatement of the change, and git history. Correction 1's preamble
states the supersede relation ("既存本文と初回expectedは履歴上のpre-review oracleとして残す") and its Review
consequence names the single corrected file. This is the l.13 discipline observed, not bent.

### Findings F-A1 through F-A10

| Finding | Severity as filed | Status | Where resolved |
|---|---|---|---|
| F-A1 E27 `ra/rc = 1` not derivable | BLOCKING | **RESOLVED** | Correction 1 § E27 pinned fixture and measure |
| F-A2 E28 `object-a/object-c = 1` not derivable | BLOCKING | **RESOLVED** | § E28 pinned semantic projection |
| F-A3 E29 loser *facts* unobserved | HIGH | **RESOLVED** | § E29 complete fixture and fact retention |
| F-A4 E29 has no fixture block; E30 partial | HIGH | **RESOLVED** | § E29 …, § E30 complete physical fixture |
| F-A10 E27 parents unnamed, scoping unstated | MEDIUM | **RESOLVED** | § E27 pinned fixture and measure |
| F-A5 six relations lack sort keys | MEDIUM | **RESOLVED** | § Global relation schemas and ordering |
| F-A6 schemas declared for only 3 of 24 | MEDIUM | **RESOLVED** | § Global relation schemas and ordering |
| F-A7 Root prefix rule under-enumerates | LOW | **RESOLVED** | § Global …, prefix paragraph |
| F-A8 E28 unclassified | LOW | **RESOLVED** | § E28 pinned semantic projection, closing para |
| F-A9 negative-marker specificity gradient | LOW | **RESOLVED** | § Global …, marker paragraph |

#### F-A1 — RESOLVED. The E27 integer now derives, and it derives to the committed value.

Correction 1 pins the fact sets and the measure, taking the repair in the form proposed:

```text
e27-ra = e27-rb = { bare alice/locale:ja , occurrence occ-a alice/role:operator }        2 facts
e27-rc           = those two + { occurrence occ-b alice/role:operator }                  3 facts
state_difference_count = |left EXCEPT right| + |right EXCEPT left|
```

Re-derived from that text alone, before re-opening the file:

```text
ra/rb   handles distinct by naming            -> handle_equal 0
        identical fact sets                   -> |{}| + |{}| = 0          committed: 0 0    y
ra/rc   handle_equal 0
        ra EXCEPT rc = {}          = 0
        rc EXCEPT ra = {occ-b}     = 1        -> 0 + 1 = 1                committed: 0 1    y
```

The fixture-fitting loophole is closed: `rc` is now a **superset** by exactly one fact, which is Reading B of
the three readings the finding enumerated, and the Correction says so rather than leaving the author to pick.
Checked against the untouched body text at l.144 ("`e27-rc`は一fact異なる"): a three-fact `rc` extending the
two-fact `ra` differs by exactly one fact, so the Correction **specializes** the body rather than contradicting
it — the append-only supersede is coherent, not a silent reversal. Adversarial check on the shared occurrence:
`ra` and `rb` both carry `occ-a`, which is legal because `RootOccurrence(root, occurrence_id)` lets two Roots
reference one occurrence, and it is what makes them state-equal while handle- and provenance-distinct. Coherent.

#### F-A2 — RESOLVED. `S` and `T` are now fact sets, the column is named, and both values derive.

```text
S = { bare alice/role:operator }                                object-a/encoding-v1, object-a2/encoding-v2
T = { bare alice/role:operator , bare alice/locale:ja }         object-c/encoding-c
semantic_difference_count = |left EXCEPT right| + |right EXCEPT left|      (column now declared, F-A6)
```

Re-derived:

```text
object-a / object-a2   both project to S   -> |{}| + |{}| = 0                committed: 0    y
object-a / object-c    S EXCEPT T = {}                     = 0
                       T EXCEPT S = {bare alice/locale:ja} = 1  -> 0 + 1 = 1 committed: 1    y
```

The count reading is adopted and declared, so R1.7's "semantic symmetric difference 0" wording is now backed by
an actual symmetric difference rather than a boolean flag. The `object-a`/`object-a2` zero is no longer a
tautology over two author-declared-equal labels: both projections are named fact sets and the zero is computed
over them.

*One adversarial observation, non-gating:* E28 makes `alice/role:operator` a **bare** fact, whereas E25, E26,
E27, E29, and E30 uniformly carry `role:operator` as occurrence-borne and `locale:ja` as bare. E28's fixture is
self-contained and no relation joins it to another experiment's, so this is legal and changes no derivation —
but it is a vocabulary inversion a fixture author skimming across experiments could mis-copy. Recorded, not
charged.

#### F-A3 — RESOLVED, relationally, at 24 files.

Correction 1 takes the count-column repair verbatim, including the anti-annotation clause the finding required:
"`retained_fact_count`はannotationでなく、保持された各Rootからresolveしたfact rowsを数える。winnerにかかわらず
`r0=1`、`ra=2`、`rb=2`を返す。" Re-derived from the newly pinned E29 facts:

```text
e29-r0 = { bare alice/locale:ja }                                        -> 1
e29-ra = r0's facts + { occurrence occ-a alice/role:operator }           -> 2
e29-rb = r0's facts + { occurrence occ-b alice/role:operator }           -> 2
independent of winner, both traces                    committed TSV: 1 / 2 / 2 in both traces   y
schema: trace,root,retained_fact_count; sort=trace,root
LC_ALL=C: a-first < b-first; e29-r0 < e29-ra < e29-rb ('0' 0x30 < 'a' 0x61)                     y
```

This is the correction the finding proposed, in the form that preserves 24 additions / 178 total — confirmed by
recount, and Correction 1 states the invariance explicitly. The observable now bites where it should: in
`a-first`, the **loser** `e29-rb` still resolves 2 facts, so an implementation retaining the loser's Root handle
while dropping its facts fails this relation. E29's one genuinely non-definitional arm is now observed at fact
granularity, and `e29-negative-winner-only-storage` has both halves of its target. The relation counts facts
rather than naming them, so an implementation retaining two *wrong* facts for `rb` would still pass — that is
the accepted limit of the count form the finding itself proposed, not a regression.

#### F-A4 — RESOLVED for both E29 and E30.

E29's missing fixture block is supplied and carries all four premises the derivation needed:

```text
Current(scope-main) initial = e29-r0                                            premise 1  supplied
e29-r0/ra/rb resolved facts named                                               (also F-A3)
every step's expected_root = e29-r0; writer a -> e29-ra, writer b -> e29-rb     premises 2,3 supplied
a-first steps a,b,a,b ; b-first steps b,a,b,a ; fixture-given, not scheduling   premise 4  supplied
```

All 8 `publication-results` rows now re-derive **from the Acceptance alone**, with no recourse to PLAN R1.8's
trace block — which was the circularity the finding named (the only text carrying the premises also carried the
answers). Re-derived against design §5's two-variant rule (`Published` iff `expected_root = Current`, else
`StaleExpected(Current)`): a-first writers a,b,a,b give published/stale/stale/stale with detail `e29-ra`;
b-first writers b,a,b,a give published/stale/stale/stale with detail `e29-rb`; final Current ra / rb; one
transition per trace. All 8 rows and all four derived relations match the committed files. The Correction also
re-states the honesty clause in the fixture itself ("fixture-givenな二serializationsであってscheduling／
concurrencyの実測ではない"), so the disclaimer travels with the premises rather than living only at l.26.

E30's fixture is completed with the indirection and corruption mechanism:

```text
normalized      3 members -> 3 layout-specific storage objects, direct
packed          3 members -> pack-a, ordinals 1=bare, 2=occ-a, 3=occ-b, three PackMember rows;
                storage IDs NOT shared with normalized
corrupt-packed  same required inventory; ONLY ordinal 3's PackMember absent
                -> present 2 (bare, occ-a), missing 1 = occurrence occ-b
                -> 0 semantic rows, exactly 1 typed diagnostic
```

`required 3 / present 2 / missing 1` now derives from a described mechanism rather than an asserted count, and
the missing member derives to `occ-b`, matching `expected-diagnostics.tsv` (`corrupt-packed missing-member
occurrence occ-b - -`) and confirming the F-A4 gap is closed at the point where it mattered: ordinal 3 is the
`occ-b` row, so the corruption and the diagnostic agree by construction of the fixture text rather than by
coincidence of two independent assertions.

#### F-A10 — RESOLVED.

"`e27-ra` parent `e27-pa`、`e27-rb` parent `e27-pb`、`e27-rc` parent `e27-pc`であり三parent handlesは相異なる。
各比較対象Rootに`RootParent` rowが一件ある。`retained-roots`は比較対象`ra/rb/rc`だけを返しparent handlesを含め
ない。`provenance-counts`は実`RootParent` rowsをRootごとに数える。"

All three sub-gaps close: the parents are named, `rc`'s parent (previously never mentioned at all) exists, the
`retained-roots = 3` scoping rule is stated rather than assumed, and `provenance-counts` is defined as a count
over actual `RootParent` rows — satisfying F-E27b's "counted rows, not annotation" and giving
`e27-negative-state-collapse-provenance` a concrete row set to destroy. `parent_row_count = 1` per Root now
derives. The parents are `e27-*` prefixed, consistent with the F-A7 rule.

#### F-A5 — RESOLVED. 24 of 24 relations declare a sort key.

The six that lacked one all have one: E26 `layout-difference` → `sort=comparison`; E28 `collision-diagnostics`
→ `sort=object_id`; E29 `final-current` → `sort=trace`; E29 `transition-counts` → `sort=trace`; E30
`layout-difference` → `sort=comparison`; E30 `diagnostics` → `sort=case_id,member_kind,occurrence_id,id,value`.
The two live cases — `final-current` and `transition-counts`, whose two-row order was previously only
incidentally LC_ALL=C — are now keyed on `trace`, so they no longer depend on the insertion order PLAN l.79
forbids promoting to semantics. All 24 files re-verified sorted.

#### F-A6 — RESOLVED, and verified mechanically rather than by eye.

Every relation now carries an explicit column list, with integer columns identified as a class
(`count`/`*_count`/`step`/`ordinal`; all others text). Declared arity checked against each file's actual field
count:

```text
E25 normalized-bare 2/2 · retained-occurrences 4/4 · root-inventory 5/5 · preservation-counts 2/2
E26 resolved-facts 5/5 · layout-difference 2/2 · merge-parents 2/2 · active-view 4/4 · resolution-counts 5/5
E27 state-comparison 4/4 · retained-roots 1/1 · provenance-counts 2/2
E28 put-results 4/4 · accepted-objects 2/2 · semantic-comparison 3/3 · collision-diagnostics 4/4
E29 publication-results 6/6 · final-current 3/3 · retained-roots 3/3 · transition-counts 3/3
E30 resolution-results 5/5 · resolved-facts 5/5 · layout-difference 2/2 · diagnostics 6/6
                                                                       -> 24/24 OK, zero mismatches
```

The specific ambiguities the finding named are all resolved: E25's fourth column is `activity`; E28
`semantic-comparison`'s third is `semantic_difference_count` (which is what made F-A2 fixable); E28
`collision-diagnostics` is `object_id,retained_representation,presented_representation,result`, and the committed
row `object-a encoding-v1 encoding-v2 id-representation-mismatch` correctly places the retained v1 before the
presented v2; E30 `resolution-results` columns 3–5 are `required_count,present_count,missing_count`. **E29
`publication-results` column 4 is declared `new_root`** — the sharpest instance the finding raised, now settled
in the direction the trace requires.

*Adversarial re-check of the Result-envelope restriction under the new names.* The schema list renames the
envelope projections relative to R1.1's `Result(case_id, operation, status, actual_root, detail_kind,
detail_key)`: E28 uses `result`/`detail_key`, E29 uses `result`/`detail_root`. `detail_key` now appears in
exactly one of the 24 relations (E28 `put-results`), where it holds object IDs or `-` — inside l.30's permitted
set. E29's Root-valued column is now `detail_root`, which is **narrower** than a generic `detail_key` and can
only hold a Root ID. E30 continues to name its member through typed `Diagnostic` columns. So l.30's rule —
`detail_key` may hold only an opaque object ID, occurrence ID, or Root ID, and a bare `(id,value)` tuple is
never scalar-encoded — **still holds across all 24 files, and the naming drift tightens it rather than loosening
it.** No bare tuple is encoded into any scalar anywhere.

#### F-A7 / F-A8 / F-A9 — all three RESOLVED.

```text
F-A7  "Root prefix ruleはE25=`e25-*`、E26=`e26-*`、E27=`e27-*`、E29=`e29-*`である。
       E30は`case_id`をoutputしRoot labelをoutputしない。"
      -> E25 licensed (it was already compliant in data); E30's absence explained rather than
         left as an apparent omission. E27's new pa/pb/pc parents conform.

F-A8  "E28のsame／mismatch result分類はfixture labelsへのfinite conformance demonstrationである。
       判定力は二negative controlsと、拒否されたstep 3後も`object-a/encoding-v1`が保持される
       `accepted-objects` relationに置く。"
      -> E28 is now classified, and its weight is placed on exactly the two things this review
         identified as load-bearing, including the accepted-objects cross-check.

F-A9  "11 negative controlsは全てglobal gateに従い、valid SQLのinner status 1と
       `not ok <negative-identity> (output mismatch)`という固有markerを要求する。
       初回E25 markerはこの共通templateの例であり特別扱いではない."
      -> the template is stated once and E25's verbatim marker is explained as an instance of it,
         which is the second of the two repair options the finding offered. Body l.80's E25 marker
         conforms to the template.
```

### Non-blocking observations for fixture authoring

New, minor, outside F-A1–F-A10, and none of them gates. Recorded so they are not lost.

1. **R1.9's "layoutごとのphysical IDs／row counts" required-evidence bullet has no expected relation.**
   Correction 1 now *states* that `normalized` and `packed` do not share storage IDs and that packed interposes
   `pack-a` with three ordinals, but none of E30's four relations *observes* the physical difference — a reader
   cannot confirm from the outputs that the two layouts are physically distinct rather than the same table read
   twice. This is the E30 analogue of F-A3, but far weaker and not gating, because the Acceptance already
   assigns the layout equality **zero** observable weight (l.26; R1.9: "observable weightはinventory counts、
   missing-member、partial-complete negativeに置く"). An unobserved physical distinctness cannot inflate a claim
   nobody is making. At fixture authoring, either add a per-layout physical row/ID count column or record that
   this R1.9 bullet is intentionally discharged by fixture text rather than by a relation. The same reasoning
   applies to E26's full/delta physical distinctness.
2. **E30 `diagnostics`'s sort key omits `code` (column 2)**, so it is not a left-prefix of the column list. With
   the relation pinned at exactly one row (R1.9: "diagnostic rows: exactly 1") this cannot bite in this batch,
   but two diagnostics differing only in `code` would order non-deterministically. Cheap to close by appending
   `code` to the key.
3. **E25 and E26 worklogs carry no Correction 2**, while E27–E30 do. Correct in substance — no E25/E26
   derivation, value, or fixture changed — but the global schema pinning did touch their relations (E25 gained
   the `activity` column name; E26 `layout-difference` gained a sort key). That change is recorded at batch
   level in Acceptance Correction 1 and the TDD ledger entry, which is the right home for a global fix; noted
   only so the asymmetry is not later read as an omission.
4. **The Acceptance body and Correction 1 now disagree on E29 `retained-roots`' arity** (two columns at l.239,
   three in the Correction). This is the intended append-only supersede and the preamble says so, but it is the
   one place a fixture author reading top-down could implement the stale shape. A one-line pointer at l.237
   would be belt-and-braces; it is not required, since the Correction's Review consequence names the file.

### Ledger and worklog accuracy

The TDD entry at 23:55 records the review's `CHANGES_REQUIRED` marker, names all ten findings and what each was,
states that all were adopted into Correction 1, and declares the one corrected expected file with counts
unchanged — an accurate account of an adverse review, with the failure recorded rather than smoothed. All four
touched worklogs append `Correction 2` beneath their retained predictions and correctly distinguish the two
kinds of repair: E27's and E30's say "expected値は変わらないが、fixture fittingの余地を除いた" / "expected値は
変わらない" (the fixture was pinned to the number), while E29's records the actual data change ("retained-roots
を実際にresolveしたfact count付き三列へ訂正し…relation数は4のままである"). That distinction is the honest one
and it is drawn correctly in each case. No worklog claims execution; none exists.

### Re-evaluation verdict

**All ten findings resolved.** Both blocking findings are closed in the only way that closes them — by pinning
the fact sets and the measures so the two disputed integers are *derived* rather than *asserted*: E27's
`ra/rc = 1` now follows from a three-fact `rc` extending a two-fact `ra` under a declared bidirectional
`EXCEPT`, and E28's `object-a/object-c = 1` now follows from named `S` and `T` under the same declared measure.
Neither committed value changed, which was the expected outcome — the defect was never that the numbers were
wrong, only that they could not be checked, and now they can. The fixture-fitting loophole that let a
not-yet-written fixture be chosen to produce a committed number is closed in both experiments.

The two HIGH findings are closed substantively rather than nominally: E29's loser retention is now observed at
fact granularity by a counted relation that returns `r0=1, ra=2, rb=2` regardless of winner, preserving 24
additions and 178 total; and E29's and E30's fixtures now carry every premise their expected rows depend on, so
all 8 publication rows and E30's `3/2/1` re-derive from the Acceptance alone without borrowing the PLAN's
answer-bearing trace block. All 24 relations declare both a column list and a sort key, every declared arity
matches its file, and the three optional findings are taken in the forms proposed.

The commit is also procedurally clean: append-only across the Acceptance, the TDD ledger, and all four
worklogs; the only deletions in the entire commit are the six replaced rows of the single expected file the
Correction names; the superseded oracle survives in the body verbatim; and no fixture, source, manifest,
evaluator, or self-test has been brought forward ahead of the gate — re-verified against the tracked tree, not
assumed. The counts are unchanged and recount correctly: 4/5/3/4/4/4 = 24 files, 24 planned additions,
154 + 24 = 178, 11 negative identities across 6 outer scripts, with 154 verified against EXIT-AUDIT-E19-E24
l.18.

Every expected relation in the batch now hand-derives from the Acceptance's fixture text, E26's two layouts
still derive independently of each other, and no relation's value is fixed by anything other than the fixture
that precedes it. The four observations above belong to fixture authoring, not to the oracle's validity.

The original verdict on commit `9652214d` stands unchanged as recorded above:
`ACCEPTANCE_EXPECTED_REVIEW_CHANGES_REQUIRED_E25_E30`. This section records that the changes were made.

**The E25–E30 fixture, source, manifest, evaluators, and self-tests may now be authored against this oracle.**

ACCEPTANCE_EXPECTED_REVIEW_ACCEPTED_E25_E30
