---
Type: REVIEW
Updated: 2026-08-11T22:01:00+09:00
Status: active
Tags: licium, review, semantics, semver, list, context, delegation, archive, e156, e164
Description: exact commit da807c0c7b90に対するE156–E164独立requirements reviewと後続adjudicationの記録。
---

# E156–E164 Plan and Acceptance Review

## Review boundary

- Reviewed commit: `da807c0c7b90`
- Commit description: `Define Licium 0.0.1 semantic candidate gate`
- Reviewer: Claude Opus 4.6 Thinking through agy
- Mode: read-only requirements review
- Files introduced by the reviewed commit: 4 files, 557 insertions, 0 deletions
- Runtime boundary: no extended or heavy tests were executed
- Initial verdict: `ACCEPTED with corrections`

The reviewer read `AGENTS.md`, the E156–E164 Plan and Acceptance, both
Semantic Versioning policy documents, and the directly referenced prior
Results, Acceptance, public-sample promotion, README, DESIGN, schema, and
Contextus binding documents. The review itself changed no repository file and
did not touch the public repository.

## Findings summary

| ID | Severity | Finding | Disposition at initial review |
|---|---|---|---|
| F-01 | medium | Acceptance 14 excludes E158 although E158 owns primitive-deletion mutations | Correction required |
| F-02 | medium | Plan and Acceptance link only the Japanese SemVer policy | Correction required |
| F-03 | medium | The relation between README's future `0.1.0` milestone and the earlier `0.0.1` candidate is not explicit | Optional sharpening |
| F-04 | medium | Plan treats provenance as a delegation derivation input while Acceptance 32 omits it from inclusion-changing axes | Optional sharpening |
| F-05 | low | SemVer policy remains `draft` | Appropriate; no correction |
| F-06 | low | Contextus binding metadata says `Version: 0.1.0` | Not a Licium-version conflict |
| F-07 | low | Reuse of the promotion state machine has no candidate-specific Profile yet | Optional future sharpening |
| F-08 | low | Epoch Rotation Results are archived evidence | Appropriate historical evidence |

The reviewer found zero blocking requirements defects.

## Detailed findings

### F-01 — primitive witness range

Acceptance 14 says every retained primitive has a positive witness and a
deletion mutation in E159–E163. Plan E158 explicitly performs the deletion
mutation and tests whether a witness is lost. The reviewer therefore required
the binding to distinguish the two roles:

```text
positive witness: E159–E163
deletion mutation and retention decision: E158
```

An equivalent `E158–E163` range would also close the mismatch, but the split
form preserves which experiment supplies which evidence.

### F-02 — bilingual SemVer references

Both SemVer policy documents exist and link to each other, but the Plan and
Acceptance References sections link only the Japanese document. The reviewer
requested an English reference in both documents.

### F-03 — `0.0.1` and the README `0.1.0` roadmap

The reviewer explicitly determined that these are not contradictory claims.
The README heading describes a future milestone; the new Plan introduces an
earlier research-release candidate gate. Likewise, `Version: 0.1.0` in
`.contextus/project/DOMAIN-BINDING.md` is the binding document's metadata, not
a Licium release version. A short authority note was recommended to prevent a
future cold reader from treating either as the current release.

### F-04 — provenance is not a permission axis

Plan E160 names scope, audience, acting role, validity, retraction, and
provenance as derivation inputs. Acceptance 32 requires the first five to
change delegated-relation inclusion one axis at a time, but omits provenance.
The reviewer considered this coherent if made explicit: provenance supports
traceability and occurrence separation; changing provenance alone does not
silently change the semantic inclusion decision.

### F-05 through F-08

The draft policy status is correct before candidate acceptance. Contextus
binding metadata is a separate version axis. The existing promotion state
machine can be reused, but a candidate-specific promotion Profile is still a
later deliverable. Archived Epoch evidence may support a new experiment as
historical evidence, provided current Results do not represent it as a fresh
run.

## Dimension assessment

The reviewer found the following requirement surfaces present and mutually
consistent, subject to F-01 and the reference corrections:

- nine named experiments map to the numbered Acceptance criteria;
- eleven mutation classes have actual-decision-site and non-vacuity rules;
- release, Core Contract, Evaluation Semantics, and replay identity are not
  collapsed into one version;
- the List decision is a gate, not an implicit `Vec<Value>` adoption;
- Context, delegation, domain separation, backend symmetry, detached restore,
  evidence inheritance, and publication authorization each have explicit
  positive and negative boundaries;
- public eligibility does not authorize sibling preparation, push, tag, or a
  GitHub release.

The review accepted the requirements gate; it did not accept any fixture,
implementation, runtime result, public candidate, or release.

## Initial verdict

`ACCEPTED WITH CORRECTIONS`

Zero blockers were reported. F-01 and F-02 were required before the
expected-first phase. F-03 and F-04 were optional sharpenings. All four are
preserved for adjudication rather than silently rewriting the reviewed text.

## Adjudication — 2026-08-11

All four findings are accepted. The Plan and Acceptance receive additive
Correction sections; both language versions of the SemVer policy receive the
same additional decision rules where the clarification affects that policy.

The primary-agent audit also identified four implementation-time ambiguities
that did not invalidate the independent verdict but would allow circular or
underspecified evidence if left unresolved:

1. each List pressure class needs frozen required observations before comparing
   representations;
2. `emit_diagnostic` needs a decision predicate comparing an envelope finding
   with a relation-operator encoding, not merely two outputs;
3. delegation validity must be an explicit pinned input, never an ambient
   clock observation;
4. evidence inheritance must cover the transitive executable closure,
   fixtures, expected relations, profile and tool locks, and prior evidence
   binding; a manifest cannot prove itself unchanged.

These are accepted as additional requirements sharpening. Backend byte
comparison is also defined as a frozen comparison-artifact encoding with an
explicit sort key; it does not adopt a canonical Core encoding. This
adjudication does not authorize implementation or publication by itself.

## Independent Correction Re-review — exact commit `9d1c7bb3705b`

Claude Opus 4.6 Thinking independently re-read the review chain, Plan,
Acceptance, and both SemVer policies at exact commit `9d1c7bb3705b`. The run
was read-only, executed no tests, did not touch the public repository, and
reported the following dispositions:

- F-01 through F-04: all `CLOSED`;
- frozen per-case List observations and non-circular decision: `CLOSED`;
- diagnostic-envelope decision predicate: `CLOSED`;
- pinned non-ambient validity: `CLOSED`;
- portable comparison encoding without canonical Core encoding: `CLOSED`;
- independently recomputed transitive evidence closure: `CLOSED`;
- major-zero bump rules: `CLOSED`;
- Japanese／English SemVer policy semantic parity: `GREEN`.

The reviewer recorded zero High, zero Medium, and two informational Low
observations: Japanese `目標` and English `milestone` are near-synonymous here,
and the language versions use different line counts because of paragraph
wrapping. Neither changes meaning or requires correction.

Final requirements verdict: `ACCEPTED`.

This verdict accepts the corrected requirements only. It does not accept the
future fixtures, implementation, runtime evidence, public candidate, release,
push, or tag.
