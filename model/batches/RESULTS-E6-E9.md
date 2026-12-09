---
Type: RESULTS
Updated: 2026-07-16T02:28:00+09:00
Status: draft
Tags: licium, model, experiment, results, ledger, e6, e7, e8, e9
Description: E6–E9 Acceptance契約に対するimplementation verdictとindependent reviewer countersignを時系列で末尾へ積むappend-only ledger。
---

# E6–E9 Acceptance Results Ledger

## Recording Rule

Entryは時系列で末尾へappendする。insert-above markerは置かず、過去entryを移動または削除しない。implementation verdictを先に置き、reviewer countersignは後続の独立timestamp entryとする。

## 2026-07-16T02:28:00+09:00 — Implementation-side provisional verdict

### Mechanical observations

```text
E1–E9 main runner: 101 evaluations passed, status 0
E1–E5 retained: 64 evaluations
E6: 9 evaluations
E7: 6 evaluations
E8: 8 evaluations
E9: 14 evaluations
Legacy verify: 3 cases passed, status 0
```

Negative controls:

```text
E6 e6-negative-pair-wide                 inner status 1, fixed marker, outer 0
E7 e7-negative-current-for-historical    inner status 1, fixed marker, outer 0
E8 e8-negative-silent-fallback           inner status 1, fixed marker, outer 0
E9 e9-negative-partial-as-complete       inner status 1, fixed marker, outer 0
```

### E6 / accepted-provisional / independent retraction capacity

Observation: cross-source pair-wide output is empty while operation-target retains `x:y` and `op-2`. Same-source count is `1` for both models; count-only occurrence is empty and operation-target occurrence is `assert-2`. Correction 1, not the superseded `2 -> 0`, is implemented.

Judgment: the supplied fixtures satisfy E6 required observations without selecting operation identity as Core.

### E7 / accepted-provisional / operation, View, and checkpoint separation

Observation: c0–c5 pair Views and active assertions match predictions; Set-collapse View equality is true while history equality is false; checkpoint-label equality is separate. Current-for-c4 negative control fails.

Judgment: the fixture supports replay under explicit order only. Snapshot identity and architecture remain undecided.

### E8 / accepted-provisional / Profile-version replay

Observation: v1 and latest v2 differ in reachability/selection; recorded v1 replays; same-label content substitution is invisible label-only and visible content-aware; missing/conflict fallback fails red.

Judgment: replay needs more than source snapshot plus mutable identity, but the representation/trust mechanism remains undecided.

### E9 / accepted-provisional / result completeness distinction

Observation: three selected outputs are byte-identical. Status is derived from E3/E8-style signals with no fixture status label; diagnostics/status distinguish complete, partial, invalid. Sentinel is absent from every output relation. Partial-as-complete fails red.

Judgment: selected pairs alone lose evaluation state. No envelope shape or status vocabulary is adopted.

### Provisional batch verdict

Implementation-side verdict is `accepted-provisional` for E6–E9 under the narrow fixtures and Acceptance contract including Correction 1. Final batch acceptance awaits independent reviewer execution/countersign and Exit Audit.

Evidence:

- [E6 Worklog](worklogs/e6-independent-retraction.md)
- [E7 Worklog](worklogs/e7-operation-view-snapshot.md)
- [E8 Worklog](worklogs/e8-profile-version-replay.md)
- [E9 Worklog](worklogs/e9-result-envelope.md)
- [Independent pre-execution predictions](reviews/e6-e9-expected-output-review.md)

## Correction — 2026-07-16T02:29:00+09:00 — E9 comparison case labels

The provisional E9 entry stated that no fixture status label existed. That was accurate for the three single-case sources but not for the initial `source-all.sql`, whose `case_id` values were `complete`、`invalid`、`partial`. Although status SQL derived from signals and did not consume `case_id`, the input still carried declared class names and failed the stronger structural acceptance reading.

The source-all case identifiers and all shape expected files are corrected to opaque `case-a`、`case-b`、`case-c`. The pre-correction 101-pass run remains historical and does not establish E9 acceptance. A new full run and structural scan are required before independent review.

## References

- [E6–E9 Acceptance Contract](ACCEPTANCE-E6-E9.md)
- [Independent expected-output review](reviews/e6-e9-expected-output-review.md)

## 2026-07-16T02:30:00+09:00 — Corrected implementation snapshot

The opaque E9 case-ID correction was applied and independently rerun by the implementation role.

```text
E1–E9: 101 evaluations passed, status 0
E1–E5 subset: 64 manifest evaluations retained
Legacy: 3 cases passed, status 0
E6–E9 negative controls: 4 outer tests passed; each required inner status 1 + fixed marker
E9 declared-class scan: none in source SQL
E9 Selection Exclusion scan: sentinel absent from all expected outputs
Tool/rowid boundary scan: clean
CS-MD new ledger/worklogs: 0 MUST errors
```

Implementation-side verdict returns to `accepted-provisional` after correction. Final acceptance still awaits reviewer countersign and Exit Audit.

## 2026-07-16T02:35:02+09:00 — Independent reviewer countersign (Claude Opus 4.8, Staged Workflow step 9)

Reviewer: Claude Opus 4.8, acting as the fresh independent reviewer under PLAN-E6-E9 §Staged Workflow
step 9 and ACCEPTANCE-E6-E9 §Independent Reviewer Countersign Commands. Working-copy state: E6–E9
artifacts untracked (`git status` shows only `??` entries); no fixture/PLAN/Acceptance/worklog/review
file modified, staged, committed, or pushed. This entry is the only mutation. Terminal output below is
support; this ledger entry is the authoritative record.

### Commands run from a fresh process and observed statuses

```text
sh model/run-experiments.sh                          -> 101 evaluations passed, EXIT 0
sh model/verify.sh                                   -> 3 cases passed, EXIT 0
sh model/self-test-e6-independent-retraction.sh      -> ok ...negative-control, EXIT 0
sh model/self-test-e7-snapshot-replay.sh             -> ok ...negative-control, EXIT 0
sh model/self-test-e8-profile-replay.sh              -> ok ...negative-control, EXIT 0
sh model/self-test-e9-result-envelope.sh             -> ok ...negative-control, EXIT 0
```

Each self-test was inspected (not merely trusted): all four require inner `run-experiments.sh` exit `1`
AND grep the E-specific marker (`e6-negative-pair-wide`, `e7-negative-current-for-historical`,
`e8-negative-silent-fallback`, `e9-negative-partial-as-complete`) before printing `ok`. Observed inner
diffs firing: E6 operation-view `x\ty` → `∅`; E7 `c4 unavailable history-not-recorded` → `c4 x y`; E8
`request-missing missing-profile` → `target sensitive-value`; E9 `partial` → `complete`. No self-test
passes on arbitrary failure.

### Independent manifest row count (awk, non-comment non-blank rows)

```text
e1 5  e2 7  e3 9  e4 15  e5 28   -> E1–E5 = 64 (retained, no regression)
e6 9  e7 6  e8 8  e9 14          -> E6–E9 = 37
TOTAL = 101  (matches main runner)
```

E1–E5 self-tests independently re-run green: `self-test-runner.sh`, `self-test-selection-exclusion.sh`
(E4 narrow invariant), `self-test-determinism.sh`.

### Structural conditions inspected directly (not trusted)

- **E6**: `same_source_count_events(id,value,source_id,delta)` carries no seq/occurrence/order column;
  the two `+1` rows are symmetric with one `-1`, so `SUM(delta)=1`. `evaluate-same-count-only` →
  `x y source-a 1`; `evaluate-same-count-occurrence` is `SELECT ... WHERE 0` → `∅` (faithful, no
  fabricated assert-id). Operation-target occurrence → `assert-2`. Implements Correction 1
  (`count=1` vs empty occurrence), not the superseded `2 → 0`.
- **E7**: negative control targets **c4**, a discriminating checkpoint — correct historical view at c4 is
  empty, so returning current `x|y` diverges and the marker fires. Main RED emits explicit
  `c1 unavailable history-not-recorded`, never silently relabels current. Checkpoint-active
  (c1=op-1, c2=op-1/op-2, c3=op-2, c5=op-5), history-equality=`false`, view-equality=`true` match.
- **E8**: latest = `MAX(version)` = `v2`; recorded-v1 reaches `target` (`target|sensitive-value`
  selected), identity-only/latest does not (`start,middle` only; latest-selected `∅`) — RED confirmed.
  Content-substitution: label-only invariant (`profile/example v1` twice), content-aware differs
  (`content-v1/Ref` vs `content-v2/Literal`). Matches pre-execution review predictions.
- **E9**: no declared `status`/`complete|partial|invalid` label in any source SQL (grep clean);
  `evaluate-status` derives solely from `traversal_signals`(dangling,cutoff) and
  `profile_signals`(resolved,conflict), consuming no `case_id`. All three fixtures' `selected.tsv` are
  byte-identical (identical md5) — selected-only RED. Sentinel `sentinel:unselected` present 6× in
  sources, absent from every expected output TSV (E4 exclusion regression holds). All five shapes carry
  explicit `ORDER BY`.

### Forbidden-tool / rowid boundary

`rowid` as semantic identity: none. Forbidden interpreters (perl/python/ruby/node/cargo/rustc) as
execution means: none — the only regex hit was the fixture value `missing/node` (a data string matching
`\bnode\b`), not a tool invocation. `LC_ALL=C` and explicit `ORDER BY` are used throughout.

### Expected-TSV vs pre-execution review (≥1 per E)

Directly compared against `reviews/e6-e9-expected-output-review.md`: E6 cross RED `∅` and
`same-source-active-occurrence` (`assert-2` vs count-only `∅`, count=`1` both models); E7 c-checkpoint
active-assertion set and `history-equal=false`; E8 identity-only/latest reaches only `start,middle` and
label-only invariance; E9 selected-only byte-identity plus derived `partial`. All agree with the durable
pre-execution predictions; no reverse-derivation (circularity) signal found.

### Deviation / unverified scope

- **Deviation (low)**: the four E6–E9 worklogs carry `Status: active`, not the `Status: archived`
  terminal snapshot named in PLAN §Worklog Requirements. They do separate prediction / execution /
  supported / unsupported, satisfying Acceptance req 5. Consistent with an `accepted-provisional`,
  pre–Exit-Audit state, but `archived` is not yet set. Recorded, not fixed (append-only).
- **Unverified scope**: did not perform verbatim audit of every one of the 101 expected TSVs (per
  Acceptance, ≥1 per E checked). `EXIT-AUDIT-E6-E9.md` does not yet exist (Exit gate 13 is downstream of
  this countersign and out of scope here). Environment: single WSL2 host, one sqlite3 build; no
  cross-platform/locale replay.

### Verdict

**ACCEPTED.** From a fresh process, all six countersign commands reproduce with the statuses the
implementation ledger claims (main runner 101/EXIT 0; verify 3/EXIT 0; four negative controls green via
inner status `1` + fixed marker). Manifest counts (E1–E5=64 retained; E6=9/E7=6/E8=8/E9=14) and every
inspected structural condition — E6 count=1-vs-empty-occurrence, E7 discriminating-c4 negative control,
E8 latest/recorded/content-substitution, E9 derive-not-declare status with sentinel-free sorted shapes,
and the rowid/forbidden-tool boundary — hold under direct inspection and agree with the durable
pre-execution predictions. Acceptance of the E6–E9 cheap-experiment batch on its narrow fixtures is
countersigned; this is not approval of Licium Core, Rust, schema, protocol, or publication. The single
low deviation (worklog `Status: active` vs `archived`) and the pending `EXIT-AUDIT-E6-E9.md` are left for
the implementation role / Exit Gate, not blockers to this countersign.
