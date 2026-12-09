---
Type: SPEC
Updated: 2026-09-13T01:48:00+09:00
Status: draft
Tags: licium, conformance, mapping, shell, evidence
Description: A finite S5 representation mapping kept separate from the model and its oracle expectations.
---

# S5 retained evidence to the pilot observation

## Ownership of meaning

[MODEL.md](MODEL.md) defines the abstract facts, cases and expectations.
This file defines one replaceable concrete test adapter, not a Core encoding.
Its input is a complete retained case directory. Its output is a local TSV
serialization of the declared observation relation. No shell expression,
arbitrary predicate or program is allowed in data files.

`map-observation.sh CASE_DIRECTORY` gets no expected Root, outcome or case
verdict. It may read `data/input-dictionary.tsv` and source-owned fixtures,
never `expected/`, the case table, or S5's expected/assertion code. Source
binding and which case to check are the caller's job, before mapping.

`check-observation.sh MODEL_EXPECTED PROFILE_EXPECTED ACTUAL` validates the
record shape, verifies that the two expected partitions are disjoint and
complete for this profile, then compares their entire union with the mapped
relation. It never calls the evaluator or recomputes a selected View from
input. Print every differing relation group, not only the first.
`check-continuity.sh ACTUAL` applies the success input-continuity rule
independently of the case-specific expected. It cannot replace full expected
comparison or supporting-evidence checks.

The model/correspondence expectations live in `expected/model/{L,E,F}.tsv`.
S5-only envelope and execution-profile expectations live in
`expected/s5-profile/{L,E,F}.tsv`. A future language adapter reuses the model
partition unchanged and supplies its own profile partition. The mapper reads
neither partition. The initial combined drafts are retained under
`expected/superseded-combined-draft/` for history and are forbidden runtime
inputs.

## Dictionary and concrete facts

The first column of `data/input-dictionary.tsv` is D/S/N0/N1/O1/O2/X/Q0/Q1/P0/P1;
the remaining ten columns are exact unchanged S5 fixture rows. Match the
**entire** row, never just its ID. A distinct arbitrary row with a familiar ID
must not collapse to the familiar fact. Unknown, malformed or duplicate input
rows are INVALID. Publications are forbidden in checked/attempted/consumed
slice channels, but allowed in repository-inventory channels.

Root IDs map `s5-r0` to R0 and `s5-r1` to R1. Other scalar binding values and
View/provenance atoms retain their exact strings. A well-formed arbitrary
producer string is allowed: an unexpected producer is a semantic mismatch,
not an invalid decoder input. A finite fact dictionary does not establish
arbitrary-input interoperability or canonical bytes.

## Local observation serialization

Each record is a set of tab-separated rows; first column names the relation.
Fields may not contain TAB/LF. Emit in `LC_ALL=C` order for deterministic
presentation, rejecting duplicates rather than removing them. Ordering of
this derived serialization is not normalization of raw evidence or adoption
of canonical Core bytes. Preserve every raw source unchanged.

| Relation group | Expected partition | Source and mapping |
| --- | --- | --- |
| input.checked / input.attempted / input.consumed | model | Every row of the corresponding trace `*.input.tsv` mapped by the exact dictionary |
| repository.before / repository.after | model | Every row of the corresponding raw inventory mapped by the same dictionary |
| result.selected / result.provenance | model | All 3-/5-field tuples in trace selected/provenance; no recomputation from input or summary |
| root.requested / root.checked / root.attempted | model | Corresponding unique keys from trace bindings, exact Root mapping |
| binding.definition / binding.receipt / binding.binding / binding.semantics / binding.shape | model | Remaining five unique binding keys; no extra keys |
| head.checked / head.use | model | Each single-line checked/used Head capture, exact Root mapping |
| capability.checked / capability.use | model | Two exact keys from capabilities; preserve present/missing value |
| result.status | model | Map S5 stdout's one complete `eligible` row to semantic success |
| result.summary | S5 profile | Preserve the remaining four implementation-specific stdout fields; this is not a portable Result |
| local.delta | model | `unchanged` only after exact before/after local-tree comparison and equality of checked/used local relation captures to the corresponding state |
| hook | S5 profile | The one complete after-check invocation, with mapped Root |
| raw.status / raw.stderr | S5 profile | Require one exact zero status record and an existing empty stderr file; failure or absent capture is INVALID in this retained-success profile |

For each of the seven set-valued groups (three input, two repository,
selected, provenance), also emit `channel<TAB>GROUP<TAB>present`. These markers
belong to the S5-profile partition. They distinguish a present empty relation
from a missing observation; they are adapter-envelope data, not mandatory Core
fields. A missing raw file is always INVALID. A present empty relation is
representable and compared as empty.

Require every declared file, key, scalar arity and final LF. No fallback empty
files, no sed-first-line acceptance of trailing data, no partial successful
output. Build output in private scratch and emit only after all input checks
pass. Reject malformed/duplicate/unknown relation groups when checking mapped
records too. Preserve arbitrary well-formed tuple strings; do not infer that
a familiar display-name proves provenance or consumed inputs.

## Exact tests for this packet

Six primary mappings reuse final-002 dash cases:
L=`late-head/none`, E=`early-head/none`, F=`early-head/latest`, for both backends.
For each key, check the full union of `expected/model/KEY.tsv` and
`expected/s5-profile/KEY.tsv`. L/E pass continuity; F must match its entire
illegal expected first, then fail continuity with `INPUT_CONTINUITY`. The full
healthy E comparison against F must also list all changed groups (attempted
Root, attempted/consumed input, selected, provenance and S5-profile summary).
Never count INVALID as that failure, and do not report a profile-only summary
difference as a portable semantic Result difference.

Five one-source controls use the flatfile cases; two backends are not five
new independent fault discoveries. Each copy records exact changed files/rows:

| Control | Source | Required result |
| --- | --- | --- |
| missing-consumed | E raw | mapper INVALID `MISSING_OBSERVATION input.consumed`, no mapped stdout |
| wrong-producer | E raw; replace producer-1 only in provenance by producer-other | valid mapping, complete expected differs only in result.provenance; PROVENANCE |
| checked-echo | F mapped relation; replace only input.consumed facts with checked facts | valid record, full F expected differs only in input.consumed; CONSUMED_INPUT |
| missing-stderr | E raw | mapper INVALID `MISSING_OBSERVATION raw.stderr`, no mapped stdout |
| id-only-content | E raw; change Alice to Mallory only in consumed s5-a0 row | mapper INVALID `UNMAPPED_INPUT input.consumed`, no mapped stdout |

`checked-echo` is an output-level observer control, **not execution of a
mutated mapper**. It demonstrates that the full illegal oracle catches that
reported defect; source review separately checks that the healthy mapper
reads consumed input. State this limit rather than claiming a code mutation.

Use ShellSpec for assertions/reporting, capturing raw stdout/stderr/status.
No new general framework. The initial code-absent/stub failure is construction
RED only. After the mapper works, retain exact control rejection evidence and
GREEN without modifying independent expected to suit actual.

## Source and run binding

Before tests, `ops/REUSE-INVENTORY.md` pins the source S5 commit/manifest and
the files consumed by each selected record. A new read-only SHA-256 manifest
binds the exact selected evidence, dictionary, expectations and task source.
The existing S5 guard/source evidence is historical evidence, not the new
guard's result. Verify selected checksums before and after replay. Hashes pin
bytes; they do not define their meaning or prove authenticity.

New raw test evidence belongs under this pilot's fresh runs directory. No
S5/S8 source or evidence is changed. A fresh real execution of those S5 cases
requires a later explicit execution packet, even if replay is GREEN.

## References

- [Model](MODEL.md)
- [Plan](PLAN.md)
- [S4 correspondence](../../docs/core-modeling-feedback-s4.en.md)
- [S5 contract](../core-modeling-s5/specs/contract.md)
