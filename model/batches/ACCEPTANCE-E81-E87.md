---
Type: ACCEPTANCE
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, sync, acceptance, tdd, multi-writer
Description: E81–E87の32 expected relations、14 negative identities、exit gates。
---

# E81–E87 Acceptance Contract

## Ordering

本契約、Plan、expected TSVをSync source、scheduler、runnerより先にcommitする。GREENは
finite filesystem fixtureへの適合であり、production synchronization protocolまたは
unbounded convergenceを意味しない。

## Fixed Relations

| File | Relations |
| --- | ---: |
| `e81-cut-delta.tsv` | 3 |
| `e82-resume.tsv` | 3 |
| `e83-bidirectional.tsv` | 4 |
| `e84-prefix-convergence.tsv` | 12 |
| `e85-root-publication.tsv` | 2 |
| `e86-conflict-identity.tsv` | 3 |
| `e87-receipts.tsv` | 5 |
| Total | 32 |

## Required Semantics

1. Syncは明示的sender／receiver cuts間のset differenceだけをmanifestにする。
2. sender cut後のwriteは現在sessionに入らず、次cutに入る。
3. manifest checksumはtransport evidenceでありObject identityではない。
4. transferはincrementalで、accepted prefixは中断／restart後も残る。
5. exact replayと別peerからの先着はObject数を増やさない。
6. bidirectional Syncは双方のlocal writeを保持し、実行順へ依存しない。
7. continuous-write ringで各Objectは五completed rounds以内に全peerへ届く。
8. epoch 12終了時、epoch 8以前の96 generated Objectsが全peerで一致する。
9. 五drain rounds後、全peerがbase二件を含む146 Objectsを持つ。
10. incomplete Rootはpartial Viewを返さない。
11. stored PublicationはSyncだけではaccepted Headにならない。
12. 別Object IDsの競合Valuesは両方保存し、logical Conflictとして導出できる。
13. same Object ID／different bytesは受理せず、既存bytesとvalid prefixを保持する。
14. receipt completeはmanifest presenceだけを表し、retention／Trust／Headを主張しない。
15. restart後のnormalized receiptとRepository inventoryはrestart前と一致する。

## Required Negative Identities

```text
SYNC_POST_CUT_LEAK
SYNC_DUPLICATE_AMPLIFICATION
SYNC_RESUME_LOST_PREFIX
SYNC_DELIVERY_ORDER_DRIFT
SYNC_REMOTE_REPLACED_LOCAL
SYNC_PREFIX_STARVATION
SYNC_PARTIAL_ROOT_VISIBLE
SYNC_PUBLICATION_AUTO_ACCEPTED
SYNC_OBJECT_ID_VARIANT_ACCEPTED
SYNC_VALID_PREFIX_ROLLED_BACK
SYNC_CHECKSUM_IDENTITY_ALIAS
SYNC_RECEIPT_OVERCLAIM
SYNC_RESTART_DRIFT
SYNC_RECEIVER_MISBIND
```

## Exit Gate

- pinned dev-sh profile、syntax、ShellCheck、ShellSpec yash／dash／busyboxがGREEN;
- 32 fixed relationsがexact一致;
- 14 negative identitiesを動的に到達して拒否;
- normal／reverse scheduleの二fresh runsがbyte一致;
- E74–E80 aggregate、BC01 smoke、63-suite Protocol Integration ProofがGREEN;
- 日英結果文書がscope外のDoS／Trust／network claimsを昇格しない。

## Correction 1 — Session Receiver Binding

実装後のclaim auditで、初版sessionがreceipt用receiver labelだけを持ち、`transfer`へ別peer
directoryを渡しても拒否できないことを検出した。これはTrust／DoSではなくSync
misapplicationなので、receiver cutのphysical peer pathへsessionをbindし、十二番目の
negative identity `SYNC_RECEIVER_MISBIND`を追加する。32 fixed positive relationsは変更しない。

## Correction 2 — Per-Object Prefix Evidence

completion auditで、一transfer call内のsame-ID／different-bytes failureがそれより前の
valid Objectsまでrollbackする実装と、その欠陥を独立して識別できない証拠を検出した。
Planの「一Objectずつ冪等に受理」を実行可能な拒否条件にするため、十三番目の
negative identity `SYNC_VALID_PREFIX_ROLLED_BACK`を追加する。32 fixed positive
relationsは変更しない。

## Correction 3 — Checksum Is Not Identity

completion source auditで、初版`plan`は同じObject IDのPOSIX `cksum`とbyte countが
一致すると、cut内のactual bytesが異なってもdeltaから除外することを検出した。
Required Semantic 3を独立した拒否条件にするため、同一のchecksum metadataと異なる
Object bytesを持つsynthetic cutsを追加し、十四番目のnegative identity
`SYNC_CHECKSUM_IDENTITY_ALIAS`を追加する。32 fixed positive relationsは変更しない。

## References

- [Plan](PLAN-E81-E87.md)
- [Dev-sh profile](../.contextus/project/DEV-SH-PROFILE.md)
