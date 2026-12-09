---
Type: WORKLOG
Updated: 2026-07-16T02:25:00+09:00
Status: active
Tags: licium, model, experiment, e6, retraction, operation
Description: E6 independent assertion/retraction fixtureの事前予測、実行結果、判断をappend-onlyで記録する。
---

# E6 Independent Retraction Worklog

## Recording Rule

Predictionはevaluator初回実行前にPLANとAcceptance Correction 1から導出した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- cross-source pair-wide model: op-3後はpair全体が消え、outputはempty。
- cross-source operation-target model: op-2だけactiveで、Viewは`x y`。
- op-4後: active assertionはなくViewはempty。
- same-source count-onlyとoperation-target: ともにactive countは`x y source-a 1`。
- count-only occurrence relation: assertion identityを保持しないためempty。
- operation-target occurrence relation: `assert-2`。
- invalid requests: missing=`target-not-found`、double/duplicate=`already-retracted`、pair-only=`target-required`。

Sort keysはpair=`id,value`、occurrence=`op_id`、diagnostic=`request_id`。count-only fixtureにはassertion order、timestamp、identityを置かない。

## Execution Log

Not executed at the time of this entry.

## Execution — 2026-07-16T02:27:01+09:00

Command:

```sh
sh model/run-experiments.sh
sh model/self-test-e6-independent-retraction.sh
```

Actual:

```text
9 E6 evaluations matched their pre-execution expected TSVs.
e6-negative-pair-wide: inner status 1, fixed mismatch marker present.
self-test outer status 0.
```

Prediction comparison: all E6 predictions matched. In particular, the corrected two-relation observation held: count-only and operation-target both returned active count `1`; only operation-target returned `assert-2` in the occurrence relation. The superseded `2 -> 0` output was not implemented.

### Supported observations

- pair-wide removal cannot preserve source-b's equal pair after source-a retracts.
- a source count preserves View membership after one same-source retract but cannot derive the surviving assertion identity.
- an explicit target relation can derive `assert-2` as active.
- the supplied invalid requests can be surfaced as separate diagnostics.

### Unsupported conclusions

- operation identity, assertion identity, or the diagnostic vocabulary is not accepted as Core.
- the fixture does not decide Set, Bag, multiplicity, invalid-target policy, retention, physical deletion, or GC.

Terminal worklog state: `archived` in body. The original `Status: active` frontmatter is retained under append-only recording.

## References

- [E6–E9 Plan](../PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [Independent expected-output review](../reviews/e6-e9-expected-output-review.md)
