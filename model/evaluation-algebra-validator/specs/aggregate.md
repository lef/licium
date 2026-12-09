---
Type: SPEC
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, evaluation-algebra, validator, shell, test
Description: E125–E139 aggregate verification contract, including exhaustive replay, mutation, freshness, and process-isolation gates.
---

# E125–E139 Aggregate Contract

`verify.sh` compares two fresh executions with frozen expected relations. `self-test.sh` requires
all EA1–EA15 mutations to be rejected by those oracles.

`run-adversarial.sh` evaluates E132–E138 into a caller-supplied fresh root. It rejects an existing root before write
with status 73 and `E132_E139_OUTPUT_NOT_FRESH`. `verify-adversarial.sh` compares frozen reports, two fresh replays, and
portable detail artifacts. `self-test-adversarial.sh` requires all EV1–EV20 mutations to reach their dedicated
detectors. `verify-adversarial-all.sh` runs static and behavioral gates in an owned session, waits for it, and requires
zero remaining processes with the recorded SID.

The adversarial contract remains bounded by the E132–E139 Acceptance document. It does not define a production
evaluator or stable public interface.

## References

- [E132–E139 Acceptance](../../ACCEPTANCE-E132-E139.md)
