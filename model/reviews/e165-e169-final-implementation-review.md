---
Type: REVIEW
Updated: 2026-08-12T00:00:00+09:00
Status: draft
Tags: licium, review, semantics, version-authority, multi-head, definition, context, replay, e165, e169
Description: E165–E169 implementationとevidence boundaryの独立最終review ledger。
---

# E165–E169 Final Implementation Review

## Review target

The final reviewer must inspect an exact clean commit and independently trace:

- all eleven POSIX and SQLite normal relations to causal fixture inputs;
- generated Receipt serialization, bindings, closure, and same-run consumption;
- one mixed-Semantics four-Head topology and explicit merge;
- detached replay from the complete archive rather than Current;
- all thirteen mutation decision sites, positive preconditions, actual illegal
  artifacts, and dedicated markers;
- exact changed-path and inherited closure disposition;
- Version-human-authority and public nonauthorization boundaries;
- current Results JA／EN, TDD, Exit Audit, claim map, CS-MD, and Contextus evidence.

Report substitution, case-name outcomes, generic mutation failures, automatic
Version assignment, or invented public authorization are blocking findings.

## Initial final-review state

`PENDING`

This placeholder records the required independent review slot.  It is not an
acceptance verdict.  The initial state is preserved when a reviewer later adds
an exact-commit verdict.

## Independent final implementation review — exact commit `cf8d2971`

`REVISE`

### Review boundary

- Reviewed clean content commit:
  `cf8d2971cae220bfddd1d0cde93831c886a926b8`.
- The complete Plan, Acceptance, TDD ledger, Japanese and English Results,
  Exit Audit, claim map, Version-authority ledger, accepted requirements
  review, every fixture and expected relation, and every executable under
  `model/cross-product-semantic-coherence` were read.  Relevant E156–E164
  closure declarations, evidence bindings, Version manifest, Results, Audit,
  claim map, and accepted final review were also inspected.
- No heavy leaf or aggregate was run.  No public sibling, copy, commit, push,
  tag, release, or other public action was performed.
- The supplied guarded runtime ledger for executable commit `e01c3c84` is
  retained as execution evidence.  Marker success does not close the causal
  false-green paths below.

Independent static recomputation confirmed 70 unique baseline-to-final paths,
all with one `RUN` disposition; 15 byte-identical inherited suite closures
containing 2,974 declared leaf rows; no reviewed-scope drift; component
manifest 62; and zero heavy runs.  The actual E156 Version manifest is the same
Git blob `72154d8aaf12c9580cda71bd4702a064d212d044` at the requirements baseline
and final target, with no intervening change.  The executable, fixture, and
ShellSpec closure is unchanged from the real executable commit
`e01c3c84fdedaa75d928491cc3d37858eeb99ce0` to the final target.

### Blocking findings

| ID | Severity | Exact finding | Required disposition |
|---|---|---|---|
| H1 | high | Acceptance 19 has no fixture, expected row, or executed control.  The only `SEMANTICS_PIN_REQUIRED` behavior is an unentered POSIX branch at `evaluate-posix.sh:573`; all four Heads are pinned or explicitly unsupported, and SQLite has no corresponding unpinned decision. | Add an expected-first unpinned request outside the fixed four-Head topology, observe the typed status and zero Result in both independent evaluators, preserve the existing expected rows, and rerun the non-heavy closure. |
| H2 | high | SQLite does not enforce the exact Receipt-to-Head or Context binding claimed for same-run consumption.  `generated_receipts` is a view, and `head_identity_relations`／`head_artifacts` join it only by `consumed_by` and `receipt_ref` (`evaluate-sqlite.sh:431-478`).  They do not compare family, synthetic decision, exact Version, Semantics Object, Definition Object／bytes, validator revision, shape, capabilities, closure, or all pinned Context fields.  The Receipt-negative predicate also omits closure equality at lines 398–408.  A mismatched Receipt or Context can therefore reach a SQLite Result while the frozen happy-path report remains unchanged. | Materialize a fresh generated-Receipt store, consume that exact same-run artifact through the complete binding predicate, validate every Context pin, add decision-site negative controls including closure mismatch, and show zero Prepared／Result for every rejected path in both executors. |
| H3 | high | SQLite `archive-replay.tsv` is an inventory/count lookup, not a detached replay (`evaluate-sqlite.sh:641-695`).  Complete cases return archived `object_bytes_ref` values directly; no archived Head, Context, input, Semantics, Receipt closure, parent Result, or merge algebra is evaluated to reconstruct and compare Result bytes.  Removed-object role and count select the failure status.  POSIX performs a bounded reconstruction, but SQLite parity can remain green without doing so. | Implement an independent SQL reconstruction from only the detached byte-bearing closure, recompute all three parents and the explicit merge, compare reconstructed literal bytes, and prove deficient archives fail without consulting Current. |
| H4 | high | MX12 is report substitution, not an actual merge-parent mutation.  `evaluate-mutation.sh:198-205` reads the final normal `identity-results.tsv` and writes a new row whose `after_bytes` field is simply the merge bytes.  It never creates a pre-merge parent store, executes the faulty publication decision, overwrites a parent Object, or reads the post-merge store.  The verifier only checks the two constructed fields (`verify-mutations.sh:145-150`). | Execute MX12 against an actual disposable parent／merge Result store, snapshot real parent bytes before the merge, inject the overwrite at merge publication, and detect the changed parent from the post-publication store. |
| H5 | high | MX13 is also a case-driven report construction.  `evaluate-mutation.sh:207-216` copies `current_before_ref` and its bytes from the replay fixtures and labels the row `CURRENT_SUBSTITUTED`; it does not construct the deficient archive, run a faulty historical resolver, or produce and inspect the replay View required by the registry.  The detector checks only those authored fields (`verify-mutations.sh:153-159`). | Build the deficient archive in disposable state, inject Current selection at the historical-input decision, execute the replay evaluator, and derive the illegal resolution source, replayed View, status, and unchanged Current from actual artifacts. |
| H6 | medium | MX08's positive precondition is disconnected from the mutated Definition.  The verifier proves only that some normal case was accepted; the mutant iterates an unordered set of every ordinary graph Definition and emits the first one lacking `Meta` (`evaluate-mutation.sh:158-167`).  The detector never requires that same Definition ref to be accepted normally (`verify-mutations.sh:111-117`).  An invalid ordinary Definition can therefore kill the mutation. | Select a deterministic Definition ref proven accepted by the normal validator, mutate validation for that exact ref, and require the detector to join the normal accepted artifact and mutant rejection on the same Definition Object／bytes. |
| D1 | medium | The exact runtime trace is internally invalid.  `TDD-E165-E169.md:306` names non-existent commit `e01c3c84732e`; the real commit is `e01c3c84fdedaa75d928491cc3d37858eeb99ce0`.  The Japanese／English Results and Exit Audit use only the valid eight-character prefix, while the TDD calls the invalid twelve-character string exact. | Correct the exact commit binding, update both Results, Audit, TDD, and claim evidence so causal claims no longer overstate H2–H5, then refresh manifest, changed-path, CS-MD, and Contextus evidence at a new exact review target. |

### Area dispositions

| Area | Disposition |
|---|---|
| Candidate outputs, Object-byte collision, A-before／after-B stability, four compatibility proposals, and synthetic authority decisions | accepted within the finite fixtures; no expected or case-name outcome oracle was found at these decision sites |
| POSIX Receipt generation／consumption, four-Head evaluation, Head-local Context／Delegation, explicit set-union merge, and detached replay | accepted as bounded causal implementation evidence |
| SQLite Receipt／Head／Context consumption and detached replay | `REVISE` under H2–H3; byte parity is not causal equivalence |
| Four-Head inventory and normal explicit merge | accepted; three Results plus one unsupported status and a separate merge Result are retained |
| MX01–MX07 and MX09–MX11 | accepted as bounded actual-artifact decision mutations with their stated positive preconditions |
| MX08, MX12, MX13 | `REVISE` under H4–H6 |
| Exact 70-path impact, 15 inherited closures, evidence markers, manifest, three-shell／ShellCheck ledger, CS-MD 10／0 MUST／30 SHOULD, and Contextus `cs-md-only` boundary | accepted as supplied and independently reconciled where static; no heavy execution was performed |
| Version authority | accepted: the actual manifest remains `initial-candidate / not-released`; synthetic decisions do not enact an actual Version |
| Japanese／English Results and traceability | boundaries are aligned, but final acceptance is blocked by the invalid exact commit citation and the causal overclaims identified above |

### Acceptance disposition

| Scope | Current disposition |
|---|---|
| 1–17 | GREEN within the documented finite boundary |
| 18–19 | `REVISE` — H1–H2 |
| 20–27 | GREEN within the documented finite boundary |
| 28–29 | `REVISE` — H2 |
| 30–34 | GREEN for the frozen outputs and cross-executor byte parity; this does not cure H2 |
| 35 | `REVISE` — SQLite does not validate the complete Context pin |
| 36–40 | GREEN within the documented finite boundary |
| 41 | `REVISE` — H3 |
| 42 | GREEN for unchanged Current／HeadSet／actual Version state |
| 43–46 | `REVISE` — H4–H6 |
| 47–49 | GREEN for frozen expected and marker identities; marker identity does not cure invalid mutation evidence |
| 50 | `REVISE` — H2–H3 prevent independent causal equivalence |
| 51–55 | GREEN for the supplied non-heavy gate and exact closure evidence |
| 56 | `REVISE` — D1 and the causal overclaims require synchronized correction |
| 57 | GREEN: CS-MD 0 MUST and Contextus claim limited to `cs-md-only` |
| 58–59 | `REVISE`; independent final acceptance and overall completion do not hold |
| 60–63 | GREEN as nonclaim and nonauthorization boundaries |
| C01–C06 | GREEN |
| C07–C08 | `REVISE` — H2 |
| C09–C10 | GREEN for the fixed topology and complete 53-Object archive inventory |
| C11 | `REVISE` — H4–H6 |
| C12–C17 | GREEN; C15 registry identity is intact even though three implementations do not yet satisfy C11 |

### Verdict and authority boundary

The final verdict for exact content commit `cf8d2971` is `REVISE`.  Successful
markers, shell portability, and exact closure inheritance do not compensate
for the missing unpinned observation, SQLite causal gaps, or MX08／MX12／MX13
false-green paths.  A new exact correction commit and independent re-review are
required before Acceptance 58–59 can become GREEN.

Version assignment／freeze remains human-only and has not started.  Public
preparation, copy, local public commit, push, tag, release, and every other
public action remain unauthorized.

## Independent final re-review — exact commit `b87397ab`

`REVISE`

### Re-review boundary

- Reviewed initially clean commit:
  `b87397ab9cf654cb6545349e5d0b2362c234861e`.
- `cs-query` recall was performed before broad repository inspection.  The
  selected E165–E169 Plan, Acceptance, requirements review, TDD, Results JA／EN,
  Exit Audit, prior final review, profile, and testing contract were resolved
  from their Git blobs before use.
- Every fixture, frozen expected relation, manifest／authority／claim ledger,
  executable, ShellSpec file, and specification under
  `model/cross-product-semantic-coherence` was read.  Relevant E156–E164
  Acceptance, Results, Exit Audit, accepted final review, actual Version
  manifest, claim map, closure roots, evidence bindings, and inventory
  algorithm were also inspected.
- No heavy leaf or aggregate was run.  No public copy, commit, push, tag,
  release, or other public action was performed.

The current non-heavy gate was independently re-executed without the resource
guard and returned:

```text
E165_E168_NORMAL_VALID reports=12 executors=2
E169_MUTATIONS_VALID mutations=13
E156_E169_QUICK_VALID
E165_E169_MANIFEST_VALID files=64
yash: 4 examples, 0 failures
dash: 4 examples, 0 failures
BusyBox sh: 4 examples, 0 failures
E165_E169_STATIC_VALID
E165_E169_GOVERNANCE_VALID
E169_IMPACT_CHANGED_PATHS_VALID rows=72
E169_IMPACT_INHERITANCE_VALID suites=15 heavy_runs=0
E169_IMPACT_VALID run=1 inherit=15 blocked=0
E165_E169_VERIFY_VALID
```

Independent inventory recomputation confirmed the same 15 inherited suites
and 2,974 declared leaf rows byte-identically at the requirements baseline and
target.  The component contains 66 regular files: the 64-row manifest excludes
itself and the separately self-normalized changed-path report.  The supplied
guarded ledger remains bound to executable correction commit
`034581fd6508780e484eb891a3b62ae71cb45dbe` and records
`E140_RESOURCE_GUARD_VALID sid=1217299 remaining=0`.  No executable or ShellSpec
path changed between that commit and this review target; the fresh current-tree
gate above refreshes the later documentation／manifest／impact bytes without
claiming that the historical SID was rerun.

The actual E156 `VERSION-MANIFEST.tsv` is blob
`72154d8aaf12c9580cda71bd4702a064d212d044` at the corrected-requirements
baseline, the prior `cf8d2971` review target, executable correction `034581fd`,
and this target.  Its three rows remain `initial-candidate / not-released`.
All three rows of `VERSION-AUTHORITY.tsv` retain human countersign and public
preparation as `NOT_STARTED`, and push／tag／release as `NOT_AUTHORIZED`.

A fresh ten-file CS-MD run returned 0 MUST but **33 SHOULD**, not the recorded
30 SHOULD.  The current Contextus binding check is GREEN only for
`binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/`.

### Prior correction disposition

| Prior finding | Re-review disposition |
|---|---|
| H1 — unpinned evaluation | `REVISE`。The fixture and expected row now exist, but neither executor sends the unpinned request through the normal Head publication path.  POSIX derives a parallel control and prints literal publication counts `0,0` at `evaluate-posix.sh:627-660`; SQLite does the same in a separate `presented` CTE at `evaluate-sqlite.sh:1033-1059`. |
| H2 — materialized complete Receipt／Context consumption | `REVISE` (partial correction)。SQLite now materializes `generated_receipts` at line 376 and its normal `head_identity_relations` path checks family, decision／exact Version, Semantics, Definition bytes, validator tuple, closure input, and every Context pin at lines 442-530.  However the Receipt-closure and Context-audience controls do not enter that path or inspect `head_artifacts`; both executors assign typed status independently and emit fixed Prepared／Result counts.  Removing a rejection predicate from the real publication path would leave all three controls GREEN. |
| H3 — detached SQLite replay | `REVISE` (partial correction)。Lines 720-879 now reconstruct three parent Views and the set-union merge from the detached archive `available` CTE, compare literal bytes, and never use Current as a historical input.  But merge reconstruction at lines 831-846 consumes only the merge Result and an arbitrary merge-request row.  It does not require or validate the archived merge Receipt, target Context Object, target Semantics／Definition, or authority decision, although all are declared members required by `MRG01`.  The two deficient fixtures remove only a parent input and a parent Receipt, so this incomplete merge-closure path can remain GREEN. |
| H4 — MX12 report substitution | resolved。The mutant creates a disposable before store, overwrites `result-employee-a-001` at merge publication, and the detector reads the changed post store. |
| H5 — MX13 report construction | `REVISE` (partial correction)。The mutant now constructs a deficient archive and separate Current store and derives the actual illegal SOC View from the selected Current object.  However `evaluate-mutation.sh:258` still authors `current_after` as literal `unchanged`; there is no before／after Current store, and `verify-mutations.sh:168` accepts that literal.  The prior requirement to derive unchanged Current from actual state is not closed. |
| H6 — MX08 disconnected Definition | resolved。The mutant deterministically selects `definition-v1` only after joining the same Object and bytes to a normal accepted validation, and the detector repeats that exact join. |
| D1 — invalid exact runtime ID | resolved。The active correction ledger uses full commit `e01c3c84fdedaa75d928491cc3d37858eeb99ce0`; the invalid `e01c3c84732e` remains only inside history that explicitly identifies it as nonexistent. |

### Blocking false-green findings

| ID | Severity | Exact finding | Required disposition |
|---|---|---|---|
| R1 | high | The new unpinned, Receipt-closure, and Context-audience rows are control-report calculations, not executions of the normal Head eligibility／publication decision.  Their Prepared／Result counts are constants in both implementations. | Build mutated Head requests or a shared consumption function／relation, pass each through the same Receipt／Context predicate and artifact publication store as normal Heads, and derive status plus zero Prepared／Result from the resulting store.  Add omission mutants proving each real predicate is necessary. |
| R2 | high | SQLite detached replay does not consume the complete merge closure it claims to replay.  The merge Receipt, target Context Object and pins, target Semantics／Definition, and authority decision can be missing or mismatched without participating in `merge_reconstruction`. | Make the complete SQL replay require and validate all merge pins and the generated merge Receipt／closure from archive bytes.  Add deficient or mismatched merge-Receipt／Context／Semantics cases that fail without Current. |
| R3 | medium | MX13 derives the illegal resolution source and View from actual archive／Current stores, but its unchanged-Current observation is still authored text rather than a before／after state comparison. | Snapshot the disposable Current store, run the faulty resolver, persist the post store, and derive `current_after` by comparing the actual states. |
| R4 | medium | The exact documentation ledger says `CS_MD_STATUS=0 MUST=0 SHOULD=30 FILES=10`, while a fresh run over those ten files returns 0 MUST／33 SHOULD.  The normative 0-MUST gate passes, but the claimed exact count is not reproducible from the current target and available checker. | Refresh the exact CS-MD receipt and synchronized TDD／Results／Audit／claim evidence, or bind and explain the exact checker receipt that produced 30. |

No additional blocker was found in candidate differencing／classification,
synthetic authority, the fixed four-Head happy path, MX01–MX07, MX09–MX11,
MX08's corrected same-Definition join, or MX12's corrected actual store.

### Full Acceptance and Correction disposition

| Scope | Re-review disposition |
|---|---|
| 1–17 | GREEN within the documented finite and history-preserving boundary |
| 18–19 | `REVISE` — R1 leaves the actual unpinned and Receipt-bound Head decision unproved |
| 20–27 | GREEN within the finite candidate／topology boundary |
| 28–29 | `REVISE` — normal materialization is causal, but rejected Receipt consumption does not traverse the publication store |
| 30–34 | GREEN for the frozen validation failures, portable parity, fixed topology, and explicit pins |
| 35 | `REVISE` — the happy path checks all Context fields, but the mismatch control is detached from that predicate |
| 36–40 | GREEN for Head-local Views, explicit merge, immutable normal parents, and the declared 53-Object archive inventory |
| 41 | `REVISE` — R2 leaves complete merge-closure replay unproved |
| 42 | GREEN for normal Current／HeadSet／actual Version-state non-mutation |
| 43–46 | `REVISE` — R3 leaves the MX13 state observation partly report-authored; the other twelve mutations, including corrected MX08／MX12, have actual-artifact evidence |
| 47–49 | GREEN for frozen expected／marker identity and expected-first coverage; these do not cure R1–R3 |
| 50 | `REVISE` — byte parity does not establish causal equivalence for the detached controls or incomplete merge closure |
| 51–55 | GREEN: current quick, 64-file manifest, 72 changed paths, 15 inherited closures, three shells 4／0, and zero heavy runs |
| 56 | `REVISE` — R4 and the remaining causal overclaims require synchronized Results／TDD／Audit／claim evidence |
| 57 | GREEN for the normative boundary: 0 MUST and Contextus limited to `cs-md-only`; the SHOULD-count mismatch remains R4 |
| 58–59 | `REVISE`; independent final acceptance and overall completion do not hold |
| 60–63 | GREEN as nonclaim, human-Version-authority, and public-nonauthorization boundaries |
| C01–C06 | GREEN |
| C07–C08 | `REVISE` — R1; fresh materialization is present, but negative same-path consumption evidence is not |
| C09 | GREEN for one four-Head topology with three Results and one typed unsupported status |
| C10 | `REVISE` — R2; inventory presence is 53／53, but complete merge closure is not consumed by SQLite replay |
| C11 | `REVISE` — R3; MX13's illegal View is actual, but its state postcondition is not |
| C12–C17 | GREEN: exact baseline, object bindings, 72 exactly-once `RUN` dispositions, 15 unchanged inherited closures, exact mutation registry, actual-manifest invariance, and retained nonclaims |

### Re-review verdict and authority boundary

The independent final re-review verdict for exact commit
`b87397ab9cf654cb6545349e5d0b2362c234861e` is `REVISE`.  Successful parity,
mutation markers, manifest／impact closure, shell portability, and the supplied
guarded SID do not close R1–R4.  A new exact correction commit and another
independent re-review are required before Acceptance 58–59 can become GREEN.

Version assignment／freeze remains human-only and `NOT_STARTED`.  Public
preparation, copy, local public commit, push, tag, release, and every other
public action remain unauthorized.

## Independent final re-review — exact commit `5214a0a8`

`REVISE`

### Review boundary

- Reviewed exact clean content commit:
  `5214a0a8e48cd6a3704ac00cc0ebaa10db1d8fe7`.
- `cs-query` recall was attempted before broad repository search for
  `e165-e169`, `cross-product-semantic-coherence`, `e165`, and `e169`; the
  active CS-Repo／flow index returned no matching record.  Every selected
  artifact was therefore resolved from the exact Git tree before use.
- README, Design, agent instructions, the active Domain Binding, complete
  Plan, Acceptance, requirements-review history, TDD, Results JA／EN, Exit
  Audit, both prior final-review `REVISE` histories, every fixture and frozen
  expected relation, all manifests／authority／claim ledgers, every executable,
  ShellSpec example, and both component specifications were read.
- The non-heavy `verify-all.sh` gate was re-executed in an isolated detached
  clone of the exact target.  No heavy leaf or aggregate was run.  Later
  uncommitted executor drift in the shared worktree was excluded from this
  exact-commit verdict and was not modified by this reviewer.
- No public copy, public commit, push, tag, release, Version countersign, or
  other public operation was performed.

The exact-target non-heavy gate returned:

```text
E165_E168_NORMAL_VALID reports=12 executors=2
E169_MUTATIONS_VALID mutations=16
E156_E169_QUICK_VALID
E165_E169_MANIFEST_VALID files=64
yash: 4 examples, 0 failures
dash: 4 examples, 0 failures
BusyBox sh: 4 examples, 0 failures
E165_E169_STATIC_VALID
E165_E169_GOVERNANCE_VALID
E169_IMPACT_CHANGED_PATHS_VALID rows=72
E169_IMPACT_INHERITANCE_VALID suites=15 heavy_runs=0
E169_IMPACT_VALID run=1 inherit=15 blocked=0
E165_E169_VERIFY_VALID
```

Independent inventory reconciliation found 12 named normal reports, 16 unique
fixture mutations and 16 matching frozen markers, 66 regular component files
with the manifest and self-normalized impact report excluded from the 64-row
manifest, 72 unique changed paths with 72 `RUN` dispositions, and 15 inherited
suites containing 2,974 declared leaf rows.  All inherited inventories were
byte-identical at the corrected-requirements baseline and target.  Heavy runs
remain zero.

The retained guarded ledger is internally consistent with the unchanged
executable closure: component SID `1619817` and outer SID `1619800` both record
`remaining=0`; the component command log contains the 12-report／16-mutation／
64-manifest／72-path／15-inherited markers, and the retained outer metrics have
no breach or abort.  The guard was not rerun for this review; the isolated
exact-target `verify-all.sh` execution above refreshed the later committed
manifest／impact bytes without claiming a new SID.

The actual E156 `VERSION-MANIFEST.tsv` is Git blob
`72154d8aaf12c9580cda71bd4702a064d212d044` at the requirements baseline,
both earlier review targets, both correction commits, and this target.  Its
three rows remain `initial-candidate / not-released`.  All three rows of
`VERSION-AUTHORITY.tsv` keep human countersign and public preparation at
`NOT_STARTED`, and push／tag／release at `NOT_AUTHORIZED`.

### Second-review R1–R4 disposition

| Finding | Exact-target disposition |
|---|---|
| R1 — shared actual Head publication predicate and omission mutants | `REVISE`.  POSIX normal Head publication is derived in the block at `evaluate-posix.sh:517-629`, while HC01–HC03 are recomputed by a second independent block at lines 637–693.  SQLite normal publication uses `head_identity_relations`／`head_artifacts` at lines 448–572, while controls use a separate report-only CTE at lines 1086–1169.  `LICIUM_HEAD_PREDICATE_OMISSION` affects only those secondary control calculations in both executors.  A targeted exact-tree probe omitted each Semantics-pin, Receipt-closure, and Context-audience predicate: `head-results.tsv` and `identity-results.tsv` remained byte-identical to normal in all six backend／omission combinations, while only `head-consumption-controls.tsv` changed to `VALID_RESULT / 1 / 1`.  MX14–MX16 therefore kill a parallel report predicate, not the actual normal Head publication predicate or store. |
| R2 — complete detached merge closure and AR168-04–06 | closed within the finite archive.  POSIX `validate_merge_closure` and replay bind the merge Receipt and its closure members, target Context and Semantics, exact Definition bytes, validator tuple, and synthetic authority decision.  SQLite `merge_reconstruction` independently joins and checks the same Receipt／Context／Semantics／Definition／validator／authority chain from `available` archive bytes.  Both executors return `ARCHIVE_CLOSURE_MISMATCH` for AR168-04 missing merge Receipt, AR168-05 missing merge Context, and AR168-06 missing Semantics, with Current unchanged.  AR168-06 also removes the Semantics Object used by B parents, so that row is not isolated mutation proof of the merge-only predicate; direct code tracing supplies the bounded merge-consumption evidence. |
| R3 — MX13 Current before／after comparison | closed.  MX13 creates separate `current-store.before.tsv` and `current-store.after.tsv`, derives `current_after` from `cmp`, executes the faulty missing-input resolver against the post store, and derives the illegal View and resolution source from actual archive／Current artifacts.  The detector independently compares the stores; their SHA-256 bytes were identical in the targeted run. |
| R4 — current CS-MD receipt | closed for the recorded ten-file receipt.  With `cs-lint` release `release-20260723T234709Z`, source revision `ae33143b69d35862301828895c7013f6087b4780`, the active Domain Binding plus Plan, Acceptance, requirements review, TDD, Results JA／EN, Exit Audit, profile, and testing specification reproduce `CS_MD_STATUS=0 MUST=0 SHOULD=33 FILES=10`.  Substituting the final-review placeholder for the Domain Binding is a different ten-file set and yields 30 SHOULD; the exact file set is therefore material to this receipt.  The current binding checker remains GREEN only for `binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/`. |

### Blocking false-green finding

| ID | Severity | Exact finding | Required disposition |
|---|---|---|---|
| F1 | high | R1 is not closed at the reviewed commit.  The normal Head path and HC01–HC03 do not traverse one shared eligibility／publication implementation, and the omission switch cannot change the actual normal Head artifact inventory.  The resulting 16-marker GREEN and synchronized Results／TDD／Audit claims overstate MX14–MX16 decision-site reachability. | Feed the control requests through the same Head consumption and publication path that produces the normal `head-results`／`identity-results` artifacts, count Prepared／Result from that path's actual private store, and inject MX14–MX16 into those predicates.  Demonstrate that each omission changes the targeted actual publication while leaving unrelated Heads unchanged, then refresh manifest／impact／documents and obtain another exact-commit review. |

No additional blocker was found in candidate differencing／classification,
synthetic Version authority, fresh Receipt generation, the fixed four-Head
happy path, Context-local Views, explicit merge, complete detached merge
closure, MX01–MX13 including the corrected MX08／MX12／MX13 paths, manifest／
impact inheritance, or the human-only Version boundary.

### Full Acceptance disposition

| Scope | Final disposition for `5214a0a8` |
|---|---|
| 1–17 | GREEN within the documented finite, expected-first, history-preserving, and synthetic-authority boundary |
| 18–19 | `REVISE` — F1 leaves the actual unpinned／Receipt-bound Head publication decision unproved |
| 20–27 | GREEN within the finite candidate and one-topology boundary |
| 28–29 | `REVISE` — fresh materialization is present, but the Receipt-closure rejection control does not traverse the actual Head publication path |
| 30–34 | GREEN for the frozen validation failures, cross-executor bytes, fixed topology, and explicit pins |
| 35 | `REVISE` — normal Context pins are checked, but the audience-mismatch control is detached from the actual publication path |
| 36–40 | GREEN for Head-local Views, local retraction, explicit merge, immutable normal parents, and the declared archive inventory |
| 41 | GREEN for independent detached parent／merge reconstruction and complete bounded merge closure; R2 closed |
| 42 | GREEN for unchanged normal Current／HeadSet／actual Version state and the actual MX13 before／after comparison; R3 closed |
| 43–46 | GREEN for the thirteen Plan mutations MX01–MX13 and their actual-artifact detectors; the invalid supplemental MX14–MX16 evidence is disposed under F1 rather than counted as Plan mutation closure |
| 47–49 | GREEN for frozen expected relations, original marker identity, and expected-first coverage; these rows do not cure F1 |
| 50 | `REVISE` — POSIX／SQLite byte parity across parallel control reports does not establish causal equivalence at the actual Head publication path |
| 51–55 | GREEN: current quick／static gate, manifest 64, changed paths 72, inherited suites 15, three shells 4／0, and heavy runs 0 |
| 56 | `REVISE` — Results／TDD／Audit／claim evidence currently overstate shared-path MX14–MX16 closure |
| 57 | GREEN: reproducible 0 MUST／33 SHOULD ten-file receipt and Contextus limited to `cs-md-only`; R4 closed |
| 58–59 | `REVISE`; this independent verdict is not acceptance and overall completion does not hold |
| 60–63 | GREEN as nonclaim, human-Version-authority, and public-nonauthorization boundaries |

### Full Correction disposition

| Scope | Final disposition for `5214a0a8` |
|---|---|
| C01–C06 | GREEN for legacy-binding separation, synthetic authority, manifest invariance, and non-circular four-case classification |
| C07 | GREEN for fresh same-run Receipt generation and materialization |
| C08 | `REVISE` — generated Receipt fields are complete, but F1 leaves rejected same-path Head consumption and publication unproved |
| C09 | GREEN for one four-Head topology with three Results and one typed unsupported status |
| C10 | GREEN for the byte-bearing archive inventory and complete detached parent／merge closure; R2 closed |
| C11 | GREEN for the exact MX01–MX13 registry and corrected actual MX13 state evidence; R3 closed |
| C12–C17 | GREEN for exact baseline／objects, 72 exactly-once dispositions, 15 unchanged inherited closures, review ordering, retained nonclaims, exact MX01–MX13 rows, and actual-manifest invariance |

### Verdict and authority boundary

The independent final verdict for exact content commit
`5214a0a8e48cd6a3704ac00cc0ebaa10db1d8fe7` is `REVISE`.  The non-heavy gate,
16 markers, exact impact closure, guard ledger, R2／R3 corrections, and
reproducible R4 receipt do not close F1.  A new exact correction commit and
independent re-review are required before Acceptance 58–59 can become GREEN.

Version assignment／freeze remains human-only and `NOT_STARTED`.  Public
preparation, copy, local public commit, push, tag, release, and every other
public action remain unauthorized.

## Independent final exact-commit re-review — exact commit `2fe38d87`

`ACCEPTED`

### Review boundary

- Reviewed initially clean detached commit
  `2fe38d872c6119ecd2062b351da24ea27bf7883f`.
- `cs-query` was unavailable in this environment.  The user-specified files,
  exact Git objects, and component paths were therefore read directly; no
  recalled decision was used without resolving its repository artifact.
- Agent instructions, README, Design, active Domain Binding, complete Plan and
  Acceptance, requirements-review history, the full additive final-review
  history, TDD, Results JA／EN, Exit Audit, claim and Version ledgers, fixtures,
  expected relations, executors, mutation implementation, verifiers,
  manifests, component specifications, and ShellSpec examples were inspected.
- The documented non-heavy `verify-all.sh` gate and focused MX14–MX16 probes
  were run against the exact target.  No heavy leaf or aggregate, public copy,
  public commit, push, tag, release, Version countersign, or other public
  mutation was performed.
- Exact guarded runtime commit
  `789601c46e056daee0b5f2967af45e1f8a1e8739` and the target have no difference
  in executors, fixtures, or `head-control-artifacts.tsv`.  The later commits
  refresh documentation, manifest, and self-bound impact evidence.  The guard
  was not rerun or re-attributed to the target; the fresh exact-target
  non-heavy gate below supplies current-tree verification.

The exact-target gate returned:

```text
E165_E168_NORMAL_VALID reports=13 executors=2
E169_MUTATIONS_VALID mutations=16
E156_E169_QUICK_VALID
E165_E169_MANIFEST_VALID files=65
yash: 4 examples, 0 failures
dash: 4 examples, 0 failures
BusyBox sh: 4 examples, 0 failures
E165_E169_STATIC_VALID
E165_E169_GOVERNANCE_VALID
E169_IMPACT_CHANGED_PATHS_VALID rows=73
E169_IMPACT_INHERITANCE_VALID suites=15 heavy_runs=0
E169_IMPACT_VALID run=1 inherit=15 blocked=0
E165_E169_VERIFY_VALID
```

The exact ten-file CS-MD set reproduced `0 MUST／33 SHOULD`; the binding check
returned `binding=licium-cs-md lifecycle=active scope=cs-md-only
flow-root=docs/`.  Earlier 30-SHOULD rows remain additive execution history and
are superseded by the later 33-SHOULD receipt.  The actual E156 Version manifest
is Git blob `72154d8aaf12c9580cda71bd4702a064d212d044` at both the corrected
requirements baseline and this target.  Its three rows remain
`initial-candidate / not-released`.  Every human countersign and public
preparation field in `VERSION-AUTHORITY.tsv` is `NOT_STARTED`; push, tag, and
release remain `NOT_AUTHORIZED`.

### Third-review F1 disposition

| Question | Exact-target evidence and disposition |
|---|---|
| One actual request／eligibility path | closed.  POSIX loads normal Heads and HC01–HC03 into one request inventory and evaluates them in one loop at `evaluate-posix.sh:544-670`; the Semantics-pin, Receipt, closure, and Context predicates are at lines 594–618.  SQLite builds one `head_requests` relation and one `head_consumption` predicate at `evaluate-sqlite.sh:448-523`; normal Identity publication joins that relation at lines 532–626. |
| Actual publication artifact relation | closed.  POSIX inserts the control Prepared／Result rows into the private `control_artifacts` relation at the successful publication branch, lines 619–623; only afterward are summary counts derived at lines 671–675.  SQLite defines `head_control_artifacts` directly from successful rows of the same `head_consumption` relation at lines 525–530; both `head-control-artifacts.tsv` and the secondary summary query that relation at lines 1173–1192.  The report is therefore not authored from a case label or fixed post-hoc count. |
| Exact omission and detector specificity | closed.  `evaluate-mutation.sh:265-272` selects exactly one of `semantics-pin`, `receipt-closure`, or `context-audience`.  The omission variable is allow-listed and each value bypasses only its named logical predicate.  `verify-mutations.sh:173-200` requires exactly two actual rows per backend: one target Prepared and one target Result, with total rows equal to two, then compares POSIX and SQLite relations.  No unrelated control row can satisfy the detector. |
| Normal-Head isolation | closed.  A focused exact-target probe compared normal and omitted-predicate outputs in all six backend／MX14–MX16 combinations.  `head-results.tsv` and `identity-results.tsv` remained byte-identical, while only the target control published Prepared＋Result.  This is the required isolation property: a control request does not rewrite a normal Head. |
| Executor independence | closed.  POSIX derives its private relations with shell／awk; SQLite imports the same causal fixtures and derives separate SQL views.  Neither evaluator reads `expected/`, the other evaluator, or the other evaluator's output.  Cross-backend comparison occurs only in the verifiers after both publications. |

F1 is resolved.  The controls and normal Heads share the actual eligibility and
publication decision in each executor, while their artifact schemas remain
intentionally isolated.  MX14–MX16 now demonstrate decision-site reachability
without requiring or permitting mutation of unrelated normal Heads.

### Prior finding closure retained as history

| Historical finding | Final disposition |
|---|---|
| H1／H2, R1, and F1 — unpinned／Receipt／Context controls were detached from normal publication | closed by the shared request／consumption predicate, direct control-artifact relation, exact omission mutants, and targeted isolation probe above. |
| H3 and R2 — SQLite replay and full merge closure | closed and unchanged.  POSIX `validate_merge_closure` and SQLite `merge_reconstruction` require the archived merge Receipt, its validation closure and members, target Context, Semantics, exact Definition bytes, validator tuple, and synthetic authority decision.  AR168-04–06 fail `ARCHIVE_CLOSURE_MISMATCH` without Current substitution. |
| H4 — MX12 report substitution | closed; the mutant changes a disposable Result store and the detector compares actual before／after parent bytes. |
| H5 and R3 — MX13 report-authored Current state | closed.  MX13 creates separate before／after Current stores, derives `current_after` from `cmp`, and produces the illegal replay View from the selected Current object; the detector independently compares the stores and reads the archive, Current, and replay artifacts. |
| H6 — MX08 disconnected Definition | closed by the exact accepted Definition Object／bytes join in both mutant selection and detection. |
| D1 — invalid exact runtime ID | closed; the invalid abbreviation remains only in explicit review history and current ledgers use valid commit IDs. |
| R4 — stale CS-MD receipt | closed by the reproducible exact ten-file `0 MUST／33 SHOULD` receipt and `cs-md-only` binding above. |

No new blocking finding was found.  Prior `REVISE` findings remain verbatim in
the preceding additive sections and are not rewritten as if they had never
occurred.

### Full Acceptance disposition

| Scope | Final disposition for `2fe38d87` |
|---|---|
| 1–17 | GREEN within the finite, expected-first, history-preserving, synthetic-authority boundary |
| 18–19 | GREEN; exact per-Head binding and the unpinned rejection traverse the shared actual publication decision |
| 20–27 | GREEN within the fixed candidate and one-topology boundary |
| 28–29 | GREEN; fresh generated Receipts are fully bound and same-run consumption gates publication |
| 30–34 | GREEN for frozen validation failures, independent parity, one four-Head topology, and explicit Context／Semantics pins |
| 35 | GREEN; all Context fields are checked and HC03 reaches that exact predicate |
| 36–40 | GREEN for Head-local Views, local retraction, explicit merge, immutable parents, and complete declared archive inventory |
| 41 | GREEN for independent detached reconstruction of all three parents and the complete bounded merge closure |
| 42 | GREEN for unchanged Current／HeadSet／actual Version state, including actual MX13 before／after state evidence |
| 43–46 | GREEN for the normative MX01–MX13 actual-artifact mutations; supplemental MX14–MX16 validly prove the corrected publication predicates |
| 47–49 | GREEN for frozen expected relations, marker identity, causal expected-first coverage, and the added header-only normal artifact relation |
| 50 | GREEN; POSIX and SQLite remain independent and byte-identical while separately traversing the corrected predicates |
| 51–55 | GREEN: quick／static gate, manifest 65, changed paths 73, inherited suites 15, three shells 4／0, and heavy runs 0 |
| 56–57 | GREEN for additive TDD／Results／Audit／authority／claim evidence, reproducible CS-MD 0 MUST／33 SHOULD, and Contextus limited to `cs-md-only` |
| 58 | GREEN; this exact-commit independent re-review finds every blocking finding resolved |
| 59 | GREEN; overall E165–E169 completion holds only within the documented bounded model-validation scope |
| 60–63 | GREEN as nonclaim, human-Version-authority, and public-nonauthorization boundaries |

### Full Correction disposition

| Scope | Final disposition for `2fe38d87` |
|---|---|
| C01–C06 | GREEN for legacy-binding separation, synthetic authority, actual-manifest invariance, and non-circular four-case classification |
| C07–C08 | GREEN for fresh same-run Receipt generation, complete binding, negative consumption, and actual publication gating |
| C09 | GREEN for one four-Head topology with three Results and one typed unsupported status |
| C10 | GREEN for the byte-bearing archive inventory and complete detached parent／merge closure |
| C11 | GREEN for exact MX01–MX13 registry identity and actual-artifact detectors; MX14–MX16 are supplemental F1 reachability evidence and do not replace the normative thirteen rows |
| C12–C17 | GREEN for the exact corrected-requirements baseline, 73 exactly-once changed-path dispositions, 15 unchanged inherited closures, ordering, retained nonclaims, mutation-row identity, and actual-manifest invariance |

### Final verdict and authority boundary

The independent final exact-commit verdict for
`2fe38d872c6119ecd2062b351da24ea27bf7883f` is `ACCEPTED`.  F1 is closed by
shared actual decision relations and direct publication-artifact evidence, not
by treating unchanged normal Heads as a failure.  R2, R3, R4, and every earlier
finding remain closed within the finite scope.  Acceptance 58–59 are therefore
GREEN for E165–E169 bounded model validation.

This acceptance is not a stable specification, production certification,
general validator／archive／backend proof, authentication or authorization
claim, SemVer enactment, or actual Version assignment.  Version
assignment／freeze remains human-only and `NOT_STARTED`.  Public preparation,
copy, local public commit, push, tag, release, and every other public action
remain separate and unauthorized.

## Final authority-order note

All earlier `REVISE` sections are retained review history.  The authoritative
final verdict is the last independent exact-commit re-review above for
`2fe38d87`: `ACCEPTED`.  This ordering statement does not authorize Version
assignment／freeze or any public operation.
