---
Type: SPEC
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, dev-sh, scenario, convergence, experiment
Description: six-peer partitionからfinal resolution／replayまでのdeterministic scenario contract。
---

# Six-Peer Scenario Contract

The scenario creates six isolated states, executes E74 through E80 in order,
and writes one normalized report per experiment. A caller supplies the output
workspace. Repeating the scenario in a fresh workspace yields identical
reports.

## References

- [Plan](../../PLAN-E74-E80.md)
- [Acceptance](../../ACCEPTANCE-E74-E80.md)
