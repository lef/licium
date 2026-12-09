---
Type: WORKLOG
Updated: 2026-07-17T13:51:02+09:00
Status: active
Tags: licium, model, e46, executor, sqlite, local, peer, tdd
Description: E46 Local同期合成とPeer段階交換のfixed-trace semantic equivalence TDD記録。
---

# E46 Executor Equivalence Worklog

## RED

Local／Peer runner不在を固有markerとstatus 1で確認した。

## GREEN

Local DBは`r1`、`r2`、untrusted `rx`、merge `r3`を一fileへ順次適用する。Peer pathはA/B別filesで`r1/r2`を作り、SQL export/import、untrusted proposal交換、`r3`交換を別stepsとして行う。

両Executorはmulti-Head時とmerge後のHeadSetをsnapshot tablesへmaterializeする。final comparisonは固定zero rowsをSELECTせず、attached Local／Peer DBのaccepted Publications、HeadSet、intermediate Heads、Published result、stored objects、trust diagnostics、Root Viewsを双方向`EXCEPT`してdifference countを導出する。

これはfixed finite traceのconformanceであり、async liveness、network retry、thread safety、lock freedom、任意Backend equivalenceを証明しない。

## Negative Control

Local pathだけ`stored Publication = accepted Publication`とするmutationを置いた。untrusted `px/rx`がnon-vacuous inputなので、correct Peer pathとの差が五relationsへ現れる。authorized-only traceでは成立しなかったため、Acceptance self-reviewで追加したinputが実際に判定力を持った。

## REFACTOR

E46をshared suiteへ接続した。Local／Peer temporary databasesは各positive／negative runで独立に再作成される。

## Post-REFACTOR Audit Strengthening

final comparisonのstored-object measureへRootParent、RootMember、Attestationのsymmetric differenceを追加した。初版measureは三relationsを見落としていた。observable expectedは0のままだが、Local／Peer layoutの一部が欠けてもfalse greenになりにくくなった。

final `published-result`もHead handleだけでなく、final HeadとState Viewをjoinした`root,id,value`のsymmetric differenceへ補強した。
