---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, scheduler, sync, trace
Description: deterministic hostile scheduler command contract for E88–E94.
---

# Scheduler Command

`scheduler.sh TRACE WORK` executes tab-separated operations in order. Paths in `WRITE` are
fixture basenames. `LINK` controls directed edges. `PLAN` fixes sender and receiver cuts.
`DELIVER` applies an exact session prefix. `DRAIN N` creates fresh sessions on every active
edge for N rounds. `CRASH NAME` exits with status 88 after recording the named stable boundary;
a caller may then invoke a new trace containing `RESTART` against the same work directory.

Unknown operations, peers, sessions, fixtures, limits, orders, and link states fail before
Repository mutation. Trace stdout is normalized and excludes physical paths.
