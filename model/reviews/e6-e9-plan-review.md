---
Type: REVIEW
Updated: 2026-07-16T02:03:20+09:00
Status: draft
Tags: licium, model, experiment, review, plan, e6, e7, e8, e9, read-only
Description: PLAN-E6-E9.mdの実装前独立plan review。初回の8指摘と条件付き妥当判定、および修正版の再評価をappend-onlyで記録するauthoritative review record。
---

# E6–E9 Plan Review (Independent)

## Review Record Metadata

- Reviewer role: independent Review role per `PLAN-E6-E9.md` Collaboration Protocol.
- Reviewer: Claude Opus 4.8 (1M context), model id `claude-opus-4-8[1m]`.
- Mode: read-only plan review (Staged Workflow step 2 / step 4). No fixture created or executed. No file other than this one modified.
- This file, not terminal or herdr pane output, is the authoritative record of the review.

### Reviewed working-copy identity (jj, unchanged by this review)

Observed with `jj status` / `jj diff --stat` at review time:

```text
Working copy  (@) : lnzvxmnw 6c0b70a1 (no description set)
Parent commit (@-): utxkkqnv d093aa93 main main@origin | Add E1–E5 acceptance contract, results ledger, and independent verification

Working copy changes:
A model/PLAN-E6-E9.md
M model/README.md

model/PLAN-E6-E9.md | 630 insertions
model/README.md     |   7 insertions
```

The re-evaluated plan is `model/PLAN-E6-E9.md` as present in working copy `@ = lnzvxmnw 6c0b70a1`
(frontmatter `Updated: 2026-07-16T02:00:00+09:00`, 630 lines, uncommitted). Creating this review
file adds `model/reviews/e6-e9-plan-review.md` to the same working copy and does not alter
`PLAN-E6-E9.md`, `README.md`, or any other path. No stage/commit/push performed.

---

## Section 1 — Initial Plan Review (2026-07-16T02:00, against the pre-revision draft)

The initial review evaluated the earlier draft of `PLAN-E6-E9.md` (before the `Review-driven
Revision Record` entries and the SAME-SOURCE / status-derivation additions). It found the plan
inherits the accepted E1–E5 methodology (method-class discipline, expected-output authorship,
"inner status 1 + specific marker" negative-control rule) and is feasible within the
`sqlite3` + POSIX `sh`/`sed`/`awk` boundary, but raised 8 findings. Issue format:
`E<n> / severity / affected claim` → missing counterexample or observation → smallest correction.

1. **E9 / high / "explicit status + diagnostics distinguishes complete/partial/invalid" (Required RED/GREEN).**
   Missing observation: nothing forced `status` to be *computed* from E3 traversal-completeness and
   E8 Profile-resolution signals; if the evaluator echoes a hand-authored status/label column, GREEN
   is circular (prints a label rather than deriving completeness) — the Q9/Q2 risk the plan claims
   to prevent, uncaught by the Expected-output Authorship rule.
   Smallest correction: require `status`/completeness be evaluator-derived from E3/E8 signals, not read
   from a fixture status column, and require the negative control to break that derivation.

2. **E6 / high / Required RED/GREEN for independent retraction (cross-source only).**
   Missing required counterexample: the same-source, same-pair, assert-twice-retract-one case — the
   only case that separates operation/occurrence identity from the weaker source-count mechanism, and
   E6's own Question — was a fixture + prediction but not a required observation. E6 could be
   "accepted" while demonstrating only the easy cross-source case.
   Smallest correction: add a Required RED/GREEN for the same-source double-assertion (RED:
   source-count model cannot independently retract one; GREEN: operation-target model retracts exactly one).

3. **E7 / medium / SEPARATION "current View equality = true" for history-a vs history-b.**
   Counterexample: equality holds only under a Set-collapse rule; under E1's undecided
   occurrence/multiplicity branch (which E6 re-opens), history-b (assert→retract→assert) need not
   equal history-a — E7 presupposes the branch under study.
   Smallest correction: state the SEPARATION uses a declared Set-collapse rule and does not generalize
   to the occurrence/multiplicity branch; make it an explicit fixture parameter.

4. **E8 / medium / Required RED covers only version-drift (identity-only/latest → v2).**
   Missing required observation: label-stable / content-changed substitution (a Profile swapped under
   a pinned version) — the more dangerous silent swap — had a fixture + prediction but no required
   RED/GREEN or negative control.
   Smallest correction: add a required Comparison (fixed outputs) showing identity+version cannot detect
   content substitution while content-identity can, or fold it into the negative control.

5. **E-ALL (E6 & E7) / medium / "Falsifiable behavioral test" label on entailed reconstructions.**
   Observation: E6's one-sided-retraction GREEN and E7's checkpoint-fold GREEN are entailed by
   construction; falsifiable teeth live only in the negative controls. Consistent with accepted E3/E4
   precedent, so no relabel needed, but E6/E7 lacked the explicit note E3 carried.
   Smallest correction: add one sentence per Method Class stating the reconstruction is a Demonstration
   and the negative control provides falsifiability.

6. **E9 / low / Dependency Order routes E3 to E9 only via E8.**
   Missing observation: E9's partial class derives directly from E3 (dangling/cutoff), independent of
   Profile/E8; the partial-completeness lineage was mis-attributed to the Profile path.
   Smallest correction: add a direct `E3 → E9` edge distinct from the `E8 → E9` invalid path.

7. **E7 / low / Exit-Gate "snapshot reference equality" vs deferred "snapshot identity".**
   Overclaim risk: reads as deciding snapshot identity while Carry-forward defers snapshot
   identity/freshness/concurrency.
   Smallest correction: clarify E7 compares fixture checkpoint-label references (metadata equality),
   not snapshot-identity semantics.

8. **E-ALL / low / "新しい判定はここより上に追記" marker convention for RESULTS-E6-E9.md.**
   Observation: this exact convention already forced a "Ledger placement correction" in E1–E5
   RESULTS.md with two writers.
   Smallest correction: specify strictly chronological append (newest at bottom, no insert-above
   marker); reviewer countersign always a separate timestamped entry after the implementation verdict.

Feasibility (Q10): no tool-boundary violation; all four experiments expressible in `sqlite3` + POSIX
`sh`/`sed`/`awk`. The E9 finding is a methodology constraint, not a feasibility blocker.

### Initial verdict

**条件付き妥当.** Blocking conditions (条件付き妥当 → 妥当), resolve these two only:

- **§E9** — require `status`/completeness to be evaluator-computed from E3/E8 signals (not a
  fixture-declared column), with the negative control breaking that derivation.
- **§E6** — add a Required RED/GREEN for the same-source double-assertion independent-retraction case.

Findings 3–8 dispositionable in `Review-driven Revision Record` without blocking Acceptance authoring.

---

## Section 2 — Re-evaluation (2026-07-16T02:03, against @ = lnzvxmnw 6c0b70a1)

Independent verification of how each finding was dispositioned in the current `PLAN-E6-E9.md`. The
plan's own `Review-driven Revision Record` (2026-07-16T02:00 entry) records all 8 as 採用 (accepted);
below I confirm each against the actual body text rather than trusting that record.

| # | Finding | Recorded disposition | Independent verification | Verdict |
|---|---------|----------------------|--------------------------|---------|
| 1 | E9/high status derivation | 採用 | §E9 Fixtures: "`status.tsv`はfixtureへ事前に記入したstatus列を読み出してはならない … E3のdangling/cutoff signalとE8のProfile resolution signalからevaluatorが導出する … 正解labelそのものはevaluatorへの入力にしない." Negative control rewritten to "status導出を壊し partial fixtureをcompleteとする." Completion Evidence: "statusが … E3/E8 evaluation signalから導出される." | RESOLVED |
| 2 | E6/high same-source | 採用 | §E6 Required RED/GREEN adds `SAME-SOURCE RED` (source-count model cannot express which of two same-source assertions was retracted) and `SAME-SOURCE GREEN` (operation-target model leaves exactly one active). | RESOLVED |
| 3 | E7/medium Set-collapse | 採用 | §E7 Fixtures: "current View equality比較には fixture parameterとして`Set-collapse`を明示 … Licium一般のView equalityへ拡張しない." SEPARATION now "明示したSet-collapse下では … occurrence/multiplicity branchでは別判定として残す." | RESOLVED |
| 4 | E8/medium content substitution | 採用 | §E8 Required RED/GREEN adds `CONTENT-SUBSTITUTION COMPARISON` with fixed output; Completion Evidence adds "pinned identity/version下のcontent substitutionをrequired Comparisonとして再現できる." | RESOLVED |
| 5 | E6/E7 method-class note | 採用 | §E6 and §E7 Method Class each add the explicit sentence that the reconstruction GREEN is a constructive demonstration and falsifiability lives in the negative control. | RESOLVED |
| 6 | E9/low dependency edge | 採用 | Dependency Order adds `E3 dangling and cutoff signals ──> E9 partial completeness`, distinct from the E8/invalid path. | RESOLVED |
| 7 | E7/low snapshot reference | 採用 | §E7 Completion Evidence: "snapshot reference equalityはfixture checkpoint labelというmetadataの比較に限定し、snapshot identity、freshness、backend transaction semanticsを決めない." | RESOLVED |
| 8 | E-ALL/low append order | 採用 | Recording Rule: "`RESULTS-E6-E9.md`は古いentryを移動せず、常に時系列で末尾へappendする。insert-above markerは置かない。reviewer countersignは … 独立したtimestamp entryにする." | RESOLVED |

Both blocking conditions (findings 1 and 2) are resolved in the body, not merely acknowledged. The
six non-blocking findings are also fixed in the body rather than deferred. The revision additionally
introduced a durable review-record mechanism (Artifact Layout `reviews/`, Collaboration Protocol
review-record requirement, second Revision Record entry on review transport) — beyond the findings and
consistent with finding 8's intent; no objection.

### Residual notes (low, non-blocking — for the Acceptance contract, not the plan)

These do not reopen a finding; they are precision items to pin when `ACCEPTANCE-E6-E9.md` and fixtures
are authored.

- **E6 / low / SAME-SOURCE RED disjunctive phrasing** ("両方を消すか、どちらを消したか表現できない").
  Missing observation: a fixed expected output cannot assert a disjunction; the source-count model must
  show one concrete behavior.
  Smallest correction: in the Acceptance contract, pin the single observable (e.g., aggregate
  active-count 2→0 on a one-assertion retract, or 2→1 with no occurrence discriminator) as the RED
  expected TSV.

- **E9 / low / Exit Gate does not restate the derived-status requirement.**
  Missing observation: Exit Gate line for E9 names only "partial-as-complete negative controlが失敗する";
  the derive-not-declare rule lives in §E9 body + Completion Evidence, enforced transitively via the
  negative control. A reviewer reading only the Exit Gate could accept a declared-status implementation.
  Smallest correction: add "statusはE3/E8 signalから導出" to the E9 Exit Gate line, or carry it verbatim
  into `ACCEPTANCE-E6-E9.md` required observations.

### Re-evaluation verdict

**妥当.** All 8 findings, including both blocking conditions, are resolved in the current
`PLAN-E6-E9.md` (@ = lnzvxmnw 6c0b70a1). The plan is judged sound for proceeding to
`ACCEPTANCE-E6-E9.md` authoring (Staged Workflow step 5) before any fixture is implemented.

Smallest condition that would drop the verdict back to 条件付き妥当: if the E9 status-derivation
requirement (finding 1) fails to carry from the plan body into `ACCEPTANCE-E6-E9.md` and the fixtures —
i.e., if `status` is implemented as a declared label rather than derived from E3/E8 evaluation signals —
the E9 completeness distinction becomes circular again and the verdict must revert. The two residual
low notes above are recommendations only and do not, by themselves, change the verdict.

---

## References

- [Cheap Semantic Experiments E6–E9](../PLAN-E6-E9.md)
- [E1–E5 Plan](../PLAN.md)
- [E1–E5 Acceptance Contract](../ACCEPTANCE.md)
- [E1–E5 Results Ledger](../RESULTS.md)
- [E1–E5 Exit Audit](../EXIT-AUDIT.md)
