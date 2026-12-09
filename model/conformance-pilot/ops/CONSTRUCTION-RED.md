---
Type: RUN
Updated: 2026-09-13T01:57:10+09:00
Status: planned
Tags: licium, conformance, construction-red, continuity
Description: Predeclared bounded construction RED for the pilot mapper/checker stubs.
---

# Construction RED packet

This packet is a construction test only. The three new entrypoints are
intentional stubs returning `INVALID<TAB>UNIMPLEMENTED` with exit status 1.
That failure is not a Licium semantic finding and must not be described as a
S5 fault or a failed backend.

## Predeclared command and output

After this packet is committed, run exactly once in a fresh output directory:

```sh
sh model/receipt-six-peer-convergence/resource-guard.sh \
  model/conformance-pilot/runs/construction-red-001/guard \
  env S5_SHELLSPEC_RUN=model/conformance-pilot/runs/construction-red-001/shellspec \
  shellspec --shell sh --format documentation \
  model/conformance-pilot/tests/shellspec/construction_spec.sh
```

Retain command stdout/stderr, exit status, guard log/metrics, and source
before/after hashes under `runs/construction-red-001/`. Do not invoke S5's
evaluator, `run-case.sh`, `verify.sh`, `assert-case.sh`, or any live backend.
The corrected expected result is a nonzero ShellSpec status caused only by the
explicit stub response for the complete retained flatfile-E directory. The
first execution below is retained but is **not** a valid construction RED:
the initial spec mistakenly asserted the stub's failure, so ShellSpec reported
2 examples/0 failures and guard exit 0. The spec was corrected to expect the
normal success contract; no second execution has been performed.

## Input binding

The test source checkpoint is commit
`3b25f7444800b3215b9a9bf8dd6b8a7d35e5fd6a`. Relevant hashes at authoring:

- `MODEL.md`: `eedbc65a82cf4420ac134b0528f7778d3fabf8f50534767c96add26da731ee56`
- `MAPPING.md`: `9144a9563ea5b4a1810057565d0e703c6989f485d41400b2fff68689e380969c`
- expected model E: `92c1b07b03a44c24838223531a30066f8ce9638b722500f008cbf8495e600e9f`
- expected S5 profile E: `454399e0833ff178f3dfdc6328c839598441f5c04ac3dc43bf25ebbd9b10bf09`
- `data/input-dictionary.tsv`: `5e45b62a6c04ca627b1405c0c5d5293a1b9e9f19c35d29101ad28f4342aa37a3`
- `data/evidence.sha256`: `34ad2132909ffdf40388ec2cf6362059d127a9fcada01f2a1bf1312853595fbc`
- S5 `runs/final-002/source.sha256`: `232d4ce100abe3f588084cc38b00d9fd6018a894854a0571078014ae0f096761`

The retained flatfile-E case is
`model/core-modeling-s5/runs/final-002/cases/dash/flatfile-early-head`.
The mapper must later read only that selected raw observation and the finite
dictionary; the checker must receive the physically split model/profile
expectations. Neither stub reads expectations or raw data yet.

## First execution correction

Raw output is retained under
`runs/construction-red-001/{stdout,stderr,exit-status,guard/}`. It records
ShellSpec exit 0, two examples and zero failures, with
`E140_RESOURCE_GUARD_VALID` and `remaining=0`. This is a construction-spec
mistake, not a semantic result. `source-before.sha256` and
`source-after.sha256` preserve the bytes used and the post-run corrected spec;
they differ only because the spec expectation was corrected after this
invalidating run. A fresh corrected RED requires a separate authorized packet.

## Resource boundary

Use the unchanged E140 guard: 120 seconds, load limit 2.00, MemAvailable at
least 50%, 16 owned processes with sustained-breach sampling, dedicated 16 MiB
TMPDIR, swap/PSI capture, and no retry or ceiling increase. This run is a
single construction RED; no GREEN execution is authorized by this record.

## Additive byte-level correction

The retained `source-before.sha256` and `source-after.sha256` files compare
equal (`cmp` exit 0) and both bind the original bad-spec blob at `893a358…`,
not the later corrected spec. The run remains invalid because its two examples
reported zero failures while asserting the stub failure. The earlier claim
that the manifests differ is historical context only and is not supported by
the retained digest pair. See
[`CONSTRUCTION-001-PRESERVATION.md`](CONSTRUCTION-001-PRESERVATION.md) and
[`preservation-001/`](preservation-001/).
