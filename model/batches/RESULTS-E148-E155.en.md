---
Type: RESULT
Updated: 2026-08-11T00:00:00+09:00
Status: confirmed
Tags: licium, result, core-v1, integration, repository, receipt, oidc, mutation, living-tests, e148, e155, english
Description: English record of E148–E155 Core Contract v1 component observations, corrections, pending gates, and claim boundaries.
---

# E148–E155 Core Contract v1 Integration Results

## Provisional verdict

The implementation connected the Repository, Validation Receipt, pinned Evaluation, Result, Effect, Publication,
multi-Head, synchronization, and restart-replay boundaries previously tested separately in E67–E147 into one
backend-neutral experimental lifecycle. It ran both `local-only` and `synchronized` Receipt placement over the same
common/domain fixtures in three fresh physical stores: SQLite A, flat-file B, and SQLite C. Placement-neutral portable
relations agreed between placements; the eligibility difference was explicit in Receipt location and the resulting
need for local revalidation.

This is a component-level provisional verdict. Final guarded gates, extended living-test regressions, CS-MD,
Contextus, and the final implementation review do not yet have completion evidence. E148–E155 is therefore not
called accepted or confirmed.

## Connected lifecycle

The experiment-local operation envelope preserved these boundaries:

```text
Objects -> complete Root -> Definition validation -> Validation Receipt
        -> pinned Evaluation -> optional Result persistence
        -> accepted Effect -> Transition / Decision Observation / new Root
        -> separate Publication -> HeadSet -> synchronization
        -> explicit merge -> restart / historical replay
```

Ordinary Evaluation did not mutate the Repository, Result store, or Observation state. `record-result` persisted only
a local Result and did not apply an Effect implicitly. An accepted Effect added the association, Transition, Decision
Observation, and complete Root as one bundle, but excluded Publication. Stored Root, rejected Publication, and
accepted Publication remained separately observable; only the final accepted Publication changed the HeadSet.

This experiment calls the trace from Result through association, Transition, Decision Observation, and new Root,
then onward to the separate Publication, the `causal path`. Frozen relations bind the `effect-left`, `effect-right`,
and `effect-merge` paths to exact identities. Only the merge path carries the fixture-local `merge-choice`
`assoc-language-ja`; no winner is inferred from arrival order, lexical order, or ambient priority.

## Two Receipt placements

Under `local-only`, A, B, and C create peer-local `receipt-main-A/B/C` occurrences. B becomes eligible after explicit
local validation. C remains `CAPABILITY_MISSING` after explicit local validation and becomes eligible only after the
required local capability is added.

Under `synchronized`, A creates the `receipt-main` closure as Repository Objects and synchronizes it to B and C. B is
eligible after synchronization. C still reports `CAPABILITY_MISSING` despite holding the Receipt and becomes eligible
only after local capability addition. Receipt synchronization is not authority or capability synchronization.

In both placements, local binding, executor capability, Prepared cache, and TransferReceipt data remain absent from
Repository export. C's Repository export is byte-identical before and after capability addition. Definition,
Semantics, validator, and output-shape mismatches have distinct statuses. Missing or incomplete Roots, missing or
wrong-kind Definitions, and unsupported Semantics return only their precedence-ordered typed failure and leave no
partial Result.

## Identity View, divergence, and replay

Two source occurrences converge to one `entity-lef : display-name : lef` association while retaining two source
occurrences and two provenance links. `SECRET-E148` exists in Source but is absent from the selected View, Result, and
OIDC surfaces.

B creates `root-left` with `preferred-language=ja`; C creates `root-right` with `preferred-language=en`. Both Roots
remain stored after synchronization, and the two-Head set reports typed `PREFERRED_LANGUAGE_CONFLICT`. Merely storing
`root-merge`, or rejecting its Publication, retains the two Heads. Only explicit accepted Publication reduces the
HeadSet to `root-merge`.

Duplicate ingest, reverse transfer, and prefix-one followed by same-session resume did not amplify inventory. A
same-ID/different-bytes transfer retained its valid prefix, failed the session, and did not replace receiver bytes.
The runner exported the Repository, ingested it into a fresh SQLite peer, and evaluated `root-base/left/right/merge`
from a fresh process and empty Prepared cache using explicit pins. Historical `root-left` was not substituted with
the current Head and reproduced the same View with two provenance occurrences.

## Actual Core-to-OIDC boundary

The integration tier uses pinned Node 22.22.2, `oidc-provider` 9.11.1, and `openid-client` 6.8.4 to execute an actual
Authorization Code + S256 PKCE flow, ID Token validation, and UserInfo over loopback.

The direct Core path initializes a SQLite peer through the actual Core kernel, constructs `root-base`, validates its
Definition, creates `root-left` through `effect-left`, and projects the pinned Evaluation View to
`subject/display-name/preferred-language`. The OIDC path does not consume or reuse that direct output. It resolves
credential -> account -> Entity from frozen identity bindings and the same base/effect inputs, then independently
creates the projection immediately before claims mapping. Each projection is compared separately with the
independently authored `expected/oidc-projection.tsv`; equality between the two paths alone is not the oracle.

Invalid proof, wrong state, wrong nonce, wrong audience, and subject substitution are rejected after reaching each
branch's positive precondition, with a branch-specific marker and postcondition. Leakage checks cover redirect,
token response, decoded claims, UserInfo, engine log, and Core outputs for `SECRET-E148`. Core relations also reject
OIDC, JWT, token, nonce, state, cookie, PKCE, client-ID, and related protocol vocabulary. This does not introduce OIDC
semantics into the Core.

## Mutation evidence

`fixtures/mutations.tsv` freezes 16 decision mutations with an exposing case, illegal observation, and dedicated
marker. Component execution killed all of the following:

| IDs | Broken boundary | Observed illegal behavior |
|---|---|---|
| IV01–IV02 | ingest/collision | duplicate raw inventory growth; canonical byte replacement |
| IV03–IV04 | Root/Definition validation | incomplete Root accepted; Result from unsupported Definition |
| IV05–IV06 | Receipt closure/local authority | forged Receipt eligible; eligibility before capability |
| IV07–IV08 | local export/selected closure | local row exported; `SECRET-E148` leaked |
| IV09–IV10 | Evaluation/Result boundary | persistent write by ordinary Evaluation; implicit Effect on Result persistence |
| IV11–IV12 | Effect/Publication boundary | partial Effect bundle; implicit publication of a stored Root |
| IV13–IV14 | multi-Head/historical pin | ambient LWW; historical request substituted with current state |
| IV15–IV16 | OIDC adapter/projection | OIDC vocabulary in Core; projection drift from the frozen oracle |

IV01–IV14 run in the portable quick tier; IV15–IV16 run in the OIDC integration tier. Detectors do not treat the
mutant ID itself as evidence. They turn the illegal persistent state, View, HeadSet, export, or projection produced by
the mutation into its dedicated marker.

## Living tests

No existing test asset has been deleted or replaced. The 14-entry inventory records each suite's claim, positive and
negative witnesses, target decision, failure postcondition, current and proposed dispositions, parity evidence, and
tier. The verifier resolves every referenced artifact. Every current disposition is `retained`.

Several proposed dispositions are `refactored`, but their parity evidence remains `pending`. No completed
supersession, retirement, or migration to equal-or-stronger semantic coverage is claimed. Fresh execution of the
extended regressions is also pending.

## Corrections retained during implementation

The TDD ledger retains these corrections additively:

1. Requirements reviews identified collapsed Effect/Publication boundaries, placement-specific eligibility gaps, a
   circular OIDC oracle, missing fixtures and mutations, premature test migration, and implicit merge priority.
   After exact fixtures and an independent oracle were added, the requirements re-review of exact commit `44920d3a`
   returned `ACCEPTED`.
2. A real wrong-validator local binding was added so `validator-mismatch` reaches its intended binding decision
   instead of being masked by an earlier failure.
3. Initial Receipt binding classified Definition mismatch as Receipt unavailable. Receipt-ID availability and exact
   binding checks were separated.
4. The initial Effect report counted the negative-validation `root-incomplete` as an accepted Effect delta. Counting
   was restricted to `root-left/right/merge` from the Effect identity fixture.
5. `cmp` diagnostics from the IV09 detector contaminated the marker relation. Persistent-diff detection was changed
   to a silent comparison.
6. The initial direct projector read frozen fixtures directly. It was replaced with a `root-left` projection through
   the actual Core kernel, accepted Effect, and pinned Evaluation.

## Current evidence status

Observed component evidence:

- both placement scenarios, validation precedence, Receipt binding, Effect negative controls, and sync
  replay/collision controls;
- byte equality with independently frozen `expected/` relations;
- historical replay after a fresh SQLite reopen with an empty Prepared cache;
- validation of the 14-entry living-test manifest;
- portable mutations IV01–IV14;
- actual OIDC positive flow, five negative controls, two independent projections, and IV15/IV16.

Evidence still pending and not recorded as GREEN:

- final guarded quick/integration/all runs and owned-process remaining zero;
- relevant extended living-test regressions and refactoring parity;
- the combined final portability gate for yash, dash, BusyBox sh, ShellCheck, and pinned dev-sh;
- CS-MD zero MUST and Contextus `cs-md-only` binding evidence;
- independent final implementation review and Exit Audit.

No execution count, guarded session ID, or final acceptance verdict is invented in this document.

## Claim boundary

Supported at component scope:

- one finite Core lifecycle can run across SQLite and flat-file stores under both Receipt placements;
- synchronized Receipts can remain non-authoritative while local binding and capability remain effective;
- Evaluation, Result persistence, accepted Effect, and Publication can remain separately observable;
- two offline Heads can be retained without a winner and reduced only by explicit merge and Publication;
- explicit historical pins can reproduce the same View and provenance after a fresh reopen;
- an actual OIDC adapter can be connected without feeding protocol state back into Core vocabulary.

Unsupported:

- arbitrary-topology or unbounded liveness, consensus, Byzantine behavior, or DoS resistance;
- cryptography, authenticated producer identity, Trust Framework correctness, or general real-network/TLS behavior;
- production durability, performance, capacity, GC, or retention;
- stable algebra, List semantics, surface syntax, or a stable CLI/API/wire format;
- Rust types, Spanner, or conformance of any production backend;
- final acceptance or production readiness.

## Final gate closure

After the fixture-authority correction, guarded quick passed at exact commit `3420bb0924aa` with SID `885238`,
actual OIDC integration with SID `890955`, and static with SID `917327`; every session reported zero remaining
processes. Static covered four examples with zero failures under each of yash, dash, and BusyBox sh, plus ShellCheck
and the exact dev-sh and ShellSpec revisions.

Relevant living regressions then passed sequentially under guarded SID `751111`: E67, E74–E101, E118–E124, and
E132–E147, ending with `CORE_V1_EXTENDED_VALID` and zero remaining processes. All 14 assets still have current
disposition `retained`; no proposed refactoring is claimed to have completed parity. CS-MD has zero MUST findings and
the Contextus binding remains GREEN at `cs-md-only`. Independent final implementation review is the only remaining
gate before confirming the Exit Audit. This section supersedes the provisional pending-gate description above.

## Corrections after the initial final review

The initial final implementation review of exact commit `557286439644` returned `REVISE`. H1 found that subject
substitution never reached an actual adapter input and that unrelated failures could satisfy the wrong-nonce and
wrong-audience controls. M2 found that IV15 used a synthetic path without an actual login. The corrected path first
establishes the valid-token and correct-expectation positive preconditions, changes only the target input, and checks
the exact error class and message. Subject substitution is rejected by the actual adapter mapping with zero case-local
accepted mappings, UserInfo artifacts, or Core relations. IV15 now injects into the adapter-to-Core relation after an
actual Authorization Code + PKCE login.

H2 found that merge choice, source and provenance counts, conflict, causal path, and Effect delta could restate
fixtures or literals and therefore false-GREEN. M1 found that merge Effect validation covered only its first parent.
The correction resolves the pinned choice against an actual Repository association and derives source/provenance,
conflict, causal fields, and before/after Effect deltas from actual state. Every base Root is validated before Effect
ingest; a missing second parent produces a typed failure and zero Repository delta.

Three targeted controls, separate from IV01–IV16, cover the decision reachability that a corrected normal path alone
cannot show. `occurrence-collapse` changes the actual Evaluation count from two to one and reads that one together
with the two Repository provenance links from the source report. `wrong-merge-choice` selects the existing
`assoc-language-en` branch and reads language `en` from the producer-local Result and merge choice
`assoc-language-en` from the causal report.
`wrong-causal-link` changes the merge Decision Observation's actual `used-result` to `result-right` and reads it from
both the Repository Object and the causal report generated from actual fields. All three match dedicated expected
markers; generic exit status, the control flag, and post-generation report editing are not evidence.

H3 found that the inventory declared fourteen retained assets while aggregate gates executed only seven entrypoints.
The living-test inventory is now the sole routing authority: `quick=1`, `integration=1`, `extended=10`, and
`extended-heavy=2`, with a route that executes every selected entrypoint exactly once per tier. Assets whose proposed disposition
is `refactored` remain retained while parity is `pending`; no replacement completion is claimed. The initial review
and this correction history remain preserved for the final re-review of the same review artifact.

## Post-review evidence status

This section is the current status authority and supersedes the old `Final gate closure` and earlier pending/GREEN
statements. The old section remains as pre-final-review execution history.

- guarded quick: exact commit `89779a473b74`, retained `core-v0` invocation one, three derived controls,
  `CORE_V1_QUICK_VALID`, SID `1907316`, remaining zero;
- guarded static: the same commit, pinned dev-sh, ShellCheck, four examples and zero failures under each of yash,
  dash, and BusyBox sh, `CORE_V1_STATIC_VALID`, SID `1906522`, remaining zero;
- guarded integration: exact commit `a6b9872118cc`, four actual OIDC relations, 63 prior protocol-proof suites,
  one retained invocation, `CORE_V1_INTEGRATION_VALID`, SID `2148128`, remaining zero;
- guarded extended: exact commit `1805594154e1`, ten retained entrypoints with one invocation each,
  `CORE_V1_EXTENDED_VALID`, SID `1256473`, remaining zero. Later implementation changes do not affect this tier's
  routing or entrypoints;
- extended-heavy: within one four-hour guarded run, backend conformance completed its sealed session, full gate, and
  negative self-tests and produced retained `PASS invocation=1`. That run timed out after starting receipt-six-peer,
  so only the receipt suite was resumed under a fresh guard; its behavior gate and all three shells passed with SID
  `2496820` and zero remaining processes. Both entrypoints have successful evidence, but no single aggregate emitted
  `CORE_V1_EXTENDED_HEAVY_VALID`;
- refactoring parity remains `pending` for every applicable asset; no test migration is claimed complete;
- the ten post-review documents pass CS-MD with zero MUST and 26 SHOULD findings, and the Contextus `cs-md-only`
  binding is GREEN. Only the independent correction re-review remains pending.

Thus all fourteen retained entrypoints have fresh successful evidence. The split-resume boundary for the heavy tier
and final review remain, so final acceptance of E148–E155 is not yet claimed.

## Final acceptance

The independent correction re-review of exact commit `ca9571ac43fe` marked H1–H3 and M1–M2 resolved and accepted
all Acceptance items 1–38. It accepted the split heavy evidence because each manifest entrypoint has fresh successful
evidence and no aggregate marker was invented. The status of these Results is therefore `confirmed`.

## References

- [Plan](PLAN-E148-E155.md)
- [Acceptance](ACCEPTANCE-E148-E155.md)
- [TDD Ledger](TDD-E148-E155.md)
- [Japanese Results](RESULTS-E148-E155.md)
