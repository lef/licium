---
Type: REVIEW
Updated: 2026-09-13T01:48:32+09:00
Status: active
Tags: licium, modeling, conformance, review, sol, input-continuity
Description: Independent review of the bounded language-neutral model and retained-evidence plan before mapping implementation.
---

# Sol review: pinned-input conformance pilot model

## Review boundary and disposition

Reviewed the actual current contents of `MODEL.md` and `PLAN.md`, then checked
their R0/R1 facts against the retained S5 fixture and the use-site observation
source. A later pre-code addendum below reviews the actual `MAPPING.md`, L/E/F
expected records, case table, finite dictionary and draft reuse inventory.
No executable mapper/checker or retained-case result is accepted here. No test
was executed.

**Initial disposition: REVISE the model and mapping documents narrowly;
semantic direction and finite L/E/F data are acceptable, implementation
remains pending.** The required revisions below concern layer separation and
evidence-disposition precision, not a rejection of the S4 B1/B3 pilot choice.
The final post-correction checkpoint disposition is recorded at the end of
this review.

Here and in later reporting, “architecture proof” must not mean mathematical,
formal or refinement proof. Prefer “bounded architecture check” or “finite
replay evidence.” The current documents already correctly deny whole-Core and
implementation-refinement proof.

## Corrections incorporated before this file review

The reviewed files correctly incorporate five findings raised before they
existed:

1. They define `PilotInput(R0/R1)` rather than misnaming the S5 six/seven-row
   slice as S4's fourteen/nineteen-fact `Need`.
2. They select `final-002`, while recording that `final-001` is not a run-level
   GREEN source.
3. They include a healthy early-Advance control on the same schedule as the
   latest-Head source fault.
4. They require the fault-specific complete illegal observation before the
   healthy contract rejects the fault.
5. They keep model expectations out of the mapper interface and distinguish
   retained replay from a fresh execution of the implementation.

These are verified properties of the current prose, not acceptance of future
mapping or execution evidence.

## Model findings requiring revision

### R1 — Use the defined input names consistently

The case table uses `Input0` and `Input1`, but only `PilotInput(R0)` and
`PilotInput(R1)` are defined. Either use the full defined names in the table or
define the aliases explicitly. An undefined shorthand is small but material in
the exact observation projection and must not be left for each mapper to infer.

### R2 — Move representation-specific controls out of the neutral model

The model's required controls include “raw empty stderr capture” and an “input
row” altered while retaining its ID. Stderr, rows and their capture mechanics
belong to the S5 mapping. They are not available in every native test adapter
and therefore should not be mandatory language-neutral observations.

Keep the neutral rules as:

- required execution evidence absent is invalid evidence; and
- content that the declared finite observation mapping cannot represent is
  invalid rather than equal by label.

Place the concrete empty-stderr and same-ID-row mutations in `MAPPING.md` as
S5 adapter controls. Likewise, remove “successful raw capture” from the neutral
projection or define it as a generic mapping-evidence completeness requirement,
not as a semantic outcome field.

### R3 — Preserve an exact INVALID reason

`PLAN.md` intentionally has three top-level dispositions: `MATCH`, `MISMATCH`
and `INVALID`. That is sufficient only if `INVALID` retains a required reason.
The current controls need at least `MISSING_REQUIRED`, `MALFORMED`,
`SOURCE_UNBOUND`, and `UNMAPPED_CONTENT` identities. Otherwise removal of
consumed evidence and an unknown same-ID value collapse to the same undiagnosed
result and the observer controls are less discriminating than their prose.

These reasons are evidence/checker dispositions, not Core error variants.

### R4 — Make future implementation independence normative, not historical

`MODEL.md` currently states that the S5 evaluator, mapper and semantic oracle
“have distinct code paths.” The mapper/checker has not yet been implemented or
reviewed. Change this to a requirement such as “must have distinct code paths”
or explicitly mark it planned. The independent expectation tables exist; code
path independence remains mapping/implementation evidence.

## Findings that are sound as written

### R0/R1 fact completeness within the declared projection

The opaque fact definitions are internally closed and match the intended S5
slice:

- R0 contains D, S, N0, O1, X and Q0;
- R1 contains D, S, N1, O1, O2, X and Q1;
- the nine input facts are all present initially, with P0 present and P1 absent;
- Advance can therefore add P1 without mutating either immutable input; and
- R0 ancestry does not import N0 into R1 membership.

The definition deliberately excludes Receipt/binding/local state from the
consumed input slice while retaining them as fixed assumptions/supporting
observations. It also explicitly excludes full S4 Pins and dependency discovery.
That is a coherent finite projection, not a claim that omitted facts are absent
from Licium generally.

### Portable meaning versus test correspondence

The model properly separates the successful semantic relations V0/PV0 and
V1/PV1 from checked/attempted/consumed input, Head timing, scheduler invocation
and local state. It also says the supporting observations are not proposed
public Result fields. This agrees with S4 B3. The mapping review must preserve
that separation and must not promote TSV order, filenames, hook variables or
exit status into the neutral model.

### Controlled source fault

Cases L, E and F are observationally discriminating:

- L proves that Head can advance after Check without replacing R0;
- E proves on the same early-Advance schedule that requesting R0 remains valid;
- F changes actual attempted/consumed input to R1 and produces the full V1/PV1
  illegal observation.

Requiring full F matching before healthy-E rejection prevents a crash, missing
trace or disabled Head transition from being counted as a source-fault kill.
Recording all semantic differences rather than only the first mismatch is also
appropriate.

### Retained-only claim boundary

`PLAN.md` accurately limits this packet to checking a new mapping/oracle against
retained `final-002` dash records. Running that checker would be a new checker
execution, not a new S5 implementation execution, backend certification or
retroactive run under the new contract. Six mappings are two backend profiles
over three cases, not six independent semantic findings.

## Independence obligations for the mapping review

The following remain pending and must be checked against `MAPPING.md`, expected
records and mapper source:

1. Expected L/E/F relations are transcribed from the model tables rather than
   generated from retained SUT output.
2. The mapper receives raw retained observations and the finite fixture
   dictionary, but not the expected outcome, expected Root or desired verdict.
3. Every row in the declared consumed slice maps exactly once; unknown,
   duplicate and unsupported contents retain an exact INVALID reason.
4. The latest-fault mapper obtains consumed input from the actual consumed
   channel, not from checked input, case name or expected output.
5. A deliberate checked-as-consumed mapper control fails specifically at
   consumed input; a missing-consumed control is INVALID/MISSING rather than a
   mismatch or mutant kill; a same-count wrong producer remains a representable
   provenance MISMATCH.
6. The S5-specific empty-stderr and same-ID-row controls, if retained, are
   labeled adapter controls and do not enter the portable semantic contract.
7. Source hashes establish artifact identity only. They do not substitute for
   semantic relation comparison or prove observer fidelity.

The existing S5 source provides a useful bounded correspondence argument:
`consumed.input.tsv` is copied from the same `ei_input` path immediately before
that path is supplied to the evaluator. This does not by itself prove arbitrary
future observers, and the new mapper must not weaken it by reconstructing
consumption from a Root label or semantic output.

## Pre-code mapping and expected-data addendum

The actual mapping packet was read after the initial model review. The finite
dictionary exactly accounts for D, S, N0, N1, O1, O2, X, Q0, Q1, P0 and P1 by
full ten-column S5 content. The six case rows select final-002 dash L/E/F for
flatfile and SQLite as planned. The L/E/F expected records retain X in every
checked/attempted/consumed input, exclude it from selected/provenance output,
and contain the exact repository-before and repository-after fact sets.

The expected semantic differences are also correct:

- L and E differ in Head-at-Check while both consume PilotInput(R0) and return
  V0/PV0;
- F keeps checked PilotInput(R0), attempts and consumes PilotInput(R1), and
  returns the full V1/PV1 fault observation; and
- E versus F differs in attempted Root, attempted/consumed facts, selected
  relation and provenance, rather than only in a count or display-name.

These checks establish shape agreement with the authored model. They do not
establish that the expected files were operationally isolated from all retained
actuals; the authored-before-code checkpoint and later source manifest remain
required evidence.

### M1 — Separate model expectations from adapter-profile expectations

The combined L/E/F records contain model-derived relations and S5-specific
profile facts. `raw.status`, `raw.stderr`, hook capture and local-tree checking
are clearly adapter evidence. `result.summary`, however, currently looks like a
portable semantic Result even though its four stdout fields are not defined by
MODEL. The expected README also calls the whole record a direct MODEL
instantiation.

Keep one combined local record if convenient, but explicitly partition it:

- model/correspondence groups derived from MODEL; and
- adapter-profile groups defined by MAPPING before code.

Rename or document `result.summary` as an adapter stdout summary, for example
`adapter.stdout.summary`; do not make its language-specific fields part of the
portable Result. A difference in an adapter-profile group must be reported as
such, even if the top-level disposition remains `MISMATCH`. The expected README
should say that only the model partition is a direct MODEL instantiation.

### M2 — Missing evidence diagnostics need the channel identity

Both `missing-consumed` and `missing-stderr` currently require only
`MISSING_OBSERVATION`. Require the exact missing group as part of the retained
diagnostic, for example `MISSING_OBSERVATION input.consumed` versus
`MISSING_OBSERVATION raw.stderr`. This satisfies R3 without expanding the three
top-level dispositions.

The same principle applies to malformed, source-unbound and unmapped-content
failures: retain their exact reason and affected channel. Unknown full-row
content remains INVALID; it is not a semantic mismatch or source-fault kill.

### M3 — Correct reuse claims in the inventory

The draft reuse inventory says the historical source manifest “proves
correspondence.” It only binds bytes to the retained S5 source snapshot; the
new mapper and source review establish the bounded correspondence argument.
It also lists S5 `verify.sh` and `assert-case.sh` as reused, although the pilot
mapper/checker does not invoke the S5 assertor. Describe those files as retained
historical source/oracle provenance, not a reused pilot oracle. Likewise,
`run-case.sh` and `run-gated.sh` are execution provenance for the retained run,
not commands invoked by this replay packet.

### M4 — Observer-control disclosure is adequate but bounded

The mapping correctly discloses that checked-echo mutates a mapped record, not
mapper code. It therefore proves only that the full F oracle rejects a reported
checked-as-consumed relation. It does not prove that the healthy mapper reads
the consumed channel. That second claim still requires source review of the
mapper, plus the existing S5 use-site dataflow. No complete J5 discharge should
be reported.

The other controls have appropriate shapes: missing consumed is INVALID,
same-count wrong producer is a representable provenance MISMATCH, missing
stderr is an adapter-profile INVALID, and same-ID changed content is an
UNMAPPED_INPUT INVALID. They are observer/adapter controls, not additional
Licium semantic defects.

## Corrections applied after the mapping addendum

With owner authorization, this review applied the bounded M1/M2 document and
expectation corrections under `MAPPING.md` and `expected/` only:

1. The current expectations are physically split into
   `expected/model/{L,E,F}.tsv` and
   `expected/s5-profile/{L,E,F}.tsv`.
2. The model partition contains the reusable semantic/correspondence relation.
   The S5 profile partition contains the seven channel-presence markers, hook,
   raw status/stderr and implementation stdout summary.
3. `result.summary` is explicitly profile-only and not a portable Result.
4. The checker interface is explicitly
   `check-observation.sh MODEL_EXPECTED PROFILE_EXPECTED ACTUAL`; it must
   validate the record and compare the complete disjoint union.
   `check-continuity.sh ACTUAL` remains the separate invariant check.
5. The initial combined L/E/F files are retained unchanged under
   `expected/superseded-combined-draft/` and forbidden as runtime inputs.
6. Missing-consumed, missing-stderr and unmapped-input diagnostics now require
   the affected channel in addition to the INVALID reason.

A read-only static comparison confirmed that, for L, E and F, each two-file
partition is individually sorted and its sorted union is byte-for-byte equal
to the corresponding superseded combined draft. No mapper, checker, ShellSpec
example or behavioral test was run. M1 and the document-level part of M2 are
therefore corrected; implementation of those interfaces remains unreviewed.
M3 was subsequently corrected by the inventory owner and reread below.

## Post-correction reread and checkpoint disposition

The corrected actual files were reread. R1–R4 are resolved:

- Input0/Input1 now explicitly alias PilotInput(R0/R1);
- neutral controls state evidence/content obligations while stderr and
  ten-column-row mechanics are delegated to MAPPING;
- INVALID retains a reason and affected channel; and
- evaluator/mapper/oracle code-path independence is now a requirement awaiting
  later source review, not an accomplished fact.

M3 is also resolved. `REUSE-INVENTORY.md` now states that the manifest binds
selected source bytes only and does not prove semantic correspondence,
authenticity or a new execution. It states that S5 `run-case.sh` and
`run-gated.sh` are not invoked by replay, and that `verify.sh` /
`assert-case.sh` are retained context rather than a pilot oracle.

The 173-file preparation manifest is admissible preparation evidence at this
checkpoint: its record explicitly excludes evaluator, mapper, oracle,
ShellSpec, guard and behavioral execution, and limits hashes to byte binding.
Its six request/status checks establish selected-path metadata only, not
semantic conformance. Dictionary and current expected files correctly remain
scheduled for the checkpoint manifest rather than being retroactively covered.

**Final disposition: MODEL/MAPPING/EXPECTED CHECKPOINT ACCEPTED;
IMPLEMENTATION AND RESULT PENDING.** This accepts the bounded contract shape,
finite dictionary, physically separated expectations, case selection,
controlled-failure requirements and source-binding plan for handoff to Luna.
It does not accept nonexistent mapper/checker code, ShellSpec tests, a replay
result, observer fidelity, whole J5 discharge or implementation conformance.

No Core change, canonical encoding, universal wire format, Rust/TLC result,
fresh S5 run, backend certification or formal proof follows from this review.
