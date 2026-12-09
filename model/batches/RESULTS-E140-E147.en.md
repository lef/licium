---
Type: RESULT
Updated: 2026-08-10T00:00:00+09:00
Status: confirmed
Tags: licium, result, validation-receipt, six-peer, convergence, multi-head, e140, e147, english
Description: English record of Validation Receipt placement, six-peer convergence, historical replay, cache, and mutation results from E140–E147.
---

# E140–E147 Results

## Verdict

Both candidate placements were implementable over the same versioned Repository substrate: Validation Receipts could
remain peer-local observations or be synchronized as candidate immutable Repository Objects. All 72 fixed schedules
converged in the mixed six-peer fixture with three SQLite and three flat-file stores. Synchronizing a Receipt did not
make it authority, grant eligibility by itself, or promote it to a Published Head.

This strengthens the case for Licium as a backend-neutral Identity Store and Evaluation Engine that separates
immutable Objects, explicit pins, derived evaluation, and local execution conditions. It does not establish general
multi-master consensus, Byzantine safety, cryptographic Receipts, production persistence, or DoS resistance.

## Main observations

- Independent SQLite and POSIX validators agreed on all 12 validation events: seven accepted, two retained, and three
  rejected. Independent eligibility executors agreed on all 54 request-placement rows, with 20 eligible rows and zero
  eligibility grants from rejected or retained Receipts.
- Both placements used the same 12 validation executions, 12 Receipt occurrences, nine semantic groups, and event
  trace. Local-only stored 49 Receipt rows in peer-local stores and zero Receipt Repository Objects. Synchronized
  stored 49 Receipt Repository Objects per peer and zero peer-local Receipt rows.
- Portable eligible requests were six for local-only and 14 for synchronized. This is a comparison, not a ranking:
  local-only requires more remote revalidation, while synchronized consumes more Repository storage.
- Eligibility still required explicit request pins, validator-produced output, a complete closure, accepted result,
  exact Definition/Semantics/revision/shape, a local accepted binding, and executor capabilities. Receipt transfer did
  not erase peer-local differences.
- The retained old v1 Receipt remained byte-identical after a new v2 accepted Receipt was added. Exact V05 replay
  created no new occurrence or effect. Semantically equivalent validations remained distinct occurrences.
- Restart with an empty Prepared cache reconstructed the same portable eligibility and View for old, new, left,
  right, and merge pins. Wrong Receipt, Definition, Semantics, or shape keys missed safely; corrupt exact-key payloads
  produced no portable result.
- All 72 `topology × order × duplicate × checkpoint × placement` schedules quiesced within the 12-round bound. Ring
  last-change/confirmation rounds were 5/6, star 2/3, and asymmetric-strong 4/5, both initially and post-merge.
  Duplicate, reverse, and interrupted/resumed delivery did not amplify inventory. A deliberately insufficient bound
  failed with typed `NONQUIESCENT`.
- Prefix-one sessions accepted one real manifest Object and retained two pending Objects in local-only or seven in
  synchronized before resuming the same session. No complete TransferReceipt existed until the pending suffix was accepted.
- Offline `r-left` and `r-right` remained simultaneous tips until explicit `r-merge`. No ambient or lexical winner was
  selected, Receipts did not become tips, and the merge Definition required a new Receipt.
- Final synchronized exports were byte-identical across all six mixed-backend peers. Peer-local accepted bindings,
  executor capabilities, PreparedDefinition objects, and TransferReceipts produced zero remote Repository hits.
- RV01–RV24 were injected into actual decision paths. All 24 produced their specified illegal observations and were
  killed by dedicated markers, not generic final-report corruption.

## Exact comparison

| Metric | local-only | synchronized |
|---|---:|---:|
| Common Repository Objects per peer | 15 | 15 |
| Receipt Repository Objects per peer | 0 | 49 |
| Peer-local Receipt rows total | 49 | 0 |
| Validation executions | 12 | 12 |
| Replay-created effects | 0 | 0 |
| Portable eligible requests | 6 | 14 |
| Capable local accepted revalidations absent from ledger | 4 | 0 |

## Corrections retained

The additive TDD history records the completion audit that rejected the earlier label-only mutation evidence and added
missing prefix, probe, restart, dual-executor, local-boundary, and failure-surface relations before implementation. It
also records removal of a recursively nested long aggregate after operator-observed host pressure, followed by
quick/behavior/regression tiers and an owned-session resource guard.

Implementation-time corrections fixed a potentially self-appending duplicate fixture, a POSIX awk array/scalar name
collision, stray literal `+` scenario arguments, closure validation against the requested rather than Receipt-owned
Definition, binding against requested rather than observed Semantics, and a comparison aggregation that could not
distinguish the same input path passed twice. Frozen expected semantics did not change for these executor corrections.

A final independent review then rejected report-derived restart, Q-number controls, toy schedule controls, four weak
mutation injection sites, tautological non-accepted auditing, an unmaterialized semantic-group count, and a synthetic
C01 session. Corrections moved Root/binding/executor conditions into fixtures, removed Q-number branches, reevaluated
reopened stores through both executors, connected duplicate/prefix/probe and TransferReceipt state to actual sessions,
added five non-accepted requests and an exact nine-group relation, strengthened RV09/RV10/RV22/RV24, and ran C01
through the existing sync contract.

## Executed evidence

### Post-review revalidation status

### Final RV02 correction and current-tree rerun

A later exact-commit review found that RV02 returned early past downstream revision and binding checks instead of
skipping only validator-output and closure predicates. Q20 was corrected to be otherwise eligible, and both POSIX
and SQLite executors now skip only validator output, scalar/finding closure, and capability closure before falling
through to all downstream checks. Normal Q20 remains `RECEIPT_NOT_VALIDATED`; only RV02 Q20 becomes eligible in both
placements and executors, and the dedicated `RV02_FORGED_SCALAR_ACCEPTED` marker kills it.

On this corrected current tree, full behavior passed with `E140_E147_BEHAVIOR_VALID`, SID `3837359`, and zero
remaining processes. A long aggregate regression was guard-stopped by external pressure after current behavior and
E74–E80 had completed, so that aggregate is not called GREEN. Each suite was instead rerun in a shorter independent
guarded session on the same current tree and exited successfully:

- E74–E80: `E74_E80_VERIFY_VALID`, SID `139278`, remaining 0;
- E81–E87: `E81_E87_VERIFY_VALID`, SID `123534`, remaining 0;
- E88–E101: `E88_E101_VERIFY_VALID`, SID `129202`, remaining 0;
- E132–E139: `E132_E139_VERIFY_VALID`, SID `138765`, remaining 0.

For these time-constrained completion runs, an operator-authorized override removed load average alone from abort
decisions. Memory availability, swap delta, memory/I/O PSI, owned tasks, TMPDIR, timeout, and session isolation stayed
active; the default load threshold was not changed. Older text below that calls SIDs `2569171` and `2720097` current
is retained as correction-history evidence; this section is the superseding current-tree record.

After SID `656582`, the independent final review required corrections to the RV01, RV21, and RV23 injection paths
and to E140's own pinned dev-sh consumer profile. Component checks, targeted independent re-reviews, the pinned
profile, and the post-correction guarded quick gate are GREEN. The current corrected full behavior subsequently
passed as SID `2569171`, reconfirming both fresh roots, all 21 relations, RV01–RV24, and zero remaining processes.
The current regression gate then passed as SID `2720097`, executing current behavior and E74–E101 plus E132–E139
once each. The older SIDs below remain evidence of the correction history.

- 12 validator events and 54 eligibility rows under independent SQLite/POSIX implementations;
- 12 Receipt occurrences, 49 normalized Receipt Objects, and nine derived semantic groups;
- 72 convergent schedules, 72 control rows, and one typed non-quiescent control;
- two placements across six mixed physical stores;
- six restart/replay cases and all 24 actual decision mutants killed;
- 21 portable scenario relations plus one mutation relation;
- current corrected guarded behavior GREEN with SID `2569171` and zero remaining processes;
- current guarded E74–E101 and E132–E139 regressions GREEN with SID `2720097` and zero remaining processes;
- historical corrected behavior before final mutation corrections with SID `656582` and zero remaining processes;
- prior guarded E74–E101 and E132–E139 regressions GREEN with SID `274605` and zero remaining processes;
- zero swap use and zero resource-guard breaches during completion runs.

## Claim boundary

The evidence supports the bounded feasibility of separating Receipt placement from Repository convergence, retaining
local authority conditions around synchronized observations, deterministic historical replay by explicit pins, and
explicit multi-Head merge on mixed backends. It does not support claims about arbitrary topology liveness, consensus,
Byzantine peers, authenticated producers, signatures or Trust, production storage/GC/retention, DoS safety,
performance, Rust/Spanner implementations, real network protocols, or a stable public API.

## References

- [Plan](PLAN-E140-E147.md)
- [Acceptance](ACCEPTANCE-E140-E147.md)
- [TDD Ledger](TDD-E140-E147.md)
- [Japanese Results](RESULTS-E140-E147.md)
- [Exit Audit](EXIT-AUDIT-E140-E147.md)
