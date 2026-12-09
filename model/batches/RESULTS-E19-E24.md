---
Type: RESULT
Updated: 2026-07-16T14:30:00+09:00
Status: active
Tags: licium, model, e19, e20, e21, e22, e23, e24, repository
Description: E19–E24 distributed attribute repository experimentsの実測、限界、回帰、reviewをappend-onlyで保存する。
---

# E19–E24 Results

## Outcome

22 relationsは事前固定expectedを変更せずgreenになり、main runnerは132から154 evaluationsへ増えた。8 negative identitiesを6 outer scriptsがexact mismatchとして検出した。

## Per-experiment observations

- E19: 同一delivery replayをnormalizeしながら、同値bytesの二occurrencesを保持できた。bytes-only collapseは一occurrenceを失った。
- E20: 有限15 pathsは同じnormalized setへfoldし、二occurrencesと一targeted retractを保持した。bytes-only mergeは独立`occ-b`を消した。初版path sourceが全ABC順だった誤りを記録し、実permutationへ訂正した。
- E21: retract-firstでもpending targeted retractを保持し、duplicate receiptを一targetへnormalizeした。pair-wideとadd-before-retract-onlyの二誤りを別々に検出した。
- E22: 矛盾attributeをrepositoryに両方保持し、opaque authority mappingを読むViewだけが選択した。storage LWWとValue bytes selectionを検出した。
- E23: shared opaque `rm`を受信した六observationsでfrontierは一Rootへreduceした。初版negativeのdomain不足を記録し、ancestor accumulationだけで失敗するcontrolへ訂正した。
- E24: repository unionは二ownersを保持し、external unique-scope Viewはconflictを診断してsafe ownerを返さなかった。arbitrary `MIN(id)`を検出した。

## Supported

この有限modelは、repository kernelをbyte-pair Setより少し豊かなimmutable recordsとして表し、delivery／occurrence identity、targeted retraction、Root ancestry、View constraintsを分離できることを支持する。多くのattribute conflictはrepository conflictではなくView inputとして保持できる。

## Not supported

CRDT一般、leaderless master-master、partition下のavailability、content-derived Root、independent merge Root agreement、unbounded convergence、tag minting、canonical encoding、performance、GC／retention、external uniqueness protocolは証明していない。全0 algebra pathsとshared-root convergenceにはtrue-by-constructionの部分がある。

## Regression snapshot

```text
main runner: 154 evaluations passed
legacy: 3 cases passed
pre-E19 standalone self-tests: 14 passed
new outer self-tests: 6 passed
new negative identities: 8 detected
state-contract suite: 4 checks passed
targeted E19-E24 suite: 6 targeted tests passed
ORDER BY: all E19-E24 evaluators
semantic rowid: absent
sh -n: clean
git diff --check: clean
```

## Independent review

Fresh Opus final countersignは未実施。この行は削除せず、review結果を末尾へ追記する。

## References

- [Plan](PLAN-E19-E24.md)
- [Acceptance](ACCEPTANCE-E19-E24.md)
- [TDD Ledger](TDD-E19-E24.md)
- [Acceptance Review](reviews/e19-e24-acceptance-review.md)
- [Japanese design result](../docs/distributed-repository-experiments-e19-e24.ja.md)
- [English design result](../docs/distributed-repository-experiments-e19-e24.en.md)

## Independent final countersign — 2026-07-16T09:24:43+09:00 — fresh Opus process

Scope: independent audit of the E19–E24 batch at commit `9e0a7a3f` and ancestors, as the
final countersign required by `ACCEPTANCE-E19-E24.md`. This section is appended only; no
prior text, caveat, or the "未実施" line above was removed or rewritten. No other file was
edited and nothing was committed.

### Suites actually re-run (not merely read)

```text
main runner (model/run-experiments.sh):        154 evaluations passed
legacy (model/verify.sh):                       3 cases passed (human, nhi, relation)
state-contract (run-state-contract-tests.sh):   4 checks passed
distributed suite (run-distributed-repository): 6 targeted tests + 8 negative identities passed
pre-E19 standalone self-tests:                  14 / 14 passed
manifest additions:                             22 rows (E19 4, E20 4, E21 4, E22 3, E23 3, E24 4); 132 + 22 = 154
```

The 14 pre-E19 standalone scripts (E1–E15's 13 + `self-test-e18-atomic-publication.sh`) were
run individually and are distinct from the 6 new outer scripts. As the Acceptance discloses,
the E18 self-test is executed both here and inside the state-contract suite; that is an
execution-count overlap, not a unique-script inflation. Confirmed, not a defect.

### Negative mechanism inspection

Each of the 8 negative identities is a syntactically valid, executable SQL evaluator that runs
to completion against the **real** source and the **real** pre-fixed expected TSV, and fails on
a genuine output mismatch — not a missing file and not a SQL error. Independently confirmed
each self-test fixture exits inner status **1** (output mismatch), and that a deliberately
missing source yields status **2**, so the harness distinguishes the two and no control can
pass by referencing an absent fixture:

```text
e19-negative-bytes-only-collapse       status 1  (GROUP BY id,value collapses occ-b; 1 row vs 2)
e20-negative-bytes-only-merge          status 1  (retract keyed on id,value erases byte-equal occ-b; empty vs occ-b)
e21-negative-pair-wide-retract         status 1  (retract keyed on id,value also kills occ-new; empty vs occ-new)
e21-negative-add-must-precede-retract  status 1  (r.seq>a.seq drops pending tombstone; retract-first keeps occ-old active)
e22-negative-storage-lww               status 1  (MAX(occurrence_id) drops one association; 1 row vs 2)
e22-negative-value-keyed-selection     status 1  (instr(value,profile) ignores authority mapping; empty vs 2)
e23-negative-naive-head-append         status 1  (no ancestor reduction; ra/rb/rm all returned vs rm)
e24-negative-arbitrary-owner           status 1  (MIN(id) without HAVING COUNT=1 invents an owner; id-a vs empty)
```

8 identities across 6 outer scripts (E21 and E22 scripts each check two inner mismatches),
matching Correction 1's C1.4 recount. The 6 wrapper scripts require both the exact marker and
inner status 1; an arbitrary non-zero would not satisfy them.

### Static gates

```text
ORDER BY:              present in all 22 E19–E24 evaluators and all 8 negative evaluators, including
                       the empty-output evaluate-safe-owner.sql
semantic rowid:        absent from all E19–E24 sources, evaluators, and self-tests
forbidden interpreters: no python/perl/ruby/node/rust/cargo invoked anywhere in the batch
zero-byte safe-owner:  expected-safe-owner.tsv is 0 bytes; evaluator emits no row under conflict (HAVING COUNT=1)
git diff --check:      clean
generated artifacts:   none stray; runner uses TMPDIR temporaries cleaned on trap
```

### Recording discipline and TDD history

- All 22 expected TSVs were added in a single pre-fixture commit `4b5d914` before any
  `source.sql`/`evaluate-*.sql`, satisfying the "expected fixed first" rule.
- The only expected TSV changed after creation is `e22 expected-selected-values.tsv`, changed
  in `10bb684` under the documented Acceptance Correction C1.2 — a review-driven, timestamped
  Correction, not a silent fit-to-actual.
- The E19 RED state was reconstructed from commit `eaa51c9`: with evaluators absent, the runner
  reports inner status **2** ("fixture not found: evaluate-delivery-normalization.sql"), i.e.
  RED fails on the missing evaluator, not on a SQL error or an expected mismatch — matching the
  TDD ledger's recorded prediction/actual. RED→GREEN→negative→REFACTOR commits are individually
  reachable and unsquashed.

### E20 permutation correction (special attention)

Commit `aecaa46f` replaced the original `e20_path_input` inserts, which assigned every ABC path
the identical literal order `A,B,C`, with `upper(substr(path, n, 1))` so each path row now
genuinely carries its own permutation (e.g. `bca` → B,C,A). Because the evaluator is set-based
(`DISTINCT`, join on replica), path order does not change the result, so no expected TSV moved
and `path-mismatches` stays all-zero. The correction fixes fixture *fidelity* — without it the
"6 permutations" label had no representational backing — while keeping outputs honest. The
true-by-construction character of the all-zero paths is openly stated in PLAN and RESULTS.
Judged legitimate.

### E23 negative-scope correction (special attention)

Commit `a15a1395` removed the `observation IN ('a-after-merge','b-after-merge')` restriction
from the naive-head negative evaluator. Before, the control mismatched partly because its domain
was narrower than `expected-frontier-by-observation` (missing the local/replay rows) — a muddy
reason. After, it returns every observation's roots minus `r0`, so `a-local`/`b-local`/replay
rows match expected and the **sole** remaining mismatch is the un-reduced `ra`/`rb` under `rm`
on the merge/replay observations. The negative now fails specifically and only on ancestor
accumulation, exactly its stated target. Judged a legitimate sharpening, not a cover-up.

### Layer boundary and overclaim check

The repository-union layer (E22 `repository-associations`, E24 `merged-associations`) retains
both contradictory associations; the View/enrollment-constraint layer is where resolution or
refusal happens (E22 authority-keyed `selected-values` + ambiguity `diagnostics`; E24
`uniqueness-diagnostics` conflict + empty `safe-owner`). The evaluators enforce this split:
`safe-owner` yields a row only at `COUNT(*)=1`, so union stays valid while single-owner
enrollment is withheld under conflict. E22/E24 evaluators join on opaque `authority` and
opaque `value`/`unique_scope` equality — no `login:`/email/`department` bytes drive selection.
This matches the batch's stated boundary: union does not resolve external uniqueness; a separate
enrollment/constraint layer does.

No overclaim survived inspection. CRDT, leaderless master-master, partition availability,
content-derived/merge-Root agreement, unbounded convergence, canonical encoding, GC/retention,
and external uniqueness protocols are placed in explicit "not proved / not supported" lists in
RESULTS and both bilingual design docs. "Spanner" appears only as a *candidate backend* for the
logical model, immediately qualified and covered by the not-proved list; it is not claimed to
have been exercised. E23's shared-`rm` assumption (both replicas receive the same opaque handle;
independent merge-root creation out of scope) is stated in the Acceptance, PLAN, and docs.

### Non-blocking observations

1. The working copy carries one uncommitted, doc-only change to
   `model/worklogs/e19-e24-completion.md` (adds a "References" section) that pre-exists this
   audit. It touches no fixture, evaluator, expected TSV, or count, and does not affect any
   result. Left untouched per the edit-scope constraint.
2. The E22 `value-keyed` negative is a mild instance — its `instr(value,profile)` never matches
   and so returns empty rather than a crossed-wrong row. It still satisfies inner status 1 +
   marker, and the actual falsifiability guarantee comes from the crossed authority mapping in
   the positive fixture (`profile-one → engineering`), under which any value/label-derived
   selection diverges from expected. Adequate; noted for completeness.

### Verdict

Every Acceptance and PLAN regression gate reproduced independently; all 22 expected relations
re-derive correctly and were fixed before their fixtures; all 8 negative controls fail for the
right reason with the right marker and inner status 1; the two flagged corrections (E20
permutation, E23 negative scope) are honest strengthenings; the repository-union vs
enrollment/constraint layer boundary is correctly drawn; no CRDT/master-master/Spanner/
merge-root-agreement/retention overclaim is present. The batch is fully valid.

FINAL_COUNTERSIGN_ACCEPTED_E19_E24
