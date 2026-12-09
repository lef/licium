---
Type: EVIDENCE
Updated: 2026-09-13T03:35:00+09:00
Status: retained-audit
Tags: licium, conformance, pilot, cs-md-only
Description: Read-only audit of candidate-005 retained artifacts.
---

# Candidate-005 retained-result audit

This is a mechanical audit of retained files, not a rerun and not an
independent conformance acceptance. No mapper, checker, evaluator, runner,
guard, or ShellSpec behavior was invoked.

## Verified artifacts

The six retained primary records (`flatfile` and `sqlite`, each L/E/F) each
match the sorted union of the corresponding exact `expected/model` and
`expected/s5-profile` TSV files. Their retained mapper/checker statuses are
0; L/E continuity is 0 and F continuity is 1; mapper and checker stderr are
empty. The retained F continuity diagnostics are exact.

The five retained controls have status 1 and empty stdout, with exact
diagnoses: missing consumed observation, missing raw stderr, unmapped
same-ID input, wrong-producer `MODEL result.provenance`, and checked-echo
`MODEL input.consumed`. Their changed-path inventories identify only the
intended file. Retained recursive diffs record deletion/content changes;
checked-echo has six consumed rows exactly matching its checked projection and
its non-consumed rows compare equal.

Raw evidence is under `runs/candidate-005/`. The audit command outputs are
under `ops/final-audit/primary-cmp.stdout`, `controls.stdout`,
`primary-and-expected.stdout`, `source-check.stdout`, and
`evidence-check.stdout` (with corresponding stderr files). The recorded
174-entry evidence check has status 0; a fresh read-only `sha256sum -c` also
returned all listed files OK on 2026-09-13. This records verification time,
not the capture stage or execution timestamp of those files.

Source-before and source-after manifests compare equal, and the current
working-tree hashes satisfy the recorded source manifest. The six expected
files compare byte-for-byte between Git commits
`3b25f7444800b3215b9a9bf8dd6b8a7d35e5fd6a` and `4e1dd940`.

## Status caveats

The retained candidate-005 raw command reports `8 examples, 0 failures` and a
valid resource-guard disposition. This audit does not promote that report to
a broader model or implementation claim. Candidate-001 is better described
as “guard-valid, test-failed, and invalid as GREEN,” not invalid raw evidence.
The preservation record also documents that intermediate uncommitted source
bytes are not fully recoverable; no reconstruction is claimed here. The sole
Git writer, `luna_commands`, must verify and stage this note and the raw audit
files.

## Additive clock/history correction

The actual review clock was `2026-09-13T02:57:28+09:00`; the front-matter time
is not an execution timestamp. Targeted Git history contains exact pilot-spec
blobs at `ceaa2f7`, `3ee3ec0`, `fcd76ab`, `122d5f3`, and `4e1dd94`, with the
current source equal to the `4e1dd94` blob. Intermediate uncommitted bytes are
not reconstructed. Candidate-001 is guard-valid with failed tests and invalid
as GREEN, not invalid raw evidence.
