---
Type: WORKLOG
Updated: 2026-07-16T02:25:00+09:00
Status: active
Tags: licium, model, experiment, e8, profile, version, replay
Description: E8 Profile identity/version replay fixtureの事前予測、実行結果、判断をappend-onlyで記録する。
---

# E8 Profile Version Replay Worklog

## Recording Rule

Predictionはevaluator初回実行前にPLANとAcceptanceから導出した。誤りは削除せずCorrectionを追記する。

## Pre-execution Prediction

- recorded v1: reachable=`middle,start,target`; selected=`target sensitive-value`。
- identity-only/latest(v2): reachable=`middle,start`; sensitive selection=empty。
- pinned label-only substitution: `profile/example v1`が二行で同一。
- content-aware substitution: baseline=`content-v1 Ref`、substituted=`content-v2 Literal`。
- diagnostics: conflict、missing、unknown-versionを別行で返す。
- parameters: p-middle reachable count=2、p-start=3。

Sort keysはreachable ID、pair、variant、request ID、parameter ID。Profileの正解result labelは入力しない。

## Execution Log

Not executed at the time of this entry.

## Execution — 2026-07-16T02:27:01+09:00

Command:

```sh
sh model/run-experiments.sh
sh model/self-test-e8-profile-replay.sh
```

Actual:

```text
8 E8 evaluations matched their pre-execution expected TSVs.
e8-negative-silent-fallback: inner status 1, fixed marker present.
self-test outer status 0.
```

Prediction comparison: recorded v1 reached `target` and selected `sensitive-value`; identity-only latest v2 did neither. The two substituted Profiles retained identical identity/version rows while content-aware rows differed. Missing, unknown-version, and content-conflict diagnostics remained distinct.

### Supported observations

- source snapshot alone plus a mutable Profile identity is insufficient for replay.
- pinning fixture identity/version reproduces v1, but identity/version labels cannot detect same-label content substitution.
- silent byte-rule fallback can change reachability and selection and is caught by the fixed negative control.
- start parameter changes reachability independently of Profile version.

### Unsupported conclusions

- Profile identity/version/content is not accepted as Core or result schema.
- content IDs do not establish canonical Profile encoding, signing, registry, trust, or distribution semantics.

Terminal worklog state: `archived` in body. The original `Status: active` frontmatter is retained under append-only recording.

## References

- [E6–E9 Plan](../PLAN-E6-E9.md)
- [E6–E9 Acceptance Contract](../ACCEPTANCE-E6-E9.md)
- [Independent expected-output review](../reviews/e6-e9-expected-output-review.md)
