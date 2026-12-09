---
Type: EXPERIMENT-RESULT
Updated: 2026-12-02T08:49:00+09:00
Status: bounded-reproduction-observed
Tags: licium, p4, primary14, tlc, reproduction
Description: Fresh bounded TLC searches and corrected-observer readbacks for the fourteen fixed P4 cases.
---

# P4 fourteen case reproduction

The fourteen fixed P4 configurations reproduced their original finite-model
results. The normal search exhausted its queue. Eight healthy target-stop
cases reached their configured witnesses, and five seeded-defect cases reached
their configured violations. A separate corrected-observer call on each new
log matched its frozen case report.

This is a separate reproduction batch, not a dispatch through the W5 or W6
transport or an acceptance of either gate. It provides no Rust correspondence,
implementation proof, Version decision, or public release authority.

## Raw TLC searches

The [raw summary](runs/full14-20261202T0843JST-01/raw-summary.tsv) records the
actual exit, invariant binding, queue counts, reported depth, final trace
state, and historical comparison for each case.

| Cases | Raw exit | Finite-model finding |
| --- | ---: | --- |
| N | 0 | `P4Judge` finished with no error under `NormalSafety` and `NormalTerminalOutput`: 203,441 generated, 68,041 distinct, queue 0, depth 24. |
| Eight H cases | 12 each | `P4Candidate` reached each deliberately negated witness condition. A nonzero queue remained in every case. |
| Five M cases | 12 each | `P4Candidate` exposed four `DoneRequiresCompleteLocalResolve` violations at State 7 and the partial-arrival mutant witness at State 8. A nonzero queue remained in every case. |

Exit 12 for a healthy H configuration records target reachability, not a
failure of healthy behavior. The M observations apply to the seeded defects.
The thirteen H/M searches did not exhaust their state spaces. All fourteen
statistics matched the original primary records, and all thirteen H/M state
bodies matched byte-for-byte from `State 1` to before the final statistics.
Whole stdout includes new run metadata and is not expected to match.

The run took place on December 2, 08:43:31–08:46:28 JST. The [model closure](runs/full14-20261202T0843JST-01/source.sha256)
contains the copied and checked 14 configs and four modules. The [tool pins](runs/full14-20261202T0843JST-01/search-tools.sha256)
bind `tla2tools-1.7.4.jar` and the Temurin 17.0.20.1 runtime; both model copies
and tools passed pre- and post-run checks. N and the other cases ran in two
bounded lanes with one TLC worker and a unique metadir per case. The fixed
fingerprint setting was `-fp 0`, seed `1`; the JVM had a 512 MiB heap cap and
a 4 MiB thread stack. The separate process-group guard sampled memory and
disk use. No guard tripped and no process group remained at readback. The
highest sampled group RSS was 303,900 KiB; the highest scratch usage was
12,016 KiB. Every case retains its command, UTC interval, resource samples,
stdout, empty stderr, and exit status.

## Corrected observer readbacks

The [observer summary](runs/full14-20261202T0843JST-01/observer/corrected-observer-20261202T0846JST-01/summary.tsv)
records fourteen new invocations of the isolated corrected CLI, using the
fresh raw logs rather than saved W5 logs. The observer and recorder each
returned 0 for every case. Every record passed its seal check and post-run
binding check; all fourteen reports matched their frozen expected bytes.
N reported `N_COMPLETE / CONSISTENT`. Six H witnesses reported
`CONSISTENT`; the two duplicate witnesses reported `NO_TERMINAL`. The five
M witnesses reported `VIOLATED`. Observer acceptance of an M report says
the intended mutant violation was present, not that its behavior was safe.

The observer records bind the input logs and exits, actual argv, the reviewed
source and tool manifests, the comparator, and the matching reports. These
are case-specific readbacks; no additional observer controls or model
configurations were executed.

The [batch checksum manifest](full14-20261202T0843JST-01.sha256) covers all
866 files in the run directory and verified after acquisition. The three
local scripts also passed Bash syntax checks and ShellCheck.
