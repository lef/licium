---
Type: RUN
Updated: 2026-09-13T02:05:04+09:00
Status: planned
Tags: licium, conformance, construction-red, evidence
Description: Source-reviewed single vertical construction RED over retained flatfile-E.
---

# Construction RED 002

Root approved this packet after Sol's v2 source review. The spec has one
vertical path: retained raw flatfile-E directory -> mapper stdout actual file
-> checker with split model/profile E expectations. It asserts checker status
success, exact local `MATCH` stdout and blank stderr. Current mapper stub emits
`INVALID<TAB>UNIMPLEMENTED` and exit 1, so the expected result is exactly one
failed ShellSpec example. This is construction RED only, not a Licium/S5
semantic finding.

## Exact one-shot command

Use a fresh output directory and run once:

```sh
sh model/receipt-six-peer-convergence/resource-guard.sh \
  model/conformance-pilot/runs/construction-red-002/guard \
  env S5_SHELLSPEC_RUN=model/conformance-pilot/runs/construction-red-002/shellspec \
  shellspec --shell sh --format documentation \
  model/conformance-pilot/tests/shellspec/construction_spec.sh
```

Capture complete stdout, stderr and exit status at
`runs/construction-red-002/{stdout,stderr,exit-status}`. Capture source
hashes before and after the run, guard logs/metrics, command log and remaining
owned-process evidence. Do not invoke S5 evaluator, S5 runner/assertor, or a
live backend. Do not retry on setup/path/syntax errors; those are INVALID
construction evidence, not RED.

## Bound source manifest

Expected/code inputs are bound to checkpoint `3b25f744` and current source
hashes:

- construction spec: `bfa213381c0dda85714c2e57d2d650c22a9df985610340f661a41ff15a82a006`
- each of three stubs: `67e62a5497cc0c120ff4d36fe733aee1b15113071f79817e056320184143fd56`
- MODEL: `eedbc65a82cf4420ac134b0528f7778d3fabf8f50534767c96add26da731ee56`
- MAPPING: `9144a9563ea5b4a1810057565d0e703c6989f485d41400b2fff68689e380969c`
- expected/model/E: `92c1b07b03a44c24838223531a30066f8ce9638b722500f008cbf8495e600e9f`
- expected/s5-profile/E: `454399e0833ff178f3dfdc6328c839598441f5c04ac3dc43bf25ebbd9b10bf09`
- input dictionary: `5e45b62a6c04ca627b1405c0c5d5293a1b9e9f19c35d29101ad28f4342aa37a3`
- selected evidence manifest: `34ad2132909ffdf40388ec2cf6362059d127a9fcada01f2a1bf1312853595fbc`
- S5 source manifest: `232d4ce100abe3f588084cc38b00d9fd6018a894854a0571078014ae0f096761`

The retained source directory is
`model/core-modeling-s5/runs/final-002/cases/dash/flatfile-early-head`.
The pinned dev-sh ShellSpec revision is
`f2d13f991885ef44e6b54e571e0842222251b111`; local ShellSpec reports
`0.29.0-dev`. The E140 guard parameters are unchanged: 120 seconds, load
2.00, MemAvailable 50%, 16 owned processes with sustained sampling, 16 MiB
TMPDIR, swap/PSI capture, no retry or ceiling increase.

Previous invalid attempt `runs/construction-red-001/` remains untouched and
must not be merged with this fresh run.
