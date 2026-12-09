---
Type: REPORT
Updated: 2026-12-02T14:16:41+09:00
Status: private-reader-evidence
Tags: licium, first-reader, reproduction, evidence
Description: Retained first-reader capsules and result summary; not a release decision.
---

# First-reader retained evidence

This directory retains the actual first-reader capsule records and selected
results. The reader artifact was
`licium-pre-rust-89-candidate.tar.gz`, SHA-256
`b4c3f4d741ed5ccc60b69e4be1c708ece6020feec57ed6879708dfba2adbded5`.
All 15 invocation capsules are retained under `commands/`, including the
initial failed bubblewrap bind/mount attempt. Each preserves exact command,
network mode, artifact hash, UTC start/end, exit code, stdout, and stderr.
`MANIFEST.sha256` and the per-lane `receipt.sha256` files hash the retained
files. No toolchain, OS image, TLC state directory, TLAPS cache, or session
home is included.

## Primary readback and TLC

The saved-record readback completed at 2026-12-02 05:06:35 UTC, exit 0. Its
exact capsule command is `commands/call.rte3ZLod/command`; the result files
are in `readback/`. The output distinguishes the healthy D/E records from
borrowed-u-e and rejects the controlled malformed record.

The primary fresh TLC result is from the exact command in
`commands/call.TCxyFJn2/command`, running at 2026-12-02 05:06:49–05:11:41
UTC (4m52s), exit 0. It ran provisioning and the pinned 14-case batch, then
compared the three H-complete-pair/M-global-D excerpts with the packaged
readback inputs. The 14 rows comprise 8 H, 5 M, and 1 N case. All 13 H/M
target-stop cases returned TLC status 12 with nonempty queues; N returned 0
with queue 0. Totals across the cases: 451,096 generated states, 154,016
distinct states. The bounded target-stop cases are witnesses, not exhaustive
searches.

An independent duplicate TLC batch is separately retained in
`../comparison/duplicate-tlc/`. Its exact capsule command and timing are in
`commands/call.lCZef1G0/command` and the matching capsule record: 2026-12-02
05:07:39–05:12:35 UTC (4m56s), exit 0. It has the same 14 case counts,
state totals, and byte-identical `results.tsv` SHA-256
`56c66fbd9baf5452d04c94d84c4efa897a806f7a742e9e755595524dcb66b916`.
This duplicate is not merged into the primary first-reader run.

## TLAPS first-reader attempt and separate serial operator run

The first-reader proof setup and sequential run command are preserved in
`commands/call.OYqbJ3AE/command`, 2026-12-02 05:09:21–05:10:56 UTC
(1m35s), exit 10. The prerequisite `P4LocalSuccess` completed with 218
generated / 217 proved, exit 0 (05:09:26–05:10:26 UTC). `P4Agreement`
generated 111 obligations, proved 110, then exited 10 at 05:10:56 UTC;
the raw stderr is retained at `tlaps/P4Agreement/stderr`. No later module
was run in this first-reader proof lane. This remains a partial proof result.

A distinct serial operator run is retained in
`../comparison/serial-tlaps/`. Its outer command is
`commands/call.mCtq33OZ/command`, 2026-12-02 05:12:39–05:14:32 UTC
(1m53s), exit 0. It reused the already provisioned proof tool and ran all
four targets serially, strict, one worker, no fingerprint reuse, and a
120-second per-target cap:

| Target | Generated / proved | Exit | UTC interval |
|---|---:|---:|---|
| P4LocalSuccess | 218 / 217 | 0 | 05:12:40–05:13:36 |
| P4Agreement | 111 / 111 | 0 | 05:13:36–05:13:54 |
| P4IndependentHistories | 46 / 46 | 0 | 05:13:54–05:14:15 |
| P4EffectiveCut | 43 / 43 | 0 | 05:14:15–05:14:32 |

The individual exact command, start/end, exit and output for each target are
under the corresponding `serial-tlaps/P4*/` directory. This is a separate
operator replay, not the first-reader result and not grounds to rewrite its
retained `P4Agreement` failure.

## Initial environment failure and integrity checks

The initial isolated `pwd` attempt (`commands/call.eGihJ7pI/`) exited 1 at
05:05:37 UTC. Bubblewrap stderr records `Can't create file at
/candidate.tar.gz: Read-only file system`. The failure is preserved rather
than omitted from the reader history.

The retained top-level manifest and all five lane receipts were checked
against their files. The primary and duplicate TLC result tables compare
byte-for-byte. Per-case TLC stdout/stderr are gzip-retained alongside all 14
case exit statuses; no solver state trees were copied.
