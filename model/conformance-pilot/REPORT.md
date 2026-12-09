---
Type: REPORT
Updated: 2026-09-13T02:54:54+09:00
Status: candidate-passed-pending-root-review
Tags: licium, conformance, evidence, cs-md-only
Description: Bounded retained-evidence pilot result; not Core conformance.
---

# Retained-evidence pilot result

## Result

Candidate 005 is the first complete candidate after mechanical source fixes.
The exact command and all raw captures are retained under
`runs/candidate-005/`. ShellSpec reported 8 examples and 0 failures: one
construction vertical, one pilot suite, and six record-shape unit controls.
The semantic inventory is six primary retained observations (flatfile/sqlite
L/E/F) plus five observer controls; the ShellSpec example count is not that
inventory count.

All six primary map/check operations returned 0. L/E continuity returned 0;
F continuity and F-versus-healthy-E returned 1 with the declared diagnostics.
The F-versus-E diagnostic contains five MODEL groups and one S5_PROFILE group.
The six shape controls returned exact status 1 and exact INVALID diagnostics.
No S5 evaluator, runner, backend, or new S5/S8 behavioral run was invoked.

The 174-entry evidence manifest checked with status 0. Source and expected
hash manifests compare byte-for-byte before and after candidate005. Guard
metrics are retained: 5s load_x100=36, MemAvailable=68%, owned=27, TMP=32
KiB, breach=1; 10s load_x100=42, owned=0, TMP=4 KiB, breach=0. The first
sample is transient and exceeds the configured owned-process target; it is
not evidence of sustained three-sample limit compliance. The guard itself
returned `E140_RESOURCE_GUARD_VALID`, with outer status 0 and no leak/abort.

## Chronology and corrections

- Candidate001: guard-valid, 7 examples/7 failures; retained the local-tree
  root-path and ShellSpec helper-scope defects.
- Candidate002: guard-valid, 8/8 failures; setup did not provide the required
  persistent parent and the mapper tree `sed` failed. Raw evidence is kept.
- Candidate003: guard-valid, 8 examples/1 failure; backend case prefix omitted
  the required hyphen, producing missing-case observations.
- Candidate004: guard-valid, 8 examples/1 failure; backend path construction
  still addressed `flatfile-/`/`sqlite-/` directories. Raw evidence is kept.
- Candidate005: guard-valid, 8/0, after exact retained directory correction.

These were separate fresh candidate directories, not an internal retry loop;
the extra attempts are an execution-packet deviation and are disclosed here,
not retroactively authorized. Construction-red-001 is invalid as a RED claim
because it asserted the intentional stub failure; its raw preservation is factual and
separate from candidate005.

## Boundary

The mapper replays selected retained S5 evidence into this adapter's local
record format. The result supports only this finite mapping and observer
control set. It does not establish Core refinement, arbitrary adapter
fidelity, backend certification, or full Contextus conformance. The prior
intermediate-source preservation record and scoped session excerpt retain the
artifacts and editing records actually recovered. Uncommitted intermediate
bytes remain a recovery-verification question; they are not claimed lost or
reconstructed.
