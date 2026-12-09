---
Type: RESULTS
Updated: 2026-08-13T00:00:00+09:00
Status: draft
Tags: licium, model, semantic-composition, merge, audit, e170, e177
Description: Results of bounded exhaustive validation separating Repository merge, Merge Roots, and post-merge Evaluation.
---

# E170–E177 Semantic Composition and Merge Algebra Results

## In one sentence

Repository Object sets admit a small set-union merge algebra, but Identity Results do not generally admit union and must be
re-evaluated from the merged Source under exact pins.

## What was learned

Union of compatible Repository Object sets satisfied identity, commutativity, associativity, and idempotency. The same Object ID
with different bytes was rejected as an Object identity collision instead of being merged.

`Evaluate(A ∪ B)` and `Evaluate(A) ∪ Evaluate(B)` were not generally equal.

| Operation | Pair cases | Pair mismatches | Triple cases | Triple mismatches |
| --- | ---: | ---: | ---: | ---: |
| composition | 4,096 | 2,360 | 262,144 | 185,436 |
| finite positive fixed point | 4,096 | 1,128 | 262,144 | 62,364 |
| projection | 4,096 | 0 | 262,144 | 0 |
| selection | 4,096 | 0 | 262,144 | 0 |
| set union | 4,096 | 0 | 262,144 | 0 |

Zero mismatches mean bounded compatibility in this finite three-node corpus, not a general proof.

## The small merge algebra

The supported boundary is:

```text
Repository merge       set union of compatible immutable Object sets
Merge Root             a new opaque Root preserving exact parents and history
Post-merge Evaluation  evaluation of merged Source under exact Definition, Context, Semantics, and other pins
```

Storing a Merge Root does not reduce the HeadSet. Only an accepted Publication reduces ancestor Heads. Head reduction does not
resolve semantic Conflict. Cross-branch composition, reachability, retraction, uniqueness, and Context reselection become a Result
or typed Conflict only through post-merge Evaluation.

## Compatibility pins

Changing exactly one of Semantics, Definition bytes, Context, knowledge cut, Receipt closure, or authority decision produced a
distinct typed incompatibility. Ambient latest and approximately matching Definitions are not adopted.

Direct and nested merges can produce the same semantic set while retaining different Root ancestry and provenance occurrences.
Semantic equality is not collapsed into historical identity.

## Archive replay

A complete detached closure replayed three parent Results and one post-merge Result without Current substitution. Removing any one
of Source parent, Semantics, Definition bytes, Context, Receipt closure, authority decision, or provenance produced
`ARCHIVE_CLOSURE_MISMATCH` and no historical View.

## Claim audit

Twelve lifts from storage to semantics, individual to composed input, or byte parity to causality were audited. In particular,
“Repository union implies Result union” requires model correction, while “Root merge resolves Conflict” requires a claim downgrade.
Every High or Medium finding requires a terminal disposition and closure evidence.

## Execution evidence

POSIX and SQLite were byte-identical across all 64 segments. The guarded run completed with `sid=2710544 remaining=0`, effective
nice 19, and idle I/O. Checkpoint resume preserved the segment hash and did not recount completed segments.

## Non-conclusions

This does not support a stable merge algebra, formal proof, unbounded graphs or topology, consensus, production readiness, Rust, or
Spanner. Version assignment and freeze remain human authority and were not performed. Public preparation, copy, push, and tagging
remain unauthorized.

The independent final review, CS-MD, and Contextus final gates were pending when this draft was written.

## Corrections after the initial review

The initial independent review returned `REVISE`: quick semantics, mutations, long parity, audit, Repository collision,
Root／Head behavior, archive／history, and checkpointing contained GREEN paths that did not exercise the claimed causal path.
The correction replaced case-ID and constant output with actual Object transactions, Root graph／Publication evaluation,
fact／Definition evaluation, archive traversal, and separate ancestry／occurrence comparison. Normal and faulty executions now
share one decision kernel, while long parity compares every case identity, output, and mismatch digest instead of totals alone.

Current lightweight evidence is GREEN for quick, three shells at four examples／zero failures each, twelve audited claims,
fifteen inherited suites with zero heavy runs, CS-MD over eleven files with zero MUST and 67 SHOULD diagnostics, and Contextus
`cs-md-only`. The corrected long rerun and exact-commit independent re-review are still running; this section does not yet claim
final acceptance.

## Corrections after the second review

The second `REVISE` found five remaining holes: mutations still used a separate kernel, six audit detectors only checked for a
nonempty file, SQLite archive evaluation counted roles without replaying bytes, Context reselection did not read Context, and the
four laws were checked over bitwise OR rather than Object maps. These were replaced by shared actual decision paths, twelve
specific properties, archive-byte replay, Context rules, and merges over 64 Object states.

SC08 was further strengthened to resolve actual Current-decoy bytes and publish an illegal historical View row. The final long run
resumed after a guarded MEMORY_PSI stop and completed as `executed=58 skipped=6`, `sid=3269454 remaining=0`; replaying the same
state produced `executed=0 skipped=64`. Exact-commit final review was pending when this section was written.

Independent review finally `ACCEPTED` the semantic implementation at exact `fea724c1e98a`. The preceding pending sentence is
historical; this paragraph is the current authority. Acceptance 1–20 are GREEN within the finite tool boundary. Version assignment,
freeze, and public promotion remain separate human decisions.

## Correction — Object-state domain narrowed by E178–E185

The Repository set-union algebra in this report applies to well-formed eligible Object states, where one Object ID maps to at most
one exact representation. It did not prove that a raw ID–Value observation substrate must reject the arrival of
same-ID／different-bytes candidates. E178–E185 subsequently compared retaining observed multivalue candidates and deriving
functional uniqueness or a typed collision through exact Roots and a Definition-relative eligible Object View.

E170 atomic rejection remains the rule for preventing partial application into eligible state. It does not require deletion of the
delivered candidate bytes, historical branch Root, or provenance.
