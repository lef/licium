---
Type: EVIDENCE
Updated: 2026-12-02
Status: private-scoped
Tags: licium, p4, tlaps, agreement, temporal-safety
Description: Conditional agreement of actual P4 outputs across independently chosen successful observations.
---

# Two completed normal evaluations agree on equal input cuts

For an arbitrary D1/D2 slot and E1/E2 slot, **if each has actually been
observed done**, the same requested evaluation on the same complete local
input cut yields equal consumed Root rows, member rows and member IDs; both
results are present, their actual stored relations and modeled stdout are
equal, and both record status 0 and empty stderr. The observations need not
be simultaneous or even from the same execution. Their peer/slot provenance
is deliberately *not* equated. This is conditional safety, not eventual
arrival, evaluation, convergence, or success.

| Fresh, separate proof | Exact input scope and link to evidence |
| --- | --- |
| [Same-history, different-time agreement](P4Agreement.tla) | Actual Use projects the held member rows, records them as consumed, and serializes the resulting relation. Normal local completeness establishes that these rows match the members selected from the frozen local cut. All actions of the unchanged 15-variable Spec preserve that output property for done slots. The theorem takes equality of **whole frozen local inventories** plus semantic requests and applied claims. [108 obligations, exit 0](runs/agreement05/stderr). |
| [Two independent histories](P4IndependentHistories.tla) | Same full-inventory condition; two independent, unmodified Spec instances (30 distinct state variables) and independently chosen case/target/fault/duplicate settings. No relationship between schedules or observation times is required. [46 obligations, exit 0](runs/independent03/stderr). |
| [Requested-closure agreement](P4EffectiveCut.tla) | Two further theorems, for the same history and for independent histories. Equal semantic requests/claims, equal ordered Root lookup values, and equal **full selected member rows**, recomputed by scanning each peer's own raw frozen inventory, suffice. No whole-inventory, held-row, consumed-row, or output equality premise. [43 obligations, exit 0](runs/effective01/stderr). |

Each count is for the named module, not an independent experiment count.
The agreement proofs import [the established local-completeness induction](../core-reference-semantics-preparation/cycle-01/post-p4-safety/local/P4LocalSuccess.tla);
the strict [204-obligation prerequisite receipt](../core-reference-semantics-preparation/cycle-01/post-p4-safety/local/runs/resume07/stderr)
binds that unchanged source to the same candidate/overlay. Importing a module
does not recheck all of its theorems; the three new leaf modules were each
checked as targets.

## Assumptions and scope

- Both runs use Mode N. The no-record sentinel is outside the two sets of
  possible inventory *values* (the exact inherited SentinelSeparated
  predicate). Completeness means the model's CompleteLocalConsumption:
  no missing Root reported by the local scan, all named members locally
  available, and actual consumption matching that scan. This is not an
  independent proof that an arbitrary parser discovers the intended members.
  For physical presence of both intended Root IDs under the prior
  PhysicalRootTest, its separate condition that neither requested ID equals
  the sentinel still applies; the concrete fixture uses a distinct model value.
- Equal semantic request/claim covers Root order, Root IDs, pin text, command,
  claim ID, semantic profile, checked definition rows, implementation pins,
  checker assumption and applied claim. The source record pre-dates Use;
  equality of checked/admitted inputs is not proof of validator correctness.
- The unchanged candidate's ProjectConflictRows is shared. The exactly-three-
  operator overlay treats CommaTokens, AsciiLess and SerializeConflictRows
  as fixed but uninterpreted; both histories share those interpretations. Thus
  equal *modeled* stdout follows; no particular bytes, parser truth, deployed
  evaluator or implementation correspondence follows. The projection can
  also operate on a partial collection; the local-success induction is what
  justifies admissible normal consumption, not output appearance.
- A done occurrence is an antecedent, not promised by Spec. There is no
  fairness, scheduler restriction, uniqueness theorem for all possible
  outputs, agreement across differing semantics, or global-repository
  convergence. The non-vacuous finite pair below has equal whole inventories;
  there is **no new witness** in this fixture of two done slots with unequal
  irrelevant inventory and equal requested closures.

## Positive witness and converse failure

[check-captures.sh](check-captures.sh) independently compares the original,
hash-pinned **concrete recursive TLC captures**. At H-complete-pair S14, D1
and E1 are both done. Their entire frozen inventories, requests after removal
of peer/slot, and applied claims match. Both have ordinary identical two-row
stdout and no missing/borrowed member. At M-global-D S7, D1 has **the exact
same stdout** and status 0, despite missing u-e locally and borrowing it; the
saved trace reports DoneRequiresCompleteLocalResolve violated. Matching
output alone does not establish admissibility. This is readback, not fresh
TLC, and the mutant is not a counterexample to the normal theorem.

## Audit and replay

[Initial predictions](ORACLE.md) and [weaker-input prediction](EFFECTIVE-ORACLE.md)
preceded their corresponding checks. P4Candidate SHA-256 is
9097fb9da3116ada758531097d7031eb840151032f97a24480ac1084d59ada53;
the prior proof-only P4Inputs overlay is
47f15dc499e42e9c285976f144a9e460716fde5186347529e21d7815d4d36eab,
and P4LocalSuccess is b00abdefe35ec714e4c28b0f2d2951abc8e102ef6f0dbfde5626c3941fb2830f.
Fresh TLAPM build 99030da, --strict --threads 1 --nofp, 120-second outer cap
per invocation. Each [run](runs/) retains its exact sources, command, tool
and source hashes, output, start/end and exit; temporary prover caches are
excluded from the deliverable. The early attempts below are not PASSes.

| Attempt group | Earlier result | Accepted result |
| --- | --- | --- |
| Same history | 01: 4/92 unproved in temporal composition; 02: 1/99 in case closure; 03: proof parser error; 04: 1/103 in initial record (subsequently split). | 05: 108/108. |
| Independent histories | 01: 2/18 unproved in right-instance specialization/composition; 02: 1/26 in shared-scan expansion (subsequently factored). | 03: 46/46. |
| Effective cuts | No earlier attempt. | 01: 43/43. |

From this directory run sh check-records.sh for existing receipts and original
controls. To repeat fresh, use sh run.sh NEW1 P4Agreement, then sh run.sh
NEW2 P4IndependentHistories and sh run.sh NEW3 P4EffectiveCut. Labels must
be fresh; do not overwrite original evidence.
