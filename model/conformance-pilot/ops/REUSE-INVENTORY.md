---
Type: EVIDENCE
Updated: 2026-09-13T01:39:41+09:00
Status: draft
Tags: licium, conformance, reuse, s5, mapping
Description: Bounded source inventory for the first retained S5 correspondence pilot.
---

# Reuse inventory: retained S5 adapter

This inventory is limited to the six records selected in
`../data/cases.tsv`. It does not claim that the whole S5 run is the pilot
model, and it does not rerun or reinterpret the implementation.

## Source binding

The semantic source is S4 blob `licium-private:389e36a`, resolved at
`docs/core-modeling-feedback-s4.en.md` (B1/B3, T01/T02, J1–J5). The adapter
contract is S5 blob `licium-private:33a8e7e`, at
`model/core-modeling-s5/specs/contract.md`. S5 execution/corrections are blob
`licium-private:70df589`, at `model/core-modeling-s5/REPORT.md`.

The unchanged concrete fixtures are
`model/core-modeling-s5/fixtures/objects.tsv` (SHA-256
`524b09cfc2c9b33e72a3d72fcfb4f85550a34a84eef0a8ba27744e145abde4b8`) and
`model/core-modeling-s5/fixtures/publication.tsv` (SHA-256
`1f26d6b587f157769f8a727d8e06a18610c996b02303b414341af7ad69883534`). The authoritative retained source manifest is
`model/core-modeling-s5/runs/final-002/source.sha256`; its recorded source
commit is `3b51e49baaa8088f3f4892e0bfae0befaf4f9547` and run exit status is
`0`. The current source code hashes are recorded by that manifest, including
`bin/run-case.sh` (`cafbc06f7cb6a5805c9a495d378fe127048e3d66d89ffeee532a9810820195b4`),
`bin/assert-case.sh` (`dce4c0f37246f73828105ebe675bb6ea6f9698a5079e7f7b500b718dd30625f2`),
`bin/verify.sh` (`f33ca083ceb06d3ddedd80e7aa8bc5d84d190992801039610067ea63585e350c`),
`bin/verify-static.sh` (`7d31032b0574386e26e8d6185925235b98c46507acbd5d9ff357ec73dfc5b560`),
`run-gated.sh` (`2a240219bc8c35d062c45cfed0d8265a8169c424fbf9701dc55ddc6eb40b7ee2`),
and the two fixture files.
The consumed-input dataflow source is additionally bound to
`model/core-v1-integration/lib/evaluation-input.sh` with SHA-256
`c0af26ae416e63ba35113b43a8883a8faedc75e1edcc4b7b2db73cc6dfff6a3c`.

## Reused unchanged versus newly mapped

| Item | Treatment | Boundary |
| --- | --- | --- |
| S5 ten-column fixture rows | reused unchanged as bytes | representation dictionary only; not a Core schema |
| `run-case.sh`, `run-gated.sh` | retained unchanged source bytes | execution/guard provenance only; not invoked by the retained-evidence replay and not model meaning |
| `verify.sh` / `assert-case.sh` | retained context only | not invoked as an independent pilot oracle; pilot mapping remains separate |
| `late-head`, `early-head`, `latest` | newly mapped to L, E, F | model case labels and expected keys are independent |
| `final-002` dash records | newly selected subset | only six paths in `data/cases.tsv` |
| `final-001` | excluded | interrupted aggregate with acquisition assertion failure |
| ShellSpec and other shells | excluded from this first subset | retained S5 evidence, not additional pilot rows |
| capability-loss, cached-boolean, observer, I/O controls | excluded | distinct S5 concerns outside this input-continuity fragment |

The six selected paths are concrete directories under
`runs/final-002/cases/dash`. Each `request.tsv` exactly binds its declared
backend, schedule and mutation, and each selected directory has recorded
`exit-status` `0`; the F records retain the complete latest-substitution
observation and rejection capture. For every selected directory, all mapper
inputs named by [MAPPING.md](../MAPPING.md) are present: the three input
traces, repository before/after, selected/provenance, bindings, checked/used
heads, capabilities, checked/used local relations, hook, stdout, stderr and
exit status. The local.before/local.after tree files are also included in the
new evidence manifest; peer database/state files are intentionally excluded.
This inventory does not replace byte-level comparison by a future mapper.

## Scope and limits

The source manifest binds selected source bytes to the recorded S5 snapshot;
that byte binding does not prove semantic correspondence, authenticity, or a
new execution. S4 J5 remains narrowed to this reviewed projection.
The dictionary is an adapter representation; TSV delimiters and line endings
are not language-neutral semantics. The pilot excludes Pins, second-peer
state, capability-loss, unavailable-input behavior, full dependency discovery,
and any claim of Core refinement or backend certification.
