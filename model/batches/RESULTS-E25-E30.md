---
Type: RESULT
Updated: 2026-07-17T02:25:00+09:00
Status: active
Tags: licium, model, e25, e26, e27, e28, e29, e30, repository-kernel
Description: E25–E30 Repository Kernel experimentsの実測、限界、回帰をappend-onlyで保存する。
---

# E25–E30 Results

## Outcome

事前固定した24 relationsは、E30 diagnosticの初回REDを契約どおり訂正した後に全てgreenとなった。main runnerは154から178 evaluationsへ増えた。11 negative identitiesを6 outer scriptsがinner status 1と固有markerで検出した。

## Observations

- E25: bare tupleはstorage rows二件からsemantic一件へnormalizeできる一方、同値occurrences二件とtargeted retractを保持できた。全entryへ一律のoccurrence IDを要求しない。
- E26: diamond DAGのfull closureとrecursive delta resolutionは同じ四factsとactive `occ-b`を返した。first-parent-onlyは`occ-b`、one-level-onlyはancestor bare factを失った。
- E27: 異なるopaque Root handlesはstate difference 0でも別々のparent provenanceを保持できた。handle equalityとstate equalityのどちらか一方へのcollapseを別々に検出した。
- E28: same ID/same representation retry、same ID/different representation collision、different IDs/same semantic projectionを分離できた。LWWとsemantic storage collapseを検出した。
- E29: fixture-givenな二serializationsは各一回だけCurrentを遷移し、loser Rootsとresolved factsを保持した。これはconcurrency／CAS executionの証明ではない。
- E30: normalizedとpack-indirectionは同じlogical factsを返し、missing member caseはpartial rowsでなく0 semantic rowsとtyped diagnosticを返した。

## Design conclusion

実験はGit／jj型のphysical repositoryを要求しない。一方で、backendから独立した狭いRepository Kernel contract、すなわちopaque Root、typed Root inventory、immutable object put、Root ancestry、conditional Current publication、complete-or-unavailable resolutionを保つ価値を支持する。SQLite、Spanner、pack storageはこのcontractの異なるphysical implementationsになり得る。

canonical bytes、content-derived Root、Merkle structure、arbitrary DAG merge、transaction contention、leaderless replication、retention／GC、performanceは未決である。

## Regression snapshot

```text
main runner: 178 evaluations passed
legacy: 3 cases passed
standalone self-tests: 26 passed
new targeted suite: 6 passed
new negative identities: 11 detected
state-contract suite: 4 checks passed
E19-E24 distributed suite: 6 targeted + 8 negative identities passed
semantic rowid: absent
sh -n: clean
CS-MD: pending final gate
git diff --check: pending final gate
```

## Independent review

Fresh Opus final countersignは未実施。この行は削除せず、review結果を末尾へ追記する。

## Final review changes required — 2026-07-17T03:00:00+09:00

Fresh Opusは全実行結果とoracle precedenceを有効と判定したが、PLANが要求したper-E RED／GREEN／negative／REFACTOR commitsを単一`09457776`へまとめた記録逸脱により`FINAL_COUNTERSIGN_CHANGES_REQUIRED_E25_E30`とした。履歴を後から捏造せずTDDへ逸脱、commit IDs、唯一のE30 RED再現方法を追記した。E29初期Current、E30 evidence discharge、low findingsも訂正し、次にnarrow re-evaluationする。

## Final countersign accepted — 2026-07-17T03:20:00+09:00

同じOpus processがF-F1–F-F8を再評価し、全件resolved、全suite再現、adversarial mutationでE29 initial CurrentとE30 negative sharpeningが実効的であることを確認した。最終markerは`FINAL_COUNTERSIGN_ACCEPTED_E25_E30`。Exit Auditはsingle-commit deviationを保持し、段階別commitsが到達可能とは主張しない。

## References

- [Plan](PLAN-E25-E30.md)
- [Acceptance](ACCEPTANCE-E25-E30.md)
- [TDD Ledger](TDD-E25-E30.md)
- [Acceptance Review](reviews/e25-e30-acceptance-review.md)
- [Japanese design result](../docs/repository-kernel-experiments-e25-e30.ja.md)
- [English design result](../docs/repository-kernel-experiments-e25-e30.en.md)
