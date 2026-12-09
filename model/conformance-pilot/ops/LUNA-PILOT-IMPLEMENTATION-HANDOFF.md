---
Type: EVIDENCE
Updated: 2026-09-13T03:01:00+09:00
Status: implementation-handoff
Tags: licium, conformance, pilot, cs-md-only
Description: Scoped handoff of pilot-spec implementation review and static checks.
---

# Luna pilot implementation handoff

This is a source-review handoff, not a behavioral result or conformance claim.
The current source boundary is only
`model/conformance-pilot/tests/shellspec/pilot_spec.sh`; `luna_commands` owns
its preservation, staging, and commit. No S5/S8 evaluator, runner, guard, or
ShellSpec behavior was invoked for this handoff.

## Chronology and corrections

The initial implementation handbacks were incomplete. Subsequent bounded
review corrected the following source issues: persistent evidence now requires
an existing `PILOT_RUN_DIR` parent and a fresh `pilot` child; flatfile/sqlite
paths no longer contain the erroneous `flatfile-/` or `sqlite-/` component;
expected diagnostics use real tab bytes; control snapshots include an
untouched `original` tree and retain both hash and raw recursive diffs; and
checked-echo replaces the seven consumed rows with exactly six checked facts,
while proving non-consumed and checked groups unchanged. Primary capture and
control setup paths received explicit failure propagation, and wrong-producer
preserves an equal row count.

These corrections are source changes only. The retained candidate-001 result
remains invalid: it recorded 7 examples/7 failures, including a mapper
unsupported-local-state defect and helpers declared after their `It` blocks
(`ops/CANDIDATE-001-RESULT.md`). The construction-red-001 record likewise
remains invalid; its two examples passed only because the intentional stub
failure was asserted (`ops/CONSTRUCTION-001-PRESERVATION.md`).

## Static evidence

Read-only syntax checks of the current pilot spec returned zero for `dash -n`,
`yash -n`, and `busybox sh -n`; ShellCheck with `-s sh` also returned zero.
These checks do not establish runtime behavior. No claim is made that every
prior working-tree byte or discarded draft is recoverable; preservation is
limited to retained records, Git history, scoped session editing records and
the current source visible to the sole Git writer.

The implementation-review corrections are also summarized in
`ops/LUNA-IMPLEMENTATION-CORRECTIONS.md`. Any durable source/evidence mapping,
including the current committed spec, must be verified and handled by
`luna_commands`; this agent did not stage or commit it.

## Additive preservation correction

The system clock read at review time was `2026-09-13T02:57:28+09:00`; the
front-matter time above is historical metadata and is not an execution
timestamp. Targeted Git history provides exact source snapshots for the pilot
spec at commits `ceaa2f7`, `3ee3ec0`, `fcd76ab`, `122d5f3`, and `4e1dd94`; the
current working-tree hash equals the `4e1dd94` blob. These recover committed
snapshots; the scoped session excerpt also preserves editing records, but does
not reconstruct uncommitted intermediate bytes. Candidate-001
is guard-valid with failed tests and invalid as GREEN, not invalid raw evidence.
The exact file SHA-256 sequence corresponding to those snapshots (oldest to
latest) is; the Git blob IDs are distinct SHA-1 values:
`bb71597ee9769bb955ceeba592974ca5e3b11e653c617f367ff1eadef5294cf2`,
`89cafa2fd79e5bd10d24dc06a470569adf9166a1fed7b53026cf5ce77f7854ac`,
`c5f2c0921a0538de8a1adfdcabb2ad454c52ddd1d6da80aa888060cbc2b03941`,
`693d42b81653d9845032aa0e8ee44801ce1e030953580239cf15360d8776750e`, and
`f88c769842cef7f67d7ec738db8d829194b088239e61a3e2c1642e08c2ccbcae`.

## Additive local-record check

On 2026-09-13, targeted read-only checks found no accessible local rollout or
session files for this pilot task under the known session locations, no scoped
patch/rollout record under `model/conformance-pilot/ops/`, and no applicable JJ
file history. Therefore the exact committed snapshots and hashes above are
the recoverable source origin; rejected intermediate patch bytes are not yet
reconstructed, despite the newly preserved scoped transcript excerpt. This is
a bounded preservation limitation, not a claim that all prior work was saved.
