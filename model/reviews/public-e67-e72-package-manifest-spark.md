---
Type: REVIEW
Updated: 2026-07-18T15:00:00+09:00
Status: completed
Tags: [publication-manifest, e67-e72, reference-slice, spark]
Description: Seed E67-E72 exact publication package manifest (evidence inventory only; no design/adoption judgment).
---

# Publication Package Manifest (Exact Inventory)

## Scope
- Seed: E67-E72
- Command source: `model/run-reference-slice-tests.sh`
- Required shell entrypoints: `run-reference-slice-tests.sh` + 12 direct test/self-test wrappers.
- Reference implementation closure files are enumerated exactly from already collected closure data; no additional recursive exploration in this pass.

## Reproduction command and ambient dependencies
- Reproduction command:
  - `sh model/run-reference-slice-tests.sh`
- Ambient dependencies:
  - a POSIX shell and ordinary POSIX utilities;
  - `sqlite3`.

The narrower command list from the Spark inventory was not retained as a
public contract. The scripts also use ordinary utilities such as `dirname`,
`sed`, `awk`, and `mktemp`; naming only five observed commands would make the
runtime boundary look smaller than it is.

## File inventory

### 7 evidence documents (seed)
- `docs/end-to-end-reference-execution-slice-e67-e72.en.md`
- `model/PLAN-E67-E72.md`
- `model/ACCEPTANCE-E67-E72.md`
- `model/TDD-E67-E72.md`
- `model/RESULTS-E67-E72.md`
- `model/EXIT-AUDIT-E67-E72.md`
- `model/reviews/e67-e72-final-review.md`

### Entrypoint
- `model/run-reference-slice-tests.sh`

### Test/self-test wrappers (12)
- `model/test-e67-durable-lifecycle.sh`
- `model/test-e68-published-evaluation.sh`
- `model/test-e69-pure-read-view.sh`
- `model/test-e70-observed-effect.sh`
- `model/test-e71-restart-replay.sh`
- `model/test-e72-recovery-explanation.sh`
- `model/self-test-e67-durable-lifecycle.sh`
- `model/self-test-e68-published-evaluation.sh`
- `model/self-test-e69-pure-read-view.sh`
- `model/self-test-e70-observed-effect.sh`
- `model/self-test-e71-restart-replay.sh`
- `model/self-test-e72-recovery-explanation.sh`

### model/reference-slice files used
- `model/reference-slice/seed-e72-mutations.sh`
- `model/reference-slice/query-e70-retry.sh`
- `model/reference-slice/check-e69-writefree.sh`
- `model/reference-slice/process-a-e71.sh`
- `model/reference-slice/process-b-e71.sh`
- `model/reference-slice/prepare-e67.sh`
- `model/reference-slice/prepare-e68.sh`
- `model/reference-slice/prepare-e69.sh`
- `model/reference-slice/run-e67-durable-lifecycle.sh`
- `model/reference-slice/run-e68-published-evaluation.sh`
- `model/reference-slice/run-e69-pure-read-view.sh`
- `model/reference-slice/run-e70-outcomes.sh`
- `model/reference-slice/run-e70-observed-effect.sh`
- `model/reference-slice/run-e70-rollbacks.sh`
- `model/reference-slice/run-e71-restart-replay.sh`
- `model/reference-slice/run-e72-failures.sh`
- `model/reference-slice/run-e72-recovery-explanation.sh`
- `model/reference-slice/assert-tsv.sh`
- `model/reference-slice/self-test-negative.sh`
- `model/reference-slice/slice.sh`
- `model/reference-slice/schema.sql`

### Expected TSV (30)
- `model/tdd/e67-durable-lifecycle/expected-duplicate-outcomes.tsv`
- `model/tdd/e67-durable-lifecycle/expected-incomplete-recovery.tsv`
- `model/tdd/e67-durable-lifecycle/expected-initial-state.tsv`
- `model/tdd/e67-durable-lifecycle/expected-ingest-inventory.tsv`
- `model/tdd/e67-durable-lifecycle/expected-root-members.tsv`
- `model/tdd/e68-published-evaluation/expected-evaluation-inputs.tsv`
- `model/tdd/e68-published-evaluation/expected-exact-published.tsv`
- `model/tdd/e68-published-evaluation/expected-heads.tsv`
- `model/tdd/e68-published-evaluation/expected-publication-decisions.tsv`
- `model/tdd/e68-published-evaluation/expected-secret-leaks.tsv`
- `model/tdd/e69-pure-read-view/expected-evaluation-results.tsv`
- `model/tdd/e69-pure-read-view/expected-read-write-diff.tsv`
- `model/tdd/e69-pure-read-view/expected-secret-leaks.tsv`
- `model/tdd/e69-pure-read-view/expected-view-provenance.tsv`
- `model/tdd/e69-pure-read-view/expected-view-rows.tsv`
- `model/tdd/e70-observed-effect/expected-effect-outcomes.tsv`
- `model/tdd/e70-observed-effect/expected-final-state.tsv`
- `model/tdd/e70-observed-effect/expected-observation-links.tsv`
- `model/tdd/e70-observed-effect/expected-retry.tsv`
- `model/tdd/e70-observed-effect/expected-rollback-summaries.tsv`
- `model/tdd/e71-restart-replay/expected-current-variation.tsv`
- `model/tdd/e71-restart-replay/expected-executor-leaks.tsv`
- `model/tdd/e71-restart-replay/expected-omission-results.tsv`
- `model/tdd/e71-restart-replay/expected-replay-equivalence.tsv`
- `model/tdd/e71-restart-replay/expected-reopen-summary.tsv`
- `model/tdd/e72-recovery-explanation/expected-explanation-closure.tsv`
- `model/tdd/e72-recovery-explanation/expected-failure-recovery.tsv`
- `model/tdd/e72-recovery-explanation/expected-integrity-findings.tsv`
- `model/tdd/e72-recovery-explanation/expected-linkage-completeness.tsv`
- `model/tdd/e72-recovery-explanation/expected-secret-leaks.tsv`

## Closure summary (from current pass)
- `total_files`: 64
- `sh_files`: 33
- `schema_files`: 1
- `tsv_files`: 30
- `total_bytes`: 45109

The seven evidence documents are outside that executable closure. The complete
candidate publication package therefore contains 71 files before link repair:
64 executable-closure files and seven evidence documents.

## Curator Validation

On 2026-07-18, GPT-5.6 copied only the 64 enumerated executable-closure files
to a fresh temporary directory and ran:

```text
sh model/run-reference-slice-tests.sh
```

The isolated run passed all six targeted experiments and all 25 negative
identities. The copied closure contained exactly 64 files and 45109 bytes.
This establishes that the executable slice does not accidentally depend on an
unlisted repository file. It does not establish that the seven evidence
documents form a public-reader-safe link closure; that is a separate curation
gate.

## Known link risks (not reevaluated in this pass)
- Evidence documents reference internal review/trace files (e.g., review/audit/plan/result/acceptance records) not in the public package list.
- Additional markdown links may target private-only document history; no redaction or link rewrites applied in this manifest-only task.

## Link Closure Audit

A subsequent read-only Spark pass inspected every local Markdown link in the
seven evidence documents.

- Eight distinct local targets are already inside the 71-file candidate.
- Thirteen distinct targets exist in `licium-private` but are outside it.
- No referenced local target is missing from `licium-private`.

The outside-package targets are one preceding design summary, five preceding
PLANs, one preceding Exit Audit, the Japanese E67–E72 summary, and five
internal review records. This is not a reason to recursively publish the whole
history. Before publication, the public-facing summary should link to a
curated evidence map, while internal plan-review attempts and self-review
provenance should either be omitted or kept in a clearly separated audit
appendix. The Japanese summary should be included if the public package claims
bilingual coverage.

The original heading above is retained as historical wording. This audit
supersedes its `not reevaluated` state without deleting it.

FINAL_SPARK_E67_E72_PUBLICATION_MANIFEST_COMPLETE
