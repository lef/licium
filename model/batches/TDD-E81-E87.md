---
Type: WORKLOG
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, sync, tdd, worklog
Description: E81–E87のrequirements-first REDからGREENまでを追加的に保持するledger。
---

# E81–E87 TDD Ledger

## L001 — Requirements-first RED

Plan、Acceptance、32 expected relationsを実装sourceより先に固定した。この時点で
`model/filesystem-sync-contract/`にはexpectedだけがあり、Sync command、scenario、runner、
ShellSpecは存在しない。したがって全positive relations、11 negative identities、fresh-run
determinismはREDである。

後続のRED／GREEN／finding／Correctionは本ledgerへ追加し、L001を削除しない。

## L002 — Missing-Runner RED Observed

requirements treeでcanonical runnerを実行し、source不在によるREDを観測した。

```text
command: sh model/filesystem-sync-contract/verify.sh
status:  2
stdout:  0 bytes
stderr:  cannot open model/filesystem-sync-contract/verify.sh: No such file
```

expected TSVだけではGREENを生成できない。

## L003 — Command-Contract RED

Sync、scenario、profileのSPECと三ShellSpec examplesをsourceより先に追加した。
`shellspec --shell yash`は三examples全てをmissing commandで失敗した。

```text
examples: 3
failures: 3
status:   101
missing:  bin/sync.sh, bin/scenario.sh, bin/profile-check.sh
```

## L004 — Sync Engine and Scenario GREEN

inventory cut、checksum-aware delta、incremental transfer、receiptと七scenarioを実装した。
最初のcomplete normal runは32 fixed relationsをexpected変更なしで通過した。

`plan`はID不存在だけでなく、同じIDでchecksum／byte countが違うentryもmanifestへ入れる。
これによりE86はlogical Value ConflictとObject identity failureを別経路で実行できた。

## L005 — Transfer Chunk Performance Finding and Correction

初版`transfer all`はObjectごとにSQLite backend全体をatomic replaceし、E84を二分以上の
O(n²)実行にした。session意味論を変えず、一transfer callを一つのatomic acceptance chunk
としてまとめた。E82は一件＋残り、E86はvalid三件＋collision一件という明示chunkで
incremental propertyを維持する。

さらにcutの`cksum`を一Object一processから一cut一processへ、plan／payload joinを
per-Object subprocessから二つのAWK set operationsへ変更した。expected relationsは
変更していない。

## L006 — Positive, Schedule, and Negative GREEN

normal／reverse schedulesの二fresh runsは七reports全てでbyte一致した。continuous-write
ringはepoch 12で六peer全てに96-object prefix、drain後に146 Objectsを返した。

```text
positive relations:  32 / 32
negative identities: 11 / 11 rejected
normal vs reverse:    identical
terminal positive:    E81_E87_VERIFY_VALID
terminal negative:    E81_E87_SELF_TEST_VALID
```

## L007 — E86 Definition Pin Sharpening

aggregate GREEN後のclaim auditで、初版E86は同predicate二rowsをcountして
`conflict-derived`と報告しており、Definition-relativeという表現に対して弱かった。
explicit `unique-role` Definition Objectと、そのDefinition／両Value Objectsをmembersに
持つRootを追加し、evaluatorが両pinsと二distinct valuesを要求するよう強化した。
expected E86 relationは変更していない。

## L008 — Full Aggregate GREEN

三ShellSpec examplesはyash、dash、busybox shでfull seven-report scenarioを含めてGREENに
なった。E74–E80 aggregate、BC01 contract、63 manifest-bound Protocol Integration Proof
suitesを含む全gateが次で完了した。

```text
E81_E87_STATIC_VALID
E81_E87_SHELLSPEC_VALID
E81_E87_VERIFY_VALID
E81_E87_SELF_TEST_VALID
E74_E80_ALL_VALID
E81_E87_ALL_VALID
```

## L009 — Receiver-Misbind RED

final claim auditで、session Bを別peer Cへtransferできるcommand binding欠陥を発見した。
ShellSpecへwrong-receiver exampleをsource correctionより先に追加する。この時点の初版
`sync.sh`はstatus 0で誤peerを受理するため、`SYNC_RECEIVER_MISBIND`を期待するexampleは
REDである。

## L010 — Receiver Binding GREEN

cutへresolved physical peer pathを記録し、planがreceiver cut pathをsession metaへbindする
よう訂正した。transferはstate変更前にactual receiver pathと比較する。先のShellSpec
exampleはstatus 0から`SYNC_RECEIVER_MISBIND` failureへGREENとなった。receiptのnormalized
public fieldsと32 expected relationsは変更していない。

## L011 — Receiver-Misbind Control GREEN

wrong-receiver ShellSpecはyash、dash、busybox shでGREENになった。self-testも実E87
sessionを新しいC peerへ適用し、Repository変更前の`SYNC_RECEIVER_MISBIND`を十二番目の
negative identityとして要求する。historical L006の11 controlsは当時の実行数として残し、
current totalは12である。

## L013 — Completion-Audit REDs

requirement-by-requirement completion auditは三つの弱い証拠を検出した。E84はepoch 12の
prefixだけでper-Object five-round boundを全epochsに検査していない。chunk ingestは同じ
call内のidentity failureより前にあるvalid Objectをrollbackし得る。E85はRoot statusだけで
partial View stdoutの非漏洩を直接実行していない。

後二件へShellSpec examplesをsource correctionより先に追加した。現実装ではvalid prefixが
欠落してstatus 99となり、`evaluate.sh`はmissing commandなので両examplesはREDである。

## L012 — Final Clean Aggregate after Receiver Binding

exact revision `e7681219`からfull aggregateを再実行した。四ShellSpec examplesは三shellで
GREEN、32 relations、12 controls、normal／reverse、E74–E80、BC01、63 protocol suitesが
全てGREENとなり、terminal `E81_E87_ALL_VALID`を得た。

## L014 — Completion-Audit Corrections GREEN

L013の二RED examplesを、ordered manifestのcollision前valid prefixを受理するSyncと、
complete RootだけがViewを返す独立evaluatorでGREENにした。どちらもyash、dash、
busybox shの4 examples／0 failuresである。

同じauditで見つけた残りの証拠gapも追加した。E82はresume前に次Objectを
別経路で先着させ、exact replayによる無増幅を確認する。E84はactive epoch 5–12と
drain 1–4の12観測点ごとに、生成から五rounds経過した全cohortsを六peerで比較する。
E85はpartial View stdoutが空であることを直接検査する。E87はrestart前後のcountではなく
Repository export全bytesを比較する。expected 32 relationsは変更していない。

valid prefix rollbackを独立した拒否条件にするため、Acceptance Correction 2で
`SYNC_VALID_PREFIX_ROLLED_BACK`を十三番目のnegative identityとして追加した。

## L015 — Completion Source Profile RED and Correction

completion correction後の最初full aggregateはbehavior実行前にstatus 1となった。

```text
DEV_SH_TOOLS_VALID
DEV_SH_SIZE_EXCEPTION_REQUIRED: bin/sync.sh:206
```

per-Object prefix validationの追加でSync sourceがprofileの200-line thresholdを六行超えたためである。
size exceptionを導入せず、意味のない空行七行を除いて199行に戻した。profile checkは
`DEV_SH_PROJECT_VALID`までGREENに戻り、behaviorとexpectedは変更していない。

## L016 — Checksum-Identity Alias RED

full aggregate再開後のsource auditで、`plan`がsame Object IDのactual bytesではなく
inventoryのPOSIX `cksum`／byte countを比較してdeltaを決めていることを検出した。
CRCとsizeの両方が衝突するとdifferent bytesをsame Objectと誤認し、Required Semantic 3に反する。

同じID／checksum／byte countと異なる`objects.tsv` bytesを持つ二cutsを直接構成する
ShellSpecをsource correctionより先に追加した。初版`plan`はmanifestを空にし、exampleは
`SYNC_CHECKSUM_IDENTITY_ALIAS`、status 99でREDとなる。

## L017 — Exact-Bytes Delta GREEN

L016で追加した最初のsynthetic fixtureは、`printf '%s'`のargument内の`\t`を
tabと誤認してliteral backslash bytesを書いていた。これは意図したObject rowではないため、
`printf` format内のtab escapesへ訂正した。訂正fixtureをL016時点の`plan`に対して再実行しても、
identical inventory metadataによりmanifestは空となり、同じstatus 99／
`SYNC_CHECKSUM_IDENTITY_ALIAS`のREDを確認した。

`plan`はchecksum inventory同士の比較をやめ、receiver／sender cutsのactual Object rowsを
Object IDごとにbyte-exact比較する。不在またはdifferent bytesのIDについてのみ、sender
inventoryからtransport checksum metadataをmanifestへ写す。これによりchecksumは配送中の
payload validationにだけ使われ、Object identityの代替にならない。synthetic collision
exampleはyash／dash／busybox shでGREENとなった。

## L018 — Transfer Checksum-Identity Alias RED

L017の後、transferのreceiver collision prevalidationにもinventory checksum比較が残っていることを
検出した。unit prefix exampleの`cksum` commandをconstant checksum／byte countを返す
deterministic fakeへ差し替える。actual sender／receiver rowsは異なるがmetadataは同じである。

L017時点のtransferはcollisionをprevalidationで見落とし、valid prefixとvariantを一batchで
backendへ渡す。backendのexact-row validationはbatch全体をrollbackするため、exampleは
`SYNC_VALID_PREFIX_ROLLED_BACK`でREDに戻る。これはbackendがidentity violationを受理する欠陥ではなく、
Syncがper-Object prefixを保持できない欠陥である。

## L019 — Transfer Exact-Bytes Prevalidation GREEN

transferもreceiver export／session payloadのactual rowsをObject IDごとにbyte-exact比較するように
訂正した。checksumとbyte countが同じでもvariant位置をordered selection上で検出し、
それより前のvalid prefixだけをbackendへ渡してから`SYNC_OBJECT_ID_VARIANT`で失敗する。
constant-checksum prefix exampleを含む五unit examplesはyash／dash／busybox shでGREENとなった。

## L020 — Completion Revision Full Aggregate GREEN

exact source revision `cb2d10fa`からfull aggregateをfresh実行し、status 0／stderr 0 bytesを得た。

```text
E81_E87_STATIC_VALID
E81_E87_SHELLSPEC_VALID
E81_E87_VERIFY_VALID
E81_E87_SELF_TEST_VALID
E74_E80_ALL_VALID
7 publication/view targeted tests and 10 negative identities passed
E81_E87_ALL_VALID
```

五unit examplesとfull scenarioはyash／dash／busybox shのすべてで7 examples／0 failures、
32 frozen relationsはnormal／reverseでbyte-identical、14 negative identitiesはすべてREJECTEDとなった。
E74–E80 aggregate、BC01、63-suite Protocol Integration Proof、E41–E47 targeted regressionもGREENである。

## References

- [Plan](PLAN-E81-E87.md)
- [Acceptance](ACCEPTANCE-E81-E87.md)
