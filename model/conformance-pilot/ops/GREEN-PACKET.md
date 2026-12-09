---
Type: RUN-PLAN
Updated: 2026-09-13T02:07:10+09:00
Status: planned
Tags: licium, conformance, green, evidence, bounded
Description: Planned bounded replay after mapper/checker source review; not an execution record.
---

# GREEN packet boundary

This is a preparation record only. No GREEN execution is authorized until
Astra independently reviews the completed mapper/checker/continuity source
and the final ShellSpec command. The construction RED 002 result is retained
as a separate checkpoint.

## Fixed input and guard

Use only the six selected `data/cases.tsv` records and the five adapter
controls declared in `MAPPING.md`. Bind `MODEL.md`, `MAPPING.md`,
`data/input-dictionary.tsv`, `data/evidence.sha256`, both expected partitions,
and the selected retained raw source before execution. Do not invoke S5's
evaluator, runner or assertor, and do not modify old S5/S8 evidence.

Use a fresh output directory under the unchanged E140 guard: 120 seconds,
load limit 2.00, MemAvailable at least 50%, 16 owned processes with sustained
breach sampling, dedicated 16 MiB TMPDIR, swap/PSI capture, remaining owned
processes zero, no retry and no ceiling increase.

The exact ShellSpec command and final example set must be written here after
Sol's source is frozen; this plan deliberately does not invent an example
count. The command must retain complete stdout/stderr/status, guard metrics,
source-before/after hashes and the fresh output path.

## Required matrix

- six primary mappings: L, E and F for flatfile and SQLite;
- five declared adapter/observer controls: missing-consumed, wrong-producer,
  checked-echo, missing-stderr and id-only-content;
- complete model and S5-profile comparisons for every primary/control record;
- separate continuity checking for successful L/E and full illegal F
  observation before healthy-E rejection;
- construction RED 002 remains historical and is not counted as GREEN.

`MATCH`, `MISMATCH` and `INVALID` remain evidence dispositions. Missing,
malformed, source-unbound or unmapped observations are not semantic failures
or mutant kills. A GREEN result can establish only this finite retained
mapping; it cannot establish Core refinement, arbitrary observer fidelity,
backend certification or a whole-S5/S8 result.
