---
Type: RESULTS
Updated: 2026-08-12T00:00:00+09:00
Status: draft
Tags: licium, experiment, semantics, version-authority, multi-head, definition, context, replay, e165, e169
Description: Observed E165-E169 cross-product semantic coherence results and non-claim boundary.
---

# E165–E169 Cross-Product Semantic Coherence Results

## Conclusion

The semantics tested separately in E156–E164 were connected into one executable path:

```text
ordinary Definition graph
  -> validation
  -> generated Receipt
  -> exact Semantics-pinned evaluation
  -> mixed-Semantics four-Head Results
  -> explicit merge
  -> detached archive replay
```

Within the finite fixtures, candidate B did not change candidate A's Result;
each Head stayed bound to its own Semantics, Definition, Receipt, and Context;
an unsupported Head did not erase valid siblings; parent Results survived an
explicit merge; and the detached archive reproduced the same bytes.

This is not a Version freeze.  The actual `VERSION-MANIFEST.tsv`, including
`0.0.1 / semantics-001-a`, remained byte-identical before and after every run.
Only a human retains authority to enact a Version binding.

## E165 — Candidate difference and Version authority

Four comparisons were derived from three candidates:

- A versus A had no observable difference.
- A versus B had one additive `selection-witness` relation.
- B versus A removed that relation and produced a breaking proposal.
- different bytes claiming the same `semantics-001-a` Object produced
  `OBJECT_REPRESENTATION_CHANGED` and an ambiguous proposal.

Proposals are limited to `unchanged`, `additive`, `breaking`, or `ambiguous` and
never return a Version number.  Experimental eligibility requires an exact
Version/Object pair in the independently authored synthetic-authority fixture.
Candidate A was actually evaluated before and after candidate B existed; both
its Result reference and literal bytes were identical.

## E166 — Mixed-Semantics four-Head evaluation

One HeadSet simultaneously contained employee/A, father/B, SOC/B, and
unknown/unsupported.  It produced three `VALID_RESULT` artifacts and one
`UNSUPPORTED_SEMANTICS` status.  There is no ambient latest or Version-number
ordering.  Each Result envelope binds its Head, Semantics Object, Definition,
same-run generated Receipt, Context, provenance, and synthetic decision.

One explicit request names the merge Semantics, Definition, Context, and
synthetic decision.  It evaluates exact-pair set union over the three parent
relation sets in C ordering and creates a new merge Result.  All four parent or
status artifacts remain alongside the merge artifact.

## E167 — Definition-as-Data to Identity

Definitions and validator inputs are ordinary graph data.  Four Receipts were
freshly generated from valid Definitions and bind the Semantics family,
synthetic decision, exact Version, Semantics Object, Definition Object and
bytes, validator revision, output shape, capabilities, and seven-member
closure.

Missing references, a negative cycle, an unknown predicate, and an unsupported
capability remained Stored and produced no Prepared or Result.  Missing,
pre-seeded, forged, stale, and modified Receipts produced distinct typed
statuses.  A stale Receipt was rejected on Definition-byte inequality even
though its Definition reference matched.

The POSIX and SQLite evaluators read neither each other nor expected output at
runtime.  They independently derived eleven reports, all byte-identical to the
frozen expected relations and to each other.

## E168 — Context, Delegation, and detached replay

The same Entity `lef` is evaluated in separate employee, father, and SOC Heads
and Contexts.  The employee active delegation, father-local retraction, and SOC
active LLM-agent delegation remain in separate Views, and Identity relations do
not leak across Contexts.

The archive contains 53 byte-bearing Objects and closes over Roots, Heads,
Contexts, inputs, Semantics Objects, Definitions, validator inputs, Receipts,
provenance, parent Results, and the merge request and Result.  Complete replay
reproduced the three parent Results and merge Result byte-identically.  Missing
input and missing Receipt produced distinct typed failures while Current,
HeadSet, and actual Version-authority state remained unchanged.

## E169 — Falsification

Thirteen mutations executed one faulty decision each.  Each detector first
checked its normal positive precondition, then read actual difference,
disposable authority-state, eligibility, Prepared/Result store, Head inventory,
Context/Delegation View, parent-Result store, or archive-resolution artifacts.
All thirteen reached their dedicated frozen markers.

The result does not count mutation names or generic failures.  For example,
MX04 actually inserted B's witness into an A-pinned Head Result; MX09 actually
published a Result from an old Receipt with unequal Definition bytes; and MX13
actually recorded Current as the source used for a missing historical input.

## Execution evidence

The current lightweight component evidence is:

```text
E165_E168_NORMAL_VALID reports=11 executors=2
PASS mutation-markers.tsv
E169_MUTATIONS_VALID mutations=13
E156_E169_QUICK_VALID
DEV_SH_TOOLS_VALID
DEV_SH_PROJECT_VALID
DEV_SH_TESTS_PRESENT 1
E165_E169_DEV_SH_PROFILE_VALID
yash / dash / BusyBox sh: 4 examples, 0 failures
ShellCheck: 0 warning-or-higher findings
```

Exact-final-commit, component-manifest, changed-path impact, final static,
CS-MD/Contextus, and independent final-review evidence remain pending until the
Exit Audit closes them.  No heavy leaf or aggregate is run.

## Unsupported claims

These results do not support a stable API or specification, arbitrary topology
or consensus, general validator soundness or termination, production resource
policy, archive integrity or durability, backend-general portability,
authentication or authorization, managed tenant isolation, legal delegation,
retention, GC, general SemVer correctness, or actual human Version authority.

They also authorize no Version assignment or freeze, public preparation, copy,
commit, push, tag, or release.

## References

- [Plan](PLAN-E165-E169.md)
- [Acceptance](ACCEPTANCE-E165-E169.md)
- [TDD record](TDD-E165-E169.md)
- [Japanese Results](RESULTS-E165-E169.md)

## Current exact evidence — executable commit `e01c3c84`

The earlier pending language remains as execution-history context.  The current
authoritative runtime evidence is:

```text
E165_E169_MANIFEST_VALID files=62
yash / dash / BusyBox sh: 4 examples, 0 failures each
E165_E169_STATIC_VALID
E169_IMPACT_CHANGED_PATHS_VALID rows=70
E169_IMPACT_INHERITANCE_VALID suites=15 heavy_runs=0
E169_IMPACT_VALID run=1 inherit=15 blocked=0
E165_E169_VERIFY_VALID
E140_RESOURCE_GUARD_VALID sid=749245 remaining=0
E165_E169_GATED_VALID mode=all
CS_MD_STATUS=0 MUST=0 SHOULD=30 FILES=10
contextus-binding-check: ok: binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/
```

The executable closure is unchanged.  Independent final review is the only
remaining completion gate, and overall E165–E169 completion is not claimed
until that review returns `ACCEPTED`.  Version and public-authorization
boundaries remain unchanged.

## Post-`cf8d2971` review correction status

The current evidence above is retained as pre-review history.  Independent
review returned `REVISE`: byte parity alone did not establish causal SQLite
Receipt/Context consumption or detached replay, entry of the unpinned branch,
or the MX08/MX12/MX13 decision sites.

The correction adds three controls outside the fixed four-Head topology:
unpinned Semantics, Receipt-closure mismatch, and Context-audience mismatch.
Both executors return the typed status and publish zero Prepared/Result
artifacts.  SQLite materializes generated Receipts before applying the complete
consumption predicate and reconstructs all three parents and the merge using
only the archive closure's byte-bearing Objects.  MX08 binds the same accepted
Definition Object/bytes; MX12 reads a real before/after Result store; and MX13
reads a deficient archive, separate Current store, and the actual replay View
derived from the wrongly selected input.

```text
E165_E168_POSIX_VALID reports=12
E165_E168_SQLITE_EVALUATION_VALID reports=12
PASS head-consumption-controls.tsv
E165_E168_NORMAL_VALID reports=12 executors=2
PASS mutation-markers.tsv
E169_MUTATIONS_VALID mutations=13
E156_E169_QUICK_VALID
```

This is corrected component GREEN, not final acceptance.  Manifest, impact,
static/document gates, and independent re-review at a new exact commit remain.
Version assignment/freeze remains human-only and `NOT_STARTED`; no public
action is authorized.

## Guarded correction evidence

Exact executable correction commit
`034581fd6508780e484eb891a3b62ae71cb45dbe` completed the guarded non-heavy
`all` gate.  Current evidence comprises 12 reports, 13 mutations, 64 manifest
files, 72 changed paths, 15 inherited suites, and zero heavy runs.  Yash, dash,
and BusyBox sh each completed four examples with zero failures.

```text
E165_E169_VERIFY_VALID
E140_RESOURCE_GUARD_VALID sid=1217299 remaining=0
E165_E169_GATED_VALID mode=all
CS_MD_STATUS=0 MUST=0 SHOULD=30 FILES=10
contextus-binding-check: ok: binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/
```

This closes correction execution but does not claim overall completion before
independent re-review.  Version freeze remains human-only and unperformed;
public action remains unauthorized.

## Correction after the second independent review

The `b87397ab` review required negative controls to traverse the same
publication predicate as the happy path and detached replay to consume the
complete merge closure, not merely produce byte parity.  The correction sends
the HEAD01 baseline and HC01–HC03 through one Receipt／Context predicate and
counts Prepared／Result artifacts from the actual private relation.  MX14–MX16
remove one of the three predicates at a time; both executors then publish one
Prepared and one Result only for the targeted rejected request.

Archive replay now requires the merge Receipt, validation closure, Context,
Semantics, Definition bytes, validator, and authority decision.  AR168-04–06
independently remove the merge Receipt, Context, and Semantics and each yields
`ARCHIVE_CLOSURE_MISMATCH`.  MX13 also derives unchanged Current by comparing
actual before／after stores.

```text
E165_E168_NORMAL_VALID reports=12 executors=2
E169_MUTATIONS_VALID mutations=16
E156_E169_QUICK_VALID
```

This is lightweight correction evidence, not final acceptance.  Manifest,
impact, static, the current CS-MD receipt, and independent re-review remain
pending.  Version freeze remains human-only and `NOT_STARTED`; public action
remains unauthorized.

## Guarded second-correction evidence

Exact commit `78d8b304c19792921893015cd61bbad680f334da` completed the
non-heavy `all` gate: 12 reports, 16 mutations, 64 manifest files, 72 changed
paths, 15 inherited suites, zero heavy runs, and 4／0 on each of yash, dash, and
BusyBox sh.  The component guard used SID `1619817` and the outer guard SID
`1619800`; both ended with `remaining=0`.  Current CS-MD is 10 files／0 MUST／
33 SHOULD, and Contextus is GREEN only for `cs-md-only`.

This corrects the prior 30-SHOULD receipt and closes execution of the second
correction.  Independent exact-commit re-review remains pending.  Version
assignment／freeze remains unperformed human authority; no heavy test or public
action was performed.
## Third-review correction — actual Head publication artifacts

The third exact-commit review correctly found that the earlier MX14–MX16
evidence still observed summary counts rather than the actual publication
artifacts themselves.

Both POSIX and SQLite now route normal Heads and all three negative controls
through the same request, eligibility, Receipt-binding, Context-binding, and
publication path.  The Prepared and Result artifacts produced by that path are
observed directly as `head-control-artifacts.tsv`.  It is header-only in the
normal run.  Each of MX14–MX16 produces exactly one Prepared and one Result row
for its targeted control, without changing unrelated controls or normal Heads.
The counts in `head-consumption-controls.tsv` are secondary evidence only.

Lightweight component evidence is GREEN for 13 reports and 16 mutations.
Exact manifest, impact, non-heavy aggregate, current CS-MD／Contextus, and
independent re-review remain pending at this point.  Version assignment and
freeze remain human-only and unperformed; public action remains unauthorized.
## Third-correction exact evidence

The non-heavy `all` gate is GREEN at exact commit `789601c4`, including the
actual Head control artifact relation.  Current authoritative counts are 13
reports, 16 mutations, 65 manifest files, 73 changed paths, 15 inherited
suites, and zero heavy runs.  Yash, dash, and BusyBox sh each completed four
examples with zero failures.  The guard ended with SID `1900859` and
`remaining=0`.  CS-MD reported ten files, zero MUST errors, and 33 SHOULD
warnings; the Contextus `cs-md-only` binding check was GREEN.

This evidence supports bounded model validation only.  The Version manifest
was not changed; Version assignment and freeze remain human-only and
unperformed.  Independent exact-commit review remains pending, and public
preparation, copy, push, tag, and release are not authorized.
## Final independent verdict

The independent review of exact commit `2fe38d87` returned `ACCEPTED`.
Acceptance 1–59 and C01–C17 are GREEN within the explicitly bounded finite
model-validation scope.  Third-review F1 is closed by the shared actual
publication decision, directly observed artifact relation, single-predicate
omissions, and normal-Head isolation.

This is not a Version freeze.  Version assignment and freeze remain
human-only and `NOT_STARTED`; public preparation, copy, push, tag, and release
remain unauthorized.
