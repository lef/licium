---
Type: PLAN
Updated: 2026-09-13T01:40:00+09:00
Status: active
Tags: licium, modeling, conformance, language-neutral, testing, pilot
Description: Separate one language-neutral input-continuity test fragment from a concrete retained-evidence adapter and ShellSpec execution.
---

# Model-based conformance: first, make the correspondence testable

## Outcome and scope

The owner approved proceeding with model-based conformance testing and
explicit Astra/Sol/Luna delegation. This first packet produces a small
language-neutral model and independent observations, then checks the
correspondence to **retained** S5 executions. It does not rerun S5 or S8,
implement a new Core, or certify either backend. A new execution of the
mapping/checker is not a new execution of the recorded implementation.

The reusable boundary is S4 B1/B3: a successful exact-input request must not
silently consume a different Root slice. Choose T01's late Head movement and
T02's early movement, with the normal control on the same T02 schedule.
Use the successful S5 `final-002` dash records for flatfile and SQLite.
`final-001` was an interrupted aggregate with an acquisition assertion failure;
it is not a run-level GREEN source.

The pilot models `PilotInput(R0/R1)`, not full S4 `Need(R0/R1)`. It does not
cover all Pins, two-peer state, dynamic dependencies or actual capabilities.
No new Core primitive, public Result schema, wire format, encoding, DSL,
Semantics Version, Rust API, TLC execution or public operation is adopted.

## Why not build the shell framework first?

The [earlier plan](../experiment-contract/PLAN.md) recorded real evidence
hazards but was drifting toward reusable shell infrastructure. Shell unit
tests remain useful, while the assertions' meaning should survive shell's
replacement. Reuse must pay down adaptation cost, not change the model to
fit an old runner. A model fragment, abstract cases, independent observations
and representation mapping are the first durable assets. ShellSpec executes
the current adapter tests. No new discovery engine or reporter is needed.

## Deliverables and order

1. Astra defines [MODEL.md](MODEL.md): state/actions, exact observation
   projection, independent expectations, assumptions and exclusions.
2. Define [MAPPING.md](MAPPING.md), the finite concrete dictionary and
   expected records separately. The mapper must not read oracle expectations.
   Sol reviews model/mapping adequacy before implementation; retain findings
   and corrections. Commit this checkpoint before code.
3. Luna implements only the settled mapper/checker and ShellSpec examples.
   First retain a failing construction test, then minimal GREEN. A missing
   implementation is a construction RED, not a semantic defect in Licium.
   Do not fabricate a production bug for TDD chronology.
4. Check six complete recorded observations (three cases, two backends) and
   declared observer controls. Keep source faults separate from mapping
   faults. A semantic mutant is recognized only after its entire illegal
   projected observation matches; generic failure is not a kill.
5. Record source binding, raw statuses, exact case coverage, resource results,
   shared-oracle dependencies, remaining judgment and reuse costs. Sol reviews
   the implementation/result independently. Publish a concise Japanese/English
   explanation privately, commit and non-force push private main.

One bounded mapping/checker execution over retained S5 evidence is sufficient
for this packet. There
is no automatic six-case live rerun, S8 migration or implementation of the
entire M01–M12 backlog. Those are later choices informed by this result.

## Meaning of results

- `MATCH`: a valid complete declared observation matches its independent
  expected relation. This does not mean all internal state was observed.
- `MISMATCH`: a valid observation differs in a named semantic assertion.
- `INVALID`: missing, malformed, unsupported or unbound observation cannot
  support judgment. It cannot count as detecting the source fault.

Every INVALID retains a reason and affected channel. Missing evidence,
malformed encoding, unbound source and unmapped contents must not collapse
to a bare nonzero status. Concrete spellings are mapping-profile data.

These are test-evidence dispositions, not three-valued Core semantics.
Model admissibility and equality with a fault-specific expectation are
separate checks. Fault-specific MATCH is necessary evidence of fault
activation; it does not make that observation admissible under the model.

Unit tests remain implementation-specific. Model-driven tests complement
them. Neither finite replay nor model/implementation agreement proves
refinement. S4 J5 is narrowed for this concrete mapping, not discharged for
arbitrary instrumentation or future languages.

## Team and continuity

Astra owns semantic decisions and expected meaning. Sol owns independent
adversarial review. Luna owns approved mechanical transformations, adapter
implementation, bounded commands and evidence. Expected changes return to
Astra; implementation authors cannot change them to match actual output.
Shared working-copy write paths are disjoint, with interface changes serial.

[RESUME.md](RESUME.md) is the current task pointer; [WORK-LOG.md](ops/WORK-LOG.md)
is append-only evidence/decision history. Before implementation and execution,
commit source/expected, record exact task and command, owner, fresh output,
completion criteria and uncertainty. On resume verify Git/jj and actual raw
evidence; do not trust a pane ID, success prose or a stale task summary.
No full Contextus continuity-profile conformance is claimed.

## Resource, history and authority limits

Only small retained-data checks, sequential, no servers or sleeps/races. Use
the unchanged E140 resource guard: 120 seconds, load 2.00, MemAvailable at
least 50%, owned tasks 16 with three sustained breach samples, dedicated
TMPDIR 16 MiB, swap/PSI record, remaining owned processes zero. A guard refusal
or abort is incomplete: no retry loop or ceiling increase. Do not run whole
repo tests. Static checks may run separately; no parallel behavioral workers.

Never alter old source, expected, runs or rejected drafts. New control copies
are explicitly test artifacts, not corrected originals. `.codex/config.toml`
is user-owned: path-only status, no read/edit/stage. Public sibling untouched.
Private main push is authorized; no force push or Version freeze.

## Source lineage

- S4 resolved `licium-private:389e36a`:
  [B1/B3, T01/T02, J5](../../docs/core-modeling-feedback-s4.en.md).
- S5 resolved `licium-private:33a8e7e`:
  [restricted adapter contract](../core-modeling-s5/specs/contract.md).
- S5 resolved `licium-private:70df589`:
  [execution and corrections](../core-modeling-s5/REPORT.md).
- [Earlier evidence-hazard backlog](../experiment-contract/PLAN.md).
- [Current dev-sh binding](../../.contextus/project/DEV-SH-PROFILE.md).

## Current role boundary (2026-09-13T02:00:38+09:00 JST)

Astra owns semantic model, expected meaning and final independent review.
Sol owns mapping/test logic and implementation. Luna owns mechanical runtime,
evidence manifests, bounded commands and Git/jj operations. This role split
does not authorize Luna to alter Sol's in-progress implementation paths.

## Current owner override (2026-09-13)

The cost-directed owner is now Luna for feasible implementation, debugging,
tests and bounded runtime/evidence operations. Astra retains semantic-model
and final-review authority. Sol is paused by the owner request; the historical
role section above is preserved as provenance and does not limit Luna's work.
