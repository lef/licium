---
Type: RESULT
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, result, evaluation-algebra, validator, receipt, exhaustive, metamorphic, e132, e139, english
Description: English record of exhaustive validator, graph metamorphic, resource-boundary, and Validation Receipt lifecycle results from E132–E139.
---

# E132–E139 Results

## Verdict

The finite Evaluation fragment from E125–E131 survived substantially stronger counterexample search within the
declared bounded domain. Independently implemented SQLite and POSIX executors agreed with test-only oracles across a
288-state validator corpus, all 64 three-node directed graphs and 511 metamorphic variants, 176 negation evaluations,
24 resource cases, and 11 Validation Receipt scenarios.

This materially strengthens the evidence that the basic model is viable. It does not prove formal soundness,
unbounded termination, production resource safety, a stable operator algebra, or cryptographic receipts.

## Main observations

- The validator produced a total portable stage, verdict, reason, and `result_present` result for all 288 Cartesian
  cases. Reordering cases or adding unrelated invalid and unknown-schema cases did not alter existing results.
- The 64 base graphs produced 336 closure relations. Across 575 total inputs, 1,791 source edges produced 3,024
  semantic relations and 575 complete statuses. Alpha-renaming, edge-order reversal, and duplicate occurrences did
  not change the semantic set. A dedicated metamorphic gate inverse-mapped every alpha variant and directly compared
  every reverse and duplicate variant with its base relation set.
- The complete two-rule signed dependency space yielded 24 accepted and 57 rejected graphs. Every negative cycle was
  rejected, while six fixed acyclic negative cases were accepted. Node swapping preserved all 81 base verdicts.
- With an experiment-local limit of eight edges, seven- and eight-edge cases completed and nine-edge cases returned
  only `resource-limit`. No partial relation escaped, and other cases in the batch continued. These closure executors
  do not expose Prepared or Result artifacts, so suppression of those artifact classes was not exercised.
- Unknown Definitions remained stored as old validation observations. The same pinned Definition could later obtain a
  new accepted receipt from a newer validator without overwriting or reinterpreting the old receipt.
- A Receipt did not become authority. Definition, Semantics, validator revision, required capabilities, output shape,
  accepted binding, and validator-produced provenance all had to match before execution eligibility was granted.

Two fresh runs produced byte-identical portable reports. An existing output root was rejected before write with
status 73 and `E132_E139_OUTPUT_NOT_FRESH`. EV1–EV20 were injected at their declared decision sites and all were killed
by their dedicated exposing-case detectors rather than a generic final-report comparison.

## Corrections

The history retains two implementation-time corrections. The first Warshall oracle accidentally emitted false awk
array entries and reported 576 instead of 336 base relations; this was detected before executor implementation and
corrected to emit only true reachability. The first metamorphic generator globally sorted edge rows and thereby erased
the intended reverse-order stimulus; static audit separated source stream order from canonical semantic output order.

## Evidence summary

- validator: 288 exhaustive cases;
- closure: 575 inputs, 1,791 source edges, 3,024 relations, 575 statuses;
- negation: 95 base/extra plus 81 swap cases;
- resources: 12 base plus 12 reverse cases;
- receipts: 5 inventory and 11 eligibility rows;
- mutations: EV1–EV20 all killed by dedicated detectors;
- ShellSpec: four examples and zero failures under yash, dash, and BusyBox sh;
- ShellCheck, three-shell syntax, and the pinned dev-sh profile: GREEN; final CS-MD set: zero MUST errors and 18
  SHOULD advisories for movable relative internal links; Contextus binding: GREEN;
- owned-session exit audit: final recorded SID `918399`, zero remaining processes after `wait`.

## Claim boundary

The results support a portable finite validator, label- and order-independent finite closure, negative-cycle rejection,
case-local no-partial resource failure, and a non-authoritative Validation Receipt lifecycle. They do not support claims
about formal verification, unbounded or distributed execution, production DoS resistance, Trust or signatures, List
representation, surface syntax, canonical encoding, Rust/Spanner implementations, Repository persistence, or a public
API.

## References

- [Plan](PLAN-E132-E139.md)
- [Acceptance](ACCEPTANCE-E132-E139.md)
- [TDD Ledger](TDD-E132-E139.md)
- [Plan Review](reviews/e132-e139-plan-acceptance-review.md)
- [Japanese Results](RESULTS-E132-E139.md)
- [Exit Audit](EXIT-AUDIT-E132-E139.md)
