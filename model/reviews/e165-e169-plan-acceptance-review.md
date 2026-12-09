---
Type: REVIEW
Updated: 2026-08-12T00:00:00+09:00
Status: active
Tags: licium, review, version-authority, semantics, multi-head, definition, context, replay, e165, e169
Description: exact commit af5fc0daba61に対するE165–E169独立requirements／implementability review。
---

# E165–E169 Plan and Acceptance Review

## Review boundary

- Reviewed commit: `af5fc0daba618f1d36b153f02214ee87c9697227`
- Commit description: `Define E165-E169 cross-product coherence`
- Reviewer: GPT-5.6 Sol through an independent read-only Codex process
- Runtime boundary: no tests were executed
- Repository boundary: no file was edited and the public repository was not touched
- Initial verdict: `REVISE`

The built-in collaboration agents could not start because their refresh token
had been revoked. An Opus 4.6 Thinking review through agy read the exact tree
but stalled while generating its verdict. The final independent review was
therefore rerun through a separate read-only GPT-5.6 Sol process. These tool
failures are execution history, not evidence for or against the requirements.

## Findings

| ID | Severity | Finding | Required disposition |
|---|---|---|---|
| H1 | high | inherited E156 `semantics-002-a / 0.0.2 / bound` conflicts with the new unassigned human-authority boundary | distinguish legacy test binding from Version authority and require actual-manifest invariance |
| H2 | high | candidate B is pre-labelled additive and the four proposal labels lack independent observations and policy-axis mapping | freeze observations first, cover all four outcomes, and prohibit authority-shaped classifier inputs |
| H3 | high | an `actual Receipt` could still be a pre-authored row rather than the artifact consumed from the validation path | require fresh generated Receipt publication and actual downstream consumption |
| H4 | high | E166 three Heads and E168 three branches could be implemented as separate scenarios | freeze one four-Head cross-product and its complete replay closure |
| H5 | high | the thirteen mutations do not yet bind exact decision sites and detector inputs | freeze a per-mutation actual-site registry before implementation |
| M1 | medium | impact inheritance omits prior exact baseline, dirty-drift, path-disposition, and closure-algorithm safeguards | carry the E156–E164 closure discipline forward |
| M2 | medium | expanded cross-product non-claims omit several directly relevant inherited limits | carry them forward explicitly |

## Detailed rationale

### H1 — legacy binding is not human Version authority

The inherited E156 fixture says `semantics-002-a`, `0.0.2`, `bound`, while the
new Plan calls that Object an unassigned candidate. E156 must remain unchanged,
so E165 cannot reinterpret that row as an actual Version decision. It is an
experiment-local lookup binding only. E165 requires its own unversioned
candidate inventory and independently authored `synthetic-human-authority`
decision. The legacy row alone must yield `HUMAN_VERSION_DECISION_REQUIRED`.
The actual E156 `VERSION-MANIFEST.tsv` must remain byte-identical before and
after every normal and mutant execution.

### H2 — observations precede classification

The implementation must not infer `additive` from candidate name, proposed
Version, synthetic decision, or expected classification. Expected-first data
must separately freeze candidate outputs, compatibility obligations, and
added／removed／changed relations. A matrix must exercise unchanged, additive,
breaking, and ambiguous proposals. The proposal is not a Version assignment
and is distinct from the release／Core／Semantics change-classification axis in
the Semantic Versioning policy.

### H3 — validation must produce the consumed Receipt

A fresh evaluation starts without a Receipt. Definition validation must create
and publish one from ordinary Definition and validator graph data. The Receipt
binds Semantics family, synthetic exact-Version decision, Semantics Object,
exact Definition Object／bytes, validator revision, output shape, capabilities,
and closure. The Head evaluator consumes that exact artifact. Missing,
pre-seeded, forged, stale, or modified Receipts produce typed failure and no
Prepared or Result artifact.

### H4 — one cross-product topology

The test topology is one four-Head set, not an E166 scenario beside an E168
scenario:

```text
employee / candidate A / active
father   / candidate B / retracted
SOC      / candidate B / active LLM-agent delegation
unknown  / unsupported Semantics
```

It yields three valid Results and one typed unsupported status. Each envelope
binds family, synthetic exact-Version decision, Semantics Object, Definition
Object, generated Receipt, Context, Head, and provenance. Replay closure also
contains the synthetic authority decision, all Heads and statuses, merge
request／Result, validator inputs, Receipts, Contexts, and provenance.

### H5 — mutation registry

Each mutation row must state its source decision, injection point, positive
precondition, produced artifact, illegal observation, detector input, and
frozen marker. Detectors consume independently materialized normal-path
artifacts; report-field substitution is not evidence. Version auto-freeze
mutation may alter only disposable synthetic state and must never write the
actual Version manifest.

### M1 and M2

Impact analysis must bind the corrected-requirements baseline, enumerate every
changed path, independently recompute reachable leaf closure from committed
objects, reject relevant dirty drift, and invalidate inheritance when the
manifest, closure algorithm, profile, lock, or evidence binding changes.

The non-claims must include stable API／specification, arbitrary topology／
consensus, general validator soundness／termination, production resource
policy, archive integrity／durability, backend-general portability,
authentication／authorization, managed tenant isolation, legal delegation,
retention, GC, general SemVer correctness, and actual human authority.

## Initial verdict

`REVISE`

H1–H5 and M1–M2 must be closed by an append-only requirements Correction before
expected fixtures, mutation registry, or implementation are created. The
review does not authorize Version freeze, public preparation, push, tag, or
release.

## Correction re-review 1 — exact commit `6f08b1590db1`

The independent GPT-5.6 Sol reviewer re-read the first Correction at exact
commit `6f08b1590db1335b454b7c7bc314487c8e3c7477` without edits or tests.

| Finding | Re-review disposition |
|---|---|
| H1 | closed |
| H2 | closed |
| H3 | closed |
| H4 | closed |
| H5 | open: the required columns existed, but the exact thirteen populated rows were not yet normative |
| M1 | partial: every changed path still lacked an explicit disposition requirement |
| M2 | closed |

Verdict remained `REVISE`. Correction 2 fixes the exact thirteen rows in the
Plan and requires `RUN／INHERIT／BLOCKED` for every changed path. This history is
preserved; the next re-review decides whether expected-first work may begin.

## Final requirements re-review — exact commit `47eb496d5fc7`

The independent GPT-5.6 Sol reviewer re-read both Corrections at exact commit
`47eb496d5fc7f0c9a312c281de839e28ff37226e` without edits or tests.

- H1–H4: closed;
- H5: closed by thirteen unique populated normative rows, MX01–MX13;
- M1: closed by exact bytes／closure／reason and exactly one
  `RUN／INHERIT／BLOCKED` disposition for every changed path;
- M2: closed;
- ordering: GREEN; no expected-first or implementation artifact preceded the
  review;
- actual E156 Version manifest: unchanged blob `72154d8a` and normatively
  protected.

`cs-query` was unavailable in the reviewer environment, so the reviewer used
exact commit-scoped Git objects. Final requirements verdict: `ACCEPTED`.

This verdict authorizes expected-first model work only. It does not authorize
actual Version assignment／freeze, public preparation, push, tag, or release.
