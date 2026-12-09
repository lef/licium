# Alternate pilot-spec transcript boundary

Updated: 2026-09-13T06:36:12+09:00

Correction: the earlier `09:20+09:00` metadata was a guessed future time;
this update uses the captured clock value and preserves the earlier text in
Git history.

## Current audited boundary

The completed audit establishes seven reconstructed pilot-spec states, four
reconstructed outputs byte-equal to Git snapshots (`ceaa2f7`, `3ee3ec0`,
`122d5f3`, and `4e1dd94`), and one unresolved filesystem correspondence:
call06 (`call_5oc7ZPCrn8ndylmUruERvmdA`, outer timestamp
`2026-09-12T17:49:09.320Z`). Its complete raw payload is preserved in
`alternate-session-2026-09-12-pilot-source-inputs.txt`; the first unresolved
context hunk is:
`cmp -s "$RUN_DIR/primary/$primary_id-F-vs-E/stderr" "$RUN_DIR/expected-f-vs-e" || return 1`.
It is in the call06 payload and the isolated replay record. The payload's original tool result is `Script completed` / `{}`; that
completion record alone does not prove a filesystem mutation.

The audit searched both relevant dated session directories (`2026/09/12` and
`2026/09/13`), all JSONL records containing the exact pilot-spec path (including
non-`const patch` tool formats), Git reflog/history, and JJ operation history.
No additional call06 base/result record was found. This is a concrete
correspondence gap, not a claim that bytes were lost.

## Bounded source

The additional source-edit record is
`alternate-session-2026-09-12-pilot-source-inputs.txt`. It preserves the
complete `const patch = ...` input strings selected from
`$HOME/.codex/sessions/2026/09/12/rollout-2026-09-12T19-33-07-01a0952d-92ca-7951-ba8b-4dfe403b8083.jsonl`.
The selection required a `custom_tool_call`, `pilot_spec.sh`, and a source
path under `model/conformance-pilot/tests/shellspec/pilot_spec.sh`. The
archive is 16,450 bytes with SHA-256
`9c64351d789507226bb6cebb393f141c7e54c8436696f192a177cf6c071815a9`.

Eight selected calls contain direct-edit payloads for `pilot_spec.sh`; their timestamps are
17:20:07, 17:20:17, 17:27:08, 17:27:24, 17:27:36, 17:49:09, 17:51:13,
and 17:52:16 UTC. The corresponding tool results were `Script completed`
with `{}` for all eight. These completion records are not, by themselves,
proof of mutation for call06. Two later selected calls edited recovery evidence
(`raw-session-2026-09-12.txt`), not the pilot source; they are retained in the
same archive because their patch text explicitly references the source.

## Known snapshot correspondence

The repository's reflog and Git history provide these byte-authoritative
pilot snapshots (Git object IDs are SHA-1 blob IDs):

| Commit | Commit time (JST) | Blob | Message |
|---|---:|---|---|
| `ceaa2f7` | 02:20:29 | `122fd133d0a3417439cdd6c9a4b3ac7b2bc8cf97` | Add bounded pilot cases and strict observation checks |
| `3ee3ec0` | 02:27:42 | `f77ceb08492ba97fadf5ee6a7be7a21b3b56fe85` | Retain pilot observations and tighten shell controls |
| `fcd76ab` | 02:49:20 | `9534e9e2ce874668556b6ec9f39bb083661dd320` | Finalize bounded pilot control propagation |
| `122d5f3` | 02:51:20 | `ab2942ea0110f031b314ec66049156709d1133b0` | Correct retained pilot backend case paths |
| `4e1dd94` | 02:52:27 | `bbadc1c1e97373cc6d98d0ed26d6c8f17a70c1af` | Use exact retained pilot case directory names |

The alternate source edits fall in the same time windows as these commits,
but the JSONL does not itself record a Git commit boundary. Therefore the
payloads can be attributed to an ordered edit stream, while the table above
is the authoritative byte snapshot set. No claim is made that every working
tree between snapshots is represented.

## Historical recovery boundary (superseded by the current audited boundary above)

| Boundary | Evidence | Status |
|---|---|---|
| alternate source edits | complete payloads and completed tool results | historical classification; superseded by the isolated results below |
| `ceaa2f7` through `4e1dd94` | Git blobs, commit times, reflog | verified committed snapshots |
| exact payload-to-commit mapping | no commit ID emitted alongside each tool call | not established |
| edits outside selected sessions or between recorded calls | no bounded record selected for them | exact record remains missing; this is not proof of loss |

The earlier 21:38 session remains separately documented in
`RECOVERY-BOUNDARY.md`; its 20 payloads and isolated replay must not be
conflated with this alternate session. The alternate archive improves the
recorded edit coverage but does not prove complete historical reconstruction.

## Isolated application results

Verification command timestamp: `2026-09-13T06:36:12+09:00`. Each test used a
new directory under `/tmp/luna-alt-*`; repository files were not patch
targets. The first two payloads applied in order to an empty reconstruction
tree. The call01-only intermediate is also retained at
`replay-verified/empty-call01-only-pilot_spec.sh`; its SHA-256 is
`9c60f91ec3f88a9b7e8da79e3a730aa442aa57e8f7c2a24be9db2f4f14b7f82f` and its
Git blob SHA-1 is `11283c8155829a1bcfb6e214a6e74f38019ea46f`. The resulting
combined file is retained at
`replay-verified/empty-call01-02-pilot_spec.sh`; its SHA-256 is
`bb71597ee9769bb955ceeba592974ca5e3b11e653c617f367ff1eadef5294cf2`, and
its Git blob SHA-1 is `122fd133d0a3417439cdd6c9a4b3ac7b2bc8cf97`, exactly the
`ceaa2f7` blob.

The remaining source payloads were first tried independently against fresh
copies of all five known snapshots (`ceaa2f7`, `3ee3ec0`, `fcd76ab`, `122d5f3`,
`4e1dd94`). That independent check was insufficient for a sequential patch
stream: call 03 applies to `ceaa2f7`, and calls 04 and 05 apply only after the
preceding successful call. Call 06 still failed after call 05 and against all
five committed snapshots because its expected context was absent. These are
recorded application results, not inferred non-applications.

Two later payloads have exact known-base matches when tested independently:

| Input | Base | Result file | SHA-256 / Git blob SHA-1 | Status |
|---|---|---|---|---|
| call 07 | `fcd76ab` | `replay-verified/fcd76ab-plus-call07-pilot_spec.sh` | `693d42b81653d9845032aa0e8ee44801ce1e030953580239cf15360d8776750e` / `ab2942ea0110f031b314ec66049156709d1133b0` | applied; byte-equal to `122d5f3` |
| call 08 | `122d5f3` | `replay-verified/122d5f3-plus-call08-pilot_spec.sh` | `f88c769842cef7f67d7ec738db8d829194b088239e61a3e2c1642e08c2ccbcae` / `bbadc1c1e97373cc6d98d0ed26d6c8f17a70c1af` | applied; byte-equal to `4e1dd94` |

The payloads' outer JSONL timestamps identify transcript events; timestamps
embedded in tool text are not treated as independent chronology. Exact patch
bytes and byte-equal outputs are the stronger correspondence evidence.

The sequential reconstruction from the byte-equal `ceaa2f7` source retained
these additional revisions:

| Applied prefix | Retained file | SHA-256 / Git blob SHA-1 |
|---|---|---|
| call 03 | `replay-verified/ceaa-plus-call03-pilot_spec.sh` | `c1c7066cadf714d8b51b6f63528eccab4a6ea83c28401448f1720c9ca01a1a76` / `36e634502315558f4c87c95e94dd7a6e9e778784` |
| call 03→04 | `replay-verified/ceaa-plus-call04-pilot_spec.sh` | `b0d19e07f4495e8670a048654bbf652a734bfa2584c14bb2ac608aa4ffaa04a8` / `5e637ce88b3f7ba698cca0bb6bde8b402671a18a` |
| call 03→04→05 | `replay-verified/ceaa-plus-call05-pilot_spec.sh` | `89cafa2fd79e5bd10d24dc06a470569adf9166a1fed7b53026cf5ce77f7854ac` / `f77ceb08492ba97fadf5ee6a7be7a21b3b56fe85` |

The final row is byte-equal to the committed `3ee3ec0` snapshot. Call 06
cannot be applied to that reconstructed state or any of the five known
committed snapshots; its exact prerequisite intermediate context remains
unrecorded. This corrects the earlier independent-only classification while
preserving that prior statement in Git history.

The artifact set now contains seven reconstructed states: call01-only,
call01→02, call03, call03→04, call03→05, call07 on its known base, and call08
on its known base. Four outputs are byte-equal to Git snapshots
(`ceaa2f7`, `3ee3ec0`, `122d5f3`, `4e1dd94`); `fcd76ab` is a known base, not a
reconstructed output.
