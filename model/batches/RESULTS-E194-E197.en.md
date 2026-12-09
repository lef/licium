---
Type: REPORT
Updated: 2026-09-08T13:00:00+09:00
Status: active
Tags: licium, results, tdd, e194, e197
Description: E194–E197 corrections strengthen real-path evaluation and the tests that judge it.
---

# E194–E197: Small Counterexamples Strengthened the Tests

## Conclusion

This batch corrected existing semantics and their oracles, not Core features.
Happy-path agreement missed overlapping facts, count-preserving changes and
shared assumptions between implementations and tests. No KV, native List or
Rust API decision was introduced.

## Observations

| Scope | Correction and evidence | Final focused oracle |
| --- | --- | --- |
| E194 mapper | Bad Binding/provenance, missing View and incomplete/duplicate mappings cannot publish partial output. Conflicting bytes for one Evidence ID reject in either order; exact source replay succeeds. | 39/39 |
| E195 sets | Cross-Root overlap, exact fact replay, row permutation and diamond derivations produce set-valued complete Result tuples without changing source facts. | 30/30 |
| E196 sequence | Reopened graph evaluation exposes exact branch/occurrence/position/value/provenance relations. Equal counts do not conceal order or provenance reassignment. | 20/20 |
| E197 input failures | Missing relation, operation or sequence files fail both backends without publishing final or staged result directories. | 18/18 |

All 107 assertions passed. Six controls mutate actual mapping, ordering,
provenance or set-construction decisions. The ordinary oracle rejects each and
the intended illegal artifact is also inspected. Generic failures and edited
reports are not counted as kills.

## TDD and Review

Expected-first commit fa116c00 precedes the first corrections. Fresh RED showed
20 protocol failures, 9 algebra failures and 12 failures for absent exact sequence
relations. All historical sequence count reports still passed, demonstrating
their limited discriminatory power.

An actual independent reviewer found two more Medium issues using small
diagnostics: source Evidence overwrites and masked POSIX input errors.
Supplemental tests were committed as 643a7c20 before fixes. Independent re-review
of 36ecf6f1 returned ACCEPTED, High 0 / Medium 0 / Low 0, with fresh checks of both
collision orders, exact replay and missing input. The initial REVISE is retained.

## Evidence Boundary

Both backends still matched all 14 historical expected reports. Seventeen rename
corpora and four inherited fixtures also passed. Actual OIDC Authorization Code
+ PKCE and signed M2M integration was rerun, preserving two occurrences, two
provenance refs and one View; both near misses now traverse the real mapper.
This execution is separate from synthetic Evidence tests.

The full historical 46-mutant and 62-field long corpora, checkpoint resume and
cold-start matrix were not rerun. Their old binding and ACCEPTED verdict are not
promoted to the changed tree. No historical expected file, Rust implementation,
Version assignment/freeze, public repository or remote was changed. Tests used
one low-priority executor at a time.

Final three-shell, manifest, CS-MD and mixed-peer receipts are recorded in the
TDD closure. These results are finite evidence, not a general proof or production
readiness claim.

## Reproduction

With the pinned dev-sh / ShellSpec profile, POSIX tools and SQLite, execute
sh model/semantic-review-corrections-e194-e197/verify-all.sh FRESH_WORK_DIRECTORY
from the private repository root. This focused suite starts no long/cold corpus.
Legacy normal, lifecycle, mixed-peer and actual protocol runners remain separate
explicit regressions. Reproduction scripts and compact evidence are tracked.

## References

- [日本語](RESULTS-E194-E197.md)
- [Plan](PLAN-E194-E197.md)
- [TDD and receipts](TDD-E194-E197.md)
- [Independent review](reviews/e194-e197-implementation-review.md)
- [Original re-review](reviews/e186-e193-adversarial-rereview.md)

## Final Closure

Subsequent gates completed: four examples and zero failures under each of yash,
dash and BusyBox sh, forwarding that shell to the actual mapper/evaluators.
The final focused suite passed all 107 ordinary assertions and six mutants.
Authority 54 paths, component manifest 81 files, CS-MD 0 MUST and Contextus
cs-md-only binding passed. Six mixed peers / 30 payloads / unchanged duplicate
replay and actual lifecycle regressions also passed. Historical expected diff is
zero. Exact receipts and source hashes are in the
[TDD final closure](TDD-E194-E197.md#final-bounded-closure), not a new long-run claim.
