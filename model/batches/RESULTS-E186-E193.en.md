---
Type: RESULTS
Updated: 2026-08-21T00:00:00+09:00
Status: draft
Tags: licium, causality, observation, resolution, cache, distribution, federation, restart, e186, e193
Description: E186-E193 semantic-saturation results for actual stores, mixed backends, causality, restart, and cold start.
---

# E186-E193 Semantic Saturation Results

[日本語](RESULTS-E186-E193.md)

## In one sentence

The batch moved beyond “the TSVs match” by tracing which input field changes which predicate and actual state transition, while reproducing Observation, cache, restart, and three-flat-plus-three-SQLite distribution through real disposable stores.

## What each experiment accomplished

| Batch | In one line |
| --- | --- |
| E186 | Classified 158 columns across 20 fixture paths and connected 61 new causal inputs to individual witnesses and semantic detectors. |
| E187 | Preserved the collision Outcome, stored Observation as ordinary multivalue data, and exposed it to a View only through later explicit Definition selection. |
| E188 | Distinguished rejected Publication, partial-parent resolution, stale resolution, and concurrent resolutions from the exact Root DAG. |
| E189 | Validated cached Results by complete tuple and separated explicit old-snapshot reuse, ambient stale reads, eviction, and local reevaluation of foreign Evidence. |
| E190 | Crossed seven primitives with two Roots and a merged Source, while observing post-merge evaluation separately from sequence occurrence and provenance. |
| E191 | Exported and imported one session across three flat-file and three SQLite peers, binding actual OIDC and M2M Evidence into the 30-row payload before convergence. |
| E192 | Injected faults at commit boundaries from candidate through cache, Epoch, archive, and checkpoint, then compared visibility after reopening actual files and transactions. |
| E193 | The temporary public-candidate expected-first contract is in progress. No public sibling, Version, tag, or release operation has occurred. |

## Why actual stores matter

The first evaluator calculated the Observation, cache, and restart reports directly from fixture rows. Matching the expected values could not detect a leaked staged file, a SQLite transaction that failed to roll back, or an archive replay that read ambient Current.

The correction stages and renames private files on the POSIX side and commits or rolls back transactions on the SQLite side. Reports are generated only after reopening those stores. The normal quick gate inspected 10 Observation stores, 28 cache stores, and 48 restart stores. O05 retained two same-ID/different-bytes candidates, while O04 returned the original Outcome and stopped after one persistence attempt with zero recursive attempts.

## Distribution is not Federation

Distribution within one Authority Domain synchronizes candidates, Roots, Publications, Results, and Observations as Repository state. Peers 1-3 use flat files and peers 4-6 use SQLite. Each edge exports portable rows from the sender store and imports them into the receiver backend. Both directions converged to 30 rows, 30 occurrences, 30 provenance references, and one derived Head; duplicate replay was unchanged.

Federation does not copy a foreign Root, Head, or Result into local authority state. Protocol-neutral Evidence produced by actual OIDC Authorization Code with PKCE and signed M2M paths is checked against an exact Binding before two occurrences and two provenance references enter local evaluation. A near miss that differs only in its Binding is `BINDING_UNAVAILABLE`.

## The deliberately small resolution rule

Only an accepted Publication reduces declared ancestors. A rejected `R` leaves `{A,B}` unchanged. An `FP` that names only `D1` as parent while `D1` and `D2` compete leaves `{D2,FP}` and does not become a single winner. Distinct opaque Root IDs do not collapse merely because their contents match.

This is not a general merge algorithm. The supported claim is limited to a finite Root DAG, exact parents, one Authority Domain, and HeadSet derivation from explicit accepted Publications.

## Causality testing

The earlier test only required some report bytes to change when one of 61 fields changed. The correction removes case labels, backend labels, inventory digests, and other forbidden-only columns before crediting a semantic delta. Inputs such as payload bytes that preserve counts are checked against actual receiver-state rows rather than a report digest.

The full checkpointed 61-field run remains pending. Targeted inventory-byte and Observation-predicate components are GREEN, but this document does not promote them into a full-coverage claim.

## Current runtime evidence

- normal POSIX and SQLite: 12 byte-identical reports;
- actual lifecycle: 10 Observation, 28 cache, and 48 restart stores;
- mixed backend: six peers, three flat-file, three SQLite, two directions, 30 payloads, duplicate replay unchanged;
- actual protocol binding: two Evidence records, two occurrences, two provenance references, zero protocol vocabulary;
- resource mechanism only: a synthetic 61-ledger completed state resumed with `executed=0`, `skipped=61`, `executor_invocations=0`, and guard remaining 0.

The last receipt proves runner mechanics, not completion of the actual 61-field corpus.

## Pending gates

The full guarded 61-field run, 40 decision-site mutants, E193 cold start, 19-suite living closure, current manifest and three-shell ShellSpec gates, CS-MD and Contextus checks, and independent final reviews remain pending.

## Unsupported conclusions

This batch does not support a stable specification, canonical encoding, wire protocol, OIDC or OAuth conformance, authentication correctness, cryptographic trust, unbounded convergence, consensus, Byzantine or DoS resistance, production durability or capacity, GC, native List, Rust, Spanner, or formal proof.

Semantic Version assignment or freeze and public preparation, copy, push, tag, or release remain separate human authorities and are not authorized by these results.

## Current correction boundary (later authority)

The earlier counts of 20 paths, 158 columns, 61 fields, 40 mutants, and a Binding-only near miss are a historical pre-review snapshot. The current implementation has 21 fixture paths, 172 columns, 62 causal witnesses, 17 actually renamed corpora plus four inherited-exact fixtures, and 45 decision-site mutants.

The corrections additionally materialized the following boundaries:

- a complete Result tuple and local evaluator capability are stored separately, and same-domain reuse is rejected without the capability;
- producer Evidence source provenance is part of the Binding tuple, with Binding-only and provenance-only near misses rejected independently;
- display relabeling and semantic-identifier alpha-renaming are actual fixture corpora rerun through both backends, including the OIDC/M2M Evidence mapper;
- each of the 62 field detectors names a report, row key, and required changed predicate, so a digest-only delta is not causal evidence;
- 52 authority paths covering expected, fixtures, specifications, requirements, and the dev-sh lock are bound to exact Git blobs;
- the living inventory resolves to 19 unique suites and entrypoints, one RUN and 18 INHERIT rows, while retaining three actual OIDC routes.

Current component markers are `E186_RENAMING_VALID executed_fixtures=17 inherited_exact=4 backends=2 protocol_mapper=1`, `E186_E193_NORMAL_VALID reports=12 backends=2 rename_gate=1`, `E186_AUTHORITY_VALID ... paths=52`, and `E193_LIVING_INVENTORY_VALID suites=19 run=1 inherit=18 unique_entrypoints=19 oidc_routes=3`.

At this point the full guarded 62-field corpus, final nine checkpoint cases, 45-mutant aggregate, cold candidate, three-shell static gate, and final reviews remain pending. No Version assignment or freeze or public operation has been performed or authorized.

## Final current authority — component and runtime closure

This section is the current authority for this document. Earlier statements about 12 reports, 48 restart stores, 40 or 45 mutants, 52 authority paths, and pending cold, long, or static gates are retained as a historical correction ledger; they no longer describe the current state.

| Batch | Final capability |
| --- | --- |
| E186 | Classified 172 columns across 21 fixture paths and connected 62 causal fields to individual input changes, row-keyed semantic detectors, and POSIX and SQLite artifacts. Fifty-four authority blobs and 17 actually renamed corpora plus four inherited-exact fixtures close the input boundary. |
| E187 | Separated the collision Outcome from Observation persistence and admitted ordinary multivalue audit data to an Identity View only through explicit Root and Definition selection. Persistence failure neither suppresses the original Outcome nor recurses. |
| E188 | Derived 2–4 candidates, independent collisions, stale, partial-parent, and concurrent resolutions, and rejected Publications from actual candidate, Root, and Publication DAG state. |
| E189 | Separated persisted cache state, actual eviction and reopen, the complete eight-axis tuple, local evaluator capability, and negative Result records, rejecting ambient stale reuse and foreign Result copying. |
| E190 | Evaluated 21 cells across seven primitives and three Sources, a post-merge counterexample, selection and projection shape, and sequence duplicate, provenance, and branch obligations as finite relations. Native List was not adopted. |
| E191 | Exported and imported 30 payload rows forward and reverse across three flat-file and three SQLite peers and converged after duplicate replay. Actual OIDC and M2M Evidence reached two local Evaluations only after Binding and source-provenance checks. |
| E192 | Checked 52 actual restart stores, four same-attempt retry cases, 26 archive replay rows, and nine checkpoint controls. `COMPLETED` without an Effect is forbidden, and detached replay reconstructs the historical View without reading the Current decoy. |
| E193 | Cold-started 18 exact overlay rows in a private `/tmp` candidate and reproduced six English/Japanese navigation paths plus Core and actual OIDC runtimes. Public and Version operation counts are both zero. |

### Execution evidence

- normal POSIX and SQLite: 14 byte-identical portable reports;
- actual lifecycle: 10 Observation, 28 cache, and 52 restart stores, four retry cases, and 26 archive replay rows;
- mixed Distribution: six peers, three flat-file, three SQLite, two directions, 30 payloads, duplicate replay unchanged;
- protocol integration: two producers, two occurrences, two provenance references, two local Evaluations, zero Core protocol vocabulary;
- decision-site mutation: all 46 mutants killed after nine checkpoint controls;
- exact component: 80-file manifest, six examples and zero failures under each of yash, dash, and BusyBox sh, warning-level ShellCheck GREEN;
- living inventory: 19 unique suites and entrypoints, one RUN, 18 INHERIT, three actual OIDC routes;
- cold candidate: 18 delta rows, six navigation paths, two runtimes, zero public operations, zero Version operations;
- full field corpus: first pass `executed=62 / skipped=0 / invocations=62`, SID `3804518`, remaining 0;
- same-state resume: `executed=0 / skipped=62 / invocations=0`, SID `746937`, remaining 0.

The long runner bound all semantic fixtures, expected relations, specifications, executors, verifiers, and runners to `6334305db391e1c35bf7c8307c4449516182843d42fdd81d2e8692ba229e960a` and recomputed digests from retained artifacts for every segment. Checkpoints from older bindings were quarantined and reexecuted rather than admitted to current evidence.

### Design conclusion

Within this finite current candidate, Observation can remain ordinary data rather than a magical dedicated object while Selection, Root and Publication, Result cache, post-merge Evaluation, Distribution, Federation Evidence, and restart and archive behavior share small explicit state-transition boundaries. The important advance is not equal output bytes; it is the ability to falsify each path from an input field to an actual predicate, state, or artifact.

This is not a stable specification or a Semantic Version assignment. It does not establish canonical encoding, a wire protocol, OIDC or OAuth conformance, authentication correctness, cryptographic trust, unbounded convergence, consensus, Byzantine or DoS resistance, production durability or capacity, GC, native List, Rust, Spanner, or formal proof. Semantic Version assignment or freeze remains human authority, and public preparation, copy, push, tag, or release requires separate explicit authorization. This batch performed and authorized none of those operations.

## Final execution evidence after the CS-MD correction

The earlier binding `633430…e960a` and SIDs `3804518` and `746937` are historical receipts from before the CS-MD correction. Adding References to the Plan, Acceptance Contract, and Domain Binding changed the long-run binding, so no old checkpoint was inherited as current evidence. Authority, manifest, static checks, and all 62 fields were rerun.

- authority: revision `3c8ba40e4c18898dd9c23018fa4876c2830083cf`, 54 exact blobs;
- component: 80-file manifest, six examples and zero failures under each of yash, dash, and BusyBox sh, ShellCheck GREEN;
- current binding: `f5f4e44ff5232326ebbe594626b9f11f97f1bf55c5a0371bf4c886ec1b1b4e69`;
- first pass: `executed=62 / skipped=0 / invocations=62`, SID `972222`, remaining 0;
- same-state resume: `executed=0 / skipped=62 / invocations=0`, SID `2094102`, remaining 0;
- decision-site faults: all 46 killed after nine checkpoint controls;
- current normal rerun: 14-report parity, actual lifecycle `10 / 28 / 52 / 4 / 26`, six mixed peers, two actual protocol Evidence records, 19 living suites, and two cold runtimes;
- documentation gate: 15 files, CS-MD 0 MUST and 246 SHOULD, Contextus `cs-md-only` GREEN.

This strengthens the causal closure of a finite model-validation candidate. It does not assign or freeze a Semantic Version; that remains human authority. Public preparation, copy, push, tag, and release also remain separately authorized operations, and their execution count in this batch is zero.

The independent exact-commit final review accepted target `5515c22a1f83` with zero High, Medium, or Low findings and accepted Acceptance 1–55 within their explicit finite boundaries. That verdict does not authorize a Semantic Version or public promotion.

## Correction — 2026-09-08 Re-review

The preceding ACCEPTED and long receipts remain historical records of their exact
revision. [Subsequent re-review](reviews/e186-e193-adversarial-rereview.md) found
masked mapper failures, backend divergence for overlapping pairs, report-only
mutation controls and count-only sequence observations. Independent review also
found source Evidence overwrites and masked POSIX input errors.
[E194–E197](RESULTS-E194-E197.en.md) is the separate correction and verification
batch. Do not cite the older near-miss rejection, actual-decision mutation or
sequence-order claims as current guarantees while ignoring these counterexamples.
Historical expected outputs were not changed.
