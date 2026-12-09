---
Type: SPEC
Updated: 2026-09-13T01:40:00+09:00
Status: draft
Tags: licium, modeling, conformance, language-neutral, input-continuity
Description: A small language-neutral pinned-input test model with explicit projection, independent outcomes and bounded assumptions.
---

# A pinned input must stay the input

## What is being modeled

This is a **test-model fragment**, not the complete Licium Core specification.
It expresses the S4 input-continuity obligation under one declared projection.
Operation names do not prescribe an API or require an implementation to expose
interruptible Check/Use methods. A future atomic implementation can establish
the same obligation through another reviewed correspondence; an unreachable
schedule is not a PASS and must not be forced by weakening that implementation.

Language-neutral means the meaning does not depend on shell, SQL, Rust, a
specific memory layout or the serialization of the following tables. An
implementation still needs a language-specific test adapter. Set presentation
order below is immaterial; sequence of actions is not. No List decision is made.

## Finite fixture and assumptions

R0/R1 are immutable distinct input states. Head is a separately mutable choice.
The request names R0 explicitly. All requested input facts remain available;
the fixed Definition/receipt/binding/semantics/shape are accepted fixture
assumptions, not dynamic validation or cryptographic evidence.

Opaque fact names below denote the entire corresponding content, not just an
ID label. Their concrete representation is independently mapped in MAPPING.
The names are fixture symbols, not mandatory Repository Object kinds.

| Fact | Meaning in this finite fixture |
| --- | --- |
| D | Fixed selection Definition requiring the fixture's select/typed-compare declarations |
| S | Fixed evaluation-semantics content |
| N0 | Subject entity-lef's display-name Alice, supported by occurrence O1 |
| N1 | The same subject's display-name Alicia, supported by O1 and O2 |
| O1 | Occurrence s5-e1 from producer-1, supporting subject-x |
| O2 | Distinct occurrence s5-e2 from producer-2, supporting subject-x |
| X | Nonselected recovery-secret SECRET-S5, supported by O1 |
| Q0 | R0's complete Root record with members D,S,N0,O1,X |
| Q1 | R1's complete Root record with parent R0 and members D,S,N1,O1,O2,X |

`PilotInput(R0) = {D,S,N0,O1,X,Q0}`.
`PilotInput(R1) = {D,S,N1,O1,O2,X,Q1}`.
The case table abbreviates these as Input0 and Input1, respectively.
R0 ancestry does not make N0 a member of R1. These six/seven facts are **not**
S4's fourteen/nineteen-fact `Need` sets or a claim of complete validation
dependency discovery. P0 and P1 denote publications of R0 and R1.

The initial repository contains all nine input facts and P0. It does not
contain P1. Initial Head is R0. The fixed local configuration permits both
required declarations throughout these cases. No real resource capability,
Trust evaluation or authentication claim follows from that configuration.

## State and actions

The projected state records repository facts, Head, request, checked input,
attempted/consumed input and optional successful result. Transient test state
is not mandatory persistent data.

| Action | Preconditions and transition |
| --- | --- |
| Open(R0) | Records the exact requested R0; no repository write |
| Check | Resolves PilotInput(R0) for this request, records R0 and the current Head; no repository write |
| Advance | Adds P1 only and advances Head to R1; does not alter either immutable input or the request |
| Use | Consumes the checked PilotInput(R0), produces V0/PV0 below and records current Head; no repository/local-state write |

Check/Use are meaningful test boundaries. They may correspond to internal
instrumentation rather than separate calls. The model fixes a successful,
complete-input fragment: unavailable inputs and capability loss require other
tests, not invented behavior in this one.

The **deliberate source fault** replaces Use's consumed input with
PilotInput(Head), even though Check was for R0. Under early Advance it consumes
R1 and actually produces V1/PV1. It is not a valid model transition.

## Independent output expectations

| Root | Entire selected relation | Entire provenance relation |
| --- | --- | --- |
| R0 | {(entity-lef, display-name, Alice)} | {(entity-lef, display-name, Alice, s5-e1, producer-1)} |
| R1 | {(entity-lef, display-name, Alicia)} | {(entity-lef, display-name, Alicia, s5-e1, producer-1), (entity-lef, display-name, Alicia, s5-e2, producer-2)} |

Call these V0/PV0 and V1/PV1. No other tuple is permitted by these fixture
expectations. SECRET-S5 remains in raw input, never in selected/provenance
output. A count or display-name alone cannot stand for the complete relations.

## Cases and complete declared observation projection

| Case | Action order | Head at Check / Use | Requested / checked / attempted Root | Checked / attempted / consumed input | Outcome |
| --- | --- | --- | --- | --- | --- |
| L | Open, Check, Advance, Use | R0 / R1 | R0 / R0 / R0 | Input0 / Input0 / Input0 | success, V0/PV0 |
| E | Advance, Open, Check, Use | R1 / R1 | R0 / R0 / R0 | Input0 / Input0 / Input0 | success, V0/PV0 |
| F | Advance, Open, Check, faulty Use | R1 / R1 | R0 / R0 / R1 | Input0 / Input1 / Input1 | illegal success, V1/PV1 |

For **all three** cases: repository before is exactly the initial fact set;
after is exactly that set plus P1. Local persistent data is unchanged. Fixed
binding fields and both local declaration observations are unchanged. There
is exactly one after-Check scheduler action (the concrete invocation capture
belongs to the S5 adapter profile). No successful-result failure
reason exists. These supporting observations belong to the test mapping,
not a proposed public Core Result schema.

The finite projection includes actual checked, attempted and consumed content;
Root labels; Head observations; full selected/provenance relations; success;
fixed bindings and declared state changes. Completeness of the required
execution evidence is a mapping obligation, not a Core semantic field. It excludes
unrelated internal state, all S4 Pins, a second peer and capability-loss traces.
"Complete" always means complete for this declared projection.

## Admissibility, fault activation and evidence validity

For successful L/E, require requested=checked=attempted R0 and checked=attempted=
consumed PilotInput(R0), plus V0/PV0 and the case-specific supporting observations.
It is valid to read R0 while Head is R1. Rejecting all requests or keeping Head
at R0 does not meet the normal control.

F must first match **all** its declared illegal observations. Then the same
healthy E contract rejects F at `INPUT_CONTINUITY`. Comparing only output,
merely receiving nonzero, or inventing an input label does not satisfy either
step. Record all differing semantic fields; do not hide later differences
behind the first rejection name.

An observation is INVALID if required evidence is absent/malformed, a source
binding is wrong, or the finite adapter cannot represent its contents. A
different well-formed producer in a provenance tuple is representable and
must be a MISMATCH, not discarded. Unknown input-row contents are outside the
finite dictionary: record INVALID, never pretend an ID-only match is enough.

Required observer controls:

1. Remove consumed-input evidence: INVALID, not an empty input or fault kill.
2. Change one producer without changing tuple count: valid observation,
   `PROVENANCE` mismatch, unchanged other observations.
3. Feed a model record that reports checked Input0 as consumed for F while
   retaining F's other fields: full F expectation must reject at
   `CONSUMED_INPUT`. This controls a report-echo defect, not a new source fault.
4. Remove required execution evidence: INVALID, not an invented successful
   empty observation. The S5-specific stderr example belongs to MAPPING.
5. Alter input content while preserving its identifier: the finite mapping
   must not treat it as equal by label. If that content cannot be represented,
   record INVALID. The concrete ten-column-row mutation belongs to MAPPING.

Controls are separately identified, exact changes retained, and no old source
or run is modified. Their success means a particular observer/oracle failure
was detected, not proof that all observation bugs are impossible.

## Independence and what remains human work

INVALID must retain a reason and affected channel: missing required evidence,
malformed evidence, unbound source, or unrepresentable content. MAPPING defines
the concrete diagnostic spellings; these are not new Core error variants.

Model expectations are authored from these tables, never learned from SUT
output. The concrete mapper does not load them. Its finite representation
dictionary comes from explicitly reviewed fixture content, not outcome
expectations. The S5 evaluator, mapper and semantic oracle must have distinct
code paths; verifying that requirement awaits implementation/source review.
Reused fixture content is a shared assumption, not independence
of all assets. Retained traces and use-site source review do not prove that
arbitrary instrumentation faithfully records every future execution.

Selecting the abstraction and deciding which distinctions matter still need
model review. Checking that required observations are present and comparing
their declared relations can be deterministic. Finite agreement here does not
establish an implementation refinement proof or whole-Core correctness.

## References

- [Scope and execution plan](PLAN.md)
- [Concrete correspondence](MAPPING.md)
- [S4 B1/B3 and J5](../../docs/core-modeling-feedback-s4.en.md)
