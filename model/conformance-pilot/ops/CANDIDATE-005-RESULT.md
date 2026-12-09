---
Type: RUN-RESULT
Status: candidate-pass-pending-review
Tags: conformance, pilot, bounded, evidence
---

# Candidate 005 result

The fresh guarded command is recorded in
`runs/candidate-005/manifest/command.txt` and was run once. It returned
`E140_RESOURCE_GUARD_VALID` and outer status 0. ShellSpec reported 8 examples,
0 failures: one construction vertical, one pilot suite, and six strict record
shape controls.

The pilot retained six primary observations (flatfile and sqlite, each L/E/F)
and five observer controls. All primary map/check operations returned 0; L/E
continuity returned 0; F continuity and F-versus-healthy-E returned 1 with
their declared diagnostics. The six shape controls returned exact status 1
and exact INVALID diagnostics. Retained files are under
`runs/candidate-005/retained/`; the complete source/expected hash manifest is
byte-identical before and after the run.

Guard metrics recorded one non-sustained breach sample at 5 seconds
(load_x100 36, MemAvailable 68 percent, owned tasks 27, TMP 32 KiB), followed
by a clear sample at 10 seconds (load_x100 42, owned tasks 0, TMP 4 KiB).
The guard remained valid: no abort, process leak, retry, S5 evaluator, runner,
backend, or new S5/S8 behavioral run.

This is finite retained-evidence candidate output pending root's final semantic
review; it is not a claim of Core conformance or backend certification.
