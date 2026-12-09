---
Type: REVIEW
Updated: 2026-09-13T03:00:00+09:00
Status: accepted-bounded-with-process-qualifications
Tags: licium, conformance, model, evidence, review
Description: Root semantic and source review of the first retained-evidence pilot, with explicit limits and execution-history qualifications.
---

# Root review of candidate 005

Reviewer: root/Astra. Implementation authors: Luna agents Harvey and Euler.
The reviewer authored the model fragment; this is not an independent review
of that author's model. It is a separate review of the implementation and
retained result against the already reviewed model/mapping checkpoint. Sol's
earlier model review is separate; no new Sol result review was performed.

## Semantic disposition

The observed result supports the finite claim in [MODEL.md](../MODEL.md):
an exact R0 request can remain valid while Head changes, but successful use
must not silently substitute R1. Nothing here requires always reading Head.

The six primary records distinguish three cases on each retained backend:

| Case | Meaning of the observed record |
| --- | --- |
| L | Head advances after Check; requested, checked and consumed input remain R0. |
| E | Head has already advanced before Check; the explicit request still uses R0. |
| F | The retained deliberate fault checks R0 but attempts/consumes R1 and produces its different View/provenance. |

F matching the complete illegal expected record establishes activation of
that retained fault, **not model admissibility**. Its comparison against the
healthy E expected reports all five model differences: attempted Root,
attempted input, consumed input, selected relation and provenance. A sixth
difference, the stdout summary, belongs only to the S5 adapter profile.
The independent continuity gate rejects it with `INPUT_CONTINUITY`.

Root read the actual per-case statuses and diagnostics, the complete flatfile
F observation, the wrong-producer/id-only-content/checked-echo raw diffs, the
final test and mapper/checker/continuity sources, and the raw ShellSpec and
guard results. The five observer controls have their declared exact distinct
outcomes. In particular, checked-echo replaces the seven consumed facts with
six checked facts without deleting the checked relation; it is an output-level
control, not execution of a mutated mapper.

## What makes the separation useful

The mapper does not load the oracle expectations or S5's assertor. It maps
the complete ten-column fixture rows and reads checked, attempted and consumed
channels separately. The checker compares the entire model/profile union;
the continuity predicate does not reconstruct the selected View. Reusing
fixture content remains a shared assumption, not total oracle independence.

The durable asset is the state/action/observation meaning and its independent
expected relations. ShellSpec remains implementation-specific test machinery.
Its eight examples comprise one construction example, one suite containing
six primary records and five observer controls, and six shape-unit examples.
Those counts are deliberately not presented as eighteen independent Core
experiments or six new executions of S5.

## Qualifications and handoff gate

- Candidate 005 is a new execution of the mapper/checker over retained S5
  records. It is not a new S5/Core run, backend certification, refinement
  proof, general adapter-fidelity proof, or adoption of a stable specification.
- The guard recorded owned tasks 27 in one sample, then zero. It returned
  VALID under its three-sustained-sample rule. Do not report a hard maximum
  of 16, a continuous resource proof, or zero transient breaches.
- Candidates 002–005 were separately retained attempts. Advancing beyond the
  requested candidate-002/report boundary was an execution-packet deviation;
  a successful final result does not erase that procedural issue.
- Construction-red-001 cannot support a construction-RED claim: it asserted
  the stub's failure as success. Its raw record remains factual evidence of
  that mistake. Candidate001 is a guard-valid failed implementation run, not
  invalid raw evidence.
- Final source/expected and retained artifacts still require the separate
  read-only artifact audit. Do not claim all overwritten intermediate source
  bytes were preserved without an exact Git/jj or patch-history recovery.

The semantic/source review finds no reason to change the model or its fixed
expectations for this finite packet. Final handoff awaits the artifact audit,
honest preservation/accounting record, and private commit/push readback.
This review does not freeze a Version or authorize any public operation.

## Artifact-audit disposition (2026-09-13T03:00:00+09:00)

The separate [Luna retained-result audit](LUNA-RETAINED-RESULT-AUDIT.md) is now
available. Root read its per-case comparison results, exact control capture
bytes, checked-echo comparisons, current-source manifest check and expected
Git comparison. All six complete primary records match the separate model
and profile expectations without invoking the pilot checker for that audit.
The expected files are unchanged between the accepted model checkpoint and
the execution checkpoint. A separately dated read-only check verifies the
174 retained source entries; it is not retrospectively described as a pre-run
capture.

Accept candidate 005 as the bounded retained-evidence mapping/checker result
described above. This supersedes the pending artifact-audit handoff gate,
not any limitations or recorded failures. Source preservation must distinguish
the committed snapshots and exact recovered patch records from any unavailable
intermediate bytes. The documented execution-packet deviation remains.
Private documentation finalization and push/readback may proceed; no further
behavioral run is needed for this acceptance.

## References

- [Mapping and declared controls](../MAPPING.md)
- [Earlier model review](SOL-MODEL-REVIEW.md)
- [Result and candidate chronology](../REPORT.md)
- [Candidate 005 raw output](../runs/candidate-005/raw/stdout)
- [Candidate 005 resource samples](../runs/candidate-005/guard/resource-metrics.tsv)
