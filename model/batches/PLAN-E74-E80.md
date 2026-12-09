---
Type: PLAN
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, distributed, conflict, convergence, dev-sh
Description: six heterogeneous peersでConflict生成、同期、競合resolution、quiescent convergenceを検証する計画。
---

# E74–E80 Six-Peer Conflict Convergence Plan

## Goal

SQLite三peerとflat-file／POSIX三peerを意図的にpartitionし、Conflictをできるだけ
生成した後、Object交換、Definition-relative evaluation、競合resolution、再起動、
historical replayがどこまで収束できるかを検証する。

これはnetwork protocol、consensus、CRDT、production multi-masterの実装ではない。
file-based deterministic schedulerで、将来の同期protocolが満たすべき意味論を
先に露出する。

## Convergence Levels

実験は次を別々に観測する。

```text
Object convergence
HeadSet convergence
Definition-relative Conflict convergence
Resolution-view convergence
Historical replay after resolution
```

異なるTrust／Definition／source pinsに同じ結果を要求しない。同じaccepted object
closure、HeadSet、Definition pinsを持つpeerだけが同じderived resultを返す。

## Topology

```text
SQLite:             A B C
flat-file / POSIX:  D E F

partition 1: A D
partition 2: B E
partition 3: C F
```

各peerは共通Root `r0`から独立Rootを作る。partition内同期、ring同期、重複、逆順、
遅延、再送を経て、最終的に同じObject closureを受信する。

## Conflict Fixtures

- base grantとsame-lineage targeted retraction;
- retract後のsame-lineage grant;
- 同じexternal login valueを異なるEntityへbinding;
- conflictしない独立attribute;
- 同じSource Headsをcompatibleと判定するDefinition;
- unknown targetとincomplete Rootのdiagnostic;
- 同じConflictを各peerが独立materializeするObservation;
- left／rightの競合resolution;
- 同じparentsを持つ独立join resolution;
- join resolution同士のsecond-order Conflict;
- 全joinを観測したfinal resolution。

## Experiments

### E74 — Heterogeneous Partition Bootstrap

六peerを別physical stateとして作り、三partition内だけで同期する。各pairは二Headsを
保持し、backend差がlogical outputへ漏れないことを観測する。

### E75 — Faulted Delivery and Object Convergence

ring配送へduplicate、reverse order、delay、retryを加える。exact replayがstateを
変えず、same ID／different payloadを拒否し、最終inventoryとsource HeadSetが一致する
ことを観測する。

### E76 — Definition-Relative Conflict Convergence

同じ六Headsをstrict、unique、compatible Definitionsで評価する。全peerが同じpinsで
同じnormalized Resultを返し、concurrencyだけを無条件Conflictにしない。

### E77 — Conflict Observation Identity

各peerが二つのsemantic Conflictsを独立にmaterializeする。十二persisted Result IDsを
保持しつつ、二つのsemantic Conflict groupsとして再導出できるか比較する。

### E78 — Concurrent Resolution Conflict

partitionごとにleft／right resolutionを作る。六resolution Objectsを失わず交換し、
異なるchoiceをDefinition-relativeなresolution Conflictとして返す。

### E79 — Resolution Convergence Candidates

全initial resolutionsをparentsとするjoinを六peerが独立生成する。opaque Object、
deterministic content identity、semantic equivalence、coordinated publisherの四候補を
同じtraceで比較し、どれも暗黙採用しない。

### E80 — Final Resolution, Restart, and Replay

全joinをparentとするfinal resolutionを配送する。quiescenceとfair delivery後に
current resolution viewが一つへ収束し、再起動後も同じ結果を返し、source Conflictと
intermediate resolution Conflictをhistorical pinsから再生できることを観測する。

## Dev-sh Boundary

実装は固定された
[Licium Dev-sh Development Profile](../.contextus/project/DEV-SH-PROFILE.md)を使う。
plumbing、backend、scheduler、scenario、reportを分離し、Tier 3 state-changing scripts
はSPEC、state effects、idempotencyを宣言する。AcceptanceとRED evidenceを実装より
先にcommitする。

## Non-conclusions

- real sockets、wire framing、gRPC／REST;
- leader election、Raft、Paxos、Byzantine tolerance;
- unbounded livenessまたはwriteが止まらない系の収束;
- canonical bytes、hash algorithm、cryptographic object identity;
- production performance、durability、security;
- Rust APIまたはSpanner conformance。

## References

- [Acceptance](ACCEPTANCE-E74-E80.md)
- [Distributed Attribute／Relation Repository](../docs/distributed-attribute-repository.ja.md)
- [Definition Graph E51R](../docs/definition-graph-e51r.ja.md)
- [Distributed Publication E41–E47](../docs/distributed-publication-view-experiments-e41-e47.ja.md)
