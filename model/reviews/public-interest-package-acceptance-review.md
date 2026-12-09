---
Type: REVIEW
Updated: 2026-07-26T16:07:00+09:00
Status: completed
Tags: licium, review, public-interest, acceptance, critical, independent
Description: Fresh independent critical review of ACCEPTANCE-PUBLIC-INTEREST-PACKAGE.md before candidate implementation. Tests P1–P7, minimality, build determinism, evidence exclusion, promotion procedure, and overclaim risk.
---

# Public-Interest Package Acceptance Review

## Scope and Guardrails

- Reviewer: fresh independent agent (Antigravity/Opus), no prior participation
  in Plan or Acceptance authoring.
- Private repository touched: only this file.
- Public repository: not accessed or modified.
- Actions: read-only inspection, cross-document comparison, executable-closure
  inventory verification.
- Output: severity-classified findings with minimal corrections and reasons.

## Materials Examined

- [AGENTS.md](../../AGENTS.md)
- [DOMAIN-BINDING.md](../../.contextus/project/DOMAIN-BINDING.md)
- [PLAN-PUBLIC-INTEREST-PACKAGE.md](../PLAN-PUBLIC-INTEREST-PACKAGE.md)
- [ACCEPTANCE-PUBLIC-INTEREST-PACKAGE.md](../ACCEPTANCE-PUBLIC-INTEREST-PACKAGE.md)
- [public-interest-package-inventory-spark.md](public-interest-package-inventory-spark.md)
- [public-e67-e72-package-manifest-spark.md](public-e67-e72-package-manifest-spark.md)
- [RESULTS-E67-E72.md](../RESULTS-E67-E72.md)
- [end-to-end-reference-execution-slice-e67-e72.en.md](../../docs/end-to-end-reference-execution-slice-e67-e72.en.md)
- [end-to-end-reference-execution-slice-e67-e72.ja.md](../../docs/end-to-end-reference-execution-slice-e67-e72.ja.md)
- [DESIGN.md](../../docs/DESIGN.md)
- [README.md](../../README.md)
- E67–E72 executable closure (scripts, schema, expected TSV)

## Severity Scale

| Level | Meaning |
| --- | --- |
| S1 — blocker | Acceptance is unsatisfiable or silently overclaims; must fix before implementation |
| S2 — significant | Omission or ambiguity that would cause a verification gate to be untestable or a public reader to be misled |
| S3 — minor | Cosmetic inconsistency, redundancy, or tightening opportunity that does not block implementation |
| S4 — observation | Design note; no correction needed |

---

## F1 — P6 count terminology mismatch (S3)

**Location**: Acceptance §4 P6 (line 113)

**Finding**: P6 says "六targeted experimentsと25 negative identitiesのpass" while
RESULTS-E67-E72 §Verification says "targeted relations: 30 / 30" and
"negative identities: 25 / 25 output mismatches". The runner itself says
"6 reference-slice targeted tests and 25 negative identities passed".

There are six experiments, each containing multiple targeted relations, totaling
30. "Six targeted experiments" and "6 targeted tests" are consistent with each
other, but a cold reader seeing P6 and then running the tests may wonder
whether 30 relations or six experiments is the canonical metric.

**Correction**: In P6, change "六targeted experimentsと25 negative identities" to
"六targeted experiments（30 targeted relations）と25 negative identities" to
match RESULTS-E67-E72 §Verification without contradiction.

**Reason**: Avoids cold-reader confusion when RESULTS shows 30/30 but P6 says
only six.

---

## F2 — Section 6 does not name `self-test-negative.sh` explicitly (S2)

**Location**: Acceptance §6 Executable Closure (lines 130–141)

**Finding**: §6 specifies that the closure must pass "six targeted＋25 negative"
and that shell syntax must pass `sh -n`, but the 25 negative identities are
produced by `self-test-negative.sh` (invoked from each `self-test-e*.sh`
wrapper), which is the single script implementing all 25 checks. The
Acceptance does not require that the manifest include `self-test-negative.sh`
by name, nor that the manifest include the `self-test-e*.sh` wrappers.

The manifest review already lists all 12 test/self-test wrappers and the 21
reference-slice helper files (which includes `self-test-negative.sh`), but
the Acceptance's §6 criteria are abstract. If the manifest accidentally
omitted `self-test-negative.sh`, §6 alone would not catch it until the build
fails.

**Correction**: Add to §6 a criterion: "manifest entrypoints include the runner,
six test wrappers, six self-test wrappers, and all transitively sourced
reference-slice scripts including `self-test-negative.sh`". Alternatively,
state that the manifest must be a superset of the Spark manifest inventory.

**Reason**: Makes the closure gate mechanically falsifiable rather than
dependent on the builder accidentally discovering transitive dependencies.

---

## F3 — Section 9 determinism: no mechanism specified (S2)

**Location**: Acceptance §9 Candidate Determinism (lines 167–172)

**Finding**: §9 requires that two builds from the same revision produce
identical file lists and SHA-256 manifests. This is a strong and correct
gate, but the Acceptance does not specify *how* to test it. No build script
exists yet, but even as a pre-implementation contract, §9 should state:
(a) the comparison operator (byte-identical file contents + identical sorted
manifest), and (b) that the build uses `LC_ALL=C` sort or equivalent to avoid
locale-dependent file ordering in the manifest.

**Correction**: Add to §9: "Comparison: sorted `manifest.tsv` lines are
byte-identical; individual file SHA-256 values match. Build and verify
scripts use `LC_ALL=C` for sort stability."

**Reason**: Without a locale constraint, two runs on different-locale systems
could produce manifests with different row orders, failing the determinism
gate for non-content reasons.

---

## F4 — Section 3 lists `model/README.md` but no gate verifies its content (S3)

**Location**: Acceptance §3 Exact Candidate Surfaces (line 50)

**Finding**: The candidate tree requires `model/README.md` with role
"dependencies、reproduction、expected output". This is a new file to be
authored during implementation. However, no gate in §10 Cold-Reader or §6
Executable Closure verifies that `model/README.md` actually contains the
reproduction command or expected output. P6 delegates reproduction to
`sh model/run-reference-slice-tests.sh`, so model/README.md's role may
overlap or conflict.

**Correction**: No blocking change needed. Suggest adding to §10 that the
cold reader should be able to find reproduction instructions from *either*
the generated root `README.md` path or `model/README.md`, not requiring
both.

**Reason**: Avoids creating a maintenance obligation for two reproduction
instruction locations.

---

## F5 — P1 does not mention "Repository" or "Evaluation" (S3)

**Location**: Acceptance §4 P1 (lines 61–65)

**Finding**: P1 describes Licium as "minimal substrateとRepository／Evaluation
modelを検討するdesign and model-validation project." This is accurate but
introduces "Repository" and "Evaluation" as first-class concepts without
context. A cold public reader may not know what these mean until reaching
DESIGN.md or REFERENCE-SLICE. This is a minor readability note, not an
overclaim.

**Correction**: None required. The cold-reader gate (§10) will surface this
if the generated README.md fails to provide sufficient context.

---

## F6 — Excluding private Plan/Acceptance/TDD/Exit/reviews: safe (S4)

**Location**: Acceptance §7 Documentation Closure (lines 142–149)

**Finding**: §7 explicitly requires that "public answerをprivate PLAN、
ACCEPTANCE、TDD、EXIT-AUDIT、reviews/、transcript、Git historyへ依存させない."
This is the correct boundary.

Testing: RESULTS-E67-E72 references PLAN-E67-E72, ACCEPTANCE-E67-E72, and
TDD-E67-E72 in its References section. The English and Japanese design
results reference ACCEPTANCE-E67-E72 and evaluation-kernel-experiments
docs. These private-to-private links exist in the *source* evidence
documents but should be omitted or rewritten in the *curated public-facing*
summaries per §7.

The manifest review's §Link Closure Audit already identified 13 outside-package
targets. The Acceptance correctly does not promise to include them; it promises
to make public answers self-contained without them.

**Risk**: The curated public EVIDENCE.md and REFERENCE-SLICE docs must not
simply copy the private originals verbatim, since those contain broken
cross-references to PLAN/TDD/EXIT documents. The builder must produce
*curated* documents with rewritten or removed internal links.

**Correction**: None to the Acceptance text itself. This is a correct exclusion
boundary. Implementation must ensure link rewriting.

---

## F7 — Promotion procedure (§12) correctly preserves user authorization (S4)

**Location**: Acceptance §12 (lines 206–218)

**Finding**: The eight-step procedure requires explicit user permission at
step 4, and steps 1–3 provide the user with revision, manifest, and diff
before authorization. Step 6 re-executes verification in the public tree
after copy. Step 8 confirms remote parity after push.

This is a sound procedure. It does not automate any step that would bypass
user consent.

**Correction**: None.

---

## F8 — Spanner overclaim risk: adequately guarded (S4)

**Location**: Acceptance §5 Evidence Fidelity (line 127), §4 P4 (line 94),
Cold-Reader Gate §10 (line 190)

**Finding**: The Acceptance correctly states "Spannerはdesign-time mappingに
留まり、conformance済みと書かない" and the Cold-Reader Gate explicitly fails
if the reader answers "real Spanner conformance済み." DESIGN.md D3 also
states "No real Spanner conformance has been executed."

README.md says "small enough to map to … Spanner without claiming that both
provide the same operational guarantees." This is careful phrasing.

**Correction**: None. The guardrails are sufficient.

---

## F9 — Rust/production status: adequately guarded (S4)

**Location**: Acceptance §4 P2 (lines 69–71), §5 (line 126), §10 (lines
189, 191)

**Finding**: P2 explicitly states Rust source does not exist. §5 prohibits
adopting SQLite schema as Core. §10 fails if the cold reader concludes Rust
or production service exists. README.md says "design and model-validation
stage" and "discussion draft, not a stable specification."

The Plan also lists Rust crate creation as a non-goal (line 105).

**Correction**: None. The guardrails are sufficient.

---

## F10 — Contextus scope not mentioned in Acceptance (S3)

**Location**: Acceptance entire document

**Finding**: The Acceptance does not reference the Contextus cs-md-only scope
or the DOMAIN-BINDING. The Plan does not either. However, the public
README.md references the DOMAIN-BINDING, and AGENTS.md instructs agents not
to claim full Contextus conformance.

If the curated public package preserves README.md's Contextus reference, the
public reader will encounter a claim about "CS-MD-only documentation binding"
without the DOMAIN-BINDING file being in the candidate surface (§3). This
could be a dangling reference.

**Correction**: Add to §8 Publication Safety or §7 Documentation Closure:
"If generated README.md references `.contextus/project/DOMAIN-BINDING.md`,
either include the binding file in the candidate surface or remove the
reference." Alternatively, note in §3 that `.contextus/` is intentionally
excluded and the reference should be removed from the curated README.md.

**Reason**: Prevents a broken link in the public tree that simultaneously
overclaims Contextus integration.

---

## F11 — Bilingual status: correctly scoped (S4)

**Location**: Acceptance §7 (line 149)

**Finding**: §7 says "Japanese reference summaryを同梱するが、bilingual
completeness全般は主張しない." This is accurate. The candidate tree (§3)
includes both REFERENCE-SLICE.en.md and REFERENCE-SLICE.ja.md but does not
promise Japanese versions of DESIGN.md, MODEL.md, or EVIDENCE.md. The P1–P7
gate says "English start pathだけでもP1–P7へ回答できる" (line 148).

**Correction**: None. The scope is correctly limited.

---

## F12 — GC-free claim delegation: adequate (S4)

**Location**: Acceptance §4 P7 (lines 116–119)

**Finding**: P7 lists "archive capacity／legal erase" as open. DESIGN.md D5
states the GC-free policy and notes E73 lacks RESULTS/EXIT-AUDIT. The
Acceptance does not mention GC directly but P7's open-question list
subsumes it.

**Correction**: None.

---

## F13 — `publication/public-interest-v1/` does not yet exist (S4)

**Location**: Plan §Candidate Shape (lines 43–66)

**Finding**: The `publication/` directory does not exist in the current tree.
This is expected — the Plan says the directory is created during
implementation. The Acceptance is a pre-implementation contract.

**Correction**: None. This is design-consistent.

---

## F14 — Manifest manifest.tsv is described but not yet formally specified (S2)

**Location**: Acceptance §6 (lines 132–133), Plan (line 64)

**Finding**: §6 says `manifest.tsv` has "source path、destination path、roleを
一行一fileで持つ" but does not specify the column separator (tab implied by
.tsv), header presence, quoting rules, or whether the role column uses a
controlled vocabulary. The Plan says the manifest "maps curated source and
repository root LICENSE and E67–E72 exact executable closure to public
destinations."

The Spark manifest review provides an inventory of 71 files but does not
itself constitute a `manifest.tsv`. The Acceptance should minimally specify
whether `manifest.tsv` has a header row and whether the role column is
free-text or constrained.

**Correction**: Add to §6: "manifest.tsv uses tab-separated values with no
header row. Role values are free-text labels. Lines are sorted by
destination path for deterministic comparison."

**Reason**: Without a format specification, the determinism gate (§9) and
the completeness gate (§6 "tracked candidate files match manifest
destinations exactly") are ambiguous about what constitutes a match.

---

## F15 — Section 11 Static Gates: `cs-lint` not available as tooling (S3)

**Location**: Acceptance §11 (line 198)

**Finding**: §11 requires "new／touched Markdown: CS-MD MUST 0." The
DOMAIN-BINDING §Enforcement profile lists `cs-lint` as the mechanism with
"manual" coverage. The tool boundary in the Plan (§KISS Boundary, line 93)
says "package manager、container image、Rust、Python、Perl、Nodeを導入しない."

If `cs-lint` requires a runtime not in the POSIX+sqlite3 boundary, this gate
cannot be executed within the stated tool boundary. However, CS-MD MUST 0
can be verified by manual YAML frontmatter inspection without `cs-lint`.

**Correction**: Clarify in §11 that CS-MD compliance is verified by manual
frontmatter inspection within the POSIX tool boundary, not by requiring
`cs-lint` installation.

**Reason**: Avoids an implicit dependency on tooling excluded by the KISS
boundary.

---

## Summary

| ID | Severity | Category | Status |
| --- | --- | --- | --- |
| F1 | S3 minor | P6 count terminology | recommend clarify |
| F2 | S2 significant | Closure gate completeness | recommend explicit manifest requirement |
| F3 | S2 significant | Determinism gate mechanism | recommend locale constraint |
| F4 | S3 minor | model/README.md overlap | note only |
| F5 | S3 minor | P1 readability | note only |
| F6 | S4 observation | Private evidence exclusion | safe; link rewriting is implementation concern |
| F7 | S4 observation | Promotion authorization | correct |
| F8 | S4 observation | Spanner overclaim | adequately guarded |
| F9 | S4 observation | Rust/production overclaim | adequately guarded |
| F10 | S3 minor | Contextus scope in public tree | recommend fix dangling .contextus reference |
| F11 | S4 observation | Bilingual scope | correctly limited |
| F12 | S4 observation | GC-free claim | adequate |
| F13 | S4 observation | publication/ not yet created | expected |
| F14 | S2 significant | manifest.tsv format | recommend specify |
| F15 | S3 minor | cs-lint tool boundary | recommend clarify |

## Blockers

None. No S1 findings.

## Disposition

The Acceptance is well-structured and correctly addresses the five primary
review axes:

1. **P1–P7 accuracy and sufficiency**: Accurate. P6's count wording could be
   tightened (F1). All seven answers are derivable from the stated candidate
   surfaces without private materials.

2. **Minimality and self-containment**: The candidate tree in §3 is minimal.
   The 71-file closure from the Spark manifest is complete. No unnecessary
   private documents are included. The exclusion of Plan/Acceptance/TDD/Exit/
   reviews is explicitly and correctly guarded by §7.

3. **Manifest/build determinism and safety gates**: Executable within the
   POSIX+sqlite3 boundary. Two gaps: locale stability for determinism (F3)
   and manifest format specification (F14) should be addressed before
   implementation.

4. **Evidence exclusion**: Private evidence is correctly excluded. Public
   answers are required to be self-contained. The only implementation risk
   is link rewriting during curation (F6).

5. **Overclaim risk**: Spanner, Rust, production, Contextus, bilingual, and
   GC claims are all adequately guarded. The one remaining risk is a
   dangling `.contextus/` reference if the public README preserves the
   DOMAIN-BINDING link (F10).

The Acceptance is ready for candidate implementation after addressing the
three S2 findings (F2, F3, F14) as append-only Corrections.

## Non-conclusions

- This review does not authorize promotion or publication.
- This review does not evaluate implementation quality, performance, or
  security.
- Findings are based on document cross-comparison and executable-closure
  inventory inspection, not on running the build (which does not yet exist).

PUBLIC_INTEREST_PACKAGE_ACCEPTANCE_REVIEW_SAVED
