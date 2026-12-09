---
Type: ACCEPTANCE
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, conflict, convergence, acceptance, tdd
Description: E74–E80の実装前に固定するexpected relationsとnegative identities。
---

# E74–E80 Acceptance Contract

## Authority and Ordering

本契約、expected TSV、TDD REDをpeer source、backend、scheduler、evaluator、runnerより
先にcommitする。GREENはfinite fixtureへの適合であり、distributed protocol採用、
production readiness、canonical identity採用を意味しない。

## Fixed Relations

expected filesは次の39 relationsを固定する。

| File | Relations |
| --- | ---: |
| `e74-partition-headsets.tsv` | 6 |
| `e75-final-inventory.tsv` | 6 |
| `e76-conflicts.tsv` | 3 |
| `e77-observation-groups.tsv` | 2 |
| `e78-resolution-conflict.tsv` | 3 |
| `e79-strategy-comparison.tsv` | 4 |
| `e80-final-replay.tsv` | 15 |
| Total | 39 |

## Semantic Requirements

1. A／B／CはSQLite、D／E／Fはflat-fileで、六つのphysical statesを共有しない。
2. partition同期後のHeadSetはpairごとの二Rootsである。
3. exact duplicate deliveryは全backendでidempotentである。
4. reverse／ring／delayed delivery後、全peerは18 source Objectsと六source Headsを持つ。
5. same object ID／different bytesを拒否し、bundleの他Objectも適用しない。
6. incomplete Rootはpartial resultを返さず`unavailable`となる。
7. unknown retraction targetはgrant／retract Conflictへ偽変換しない。
8. strict Definitionはsame-lineage grant／retract Conflictを返す。
9. unique Definitionはexternal login collisionを返す。
10. compatible Definitionは同じHeadsをConflictにしない。
11. 同じpinsでは六peerのnormalized outputsが一致する。
12. 二semantic Conflictsについて各六Observation IDsを保持する。
13. persisted Result identityをsemantic Conflict identityへcollapseしない。
14. initial resolution choicesはleft四、right二を保持しConflictを返す。
15. independent joinsはopaque Heads六、deterministic groups二、semantic groups二を返す。
16. coordinated候補だけは一Headを返すがcoordination requirementを明示する。
17. final resolution配送後は一resolution Headと`resolved-left`を返す。
18. restart後のinventoryとderived outputsはrestart前と一致する。
19. final stateからsource Conflict二件とintermediate resolution Conflictを再生できる。
20. Definition pinsが違うpeer結果をfalse non-convergenceとして数えない。

## Required Negative Identities

```text
E74_BACKEND_ALIAS
E75_DUPLICATE_CHANGED_STATE
E75_OBJECT_ID_COLLISION_ACCEPTED
E75_PARTIAL_BUNDLE_APPLIED
E75_DELIVERY_ORDER_CHANGED_RESULT
E76_INCOMPLETE_ROOT_PARTIAL_RESULT
E76_DANGLING_RETRACTION_CONFLICT
E76_CONCURRENCY_ALWAYS_CONFLICT
E76_AMBIENT_DEFINITION
E77_OBSERVATION_COLLAPSE
E77_SEMANTIC_GROUP_SPLIT
E78_RESOLUTION_LWW
E79_OPAQUE_FALSE_CONVERGENCE
E79_COORDINATION_HIDDEN
E80_HISTORY_LOST
E80_RESTART_DRIFT
```

## Execution Gate

- pinned dev-sh revision and ShellSpec revision validate;
- dev-sh project, syntax, ShellCheck, ShellSpec yash／dash／busybox gates pass;
- all 39 relations match exact expected TSV;
- all 16 negative identities are dynamically reached and rejected;
- two fresh complete runs produce identical normalized outputs;
- existing Protocol Integration Proof and SQLite backend conformance smoke gates remain GREEN.

## References

- [Plan](PLAN-E74-E80.md)
- [Dev-sh profile](../.contextus/project/DEV-SH-PROFILE.md)
