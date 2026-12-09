---
Type: RESULT
Updated: 2026-08-09T00:00+09:00
Status: confirmed
Tags: licium, model, sync, multi-writer, filesystem, convergence
Description: E81–E87がinventory-cut Sync、resume、continuous-write prefix convergence、receipt境界について示した結果。
---

# E81–E87 Filesystem Sync Contract Results

## Verdict

```text
physical peer states:     6
active-write epochs:      12
drain rounds:             5
accepted relations:       32
negative identities:      14
fresh schedules:          normal / reverse identical
```

有限filesystem fixtureとfair directed-ring scheduleにおいて、Syncを明示的inventory cuts間の
exact-byte set difference、checksum-aware transport、incremental acceptance、normalized receiptとして実行できた。
全peerが毎epoch writeを続けても、各Objectは五completed rounds以内に全peerへ届いた。

## Observations

### Cut is the consistency boundary

sender cut後のObjectsは現在manifestへ混入せず、次cutのdeltaへ入った。delta判定は
same Object IDのactual row bytesを比較する。manifestのPOSIX `cksum`／byte countは
transport payload validationに使うが、Object identityには使っていない。synthetic cutsで
checksumとbyte countを同じにしても、different bytesをdeltaとして検出した。

### Sessions are incremental, not giant transactions

transferはordered Objectsを一件ずつ検証し、identity failureより前のvalid prefixだけを
backend chunkとして受理した。中断時に受理済み一Objectを保持し、次のObjectが別経路で
先着した後も、restart／reverse resumeで残りを冪等に受理した。同sessionの再実行は
Object数を増やさなかった。

双方向sessionsはA／B双方のlocal Objectを保持し、A-first／B-firstの両方で同じunionを
返した。remote stateによるlocal replacementはない。

### Continuous writes converge by prefix

六peerは各12 epochsで一Factと一Root、合計144 generated Objectsを書いた。各roundは全cutsを
配送前に固定したため、Objectは一roundに一hopだけ進む。

active epoch 5–12とdrain 1–4の各観測点で、各Object cohortが生成から五completed
rounds以内に六peerすべてへ到達したことを直接比較した。epoch 12終了時、epoch 8以前の
96 generated Objectsが全peerで一致した。新しいepochsは合法的に
部分伝播中であり、瞬間的global latest equalityは要求していない。五no-write drain rounds後、
base二Objectsを含む146 Objectsが全peerで一致した。

### Sync does not accept Heads

Root、Publication、AttestationをRoot-first順で配送すると、member欠落中のRoot evaluationは
`SYNC_ROOT_UNAVAILABLE`で失敗し、View stdoutは空だった。closure完成後はselected memberだけを
Viewに返したが、Syncはstored
Publicationをaccepted Headへ昇格しなかった。Trust／HeadSet意味論は既存E41–E47の別評価に
残る。

### Two collision layers remain distinct

別Object IDsで同じ`alice/role`へ`admin`／`revoked`を持つObjectsは両方受理された。explicit
`unique-role` DefinitionとRoot pinsは二distinct valuesからlogical Conflictを導いた。

同じObject ID／異なるbytesはwell-formed Object identity違反として拒否され、receiverの
local bytesを置換しなかった。同sessionの先行valid chunkは残った。invalid variantを
canonical Orphanとして保存していない。

### Receipt is a narrow observation

receiptの`complete`はmanifest二entriesがreceipt時点でreceiverに存在したことだけを示す。
retention、future availability、Trust、Head acceptanceはunclaimedであり、receiptは
Repository Objectではなくfilesystem executor artifactである。

restart前後のnormalized receiptだけでなく、receiver Repositoryのexport bytes全体も一致した。
sessionはreceiver labelだけでなく、receiver inventory cutが参照したphysical peer pathへ
bindされた。別peer directoryへの誤適用はRepository変更前に`SYNC_RECEIVER_MISBIND`として
拒否された。

## Engineering Finding

初版は一ObjectごとにSQLite全体をreplaceし、一Object一`cksum` processとper-Object AWK
lookupを実行してO(n²)化した。transfer-call単位のchunk ingest、一cut一`cksum` process、
AWK set joinsへ変更し、意味論とexpected relationsを変えずに実行境界を現実的にした。

## Multi-master Interpretation

本実験は、Licium Repository層を中央masterなしのmulti-writer／multi-masterとして
構成できるという仮説を強く支持する。ただし、現時点の確認範囲はfinite fixtureの
Repository storage convergenceであり、multi-master IdP全体のproduction claimではない。

正常なRepository stateを`Object ID -> immutable bytes`の写像とする。共通IDのbytesが同じ
compatible statesについては、mergeはset unionであり、交換法則、結合法則、冪等律を
満たす。same ID／different bytesはmerge候補ではなく、compatible state domainの外側にある
well-formedness failureとして局所化した。logical Conflictは別IDsのObjectsとして保持する。

この性質が支持するのは次の境界である。

```text
multi-master Repository storage   strongly supported by finite evidence
multi-master Head publication     separately modeled; more validation needed
multi-master Identity authority   depends on explicit Trust Framework inputs
multi-master IdP service          not yet established
```

次の反例探索は、arbitrary topology、partition／rejoin、複数sessionsのinterleaving、crash
injection、partition中のindependent Publication、複数Headsを対象にする。Repository Object集合の
収束と、同じpinned inputsに対するIdentity Viewの収束は別々に判定する。

## Supported Boundary

- explicit inventory cutからreplayable missing setを作れる;
- incremental、interruptible、idempotentな一方向Syncを双方向へ合成できる;
- continuous-write中でもglobal latest equalityなしにolder prefixを収束できる;
- incomplete closure、stored Publication、accepted Headを分離できる;
- logical ConflictとObject identity failureを分けられる;
- receiptのknowledge claimをmanifest presenceへ限定できる。

## Not Supported

- infinite execution、unfair scheduler、real network liveness;
- malicious peer、DoS、quota、rate limiting、resource admission;
- authentication、Trust negotiation、signature、Byzantine behavior;
- consensus、leader election、global current、wire protocol;
- canonical encoding、cryptographic Object identity;
- Spanner、Rust、production durabilityまたはperformance。

## References

- [Plan](PLAN-E81-E87.md)
- [Acceptance](ACCEPTANCE-E81-E87.md)
- [TDD Ledger](TDD-E81-E87.md)
- [Exit Audit](EXIT-AUDIT-E81-E87.md)
- [Completion Audit](COMPLETION-AUDIT-E81-E87.md)
- [Final Self Review](reviews/e81-e87-final-self-review.md)
- [Executable aggregate](filesystem-sync-contract/verify-all.sh)
