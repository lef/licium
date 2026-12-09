---
Type: PLAN
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, sync, multi-writer, filesystem, convergence
Description: filesystem上でSyncのinventory-cut、resume、continuous-write prefix convergence、receipt境界を検証する計画。
---

# E81–E87 Filesystem Sync Contract Plan

## Goal

E74–E80が仮定したObject配送を、一方向anti-entropy sessionとして定義する。Syncは
明示的なsender／receiver inventory cutsからmissing immutable Objectsを交換する。
Publication、Attestation、Rootを特別扱いせず、Trust acceptance、HeadSet、Identity
evaluationは同期後の別評価に残す。

連続write下では瞬間的global equalityを要求しない。各round開始時に全sender cutsを
固定し、各Objectがfairな反復Syncにより有限round後に全peerへ届くprefix convergenceを
観測する。

## Experiments

### E81 — Inventory Cut and Delta

cut後のwriteを現在sessionへ混入させず、次cutのdeltaへ入れる。manifestはObject ID、
POSIX `cksum`、byte countを持つが、checksumをcanonical identityにしない。

### E82 — Incremental Transfer, Interruption, and Resume

session全体のatomic transactionを要求せず、一Objectずつ冪等に受理する。中断、process
restart、再送後にaccepted prefixを失わずcompleteへ進める。

### E83 — Bidirectional Multi-Writer Sync

双方が独立writeした後、二つの一方向sessionsを異なる順で実行する。remote replacementを
行わず、両local writesを保持したunionへ収束する。

### E84 — Continuous-Write Prefix Convergence

六peerを有向ringに置き、12 epochsにわたり全peerが毎epoch一Factと一Rootを生成する。
各epochは全cutsを先に固定してから一hop配送する。Objectは五completed rounds以内に全六
peerへ届き、epoch 12でepoch 8以前のprefixが一致する。その後五drain roundsで全Objectsを
一致させる。

### E85 — Root／Publication Ordering and Non-Leakage

Root、members、Publication、Attestationを異なる順で配送する。incomplete Rootを
`unavailable`とし、stored Publicationをaccepted Headへ自動昇格しない。

### E86 — Logical Conflict and Object-Identity Failure

別Object IDsの競合Valuesは両方受理してDefinition-relative Conflictへ渡す。同じObject
ID／異なるbytesはwell-formed input domain違反として拒否し、canonical Orphanにしない。
session内で既に受理したvalid prefixは保持する。

### E87 — Receipt and Knowledge Boundary

receiptはfilesystem executorのsession artifactとする。`complete`はreceipt時点でmanifest
entriesがreceiverに存在したことだけを意味し、durability、Trust、Head acceptanceを
主張しない。restart後に同じnormalized receiptを得る。

## Tool and Layer Boundary

filesystem、SQLite、POSIX sh、sed、awk、`cksum`だけを使う。thread、socket、Python、
Perl、Rust、gRPC、RESTは使わない。peerとinputはtransport／deployment層でadmission済みと
仮定し、malicious peer、DoS、quota、rate limiting、authentication、Trust negotiationを
対象外とする。

## Non-conclusions

- infinite executionの形式証明、unfair scheduler、network liveness;
- consensus、leader election、global current、wire protocol;
- canonical encoding、cryptographic identity、signature verification;
- DoS resistance、resource admission、Byzantine behavior;
- Spanner、Rust、production durabilityまたはperformance。

## References

- [Acceptance](ACCEPTANCE-E81-E87.md)
- [E74–E80 Results](RESULTS-E74-E80.md)
- [Distributed Publication／View Results](RESULTS-E41-E47.md)
