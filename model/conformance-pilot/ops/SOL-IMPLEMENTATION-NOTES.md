---
Type: NOTE
Updated: 2026-09-13T01:48:32+09:00
Status: active
Tags: licium, conformance, implementation, sol, tdd, evidence
Description: Sol-owned implementation boundary and staged construction evidence requirements for the retained-observation pilot.
---

# Sol implementation notes

## Role adjustment and source boundary

After the accepted MODEL/MAPPING/EXPECTED checkpoint, implementation and test
design ownership for `bin/`, `lib/` and `tests/shellspec/` moved to Sol because
the remaining work determines observation validity, partition comparison and
fault activation. Astra will independently review Sol's source. Sol must not
describe a later self-check as independent review. Luna continues to own the
bounded commands, raw evidence and commits.

The historical construction attempts remain in Git. Commit `893a358` retained
and invalidated a spec that asserted the stub's failure and therefore produced
a false construction GREEN. Commit `9fd688d` corrected that assertion but its
spec still used the wrong retained-case path and passed the case directory to
the checker as if it were a mapped record. Source checkpoint `3b25f744` precedes
this correction. These are construction-history defects, not Licium semantic
REDs.

## Genuine vertical construction source

`tests/shellspec/construction_spec.sh` now defines one normal E path:

1. read the actual retained flatfile early-head directory at the sibling
   `core-modeling-s5` path;
2. send that raw case directory only to `map-observation.sh`;
3. capture mapper stdout in a private actual-record file; and
4. pass explicit `expected/model/E.tsv`,
   `expected/s5-profile/E.tsv`, and that actual file to
   `check-observation.sh`.

The example expects semantic construction success; it does not expect or bless
`UNIMPLEMENTED`. With current stubs the mapper stops the vertical path with
`INVALID UNIMPLEMENTED`, so the ShellSpec example must fail. The checker is
reached only after mapper success. This is one construction RED boundary, not
two independent tests and not a behavioral defect in the retained S5 evidence.

For this local CLI, successful full-union comparison prints exactly `MATCH` on
stdout and nothing on stderr. ShellSpec asserts both in addition to exit status
zero. `MATCH` is checker status presentation, not model data, a portable Core
Result or another expected relation. Raw capture retains the terminating LF;
ShellSpec's string matcher may omit it only in its displayed comparison.

No expected file, dictionary, retained artifact, accepted MODEL/MAPPING or old
construction evidence was changed. No behavioral test was run by Sol.

## Required construction-red-002 packet

Luna owns execution and raw capture after root accepts this source handoff.
Use a fresh `construction-red-002` output path; never overwrite or reinterpret
the prior construction packets. Before execution, bind at least:

- the three unchanged stubs and this construction spec;
- MODEL, MAPPING and both E expected partitions;
- the finite dictionary and case table;
- the selected retained E raw inputs or their exact preparation manifest and
  byte-bound source identity; and
- the command/guard source and current task source used for the run.

The packet must record the exact command, source manifest, fresh output path,
raw stdout/stderr/status, guard/resources, worktree/source identity and remaining
owned processes. Hashes bind bytes only. Do not read or hash user-owned Codex
 configuration content.

Expected evidence is one ShellSpec example failing because the mapper stub
returns the exact construction absence. The spec itself still expects success.
A wrong path, missing retained input, syntax/setup failure, checker receiving a
directory, or an assertion that expects the stub is INVALID construction
evidence, not `construction-red-002`. Retain such an attempt and correct it only
in a new source/evidence step.

Call a valid capture `CONSTRUCTION RED CAPTURED`, never PASS, semantic RED,
mapper rejection success or S5 failure. It authorizes no automatic GREEN work.
Root must confirm the exact RED packet before Sol replaces the stubs.

## Next gated stage, not yet authorized

After root confirms construction-red-002, Sol may implement only the accepted
bounded mapper, full-union observation checker, continuity checker and the
six-case/five-control ShellSpec design. Luna will still execute and retain raw
results. No whole framework, live S5/S8 run, expected change, public Core/API,
Rust/TLC work, backend certification or formal proof enters that stage.
