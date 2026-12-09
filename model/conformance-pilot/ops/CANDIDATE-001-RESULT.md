---
Type: RUN-RESULT
Status: candidate-invalid
Tags: conformance, pilot, diagnostic
---

# Candidate 001 result

The single guarded command in `manifest/command.txt` was run once on
2026-09-13. Source hashes before and after compare equal. The outer guard
returned 101 with `E140_RESOURCE_GUARD_VALID`; its retained child output is in
`raw/stdout` and `raw/stderr`.

Observed ShellSpec result: 7 examples, 7 failures. The construction example
failed with `INVALID<TAB>INVALID UNSUPPORTED_LOCAL_STATE`: the mapper's tree
manifest accidentally retained the root directory's absolute path. The five
control examples were not invoked by the ShellSpec subprocess (`not found`),
because their helper definitions follow their `It` declarations. The primary
example consequently stopped at its first mapper failure. This is candidate
diagnostic evidence, not an accepted GREEN result.

Guard metrics: elapsed 5 seconds, load_x100 13, MemAvailable 68 percent,
swap delta 0, PSI 0/0, owned tasks 0, TMP 8 KiB, breach 0. No S5 evaluator,
runner, backend, or retry was invoked.
