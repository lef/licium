---
Type: CHECK
Updated: 2026-09-13T01:00:00+09:00
Status: recorded
Tags: licium, experiment-contract, cs-md, preparation
Description: P0 docs-only CS-MD, reference, and whitespace check.
---

# Preparation check 001

This is a docs-only check of the four owned planning files. It did not invoke
S7/S8 behavior, a guard, runtime tooling, TLC, or any test suite. The raw tool
outputs and exit statuses are retained in this directory.

## Scope

```text
docs/DESIGN.md
model/experiment-contract/PLAN.md
model/experiment-contract/RESUME.md
model/experiment-contract/ops/WORK-LOG.md
```

## Commands and results

```sh
.contextus/runtime/bin/cs-lint --format=jsonl docs/DESIGN.md \
  model/experiment-contract/PLAN.md \
  model/experiment-contract/RESUME.md \
  model/experiment-contract/ops/WORK-LOG.md
.contextus/runtime/bin/cs-lint --check refs --format=jsonl docs/DESIGN.md \
  model/experiment-contract/PLAN.md \
  model/experiment-contract/RESUME.md \
  model/experiment-contract/ops/WORK-LOG.md
git diff --check HEAD -- docs/DESIGN.md \
  model/experiment-contract/PLAN.md \
  model/experiment-contract/RESUME.md \
  model/experiment-contract/ops/WORK-LOG.md
```

Actual results:

```text
cs-lint: exit 0; 4 files checked; 0 MUST errors; 196 SHOULD warnings
cs-lint --check refs: exit 0; 4 files checked; 0 MUST errors; 196 SHOULD warnings
git diff --check HEAD: exit 0; 0 diagnostic lines
```

The warnings are warnings only and do not constitute a full-conformance claim.
Raw stdout/stderr and exit files are `cs-lint.jsonl`, `cs-lint.stderr`,
`cs-lint.exit`, `cs-refs.jsonl`, `cs-refs.stderr`, `cs-refs.exit`,
`whitespace.stdout`, `whitespace.stderr`, and `whitespace.exit`.

The observed repository status after the check was path-only: the pre-existing
user-owned `.codex/config.toml`, the four owned docs above, and this raw check
directory. The config was not read, staged, or changed. No commit or push was
performed; the intended later scoped set is the four docs plus this check
directory, excluding the config.

## Scope correction (2026-09-13)

This check was captured while the planning files were untracked. Consequently
`git diff --check HEAD -- ...` did not inspect those untracked files even though
it returned exit 0. The raw result is retained unchanged as preparation history,
but it is not final all-four-file whitespace evidence. Main review edits also
landed after this check; `preparation-check-002/` records the final snapshot.
