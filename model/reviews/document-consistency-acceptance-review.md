---
Type: REVIEW
Updated: 2026-07-24T20:25:00+09:00
Status: completed
Tags: licium, architecture, review, document-consistency, acceptance, claude-opus
Description: ACCEPTANCE-DOCUMENT-CONSISTENCY.md（commit 38f642fd）のfresh independent critical review。D1–D5のevidence fidelity、overclaim、authority-path sufficiency、historical accuracy、cold-reader falsifiabilityを検査する。
---

# Document Consistency Acceptance — Independent Critical Review

## Provenance

- **Reviewer**: Claude Opus 4.6 (fresh process, no prior participation in
  Acceptance authoring or PLAN authoring)
- **Date**: 2026-07-24
- **Authority**: Read-only review. Existing files are not modified. [Review
  Authority Boundary](README.md) に従い、verdictはcurrent designの直接変更を
  意味しない。
- **Subject**: [ACCEPTANCE-DOCUMENT-CONSISTENCY.md](../ACCEPTANCE-DOCUMENT-CONSISTENCY.md)
  at commit `38f642fd`
- **Ordered before**: Current Contract Index implementation

## Scope

D1–D5の各expected answer、authority path、supporting evidence、historical/scope
boundary、open itemsを次の七検査軸で評価する。

1. **Evidence fidelity** — 引用されたfixture、Results、Correctionsが実在し、
   Acceptanceの記述と矛盾しないか。
2. **Overclaim** — fixtureまたはreview evidenceが支持する範囲を超えた結論を
   expected answerが含まないか。
3. **Authority-path sufficiency** — `docs/DESIGN.md`から各authority documentへ
   repo-wide searchなしで到達できるか。
4. **Historical accuracy** — supersession、方針転換、Not Supported項目の記述が
   Git chronologyおよび原文と一致するか。
5. **Cold-reader falsifiability** — expected answerの各部分がcold readerの
   誤答を判別できる精度を持つか。
6. **Circular review reliance** — Acceptanceがreview verdictを暗黙のcurrent
   authorityとして使用していないか。
7. **Premature normative design** — Acceptanceが語彙、phase構造、terminologyを
   current contractとして密輸していないか。

## Evidence Base

以下を直接精読した。

- [ACCEPTANCE-DOCUMENT-CONSISTENCY.md](../ACCEPTANCE-DOCUMENT-CONSISTENCY.md) at
  commit `38f642fd`（全383行）
- [PLAN-DOCUMENT-CONSISTENCY.md](../PLAN-DOCUMENT-CONSISTENCY.md)
  （全322行、Correction 1含む）
- [repository-wide-design-consistency-review.md](repository-wide-design-consistency-review.md)
- [repository-wide-design-consistency-adjudication.md](repository-wide-design-consistency-adjudication.md)
- [repository-wide-design-consistency-adjudication-review.md](repository-wide-design-consistency-adjudication-review.md)
- [document-consistency-plan-review.md](document-consistency-plan-review.md)
- [e73-spark-implementation-audit.md](e73-spark-implementation-audit.md)
- [README.md](README.md)（authority boundary）
- [docs/DESIGN.md](../../docs/DESIGN.md)（全260行、Current Contract Indexなし）
- [RESULTS-E61-E66.md](../RESULTS-E61-E66.md)（E64 identity roles、Not Supported L64）
- [ACCEPTANCE-E61-E66.md](../ACCEPTANCE-E61-E66.md)（Section 11.3 Candidate Evidence）
- [RESULTS-E31-E35.md](../RESULTS-E31-E35.md)（retention/GC、Spanner Not Supported）
- [RESULTS-PAIR-TUPLE.md](../RESULTS-PAIR-TUPLE.md)（PT3 Change-ID Analogy L222–228）
- [RESULTS-EPOCH-ROTATION.md](../RESULTS-EPOCH-ROTATION.md)（GC-free定義 L87–99）
- [PLAN-E73.md](../PLAN-E73.md)（retention witness plan）
- E64 fixtures: `expected-identity-role-matrix.tsv`, `expected-duplicate-collision.tsv`,
  `expected-occurrence-ledger.tsv`, `expected-role-candidate-comparison.tsv`
- E66 `expected-evaluation-side-effects.tsv`
- E69 `expected-read-write-diff.tsv`
- [gc-free-policy-transition-for-review.en.md](../../docs/gc-free-policy-transition-for-review.en.md)
- Git search for `RESULTS-E73.md` and `EXIT-AUDIT-E73.md`（both absent）

---

## Findings

### F-A1 / high / D1: "Not Supported" versus "rejected" — evidence fidelity gap

**Evidence**: RESULTS-E61-E66.md L64 lists:

```text
canonical bytes、global Evaluation ID、Result content hash、Change-ID相当。
```

This appears under the heading "Not Supported" (L60), not "Rejected" or
"Prohibited." The Acceptance D1 §3 expected answer correctly says "E64は
Licium全域のstable lineage IDを棄却しない" but the specific claim requires
precision about what "Not Supported" means in the repository's vocabulary.

**Issue**: "Not Supported" in this repository means "not demonstrated or proven
by the experiment's evidence," not "rejected as incorrect." The Acceptance
historical/scope boundary (L92–94) correctly frames it as a non-adoption reason
within fixture scope, but the expected answer (L56) uses "限定的な結果" (limited
result) without explicitly distinguishing "Not Supported" (insufficient evidence
to support) from "rejected" (evidence contradicts). A cold reader might confuse
these two dispositions, especially since the PLAN §5 uses "棄却" (reject) in
the Acceptance Question itself.

**Cold-reader risk**: The question asks "Does E64 reject every Change-ID-like
stable ID?" The verb "reject" does not appear in RESULTS-E61-E66.md. E64 placed
Change-ID in the "Not Supported" list — a finding that no fixture operation
justified it, not an active rejection. A cold reader navigating from DESIGN.md
§36 to RESULTS-E61-E66.md will encounter "Not Supported" and must infer
that this means "not rejected." The Acceptance should ensure that the scope
Correction to E61–E66 explicitly distinguishes the two dispositions.

**Severity**: High — this is the semantic core of D1. Without this distinction
in the Correction, the very reading risk that D1 was created to address remains
ambiguous even after implementation.

**Minimal correction**: The E64 scope Correction (target authority path item 2)
must state that "Not Supported" means the fixture provided no operation
requiring this role, not that the role was tested and found harmful. The
Acceptance expected answer should note this distinction explicitly rather than
relying on the reader to infer it from context.

---

### F-A2 / high / D2: computation versus optional Result persistence versus state transition — candidate vocabulary leakage

**Evidence**: Acceptance D2 §4 expected answer decomposes the question into
five observation-level statements (L111–118). This is well-grounded in
fixture evidence:

- E66 `expected-evaluation-side-effects.tsv`: ordinary read = `0,0,0`;
  effect-targeting evaluations = `0,1,0`; retry = `0,0,0`.
- E69 `expected-read-write-diff.tsv`: `evaluation-read-1 0`, `evaluation-read-2 0`.

**Issue**: The five observations are excellent. However, statement 4 — "accepted
EffectだけがResult、State Transition、Decision Observationを結ぶ" — introduces
"Decision Observation" as a term in the expected answer. This term appears in
E66 fixtures (`observation_count` column) but is not defined in any current
normative document reachable from DESIGN.md. The Acceptance thus requires the
cold reader to understand a term whose current authority path does not yet exist
in DESIGN.md's index.

Additionally, the candidate vocabulary `Evaluate/Record/Apply` appears at
L120–121 with a reservation that it is not adopted. PLAN Correction C1.1
explicitly bound D2 to fixture observations, not phase names. The Acceptance
correctly marks the vocabulary as candidate, but the five numbered statements
implicitly encode the three-phase boundary (statements 1–3 map to
Evaluate/Record/Apply respectively). The conceptual content is sound, but a
cold reader could reasonably interpret these five statements as normative phase
definitions rather than observation summaries.

**Severity**: High — the Acceptance's strength is in the fixture-grounded
observations, but "Decision Observation" lacks an authority document in
DESIGN.md and the five statements structurally recapitulate the candidate
vocabulary that C1.1 said should not be presupposed.

**Minimal correction**: (a) Ensure the Current Contract Index or its linked
Correction defines "Decision Observation" before the cold reader encounters it.
(b) Annotate the five statements with the specific fixture evidence each
derives from, so a cold reader sees them as observation summaries rather than
phase definitions. The PLAN Correction C1.1 already provides the framework
for this — the Acceptance should reference it explicitly.

---

### F-A3 / medium / D3: real-Spanner threshold — question precision is good, evidence citation has a gap

**Evidence**: D3 expected answer (L169–172) and target authority path are well
constructed. The question was sharpened by PLAN Correction C1.4 to mean
"verified by executing Licium conformance fixtures against a real Spanner
instance." The expected answer is `No`.

**Issue**: D3 supporting evidence (L188–190) cites three items:

1. Capability mapping self-declaration of no fixture output (accurate).
2. E25–E30 and E31–E35 used SQLite, not real Spanner adapter (accurate).
3. `RESULTS-E31-E35.md` "はSpanner transactionsをNot Supportedとする" (L190).

Item 3 is imprecise. RESULTS-E31-E35.md L71 says "SQLite以外のbackend、Spanner
transactions、distributed GC、partition tolerance、performanceは未検証" —
this is "未検証" (unverified), not "Not Supported." The Acceptance uses
"Not Supported" which is a different label in the repository's vocabulary.
"未検証" means the experiment did not attempt verification; "Not Supported"
means the experiment attempted but found no support. This is the same
vocabulary confusion identified in F-A1.

**Severity**: Medium — the cold reader will arrive at the correct `No` answer
regardless of this imprecision. The error is in evidence citation fidelity,
not in the conclusion.

**Minimal correction**: Change the citation to quote the actual disposition:
"未検証" or "unverified," not "Not Supported."

---

### F-A4 / high / D4: authoritative Source / Repository Root / derived Identity / projection — Context is absent from the derivation chain

**Evidence**: D4 expected answer (L213–228) presents a four-layer chain:

```text
authoritative Source data
    -> complete Repository state / Root
    -> pinned evaluation
    -> derived Identity
    -> optional materialized projection
```

This is well-grounded in the repository's evidence and terminology.

**Issue**: The chain omits Context. The Acceptance itself mentions
"Definition／Profile／Context等で評価して得るvalues and relationsのderived
result" (L215) — Context is a named participant in the evaluation step. However,
the four-layer chain does not show where Context sits. In E48–E54 and E55–E60,
Context is an explicitly pinned evaluation input alongside Definition. If a
cold reader follows the authority path to `evaluation-kernel-experiments-e61-e66`
they will find that E61 pinned input closure includes dependency resolution
through Contexts. The four-layer chain, by omitting Context, could lead a reader
to think Identity is derived from Source data and Definition alone.

Similarly, the question asks "where is authoritative input held?" The answer
correctly says "Repository" but does not distinguish between Source data that
is authoritative because it is the master record (e.g., a Grant, an
Attestation) and Source data that is authoritative because it was pinned at a
specific knowledge cut. This is an important nuance because the same Source
object at different cuts may yield different derived Identities.

**Severity**: High — this is a precision gap in the expected answer, not an
error. The cold reader is directed to correct documents but may not reconstruct
the full derivation chain accurately from the Acceptance's summary.

**Minimal correction**: (a) Include Context explicitly in the derivation chain
or note that Definition/Profile/Context are named evaluation inputs at the
"pinned evaluation" step. (b) Ensure the terminology Correction in
`licium-minimal-data-model.md` mentions that "authoritative" applies to the
pinned state at a specific knowledge cut, not to a single canonical version
of Source data.

---

### F-A5 / high / D5: E73 as non-accepted evidence — correctly noted but authority path creates a dependency on a review

**Evidence**: D5 expected answer (L283–286) states:

> E73 Spark prototypeはaccepted completion evidenceではない。現状はdirectly
> asserted witnessを読み返すpositive projectionであり、source stateからの
> witness derivation、negative controls、policy transition、physical deletion
> independenceを満たしていない。

This is accurate and matches the E73 Spark Implementation Audit verdict:
`changes-requested`, with FAIL on TDD ordering, negative controls, source
requirement coverage, and derivation non-circularity.

**Issue**: The target authority path (L299–300) directs the cold reader to
`model/reviews/e73-spark-implementation-audit.md` as "E73のcurrent status."
This creates a dependency where a review document is the authority for E73's
status — a tension with the Review Authority Boundary (README.md L26: "REVIEW
は評価記録であり、仕様ではない").

The audit is the only document that explicitly states E73 is not accepted.
Neither `RESULTS-E73.md` (absent) nor `EXIT-AUDIT-E73.md` (absent) exist.
The Acceptance correctly notes E73's incomplete status, but routing the cold
reader through a review to learn this violates the principle that reviews
are not authority documents.

Furthermore, DESIGN.md does not link to E73 or to its audit. The authority
path `docs/DESIGN.md -> ... -> e73-spark-implementation-audit.md` has no
existing link chain. The cold reader would need repository-wide search to
find the audit, which is a failure condition per Acceptance §9 L352.

**Severity**: High — this is a structural gap. E73's incomplete status is a
correct observation, but the Acceptance prescribes an authority path that
(a) relies on a review as authority and (b) is unreachable from the DESIGN.md
start node without the Current Contract Index.

**Minimal correction**: (a) The Current Contract Index D5 row must link E73
status from DESIGN.md, not only through the review. (b) If no accepted Results
document for E73 exists, the D5 authority path should state this absence
explicitly ("RESULTS-E73.md does not exist; E73 Acceptance is incomplete")
rather than delegating status determination to a review. The review may be
cited as corroborating evidence, not as the authority.

---

### F-A6 / high / D5: E31–E35 to Epoch policy transition — historical chain is accurate but the Acceptance does not cite the transition document

**Evidence**: D5 expected answer (L272–281) accurately describes three stages:

1. E31–E35: mechanism feasibility in SQLite prototype.
2. Pair/Tuple + Epoch: intentional scope narrowing to GC-free normal operation.
3. E73: incomplete retention witness work.

This matches Git chronology and the repository's evidence trail.

**Issue**: The transition from mechanism (E31–E35) to GC-free policy (Epoch)
is documented in `gc-free-policy-transition-for-review.en.md`. This document
was created specifically to explain the transition for the GPT-5.6 adjudication.
The Acceptance does not cite it in D5's supporting evidence or authority path,
despite it being the only document that explicitly narrates the policy transition
as an intentional design choice.

Instead, the authority path points to:
- `repository-kernel-and-backend-contract.*.md Correction 2` (current policy)
- `pair-tuple-gc-free-epoch-conclusion.*.md` (current summary)
- `RESULTS-E31-E35.md` (historical mechanism)
- `e73-spark-implementation-audit.md` (review)

The transition narrative itself — why the project moved from mechanism to
GC-free policy — is only accessible through `gc-free-policy-transition-for-review.en.md`,
which PLAN Correction C1.5 discusses but the Acceptance does not cite.

**Cold-reader risk**: PLAN Correction C1.5 requires that the transition's
existence and intentional scope narrowing be positively described. The
Acceptance expected answer does this well in prose. But a cold reader
following the authority path will find the "before" (RESULTS-E31-E35) and
the "after" (Epoch conclusion / backend contract Correction 2) without a
document that connects them. The connection exists only in the Acceptance's
own prose, which the cold reader is not supposed to have read.

**Severity**: High — the Acceptance prescribes an authority path that does
not contain the transition narrative. The reader must reconstruct it from
separate documents or rely on the Current Contract Index to supply the link.

**Minimal correction**: Add `gc-free-policy-transition-for-review.en.md` to
D5 authority path or supporting evidence as the transition narrative, or
ensure the Current Contract Index D5 row provides the transition link. Note
that this document was created for review purposes and should be cited as
historical evidence, not as normative policy.

---

### F-A7 / medium / Common Answer Contract: missing authority documents that do not yet exist

**Evidence**: Acceptance §2 (L31–44) requires cold readers to answer from
`docs/DESIGN.md` as start node. Every D1–D5 authority path begins with
"docs/DESIGN.mdのCurrent Contract Index."

**Issue**: DESIGN.md currently has no Current Contract Index. This is by
design — the Acceptance precedes implementation. However, the Acceptance does
not enumerate which authority documents exist today versus which must be
created during implementation. A reader of the Acceptance alone cannot
distinguish "this path already works" from "this path will work after
implementation."

This is not a defect in the Acceptance's logic — the ordering contract (§1)
makes the sequence clear. But it creates a fragile assumption: if
implementation is incomplete, the Acceptance's expected answers become
unreachable, and there is no fallback.

**Severity**: Medium — the ordering contract addresses this structurally, but
the Acceptance would benefit from a single note acknowledging that all D1–D5
authority paths require the Current Contract Index to be created first, and
that cold-reader review cannot proceed until that prerequisite is met.

**Minimal correction**: Add a sentence to §2 or §8: "All target authority
paths assume the Current Contract Index and cited append-only Corrections
have been implemented. Cold-reader review before implementation is not
meaningful."

---

### F-A8 / medium / Circular reliance on reviews as authority

**Evidence**: The Acceptance cites review documents in three places:

- D1 L87–88: `ACCEPTANCE-E61-E66.md Section 11.3` — this is an Acceptance
  Correction, not a review. Correctly cited.
- D5 L299–300: `e73-spark-implementation-audit.md` — this is a review.
  Used as authority for E73 status.
- §12 References L378–381: three review documents and one plan review.

**Issue**: The References section lists reviews alongside the PLAN as
references. This is appropriate for provenance. However, D5's authority path
(F-A5 above) uses a review as the determination of E73's current status. The
Review Authority Boundary (README.md L26–31) explicitly states reviews are
not specifications and findings require adjudication before they affect
current design.

Using the audit as authority for "E73 is not accepted" is pragmatically
correct (no Results or Exit Audit exist), but architecturally, the absence
of RESULTS-E73.md is itself the authority — a null document. The review is
corroboration, not the primary signal.

**Severity**: Medium — the practical impact is low because the review's
conclusion aligns with the observable absence. But the pattern sets a
precedent where reviews serve as negative-authority documents.

**Minimal correction**: Reframe D5's E73 reference as: "RESULTS-E73.md and
EXIT-AUDIT-E73.md do not exist. The E73 Spark Implementation Audit
corroborates that Acceptance completion conditions are unmet."

---

### F-A9 / medium / Premature normative design: D4 terminology chain

**Evidence**: D4 §6 expected answer (L218–224) presents a four-term hierarchy:

```text
authoritative Source data
    -> complete Repository state / Root
    -> pinned evaluation
    -> derived Identity
    -> optional materialized projection
```

PLAN §8 (L156–168) also presents this hierarchy as "Minimal Terms" and says
"canonical identity data は上記のどれを指すか曖昧なまま新規使用しない."

**Issue**: The four-term hierarchy is a terminology proposal, not an
observation from fixture evidence. No experiment has tested whether
"authoritative Source data → pinned evaluation → derived Identity" is the
only derivation path, or whether there are operations that produce Identity
without pinning (e.g., real-time evaluation against latest state).

The PLAN explicitly flags this as candidate terminology. The Acceptance
presents it as the expected current answer. The boundary between "what the
cold reader should be able to derive from documents" and "what is a design
proposal that the Acceptance is establishing" is thin here.

This does not constitute smuggled Core design (no Rust types, schemas, or
APIs are implied). But it is a terminological commitment that goes beyond
fixture evidence. The evidence supports that Repository holds Source data
and that Identity is derived — the specific four-layer chain with named
steps is a design proposal.

**Severity**: Medium — the terminology is reasonable and consistent with
evidence, but the Acceptance should acknowledge that the four-term chain is
a candidate terminology (as the PLAN does) rather than presenting it as the
only correct cold-reader answer.

**Minimal correction**: Mark the four-term chain as "candidate current
terminology" and note that the cold reader should derive the conceptual
relationship (Repository holds authoritative input; Identity is derived; 
Directory is a projection) without being required to reproduce the exact
four-term hierarchy verbatim.

---

### F-A10 / low / Public-reading risk: Acceptance cites private review chain

**Evidence**: The Acceptance References (L377–382) cite six documents, all
in the private repository. The Acceptance itself is in the private repository.
§10 L364 states "public repositoryはこのAcceptanceとprivate implementation
では変更しない."

**Issue**: If the Current Contract Index is later added to `docs/DESIGN.md`
(which is a public-candidate document per DESIGN.md §Publication Boundary),
the authority paths will cross the public/private boundary. DESIGN.md is
intended to be publishable; the Acceptance and its review chain are private.

A public reader following DESIGN.md's Current Contract Index to E64 scope
Corrections or E73 status would hit broken links to private documents. This
is not a current problem (no public links exist yet), but it becomes one at
implementation time.

**Severity**: Low — the Acceptance correctly states that public repository
is unchanged. The risk is future, not present.

**Minimal correction**: The Current Contract Index implementation should
ensure that authority paths from DESIGN.md link only to documents that are
either (a) public or (b) have public equivalents. Private-only evidence
should be cited as supporting evidence, not as the primary authority link.

---

### F-A11 / low / Cold-reader falsifiability: E73 fail condition is correct but may produce false fails

**Evidence**: Acceptance §9 L351 lists as a fail condition:

> E73をaccepted reclaim-safety evidenceと回答する。

**Issue**: This fail condition is binary. However, E73 has partial evidence:
five positive fixtures reproduce (per audit), but TDD ordering, negative
controls, source coverage, and derivation non-circularity fail. A cold reader
who answers "E73 provides partial positive evidence but is not accepted as
complete" should pass. The fail condition as written would incorrectly fail
a reader who says "E73 demonstrates some reclaim concepts" without adding
"but is not accepted."

**Severity**: Low — the expected answer (L283–286) provides sufficient nuance
to distinguish partial from complete. The fail condition is slightly coarser
than ideal.

**Minimal correction**: Expand the fail condition to: "E73をaccepted
reclaim-safety evidenceと回答する, or fail to distinguish its exploratory
positive prototype status from Acceptance completion."

---

## Summary Table

| ID | Severity | D | Issue |
| --- | --- | --- | --- |
| F-A1 | high | D1 | "Not Supported" ≠ "rejected"; scope Correction must distinguish |
| F-A2 | high | D2 | "Decision Observation" lacks authority path; five statements recapitulate candidate vocabulary |
| F-A3 | medium | D3 | "未検証" miscited as "Not Supported" |
| F-A4 | high | D4 | Context absent from derivation chain; knowledge-cut nuance missing |
| F-A5 | high | D5 | E73 authority path relies on review, unreachable from DESIGN.md |
| F-A6 | high | D5 | GC-free policy transition document uncited in authority path |
| F-A7 | medium | all | Authority paths require non-existent Current Contract Index |
| F-A8 | medium | D5 | Review used as negative authority (vs. document absence) |
| F-A9 | medium | D4 | Four-term terminology chain is design proposal, not observation |
| F-A10 | low | all | Future public-reading risk from private authority paths |
| F-A11 | low | D5 | E73 fail condition too coarse for partial-evidence answers |

## Inspection Axis Audit

### 1. Evidence Fidelity

D1, D2, D3 supporting evidence citations are accurate against actual fixture
files. D3 has one mislabel (F-A3). D5 correctly identifies E73's incomplete
status. D4 evidence is accurate but incomplete (F-A4, Context omission).

Overall: **adequate with two precision gaps** (F-A1 vocabulary, F-A3 label).

### 2. Overclaim

No D section claims more than its evidence supports. D2 is carefully bounded
to fixture observations. D3 correctly says `No`. D5 correctly distinguishes
mechanism from policy. D4's four-term chain is the closest to overclaim but
is consistent with existing documents (F-A9).

Overall: **no overclaim detected**.

### 3. Authority-path Sufficiency

All paths begin with "DESIGN.md Current Contract Index" which does not exist.
This is structurally sound (Acceptance precedes implementation) but creates a
total dependency (F-A7). D5 has a broken path through a review (F-A5) and a
missing transition link (F-A6).

Overall: **structurally sound but two D5 paths are deficient**.

### 4. Historical Accuracy

D1 chronology (PT3 before E61–E66) is correct. D5 supersession chain is
accurate. D2 evolution from "pure Evaluation" to three-phase distinction is
faithfully recorded. D3 correctly traces the progression from initial
present-tense Spanner claims to Correction-limited unverified status.

Overall: **accurate**.

### 5. Cold-reader Falsifiability

D1–D3 questions produce unambiguous Yes/No answers with distinguishable fail
modes. D4's open-ended question ("where is authoritative input held?") has a
clear expected shape but less precise fail conditions. D5 is well-falsifiable
for the GC question but the E73 sub-question is slightly coarse (F-A11).

Overall: **adequate with one refinement needed** (F-A11).

### 6. Circular Review Reliance

D5 relies on a review for E73 status (F-A5, F-A8). No other D section treats
a review as authority. The Acceptance correctly separates reviews from
normative claims in its structure.

Overall: **one instance of circular reliance in D5**.

### 7. Premature Normative Design

D2 candidate vocabulary is properly reserved (L120–121). D4 terminology chain
is presented with less reservation than the PLAN's "candidate" framing (F-A9).
No Rust types, schemas, APIs, or protocols are adopted.

Overall: **one mild terminological commitment in D4**.

---

## Verdict

The Acceptance is structurally sound and achieves its stated goal: fixing
expected answers, authority paths, and evidence boundaries before
implementation. The five D sections correctly address the five reading risks
identified by the three-stage review chain (Gemini → GPT-5.6 → Opus).

Five findings are high severity. None are structural defects — they are
precision gaps that can be closed by annotation during implementation:

1. **F-A1**: Ensure the E64 scope Correction distinguishes "Not Supported"
   from "rejected."
2. **F-A2**: Define "Decision Observation" in an authority document and
   annotate the five D2 statements with fixture references.
3. **F-A4**: Include Context in D4's derivation chain and note the
   knowledge-cut nuance.
4. **F-A5**: Replace the D5 review-as-authority with document-absence-as-authority.
5. **F-A6**: Add the policy transition document to D5's evidence chain.

Three medium findings (F-A3, F-A7, F-A8, F-A9) are annotation corrections
that do not alter the Acceptance's conclusions. Two low findings (F-A10,
F-A11) are future risks requiring no immediate action.

The Acceptance does not smuggle Core design decisions, does not delete or
rewrite historical evidence, and does not promote review verdicts to normative
claims (with the partial exception of D5/E73 noted above). The ordering
contract, common answer format, cold-reader protocol, and static gates are
well-constructed.

This review recommends adopting the Acceptance with the five high-severity
annotations applied as append-only Corrections before proceeding to Current
Contract Index implementation.

---

## Existing Files

本reviewはread-only reviewとして実施した。PLAN、ACCEPTANCE、RESULTS、DESIGN、
既存review、fixture、その他の既存ファイルを一切変更していない。commitも行わない。

DOCUMENT_CONSISTENCY_ACCEPTANCE_REVIEW_SAVED
