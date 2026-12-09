---
Type: REVIEW
Updated: 2026-07-26T18:30:00+09:00
Status: draft
Tags: licium, review, public-package, evidence-audit, closure
Description: Recompute and audit evidence/closure facts for the public-facing package and E67-E72 acceptance evidence, without changing existing files.
---

# Public Interest Package Closure Refresh (Spark)

## Scope and inputs

Read-only sources used:

- `AGENTS.md`
- `.contextus/project/DOMAIN-BINDING.md`
- `model/PLAN-DOCUMENT-CONSISTENCY.md`
- `model/reviews/public-interest-package-inventory-spark.md`
- `model/reviews/public-e67-e72-package-manifest-spark.md`
- `docs/DESIGN.md`
- `docs/licium-minimal-data-model.md`
- `docs/end-to-end-reference-execution-slice-e67-e72.en.md`
- `docs/spanner-backend-capability-mapping.en.md`
- `docs/repository-kernel-and-backend-contract.en.md`
- `model/RESULTS-E61-E66.md`
- `model/ACCEPTANCE-E61-E66.md`
- `model/PLAN-E61-E66.md`
- `model/RESULTS-E67-E72.md`
- `model/ACCEPTANCE-E67-E72.md`
- `model/EXIT-AUDIT-E67-E72.md`
- `model/TDD-E67-E72.md`
- `model/PLAN-E73.md`
- `model/ACCEPTANCE-E73.md`
- `model/reviews/e73-spark-implementation-audit.md`
- `docs/committed-state-retention-and-runtime-boundaries.en.md`
- `docs/identity-generation-hypothesis.md`
- `docs/references/identity-authorization-systems.md`

No existing file was edited.

## 1) Acceptance-authority bounded audit (D1-D5)

### D1 — Evaluation identity scope
- **Exact current answer:** `E64` rejects/limits only a Change-ID-like stable ID for `Evaluation` logical equivalence in `model/RESULTS-E61-E66.md`; it does **not** reject all stable lineage IDs across Licium.
- **Best authority doc + section heading:** `docs/evaluation-kernel-experiments-e61-e66.en.md`, section `Correction — 2026-07-24 — Scope of Evaluation identity and Effect observations`.
- **Supporting experiment files:** `model/RESULTS-E61-E66.md` (`E64` section), `model/ACCEPTANCE-E61-E66.md` (corrected `Evaluation identity` subsection), `model/TDD-E61-E66.md` records `E64` fixture rows (`expected-identity-role-matrix.tsv`, `expected-role-candidate-comparison.tsv` if read from acceptance context).
- **Historical/superseded boundary:** Initial `E64`/`Not Supported` wording was narrowed by PLAN-DOCUMENT-CONSISTENCY correction (`C1.3`) into a scoped correction and must not be treated as repository-wide doctrine.
- **Unresolved item:** Namespace policy for stable lineage IDs across all non-evaluation domains (grant, selector, lineage-specific objects) remains unresolved; only evaluation logical-equivalence role is resolved in current authority.
- **Broken/misleading authority path:** Using only the phrase "No Change-ID-like identity" or `E64` without the correction heading misleads into a global rejection claim.

### D2 — Evaluate / Record / Effect separation
- **Exact current answer:** `Evaluate` (pinned closure and pure computation) is separate from optional persisted `Result` emission, and both are distinct from state-changing `Effect` + `Decision Observation` updates. Ordinary read remains write-free.
- **Best authority doc + section heading:**
  - `docs/evaluation-kernel-experiments-e61-e66.en.md`, `Correction — 2026-07-24 — Evaluation identity and Effect observations`
  - `docs/end-to-end-reference-execution-slice-e67-e72.en.md`, section `Effect Boundary`.
- **Supporting experiment files:** `model/RESULTS-E61-E66.md` (`E66`), `model/RESULTS-E67-E72.md` (`E69` ordinary read write-free, `E70` atomic observed effect, `E71` pinned replay, `E72` explanation closure), `model/ACCEPTANCE-E67-E72.md` (`expected-read-write-diff.tsv`, `expected-observation-links.tsv`, `expected-effect-outcomes.tsv`).
- **Historical/superseded boundary:** `Evaluate/Record/Apply` is explicitly called a candidate vocabulary in `PLAN-DOCUMENT-CONSISTENCY` and in `evaluation-kernel` docs; it has not been promoted to final Rust API / schema boundary.
- **Unresolved item:** No current file establishes external side-effect atomicity or protocol delivery semantics; these are explicitly scoped out of scope.
- **Broken/misleading authority path:** Any authority that reads only `E66` numeric outputs and treats them as a production API contract is over-claimed.

### D3 — Spanner evidence level
- **Exact current answer:** There is no accepted completion evidence of Spanner conformance from E61-E72 artifacts; Spanner mapping is explicitly an unverified design-time reading.
- **Best authority doc + section heading:** `docs/spanner-backend-capability-mapping.en.md` section `Status`, reinforced by `docs/repository-kernel-and-backend-contract.en.md` (backend abstraction sections).
- **Supporting experiment files:** `model/PLAN-E25-E30.md`, `model/RESULTS-E25-E30.md` (SQLite-rooted contract evidence), and no `model/RESULTS-` file for real Spanner execution under this experiment batch.
- **Historical/superseded boundary:** `E29` conformance language in E25–E30 is absent by design; Spanner behavior remains a separate capability claim.
- **Unresolved item:** Conformance against a real Spanner instance and concurrency/abort-retention behavior remain unresolved.
- **Broken/misleading authority path:** Linking to `spanner-backend-capability-mapping.en.md` as if it were adapter conformance evidence is a false authority upgrade.

### D4 — Source authority and derived Identity
- **Exact current answer:** Authoritative input is Source graph data at a pinned complete Root/knowledge cut; `Digital Identity` is a `Select(SourceRoot, Selector, Context)` result; protocol artifacts (Directory, LDAP, search, etc.) are projections/materializations.
- **Best authority doc + section heading:**
  - `docs/committed-state-retention-and-runtime-boundaries.en.md`, section `2.2 Digital Identity` and section `2.1 Semantic Core` / `3. A write publishes a new Committed State`.
  - `docs/licium-minimal-data-model.md`, section `3.1 Core に持ち込まない概念` and section `6. Selector と Identity View`.
- **Supporting experiment files:** `model/RESULTS-E61-E66.md` (`E61` pinned input closure), `model/RESULTS-E67-E72.md` (`E68` pinned evaluation inputs, `E69` view provenance, `E71` replay without ambient substitution).
- **Historical/superseded boundary:** Earlier explanatory drafts treated identity and source coupling differently; current authority now splits Source, Derived Identity, and Materialized Projection explicitly.
- **Unresolved item:** Exact Definition/Profile/Context representation and directory projection synchronization strategy remains open.
- **Broken/misleading authority path:** Citing only the minimal data model (without the bound to committed state/knowledge cut) can understate the required Source-source-closure role for pinned evaluation.

### D5 — GC / retention chain
- **Exact current answer:** Current canonical operation remains **GC-free** (no required reachability sweep or canonical delete in normal operation); active replica release is a placement transition after verified archive and continuation/recovery semantics.
- **Best authority doc + section heading:**
  - `docs/repository-kernel-and-backend-contract.en.md`, `Correction 2 — 2026-07-17T15:25:00+09:00 — Pair/Tuple and GC-free Epoch results`
  - `docs/pair-tuple-gc-free-epoch-conclusion.en.md`, section `Exact meaning of GC-free` / `Conclusion`.
- **Supporting experiment files:** `model/RESULTS-EPOCH-ROTATION.md` (`ER1`–`ER4`), `model/RESULTS-E61-E66.md` (no GC commitments), `model/RESULTS-E67-E72.md` (`open questions` includes GC/backup/retention).
- **Historical/superseded boundary:** `E31–E35` + `Pair/Tuple and GC-free Epoch` show mechanism evidence without canonical delete as default canonical policy.
- **Unresolved item:** Archive capacity, legal erase, policy transitions, and physical retention reclamation protocols are not yet completed in this chain.
- **Broken/misleading authority path:** `E73` is not accepted completion evidence for retention/reclaim:
  - `model/ACCEPTANCE-E73.md` exists, but `model/RESULTS-E73.md` and `model/EXIT-AUDIT-E73.md` are absent.
  - `model/reviews/e73-spark-implementation-audit.md` explicitly reports missing TDD ordering, missing negative controls, missing source requirement coverage, and no exit gate.

## 2) Executable closure recompute for E67-E72

### Closure build and counts
- `model/run-reference-slice-tests.sh` was statically enumerated and copied into an isolated scratch directory.
- **Computed executable closure size:** `64` files.
- **Breakdown (current):**
  - `1` top-level runner
  - `33` shell scripts
  - `30` TSV expected files
  - `1` SQL schema
- **Total bytes (current):** `45109`.

### Re-run result (isolated)
Command: `sh model/run-reference-slice-tests.sh`
- **Exit status:** `0`
- **Terminal tail summary:** all 6 reference-slice targets and 25 negatives passed.

## 3) Relative Markdown link-closure audit

### Audit scope
Proposed public-facing and E67-E72 evidence docs:

- `docs/DESIGN.md`
- `docs/licium-minimal-data-model.md`
- `docs/identity-generation-hypothesis.md`
- `docs/references/identity-authorization-systems.md`
- `docs/end-to-end-reference-execution-slice-e67-e72.en.md`
- `model/PLAN-E67-E72.md`
- `model/ACCEPTANCE-E67-E72.md`
- `model/TDD-E67-E72.md`
- `model/RESULTS-E67-E72.md`
- `model/EXIT-AUDIT-E67-E72.md`
- `model/reviews/e67-e72-final-review.md`

### Findings
- **Missing targets:** `0`
- **Private-only/internal-review links:** `21` review dependencies (all relative links into `model/reviews/...` and one to `../model/reviews/README.md`).
- **Local absolute paths:** none in the 11 audited doc set above.
- **Secret-like patterns (`sk-`, `ghp_`, `AKIA`, PEM-like markers):** none detected in the audited set.

#### Internal-review dependencies detected
- `../model/reviews/README.md`
- `../model/reviews/e73-spark-implementation-audit.md`
- `../model/reviews/e41-e47-plan-self-review.md`
- `../model/reviews/e41-e47-acceptance-self-review.md`
- `../model/reviews/e41-e47-final-self-review.md`
- `../model/reviews/e48-e54-plan-self-review.md`
- `../model/reviews/e48-e54-acceptance-self-review.md`
- `../model/reviews/e48-e54-final-self-review.md`
- `../model/reviews/e51r-final-self-review.md`
- `../model/reviews/e55-e60-plan-self-review.md`
- `../model/reviews/e55-e60-acceptance-self-review.md`
- `../model/reviews/e55-e60-final-self-review.md`
- `../model/reviews/e61-e66-plan-review.md`
- `../model/reviews/e61-e66-plan-rereview.md`
- `../model/reviews/e61-e66-final-self-review.md`
- `../model/reviews/e67-e72-plan-self-review.md`
- `../model/reviews/e67-e72-plan-review-attempt.md`
- `../model/reviews/e67-e72-plan-review.md`
- `../model/reviews/e67-e72-plan-rereview.md`
- `reviews/e67-e72-final-review.md`
- `../model/reviews/e67-e72-final-self-review.md`

## 4) Local absolute paths and secret-like patterns outside the audited set

- `model/reviews/public-interest-package-inventory-spark.md` contains many absolute repository paths under `$HOME/repos/...`.
- Those entries are useful for private inventory evidence but are not portable for direct public consumption without rewrite.

## 5) Proposed minimal self-contained public candidate inventory (no design decisions)

### 5.1 Minimal public docs package
- `docs/DESIGN.md`
- `docs/licium-minimal-data-model.md`
- `docs/identity-generation-hypothesis.md`
- `docs/references/identity-authorization-systems.md`
- `docs/end-to-end-reference-execution-slice-e67-e72.en.md`

### 5.2 E67-E72 evidence package
- `model/PLAN-E67-E72.md`
- `model/ACCEPTANCE-E67-E72.md`
- `model/RESULTS-E67-E72.md`
- `model/TDD-E67-E72.md`
- `model/EXIT-AUDIT-E67-E72.md`
- `model/reviews/e67-e72-final-review.md`

### 5.3 Reproducibility package (exact runnable evidence)
- `model/run-reference-slice-tests.sh`
- 12 wrappers (`test-*`, `self-test-*`)
- 20 `model/reference-slice/*.sh`
- 30 TSV files under `model/tdd/e67-*` … `model/tdd/e72-*`
- `model/reference-slice/schema.sql`
- `model/ACCEPTANCE-E67-E72.md` and `model/RESULTS-E67-E72.md` as the intended authority pair for result interpretation.
- This set is exactly the 64-file closure above and can execute standalone in a temp directory.

## 6) Historical vs current boundary

- Historical baseline in `public-e67-e72-package-manifest-spark.md` (Updated `2026-07-18`) is `total_files: 64` for the executable closure.
- Current recomputation is also `64` files, `33` shell, `30` TSV, `1` schema, `45109` bytes.
- Therefore no regression in executable-closure cardinality is detected; only provenance/rewrites remain to be curated for publication scoping.

FINAL_SPARK_PUBLIC_PACKAGE_CLOSURE_REFRESH_COMPLETE
