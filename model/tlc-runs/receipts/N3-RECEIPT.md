# N3 verification receipt — 2026-12-05

State: normal-complete. The exact unrestricted N3 configuration completed
from its verified checkpoint, with no safety, terminal-output, or deadlock
error reported by TLC.

- Historical E5: exit 124, no completion; no committed checkpoint in its
  remaining state directory. Historical artifacts are unchanged.
- Harness qualification: Bash syntax and ShellCheck passed. Independent
  post-cleanup smoke readback checked original stdout/stderr and exit for
  success (0), failure (23) and controlled interruption (137), including
  each file's SHA-256 and stream modes 0600.
- Unrestricted run: `n3-20261205T132459Z-60153`, user service
  `licium-n3-20261205T132459Z-60153.service`, launched 13:24:59 UTC with
  `RuntimeMaxUSec=infinity`. Raw evidence is not tracked; private capture
  path: `~/.local/state/licium-n3-recovery/n3-20261205T132459Z-60153`.
- Preflight: quiet gate and disk reserve checked; actual one-CPU cgroup,
  640 MiB high / 768 MiB max, no swap, 64 tasks. All 8 input pins and 110
  tool pins verified.
- First process entered exact N3 search at 13:25:33 UTC. The pinned 1.7.4
  jar displays `TLC2 Version 2.19 of 08 August 2024 (rev: 5a47802)`.
- TLC reported `Checkpointing completed at (2026-12-05 13:26:36)`.
  The harness subsequently interrupted that process group (raw exit 137).
  Independent readback verified its stream manifest and all 11 preserved
  state files, including four `.chkpt` components. SHA-256 manifest digests:
  checkpoint `1356f39f786d27a35dfbdbb334c1c8180ccb643f119ebbab514a9ea0e0b83ac9`;
  pilot capture `36defd01ecd6cee9cbcfd96ec016fe81e3387ccdba46c095098d90f8fb9fe0f5`.
- The verified copy was supplied to the second TLC invocation. It reported
  `Recovery completed. 70757 states examined. 27342 states on queue.` and then
  advanced to 71,081 distinct states at depth 12 (13:26:45 UTC). The recovered
  totals describe the committed checkpoint, not the slightly later progress
  line preceding the pilot interruption. TLC's generated-state counter after
  recovery is not the pilot's running generated-state total.
- TLC completed at 13:36:54 UTC: resume exit 0, harness exit 0, no-error
  completion banner, 1,491,271 states generated in the reported resume
  counter, 382,509 distinct states, zero states left on queue, and complete
  graph depth 23. TLC reported fingerprint collision estimates of
  `2.3E-8` (calculated) and `2.3E-9` (based on actual fingerprints).
  TLC reported 10 min 15 s after restart; harness measured 68 s for the
  interrupted pilot and 618 s for the resumed stage.
- The separate `read-result.sh` process verified all input, raw capture and
  checkpoint hashes; the interruption and recovery markers; the terminal
  result and resource checks. Resume stderr is empty. The resume stdout
  SHA-256 is `1c4aae170f73d10bf2acd660203248377007d5a069903c07a521f49ba2a25e13`;
  resume capture manifest SHA-256 is
  `c38cd858b0c91c3832306710e9dabb98e26535cb3a79987cc02cc35d6e4fc3c2`.
- Cgroup peak was 671,174,656 bytes. Final `memory.events`: high=4, max=0,
  oom=0, oom_kill=0, oom_group_kill=0; swap current=0. The high-water mark
  caused throttling, not OOM termination.

The finite run covers the exact pinned three-peer/one-slot N3 configuration.
Its result does not imply an arbitrary-peer theorem or substitute for a
separate witness trace and semantic readback.
