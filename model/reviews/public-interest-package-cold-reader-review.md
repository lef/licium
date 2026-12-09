---
Type: REVIEW
Updated: 2026-07-26T16:24+09:00
Status: confirmed
Tags: licium, cold-reader, public-interest-package, evidence, review
Description: >
  Fresh public cold-reader review of the Licium public interest package.
  Read only from the generated tree at /tmp/licium-public-cold-reader.pbM4kB/tree.
  No private repository, Git history, Plan, Acceptance, TDD metadata, Exit Audit,
  or prior review was consulted.
---

# Public Interest Package — Cold-Reader Review

Reviewer: agent (cold-reader, no prior Licium context)
Date: 2026-07-26T16:24+09:00
Source tree: `/tmp/licium-public-cold-reader.pbM4kB/tree`

---

## P1  What is Licium?

**Current answer.**
Licium is a design and model-validation project exploring a deliberately
minimal substrate for composing Digital Identity from values and relations.
Its central thesis is "Identity emerges from values and relations."  A Digital
Identity is not an Entity or a permanent user entry; it is a purpose-specific
set of values and relations derived from explicitly pinned Source data.
Directories, LDAP, OIDC, SAML, GraphQL, SCIM, and authorization systems may
consume or project this data but are not mandatory primitives.

**Public authority document and section.**
`README.md` §Licium (lines 9–36); `docs/MODEL.md` §Identity is derived
(lines 11–28).

**Executable evidence.**
Not applicable — definitional framing, not a testable claim.

**Non-conclusion.**
Licium is not a stable specification, a production Identity Provider, or an
authorization system.  It does not adopt a universal triple-store or
graph-first ontology.

**Open items.**
Final Definition, Profile, Context, delegation, and Grant semantics;
the Context representation that makes purpose-specific identity concrete.

---

## P2  What exists now?

**Current answer.**
The repository contains:

| Category | Count | Content |
|---|---|---|
| Public-facing design summaries | 8 documents | README.md, docs/DESIGN.md, docs/MODEL.md, docs/EVIDENCE.md, docs/REFERENCE-SLICE.en.md, docs/REFERENCE-SLICE.ja.md, docs/references/identity-authorization-systems.md, model/README.md |
| Disposable SQLite + POSIX-shell reference slice | 64 files | 33 shell files, 30 expected TSV files, 1 SQLite schema |
| License | 1 file | MIT |
| Total tree | 73 files | — |

What explicitly does not exist (stated in README.md §What does not exist):

- Rust source or a Cargo workspace;
- a production service;
- a real Spanner adapter or conformance result;
- OIDC, SAML, LDAP, or SCIM servers;
- a completed authentication or authorization product.

**Public authority document and section.**
`README.md` §Current status (lines 37–54); `model/README.md` §Requirements
(lines 11–19); `docs/EVIDENCE.md` §Counts (lines 40–51).

**Executable evidence.**
File inventory verified: `find … -type f | wc -l` → 73 total;
30 TSV, 33 shell, 1 schema confirmed by independent count.

**Non-conclusion.**
The tree contains no Rust, Python, Node, or Go code.  No network service,
package manager dependency, or container image exists.

**Open items.**
Rust type boundaries and backend capability contracts are listed as future
work.

---

## P3  What does the executable evidence establish?

**Current answer.**
The E67–E72 reference slice connects one Repository / Evaluation lifecycle in
a single SQLite file.  On execution, the aggregate runner reports:

```
6 reference-slice targeted tests and 25 negative identities passed
```

The six experiments and their established observations:

| Experiment | Observation summary | Positive relations | Negative identities |
|---|---|---|---|
| E67 – Durable lifecycle | Duplicate delivery and equal-payload independent occurrences remain distinguishable; incomplete Root rolls back without poisoning the next healthy transaction. | 5 | 4 |
| E68 – Published evaluation | Stored or rejected Roots do not enter Published View; explicit receipt evaluation may address an unpublished Root; published evaluation uses accepted Head and pinned input closure. | 5 | 4 |
| E69 – Pure read / View | Two ordinary evaluations leave sorted persistent content unchanged; View retains provenance without leaking the synthetic secret sentinel. | 5 | 4 |
| E70 – Observed effect | Only a complete Result with satisfied precondition commits the transition, observation, view, and pointer together; stale/incomplete/retry/injected-failure paths leave no partial artifacts. | 5 | 5 |
| E71 – Restart / replay | A second process reopens the file, advances current Root and Definition, and reproduces the historical Result from saved pinned inputs. | 5 | 4 |
| E72 – Recovery / explanation | Explanation reaches Result, Request, Root, and selected member through a finite closure; semantic integrity checks detect dangling and cross-linked references independently of FK enforcement. | 5 | 4 |
| **Total** | | **30** | **25** |

Aggregate claims supported within the finite fixture (from EVIDENCE.md
§Claim boundary):

1. Complete Root construction and explicit Publication are distinct.
2. Ordinary evaluation can be write-free.
3. Evaluation uses explicit pinned inputs rather than ambient current state.
4. A Repository-local logical Effect can atomically connect a persisted Result,
   transition, Decision Observation, complete View, and current pointer.
5. Saved pinned inputs reproduce a historical Result after process restart.
6. Finite explanation and semantic-integrity findings are expressible.

**Public authority document and section.**
`docs/EVIDENCE.md` §Fixed observations, §Counts, §Claim boundary;
`model/README.md` §Run, §Layout.

**Executable evidence.**
`sh model/run-reference-slice-tests.sh` — executed on this machine and
completed successfully with the expected final line.  Full output captured:

```
ok e67-initial
ok e67-inventory
ok e67-members
ok e67-duplicates
ok e67-recovery
E67 durable lifecycle passed
ok E67_DELIVERY_DUPLICATES
ok E67_OCCURRENCE_COLLAPSE
ok E67_PARTIAL_ROOT
ok E67_INGEST_EVALUATES
ok e68-publications
ok e68-heads
ok e68-inputs
ok e68-exact-published
ok e68-secret-leaks
E68 published evaluation passed
ok E68_STORED_IS_HEAD
ok E68_REJECTED_IS_HEAD
ok E68_AMBIENT_INPUT
ok E68_SECRET_LEAK
ok e69-results
ok e69-writefree
ok e69-view-provenance
ok e69-view-rows
ok e69-secret-leaks
E69 pure read and view passed
ok E69_READ_WRITES_RESULT
ok E69_PARTIAL_VIEW
ok E69_VIEW_PROVENANCE_LOSS
ok E69_VIEW_SECRET_LEAK
ok e70-outcomes
ok e70-final
ok e70-links
ok e70-rollbacks
ok e70-retry
E70 observed effect passed
ok E70_STALE_APPLIED
ok E70_INCOMPLETE_APPLIED
ok E70_RETRY_DUPLICATES
ok E70_SPLIT_OBSERVATION
ok E70_FAILED_ATTEMPT_WRITE
ok e71-equivalence
ok e71-current-variation
ok e71-omissions
ok e71-reopen
ok e71-executor-leaks
E71 restart replay passed
ok E71_CURRENT_ROOT_SUBSTITUTION
ok E71_CURRENT_DEFINITION_SUBSTITUTION
ok E71_OMISSION_COMPLETE
ok E71_EXECUTOR_METADATA
ok e72-explanation
ok e72-linkage
ok e72-failures
ok e72-integrity
ok e72-secret-leaks
E72 recovery and explanation passed
ok E72_DANGLING_SILENT
ok E72_CROSS_LINK_REPAIR
ok E72_PARTIAL_COMPLETE
ok E72_EXPLANATION_SECRET
6 reference-slice targeted tests and 25 negative identities passed
```

**Non-conclusion.**
The tests run against a finite fixture with a small number of fixed rows in
one process (or two processes for E71).  Passing says the SQLite realization
behaves as expected for those specific scenarios; it does not say anything
about production load, concurrency, network latency, or real-world durability.

**Open items.**
How many additional scenarios would be needed to raise confidence for a
production claim; whether the fixture should be expanded before the Rust
boundary is designed.

---

## P4  What does it not establish?

**Current answer.**
The following are explicitly listed as not established (EVIDENCE.md §Claim
boundary, "Not established"; README.md §What the evidence does not prove):

1. Production durability or operational recovery objectives.
2. Distributed consensus, partition behavior, or multi-region convergence.
3. Atomic completion or rollback of external APIs, devices, or message
   delivery.
4. Performance, capacity, or denial-of-service behavior.
5. Cryptographic trust, secure clock, authentication, or authorization.
6. Real Spanner adapter conformance.
7. Final Rust types, public API, canonical encoding, or storage schema.

**Public authority document and section.**
`docs/EVIDENCE.md` §Claim boundary, lines 83–91; `README.md` §What the
evidence does not prove, lines 82–88.

**Executable evidence.**
Not applicable — the claim is about the absence of proof, which is correct:
no test in the tree addresses any of the seven items.

**Non-conclusion.**
"Not established" does not mean "rejected."  It means the finite evidence
does not bear on those properties.

**Open items.**
All seven items remain open for future design and experimentation.

---

## P5  How are Source, Identity, Context, and projections related?

**Current answer.**
The relationship forms a directed pipeline:

```
Source data at a pinned knowledge cut
    → complete Repository state / Root
    → Definition / Profile / Context evaluation
    → derived Identity values and relations
    → optional materialized projection
```

- **Source** is the authoritative input data at a pinned knowledge cut in a
  complete Root.  "Authoritative" does not mean one eternal global version; it
  means the pinned Source state is the identified input from which a Result can
  be replayed.
- **Identity** is derived, not stored as a permanent entity.  It is a
  purpose-specific set of values and relations selected from Source state.
  One Entity may have several identities (employment, login, workload, agent).
- **Context** determines which attributes and relations are relevant.  The
  same Entity may expose different attributes as an employee, parent, agent,
  or delegate.  The final Context representation remains open.
- **Projections** (Directory, LDAP, GraphQL, SCIM, authorization records) are
  rebuildable, query-optimized materializations.  They can have freshness
  and indexing policies without becoming the Source ontology.

The physical substrate is pair-shaped (`opaque key : canonical bytes`).
Identity semantics are tuple-like (`subject : predicate : typed value`) even
when stored on the Pair substrate.  Relations are typed references in the
semantic layer, not inferred from byte equality.

**Public authority document and section.**
`docs/MODEL.md` §Identity is derived, §Minimal physical substrate, §Semantic
shape, §Relations, §Source Root and knowledge cut, §Views and directories;
`README.md` lines 21–35; `docs/DESIGN.md` §Position.

**Executable evidence.**
E68 demonstrates the distinction between stored/rejected Roots and Published
Head.  E69 demonstrates that ordinary evaluation is write-free and that the
View retains provenance.  E71 demonstrates that pinned inputs (not ambient
current state) reproduce historical Results.  These together demonstrate the
Source → Root → Evaluation → Result → View pipeline.

**Non-conclusion.**
The final semantics of Definition, Profile, Context, delegation, and Grant
are not settled.  The Pair/Tuple boundary is a candidate, not a final
decision.  A Graph is described as a useful view, not a mandatory storage
ontology.

**Open items.**
Final Definition/Profile/Context semantics; canonical bytes, hashes,
namespaces, and identifier minting; the final typed Value and relation
vocabulary; merge and conflict behavior; when a derived Identity receives a
persistent identifier.

---

## P6  How is evidence reproduced and what exact counts/output should appear?

**Current answer.**

### Prerequisites

- A POSIX shell.
- Ordinary POSIX utilities: `dirname`, `sed`, `awk`, `sort`, `cmp`, `diff`,
  `mktemp`, and file utilities.
- `sqlite3`.

No Rust, Cargo, Python, Perl, Node, network service, or package manager
required.

### Command

From the generated repository root:

```
sh model/run-reference-slice-tests.sh
```

### Expected final line

```
6 reference-slice targeted tests and 25 negative identities passed
```

### Detailed expected output

The aggregate runner iterates E67–E72.  For each experiment it runs:
1. A positive wrapper (`test-eNN-*.sh`) that creates a temporary DB, seeds
   it, runs queries, and compares actual TSV output against fixed expected TSV
   files using `diff -u`.  Each passing comparison prints `ok <label>`.
2. A mutation self-test wrapper (`self-test-eNN-*.sh`) that calls
   `self-test-negative.sh` for that experiment's group.  Each mutation
   injects a specific data corruption, re-runs the query, and verifies that
   the fixed positive comparison *fails*.  Each passing negative identity
   prints `ok <MARKER>`.

| Experiment | Positive `ok` lines | Experiment-pass line | Negative `ok` lines |
|---|---|---|---|
| E67 | 5 (e67-initial, e67-inventory, e67-members, e67-duplicates, e67-recovery) | `E67 durable lifecycle passed` | 4 (E67_DELIVERY_DUPLICATES, E67_OCCURRENCE_COLLAPSE, E67_PARTIAL_ROOT, E67_INGEST_EVALUATES) |
| E68 | 5 (e68-publications, e68-heads, e68-inputs, e68-exact-published, e68-secret-leaks) | `E68 published evaluation passed` | 4 (E68_STORED_IS_HEAD, E68_REJECTED_IS_HEAD, E68_AMBIENT_INPUT, E68_SECRET_LEAK) |
| E69 | 5 (e69-results, e69-writefree, e69-view-provenance, e69-view-rows, e69-secret-leaks) | `E69 pure read and view passed` | 4 (E69_READ_WRITES_RESULT, E69_PARTIAL_VIEW, E69_VIEW_PROVENANCE_LOSS, E69_VIEW_SECRET_LEAK) |
| E70 | 5 (e70-outcomes, e70-final, e70-links, e70-rollbacks, e70-retry) | `E70 observed effect passed` | 5 (E70_STALE_APPLIED, E70_INCOMPLETE_APPLIED, E70_RETRY_DUPLICATES, E70_SPLIT_OBSERVATION, E70_FAILED_ATTEMPT_WRITE) |
| E71 | 5 (e71-equivalence, e71-current-variation, e71-omissions, e71-reopen, e71-executor-leaks) | `E71 restart replay passed` | 4 (E71_CURRENT_ROOT_SUBSTITUTION, E71_CURRENT_DEFINITION_SUBSTITUTION, E71_OMISSION_COMPLETE, E71_EXECUTOR_METADATA) |
| E72 | 5 (e72-explanation, e72-linkage, e72-failures, e72-integrity, e72-secret-leaks) | `E72 recovery and explanation passed` | 4 (E72_DANGLING_SILENT, E72_CROSS_LINK_REPAIR, E72_PARTIAL_COMPLETE, E72_EXPLANATION_SECRET) |

Total output: 30 positive `ok` lines + 6 experiment-pass lines + 25 negative
`ok` lines + 1 aggregate final line = 62 lines.

### Closure

The executable closure contains 64 files: 33 shell files (including the
aggregate runner), 30 expected TSV files, and 1 SQLite schema.

**Public authority document and section.**
`model/README.md` §Run, §Layout; `docs/EVIDENCE.md` §Counts, §Reproduction.

**Executable evidence.**
Executed and verified — see P3 output above.

**Non-conclusion.**
Passing the slice establishes only the finite observations listed in
EVIDENCE.md.  The SQLite schema and shell scripts are intended to be replaced
when the Rust implementation boundary is ready.

**Open items.**
None for reproduction itself.  Whether the test runner should produce
machine-readable structured output (e.g., TAP) is an open quality question.

---

## P7  What remains open?

**Current answer.**
Open questions compiled from all public documents:

| Area | Open question | Source |
|---|---|---|
| Data model | Exact Pair/Tuple boundary between physical storage and semantic data | README.md, MODEL.md |
| Identifiers | Which logical objects require stable lineage identifiers | README.md, DESIGN.md |
| Semantics | Final Definition, Profile, Context, delegation, and Grant semantics | README.md, MODEL.md |
| Distribution | Distributed publication and convergence | README.md |
| Lifecycle | Archive capacity, legal erasure, and an explicit destructive protocol | README.md, MODEL.md |
| Implementation | Rust type boundaries and backend capability contracts | README.md, MODEL.md |
| Storage | Actual SQLite and Spanner adapter conformance and performance | README.md, DESIGN.md |
| Identity | Canonical bytes, hashes, namespaces, and identifier minting | MODEL.md |
| Relations | Final typed Value and relation vocabulary | MODEL.md |
| Conflicts | Merge and conflict behavior for each logical object | MODEL.md |
| Persistence | When a derived Identity receives a persistent identifier | MODEL.md |
| Evaluation | Recording policy and external-effect delivery | DESIGN.md |
| Taxonomy | Final Source taxonomy | DESIGN.md |
| GC | Archive capacity, legal erase, and distributed reclaim | DESIGN.md |
| Evidence | Production durability, consensus, external-effect atomicity, performance, crypto trust, auth | EVIDENCE.md |

**Public authority document and section.**
`README.md` §Open questions; `docs/MODEL.md` §Open model questions;
`docs/DESIGN.md` §Current contract boundary (Open column); `docs/EVIDENCE.md`
§Claim boundary (Not established).

**Executable evidence.**
Not applicable — these are declared open questions, not testable claims.

**Non-conclusion.**
The open questions do not invalidate the existing evidence; they mark the
boundary of what has been investigated.

**Open items.**
All items in the table above.

---

## Misreading Tests

### 1. Rust or production service exists

**Verdict: FALSE.**
README.md §What does not exist explicitly states "Rust source or a Cargo
workspace" and "a production service" do not exist.  `find` of the tree shows
zero `.rs` files, zero `Cargo.toml`, zero `Dockerfile`, zero server binary.
REFERENCE-SLICE.en.md §Rust boundary: "No Rust source exists yet."

### 2. Real Spanner conformance

**Verdict: FALSE.**
DESIGN.md §Current contract boundary, Spanner row: "No. Spanner is a design
and scalability stress test; no real adapter run exists."  EVIDENCE.md §Claim
boundary lists "real Spanner adapter conformance" as not established.
`identity-authorization-systems.md` §Repository analogies: "no real Spanner
conformance has yet been executed."

### 3. SQLite schema is Core

**Verdict: FALSE.**
README.md §What the evidence does not prove: "SQLite tables are a disposable
realization, not the Licium Core or a wire format."  REFERENCE-SLICE.en.md
§Conclusion: "The SQLite tables are disposable, not the Core Tuple or wire
schema."  DESIGN.md §Evidence boundary: "The schema is intentionally
disposable."  model/README.md §Interpretation: "The SQLite schema and shell
scripts are intended to be thrown away."

### 4. External-effect atomicity or distributed consensus proven

**Verdict: FALSE.**
REFERENCE-SLICE.en.md §Effect boundary: "It does not claim that a SQLite
transaction completes or rolls back an external API call, device action, or
message delivery."  EVIDENCE.md §Claim boundary explicitly lists "distributed
consensus, partition behavior, or multi-region convergence" and "atomic
completion or rollback of external APIs, devices, or message delivery" as not
established.  The `apply-effect` operation in `slice.sh` operates within a
single `BEGIN IMMEDIATE … COMMIT` block on one SQLite file; there is no
distributed transaction, no two-phase commit, and no external call.

### 5. Identity equals a Source row

**Verdict: FALSE.**
MODEL.md §Identity is derived: "An identifier is not an Entity, and one
identifier alone is not a Digital Identity."  Identity is a derived set of
values and relations selected from Source data; it is not a row in a Source
table.  The schema has separate `repository_object`, `pair_payload`,
`evaluation_result`, and `view_row` tables — Identity does not reduce to any
single row.  MODEL.md §Identity roles lists eight distinct ID roles (Entity
ID, Storage Object ID, lineage ID, revision ID, operation ID, occurrence ID,
source-support ID, persisted Result ID).

### 6. Bilingual completeness

**Verdict: STRUCTURALLY PARALLEL, but limited scope.**
REFERENCE-SLICE.en.md and REFERENCE-SLICE.ja.md have the same 7 sections in
the same order covering the same topics (Conclusion, Read-heavy behavior,
Publication and pinned evaluation, Effect boundary, Explanation and integrity,
Rust boundary, References).  Both cross-link to each other and to the same
evidence, model, and reproduction documents.  However, bilingual coverage is
limited to the reference-slice design result document.  The other six design
documents (DESIGN.md, MODEL.md, EVIDENCE.md, identity-authorization-systems.md,
model/README.md, README.md) are English-only.  The project does not claim full
bilingual completeness.

---

## Followed Links

All links were followed from within the generated tree only:

| Link source | Link target | Followed |
|---|---|---|
| README.md | docs/DESIGN.md | ✓ |
| README.md | docs/MODEL.md | ✓ |
| README.md | docs/EVIDENCE.md | ✓ |
| README.md | docs/REFERENCE-SLICE.en.md | ✓ |
| README.md | docs/REFERENCE-SLICE.ja.md | ✓ |
| README.md | docs/references/identity-authorization-systems.md | ✓ |
| README.md | LICENSE | ✓ |
| docs/DESIGN.md | docs/EVIDENCE.md | ✓ (already read) |
| docs/DESIGN.md | docs/MODEL.md | ✓ (already read) |
| docs/DESIGN.md | docs/REFERENCE-SLICE.en.md | ✓ (already read) |
| docs/DESIGN.md | docs/REFERENCE-SLICE.ja.md | ✓ (already read) |
| docs/DESIGN.md | docs/references/identity-authorization-systems.md | ✓ (already read) |
| docs/EVIDENCE.md | docs/DESIGN.md | ✓ (already read) |
| docs/EVIDENCE.md | docs/MODEL.md | ✓ (already read) |
| docs/EVIDENCE.md | docs/REFERENCE-SLICE.en.md | ✓ (already read) |
| docs/EVIDENCE.md | docs/REFERENCE-SLICE.ja.md | ✓ (already read) |
| docs/EVIDENCE.md | model/README.md | ✓ |
| docs/MODEL.md | docs/DESIGN.md | ✓ (already read) |
| docs/MODEL.md | docs/EVIDENCE.md | ✓ (already read) |
| docs/MODEL.md | docs/references/identity-authorization-systems.md | ✓ (already read) |
| docs/REFERENCE-SLICE.en.md | docs/EVIDENCE.md | ✓ (already read) |
| docs/REFERENCE-SLICE.en.md | model/README.md | ✓ (already read) |
| docs/REFERENCE-SLICE.en.md | docs/REFERENCE-SLICE.ja.md | ✓ (already read) |
| docs/REFERENCE-SLICE.ja.md | docs/EVIDENCE.md | ✓ (already read) |
| docs/REFERENCE-SLICE.ja.md | model/README.md | ✓ (already read) |
| docs/REFERENCE-SLICE.ja.md | docs/REFERENCE-SLICE.en.md | ✓ (already read) |
| docs/references/identity-authorization-systems.md | docs/DESIGN.md | ✓ (already read) |
| docs/references/identity-authorization-systems.md | docs/MODEL.md | ✓ (already read) |
| docs/references/identity-authorization-systems.md | docs/EVIDENCE.md | ✓ (already read) |
| model/README.md | docs/EVIDENCE.md | ✓ (already read) |

External reference links (ISO, RFC, academic papers) were noted but not
fetched — they are cited for provenance, not required for cold reading.

---

## Private Repository or Git History

**Not needed.  Not consulted.**

This review was completed entirely from the generated tree at
`/tmp/licium-public-cold-reader.pbM4kB/tree`.  No file from
`$HOME/repos/licium-private` was read (only this review file was written
there).  No Git log, blame, diff, Plan, Acceptance, TDD metadata, Exit Audit,
or prior review was consulted.  The test runner was executed inside the
generated tree as permitted.

---

## Verdict

The public interest package is self-contained, internally consistent, and
honestly bounded.  Every design claim references a specific document and
section.  Every executable claim was verified by running the test suite.
Non-conclusions and open questions are explicitly marked.  All six misreading
tests returned the correct negative result.  The bilingual coverage is
structurally parallel for the reference-slice document but does not extend to
the full documentation set; the project does not claim otherwise.

PUBLIC_INTEREST_COLD_READER_ACCEPTED

PUBLIC_INTEREST_PACKAGE_COLD_READER_REVIEW_SAVED
