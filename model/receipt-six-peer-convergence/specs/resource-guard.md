---
Type: SPEC
Updated: 2026-08-10T00:00:00+09:00
Status: active
Tags: licium, test, resource-guard, process-isolation, load, swap, psi
Description: E140–E147 test gatesをhost pressureより前に自主停止するresource guard contract。
---

# E140–E147 Resource Guard Contract

## Purpose

The guard protects the host from an experimental test harness. It does not establish production resource policy,
DoS resistance, or a Licium Core primitive. It never relies on the system OOM killer as its normal control path.

One command runs under a new session at `nice -n 15` and, when available, idle-class `ionice -c 3`. The guard owns
only that session. It does not signal unrelated processes.

The 72-case scheduler yields for a fixed two seconds after each complete case to reduce sustained host load. This
pacing does not enter round arithmetic, transfer order, quiescence, or any portable report.
The mixed-backend physical drain likewise yields for two seconds after each complete round. These yields are harness
safety controls, not Repository or Sync semantics.
A fixed 60-second cooldown separates the schedule and physical hot paths in each scenario so the host-global
one-minute load observation is not forced to accumulate across unrelated evidence components.
A fixed 60-second cooldown also separates the two fresh-root scenarios. It occurs after the first scenario is
complete and before the second scenario starts, and therefore cannot affect either scenario's state, portable
reports, schedule order, or byte-identity comparison.

## Start Gate and Observations

Before starting the command, the guard refuses execution when one-minute load or `MemAvailable` is already outside
the configured boundary. During execution it records, at a fixed interval:

- one-minute load scaled by 100;
- `MemAvailable` as a percentage of `MemTotal`;
- global swap-in plus swap-out page delta;
- memory and I/O `full avg10` PSI scaled by 100;
- processes in the owned session; and
- disk usage under the command's dedicated `TMPDIR`.

The default load ceiling is three quarters of the online CPU count, bounded to the range 2.00–6.00. A non-timeout pressure reason
must persist for three samples before termination. Timeout is immediate once exceeded.
An explicit operator-supplied `E140_GUARD_MAX_LOAD_X100` overrides the default ceiling without the default cap. Such a
run must retain all other observations and record the override with its evidence; it does not change the project default.

## Termination

On a sustained breach, the guard sends `TERM` only to processes in the owned session, waits up to five seconds, then
sends `KILL` only to remaining owned processes. It waits for the child, verifies that the session contains zero
processes, clears the dedicated command `TMPDIR`, and exits 75 with `E140_RESOURCE_GUARD_ABORTED` and a typed reason.

Preflight refusal exits 76 with `E140_GUARD_START_REFUSED`. A normal command preserves its own exit status after the
zero-process audit and dedicated `TMPDIR` cleanup. Metrics and the command log remain outside that cleaned directory.
No `MemoryMax`, cgroup OOM, global process killer, or automatic retry is used.

## Gate Tiers

```text
quick
    pinned dev-sh profile, static checks, small relations, yash／dash／BusyBox ShellSpec, negative self-test

behavior
    quick plus the new E140–E147 two-fresh-root behavioral suite

regressions
    behavior plus each prior behavioral verify.sh exactly once
```

`verify-all.sh` and the compatibility `run-long.sh` enter the guarded, de-duplicated regression tier. Prior
`verify-all.sh` scripts are not nested. Behavior and regression tiers require explicit invocation and are not part of
the lightweight guard self-test.

The behavior tier allows 1,200 seconds because its two scenarios contain three fixed 60-second cooldown boundaries;
the regression tier retains its separate 1,800-second bound. Timeout remains an immediate abort and does not disable
any pressure observation.

## Claim Boundary

The guard observes host-global pressure and may conservatively abort because of unrelated load. Its thresholds are
test controls, not capacity recommendations. Passing means only that the selected finite gate completed without
crossing the configured observations; it does not prove absence of resource leaks or safe unbounded execution.

## References

- [E140–E147 Plan](../../PLAN-E140-E147.md)
- [E140–E147 Acceptance](../../ACCEPTANCE-E140-E147.md)
- [Executor Contract](executor.md)
