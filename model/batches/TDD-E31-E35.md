---
Type: WORKLOG
Updated: 2026-07-17T03:45:00+09:00
Status: active
Tags: licium, model, tdd, repository-kernel, e31, e32, e33, e34, e35
Description: E31–E35のtest list、RED、GREEN、refactor、failure、correction、commit IDをappend-onlyで保存する台帳。
---

# E31–E35 TDD Ledger

## Recording rule

Entryは時系列にappendする。失敗、誤予測、逸脱、actual、review findingを削除または成功へ書き換えない。訂正は元記録を残してCorrectionとして追加する。各testをt-wada式RED→GREEN→REFACTORで個別commitし、commit IDを後続entryへ記録する。

## 2026-07-17T03:35:00+09:00 — Goal and correction

Goalはreal-file restart、atomicity、two-process publish、layout replacement、retention／forget／backup／GCの実装である。当初Rust reference implementationを検討し環境versionをread-only確認したが、user correctionによりRustは時期尚早と判断した。Rust codeは作成していない。

実装境界をSQLite＋POSIX shのdiscardable prototypeへ訂正した。Python／Perl／Rustを使わない。前batchで発生したsingle implementation commit逸脱を繰り返さず、各RED／GREENを到達可能なjj commitsとして残す。

## 2026-07-17T03:45:00+09:00 — Test list authored

E31–E35 PLAN、tool boundary、evidence preservation、test listをfixture／implementation前に作成した。

```text
model/kernel-prototype: absent
E31-E35 tests: absent
Rust/Cargo files: absent
working copy base: c54b8de1
next: commit plan, then author E31 RED only
```

## References

- [Plan](PLAN-E31-E35.md)
- [E31 Worklog](worklogs/e31-real-file-restart.md)
- [E32 Worklog](worklogs/e32-transaction-atomicity.md)
- [E33 Worklog](worklogs/e33-two-process-publication.md)
- [E34 Worklog](worklogs/e34-layout-replacement.md)
- [E35 Worklog](worklogs/e35-retention-backup-gc.md)

## 2026-07-17T04:00:00+09:00 — E31 RED authored and observed

E31 expected Current／resolved relationsとreal-file restart testだけを追加し、implementationを追加せず実行した。

```text
command: sh model/tdd/e31-restart/test.sh
status: 1
actual: not ok e31-restart: kernel prototype missing
expected RED reason: model/kernel-prototype/kernel.sh absent
database created: no
```

REDはSQL errorやexpected mismatchでなく、最初のproduction codeが未実装であるための明示的failureである。次はこのRED stateをcommitし、最小normalized implementationだけを追加する。

## 2026-07-17T04:15:00+09:00 — E31 GREEN

RED commit `ee340de8`のdescendantとして、normalized schemaと最小prototype CLIを追加した。実装operationは`init`、`put-bare`、`put-occurrence`、`create-root`、`bootstrap-current`、`publish`、`current`、`resolve-current`、`resolve-root`だけである。

```text
command: sh model/tdd/e31-restart/test.sh
status: 0
actual: ok e31-real-file-restart
Current after reopen: scope-main / r1
resolved after reopen: bare locale:ja + occurrence occ-a role:operator
```

各CLI invocationは別sqlite3 processであり、最終readは明示的な別`sh -c` processから同じDB fileをopenした。packed、failpoint、retentionは未実装。次はGREEN stateをcommitする。

## 2026-07-17T04:20:00+09:00 — E31 cycle closed

```text
RED: ee340de8
GREEN: 7b0b297c
REFACTOR: none; no duplication or boundary change justified yet
E31 rerun: ok e31-real-file-restart
E1-E30 regression: 178 evaluations passed
```

E31のtest list itemを完了する。次はE32 Root construction failureのtestだけを追加する。

## 2026-07-17T04:30:00+09:00 — E32 Root construction RED

Root row insert直後にfailureを注入するtestとrollback expectedを追加した。現implementationはfailpointを解釈しない。

```text
command: sh model/tdd/e32-atomicity/test-root-construction.sh
status: 1
actual: not ok e32-root-atomicity: failpoint was ignored
expected failure reason: Root construction transaction has no injectable failure boundary
```

testはstatus 0を明示的failureにするため、現時点では残存row countを合格扱いしない。REDをcommit後、Root insertとmembership insertの間でSQL errorを発生させ、connection close rollbackを観測する。

## 2026-07-17T04:35:00+09:00 — E32 Root construction GREEN

RED commit `26f2dd96`。`LICIUM_FAIL_AFTER_ROOT=1`時だけRoot insert後にvalid transaction内で存在しないrelationを読むfailpointを置き、sqlite3 `-bail`とconnection closeでrollbackさせた。

```text
E32 root command status: non-zero
post-failure root count: 0
post-failure root-object count: 0
test: ok e32-root-construction-atomicity
E31 regression: ok e31-real-file-restart
```

failpointはtest-only mechanismでありproduction error taxonomyではない。最小GREENをcommitする。

## 2026-07-17T04:45:00+09:00 — E32 publication RED

complete proposal Root `r1`を事前保存し、Current update直後のfailureを要求するtestを追加した。現implementationはpublish failpointを無視してstatus 0。

```text
command: sh model/tdd/e32-atomicity/test-publication.sh
status: 1
actual: not ok e32-publication-atomicity: failpoint was ignored
expected boundary: proposal Root remains; Current stays r0
```

RED commit後、conditional UPDATEとresult出力の間にfailureを注入しtransaction rollbackを観測する。

## 2026-07-17T04:50:00+09:00 — E32 publication GREEN

RED commit `0afc9693`。conditional UPDATE直後のinjected SQL errorでpublish transactionをrollbackした。

```text
failed publish command: non-zero
Current after failure: scope-main / r0
proposal r1 after failure: complete and resolvable
test: ok e32-publication-atomicity
E32 root regression: green
E31 restart regression: green
```

Root/object保存transactionとCurrent publication transactionを分離したままatomicityを得た。GREENをcommitする。

## 2026-07-17T04:55:00+09:00 — E32 cycle closed

```text
root RED/GREEN: 26f2dd96 / 782e6482
publication RED/GREEN: 0afc9693 / 9797e8c0
REFACTOR: none; two explicit failpoint sites are clearer than premature abstraction
E31-E32: 3 tests green
E1-E30 regression: 178 evaluations passed
```

E32を完了する。保証はSQLite transaction／connection-close rollbackに限定し、disk corruptionやpower-loss durabilityは主張しない。

## 2026-07-17T05:10:00+09:00 — E33 RED

二OS processesを同じgateから開始し、persistent publication auditとwinner-independent invariantsを要求するtestを追加した。winner handleはexpectedへ固定しない。

```text
command: sh model/tdd/e33-competing-publish/test.sh
status: 1
actual: two `kernel: unknown operation: publish-attempt`
marker: not ok e33-competing-publish: contender command failed
database before contenders: r0, ra, rb complete; Current=r0
```

既存`publish`のconditional updateだけではattempt identity／resultを保存しないため、RED理由は骨格のaudit欠落である。次は同一transactionでCurrent判定と`publication_event`保存を行う最小operationを実装する。

## 2026-07-17T05:20:00+09:00 — E33 GREEN

RED commit `e064a86b`。`publication_event`と`publish-attempt`を追加し、`BEGIN IMMEDIATE`内でCurrent conditional UPDATE、result/actual Root捕捉、attempt insertを行った。

```text
two independent contender processes: exit 0 / 0
publication events: 2
published: 1
stale-expected: 1
distinct actual roots: 1
proposal roots: 3 retained
ra/rb fact counts: 2 / 2
repeat: 10/10 green
E31-E32 regression: 3/3 green
```

process gateは開始機会を近づけるだけで同時実行やwinnerを保証しない。保証はSQLite serialization後のobservable resultである。GREENをcommitする。

## 2026-07-17T05:25:00+09:00 — E33 cycle closed

```text
RED: e064a86b
GREEN: 5438f31a
REFACTOR: none; keep explicit audited publish operation separate until retry semantics are tested
E33 rerun: green
E1-E30 regression: 178 evaluations passed
```

既存`publish`はE31/E32の最小unaudited operation、`publish-attempt`はE33のaudited operationとして両方残る。この差は未解決API debtであり、黙って統合しない。後続設計判断へ持ち越す。

## 2026-07-17T05:40:00+09:00 — E34 RED

同じbuild functionをnormalized／packed DBへ適用し、logical equalityとphysical differenceを要求するtestを追加した。

```text
command: sh model/tdd/e34-layout/test.sh
status: 1
primary actual: kernel: unsupported layout: packed
secondary noise: three repository-not-found messages
marker: not ok e34-layout-replacement: packed layout unavailable
```

primary RED reasonは予測どおりpacked init未実装。`if ! build` contextではPOSIX `set -e`がfunction内commandsを止めずsecondary noiseが出た。このtest harness flawも削除せず記録し、RED commit後にexplicit `|| return`で同じRED理由へ鋭利化する。

## 2026-07-17T05:45:00+09:00 — E34 RED test sharpened

RED commit `eda780f0`。build functionの各commandへexplicit `|| return`を追加した。再実行はstatus 1を維持し、actualは`unsupported layout: packed`と固有markerだけになった。production code／expectedは未変更。

## 2026-07-17T06:00:00+09:00 — E34 GREEN

RED=`eda780f0`、RED refinement=`4039a08f`。packed schemaとlayout-dispatched writes／Root construction／resolutionを追加した。

```text
normalized physical: root_object direct members = 2
packed physical: root_pack -> one pack -> two ordinal members
Root handle: r1 in both files
logical outputs: byte-identical two facts
test: ok e34-physical-layout-replacement
E31-E33 regression: 4/4 green
```

packed payloadはcanonical bytes、compression、Git pack互換ではない。異なるphysical join pathを同じlogical contractへ写す最小実装である。GREENをcommitする。

## 2026-07-17T06:10:00+09:00 — E34 REFACTOR and cycle close

GREEN commit `cee76001`。両schemaへ同名`resolved_root_fact` viewを追加し、kernelのlayout別resolve branchesを一つのqueryへ統合した。physical tables／joinsは異なる。

```text
RED: eda780f0
RED refinement: 4039a08f
GREEN: cee76001
REFACTOR: this commit
E31-E34: 5/5 green
E1-E30: 178 evaluations passed
```

logical read portをschema viewとして初めて具体化した。これはSQLite内部contractであり、将来Rust traitやpublic SQL Viewを決めない。

## 2026-07-17T06:25:00+09:00 — E35 forget RED

Currentとは独立したold Rootをpinし、forget後もGC前はresolve可能で、pin／forget eventsがappend-onlyに残るtestを追加した。

```text
command: sh model/tdd/e35-retention/test-forget.sh
status: 1
actual: kernel: unknown operation: pin
marker: not ok e35-forget: pin operation unavailable
```

RED理由はretention roots自体の未実装。次は`retention_pin` materialized stateと`retention_event` append log、pin／forgetだけを実装する。物理deleteは加えない。

## 2026-07-17T06:35:00+09:00 — E35 forget GREEN

RED commit `8959e8bd`。両layoutへ`retention_pin`とappend-only `retention_event`を追加し、pin／forgetを別transactionsとして実装した。

```text
events: pin then forget = 2
active pins after forget: 0
old Root rows after forget: 1
old Root facts after forget: 1 and resolvable
test: ok e35-forget-is-logical-only
E31-E34 regression: 5/5 green
```

forgetはretention rootのmaterialized stateだけを変更し、Root/Objectをdeleteしない。GREENをcommitする。

## 2026-07-17T06:50:00+09:00 — E35 GC RED

Current、Pinned、unreachableの三独立Rootsを作り、dry-run候補とapply後audit／survivalを固定するtestを追加した。

```text
command: sh model/tdd/e35-retention/test-gc.sh
status: 1
actual: kernel: unknown operation: gc-dry-run
marker: not ok e35-gc: dry-run unavailable
expected candidates: root r-garbage + object object-garbage
```

RED理由はmark/sweep interface不在。次はnormalized layoutだけに、`Current ∪ Pins` mark、candidate query、transactional audit-before-deleteを最小実装する。

## 2026-07-17T07:05:00+09:00 — E35 GC GREEN

RED commit `eb2f553c`。normalized layoutへmark query、dry-run、transactional apply、persistent `gc_run`／`gc_deletion`を追加した。

```text
mark roots: Current r-current + Pin r-pinned
dry-run candidates: root r-garbage + object object-garbage
apply audit deletions: 2
post-apply current/pinned roots: retained
post-apply garbage root/object: absent
test: ok e35-retention-mark-and-gc
E31-E35 prior tests: 6/6 green
```

deletion IDsはdelete前に同一transaction内でauditへinsertする。packed GC、Root dependency traversal、backupはまだ未実装。GREENをcommitする。

## 2026-07-17T07:15:00+09:00 — E35 backup RED

pin済みold Rootを独立DBへbackupし、sourceでforget＋GCした後もbackupでresolveするtestを追加した。

```text
command: sh model/tdd/e35-retention/test-backup.sh
status: 1
actual: kernel: unknown operation: backup
marker: not ok e35-backup: backup operation unavailable
```

sourceへbackup success event、forget event、GC deletion auditを要求する。次はSQLite online backup command成功後にsource auditをappendする最小operationを実装する。

## 2026-07-17T07:30:00+09:00 — E35 backup GREEN

RED commit `369ce203`。backup attemptをsourceへ`pending`で保存し、SQLite `.backup`成功後に`succeeded`、失敗時に`failed`へ更新するoperationを追加した。

```text
backup before forget/GC: succeeded
source after GC old Root: absent
backup after source GC old Root: resolves locale:en
source backup events: 1
source retention events: 2
source GC deletion audit: 2
test: ok e35-backup-preserves-forgotten-history
E31-E35 prior tests: 7/7 green
```

backup file内のeventはcopy時点の`pending`で、sourceがauthoritative succeeded statusを持つ。backupとsource audit updateは一つのSQLite transactionではなく、このfailure windowは記録して後続課題へ残す。GREENをcommitする。

## 2026-07-17T07:40:00+09:00 — E35 packed GC RED

E34 layout replacementをretention/GCまで貫くため、同じlogical candidatesとauditをpacked DBに要求するtestを追加した。

```text
command: sh model/tdd/e35-retention/test-packed-gc.sh
status: 1
actual: kernel: gc prototype currently supports normalized layout only
marker: not ok e35-packed-gc: packed collector unavailable
```

RED理由は明示的layout restriction。次はmark semanticsとlogical auditを共通に保ち、packed physical sweepだけを追加する。

## 2026-07-17T07:55:00+09:00 — E35 packed GC GREEN

RED commit `a9f551ad`。packed markはprotected Rootへ接続するpack membersからobject reachabilityを求め、sweepはunreachable pack members、root-pack links、packs、Roots、loose objectsの順に行う。

```text
logical dry-run candidates: object-garbage + r-garbage
logical audit deletions: 2
physical unreachable pack: deleted
protected packs: 2 retained
current/pinned Roots: resolvable
test: ok e35-packed-retention-mark-and-gc
E31-E35 all tests: 9/9 green
```

normalized／packedでphysical delete sequenceは異なるが、mark roots、logical candidates、audit contractは同じ。GREENをcommitする。

## 2026-07-17T08:10:00+09:00 — E35 dependency closure RED

Current Root `r-head`から`r-base`へのdependency edgeを作り、GC markがancestor closureを保持するtestを追加した。

```text
command: sh model/tdd/e35-retention/test-dependency-gc.sh
status: 1
actual: kernel: unknown operation: link-root
marker: not ok e35-dependency-gc: Root dependency operation unavailable
```

Current／Pinの直接集合だけではGit／jj型Root graphの骨格として不十分。次はtyped Root edgeとdependencyだけを辿るrecursive markを両layoutsへ実装する。provenance edge retentionは別意味として混ぜない。

## 2026-07-17T08:25:00+09:00 — E35 dependency closure GREEN

RED commit `edd58885`。typed `root_edge(child,parent,dependency|provenance)`と`link-root`を追加し、両layoutのmarkをrecursive dependency closureへ変更した。

```text
Current seed: r-head
dependency closure: r-head -> r-base retained
unreachable: r-garbage + object-garbage only
dependency edge after GC: retained
test: ok e35-dependency-closure-retained
E31-E35: 10/10 green
```

provenance edgesはmark closureへ含めない。dependencyとprovenanceの意味を同じparent relationへ潰さない。GREENをcommitする。

## 2026-07-17T08:40:00+09:00 — E35 mark REFACTOR stayed GREEN

Dependency GREEN commit `985474d5`。normalized／packedで重複していたrecursive retention closureを、両schemaが同じ名前と同じ論理内容で提供する`retained_root` Viewへ移した。kernelはCurrent、Pin、transitive dependencyの定義を一度だけ参照し、layout branchにはobject reachabilityとphysical sweepだけを残す。

```text
targeted rerun: E31-E35 10/10 green
logical mark seeds: Current union Pins
recursive closure: dependency ancestors only
layout-specific remainder: object reachability and physical deletion order
Rust/Cargo/Python/Perl: not introduced
```

このrefactorはpublic SQL contractや将来のRust traitを決めない。SQLite prototype内でlogical mark portとphysical layout adapterの境界を可視化するだけである。REFACTOR commit IDは後続entryへ記録する。

## 2026-07-17T08:43:00+09:00 — Tooling correction before REFACTOR commit

`jj diff --check`でwhitespace検査できると予測したが、installed jjは`--check`を受理せずstatus 2になった。`&&`で後続を接続していたためcommitは実行されず、working copyはそのまま保持された。これはtest failureではなく補助commandの誤用である。通常の`jj diff`目視とtestsのstatus 0をevidenceとしてcommitへ進む。

## 2026-07-17T08:47:00+09:00 — E35 mark REFACTOR committed

REFACTOR commit=`cc6b8681`。`jj diff --git`目視後にcommitし、working copyはclean。次のcompletion audit前に、layout差し替えがatomic Root constructionでも成立するか、およびpublication auditがGCの暗黙retention rootになっていないかをtest listへ追加して検査する。

## 2026-07-17T09:00:00+09:00 — E32×E34 packed Root completeness test authored

存在する`object-a`と存在しない`object-missing`を同じpacked Rootへ要求し、command non-zeroとRoot／Pack／membership全rollbackを要求する最小反例を追加した。normalizedのFK failureと違い、packed implementationの`INSERT ... SELECT`はmissing sourceが0 rowsでもSQL成功になり得る。testを先にcommit可能なRED stateにする。

```text
command: sh model/tdd/e32-atomicity/test-packed-root-construction.sh
status: 1
actual: not ok e32-packed-root-atomicity: missing member was accepted
expected RED reason: packed INSERT SELECT silently inserted zero rows for object-missing
```

予測どおりcommandは成功扱いになり、test自身がstatus 1へ変換した。次は各requested Objectがexactly one loose Objectへ解決したことを同一transaction内で検証し、不足時にtransaction全体をrollbackする。

## 2026-07-17T09:10:00+09:00 — E32×E34 packed Root completeness GREEN

RED commit `e403c813`。packed Root transaction内でrequested Object数と作成済みpack membership数の一致をCHECK constraintへ通した。不一致時はconstraint failureになり、Root、Pack、先行membership、Root-Pack linkの全てがconnection closeでrollbackする。

```text
missing-member command: non-zero
post-failure root: 0
post-failure pack: 0
post-failure pack-member: 0
post-failure root-pack: 0
test: ok e32-packed-root-construction-atomicity
E31-E35: 11/11 green
```

一Objectが複数rowsへ展開されるschemaではなく`loose_object.object_id`がPRIMARY KEYなので、requested countとmembership countの一致がこのprototypeでのcomplete inventoryを判定する。GREENをcommitする。

## 2026-07-17T09:25:00+09:00 — E33×E35 audit/retention separation test authored

published attemptとstale attemptを順に保存し、Currentではないbase／losing proposal RootsをGCした後も二publication eventsが残ることを要求する。publication audit中のRoot handlesは出来事の論理evidenceであり、明示した`Current ∪ Pins ∪ dependency closure`へ暗黙のretention seedを追加してはならない。

```text
command: sh model/tdd/e35-retention/test-publication-audit-gc.sh
status: 1
actual: not ok e35-publication-audit-gc: audit foreign key became retention root
underlying boundary: DELETE root is rejected by publication_event new_root foreign key
```

予測どおりGC transactionはrollbackした。testはSQLite error textへ依存せず、GC command non-zeroをsemantic REDとして捕捉する。次はpublication eventのRoot fieldsをlogical identifiersとして保持し、referential liveness constraintだけを外す。

## 2026-07-17T09:35:00+09:00 — E33×E35 audit/retention separation GREEN

RED commit `23f5cd93`。両schemaの`publication_event.new_root`／`actual_root`からphysical Root livenessを要求するFKだけを外した。columnsとbytesは残り、event自体は削除しない。Current／Pin／dependencyだけがmark seedとなる既存contractへ合わせた。

```text
publication events after GC: 2
Current Root ra: retained
shared base object: retained through ra
non-Current Roots r0/rb: deleted
losing object-b: deleted
GC deletion audit: 3 logical IDs
test: ok e35-publication-audit-does-not-pin-root
E31-E35: 12/12 green
```

これはreferenced Rootの内容をauditだけから復元できるという主張ではない。その役割はexplicit Pin／backup／retention policyにある。eventはpublication時に観測したopaque handlesと結果を欠落なく保持する。GREENをcommitする。

## 2026-07-17T09:50:00+09:00 — E32×E33 audited publication atomicity test sharpened

E32 publication testをunaudited `publish`から`publish-attempt`へ切り替え、Current rollbackとproposal preservationに加えてfailed transactionのpublication eventが0件であることを要求した。`LICIUM_FAIL_AFTER_PUBLISH_UPDATE`は現状`publish-attempt`に存在しないため、意図したREDになる予測である。

```text
packed completeness GREEN commit: 6c994050
publication audit/retention GREEN commit: e9435919
command: sh model/tdd/e32-atomicity/test-publication.sh
status: 1
actual: not ok e32-publication-atomicity: failpoint was ignored
```

予測どおりaudited operationがpublicationを成功させ、testがstatus 1へ変換した。このREDをcommit後、Current UPDATE直後かつresult/event insert前にfailureを注入する。

## 2026-07-17T10:00:00+09:00 — E32×E33 audited publication atomicity GREEN

RED commit `d758a486`。`publish-attempt`のCurrent conditional UPDATE直後へ同じtest-only failureを移植した。failure時はCurrent UPDATEと一時resultがrollbackし、persistent publication eventはinsert前なので0件、事前にcompleteなproposal Rootは別transactionのため残る。

```text
failed audited publish: non-zero
Current after failure: scope-main / r0
publication events after failure: 0
proposal r1: complete and resolvable
test: ok e32-publication-atomicity
E33 competing publish regression: green
E35 publication-audit/GC regression: green
```

GREENをcommitする。次のREFACTORでE31をaudited operationへ移し、prototypeからunaudited `publish` branchを削除する。

## 2026-07-17T10:10:00+09:00 — E31–E33 publication REFACTOR

Audited atomicity GREEN commit `9b07b08f`。E31 restart pathを`publish-attempt`へ移し、unaudited `publish` operationをprototypeから削除した。これによりconditional publicationの実行経路は、成功／stale双方をpersistent eventへ保存する一系統だけになる。

このrefactorは過去のE33判断を削除しない。`5438f31a`時点ではretry/failure semantics未検証のため統合を保留したが、`d758a486`→`9b07b08f`でaudited failure atomicityを追加したため、保留理由を解消して今統合する。

```text
E31 restart: green through audited publication
E32 failure: green with Current/event rollback
E33 competition: green with two persistent outcomes
E31-E35 complete targeted set: 12/12 green
remaining unaudited publish branches: 0
```

REFACTORをcommitする。retry時の同一`attempt_id`再送はPRIMARY KEY failureとなる現状を保持し、idempotent retry contractは本batchの未決事項として勝手に追加しない。

## 2026-07-17T10:25:00+09:00 — Regression command correction

回帰outputを一時filesへ集約して終了時に`rm -f`するcommandを組んだが、execution policyが`rm -f style commands are not permitted`としてcommand全体を起動前に拒否した。runner failureではなく、実行件数は0である。artifactを作らず五runnerを直接並列実行する手順へ訂正した。

## 2026-07-17T10:35:00+09:00 — Full regression and static snapshot

```text
main: 178 evaluations passed
legacy: 3 cases passed
state contract: 4 checks passed
E19-E24 distributed: 6 targeted + 8 negative identities passed
E25-E30 repository kernel: 6 targeted + 11 negative identities passed
standalone self-tests: 26 scripts passed
E31-E35: 12 scripts passed
sh -n: 64 files clean
git diff --check: clean
semantic rowid in new executable scope: absent
Rust/Cargo/Python/Perl/Ruby/Node executable references in new scope: absent
```

Negative suitesが表示したdiffsは意図的mutantをinner status 1で検出したevidenceであり、outer distributed／repository-kernel runnersはいずれもstatus 0。Resultsと日英設計resultを追加し、次はCS-MD、独立review、Exit Auditを行う。

## 2026-07-17T10:45:00+09:00 — CS-MD pre-review gate

E31–E35のPLAN、TDD、RESULTS、五worklogs、日英resultの10 filesをsibling contextus `cs-lint.sh`で個別検査した。10/10 status 0、0 MUST errors、33 SHOULD warnings。全SHOULDはrepo既存方針と同じmovable relative internal linkへのblob-hash preferenceであり、構造欠陥ではない。

## 2026-07-17T13:00:00+09:00 — Independent review changes required

Fresh Opus review commit=`27f55453`。12/12、全回帰、全RED reason、history authenticity、overclaim disciplineは確認された。一方、mutation testingによりF-1 runner不在、F-2 normalized completeness無test、F-3 provenance non-retention無testをExit Audit前requiredと判定した。F-4 edge deletion audit、F-5 backup status、F-6 reopen wrapper、F-7 retraction dead schema、F-8 multi-scope backup attributionはnon-blocking sharpeningとして記録された。

## 2026-07-17T13:10:00+09:00 — Review remediation tests authored

F-1へ13 scriptsをstable orderで呼ぶ`run-kernel-prototype-tests.sh`を追加した。F-2へnormalized missing-member characterization test、F-3へCurrent Rootからprovenance-only parentを接続しGC候補／削除を要求するcaseを追加した。F-5はbackup event countを`status='succeeded'`のcountへ鋭利化した。

これらはreview時点のHEADですでに正しいbehaviorを固定するcoverage correctionであり、初回からGREENになる予測である。存在しないproduction defectを作ってREDを演出せず、reviewerが用いたFK-off／provenance-following mutantsを再評価でkillすることを要求する。

## 2026-07-17T13:15:00+09:00 — Review remediation characterization GREEN

```text
command: sh model/run-kernel-prototype-tests.sh
status: 0
normalized missing-member: ok
dependency retained / provenance collected: ok
backup succeeded status asserted: ok
runner: 13 kernel prototype checks passed
```

予測どおりproduction変更なしで初回GREEN。次にmutant killを試みたが、`git archive HEAD`は未commitの新testを含まないためscratchでtest path不在、status 2になった。これはmutant survival／killの結果ではない。coverage correctionをcommit後、そのcommitをarchiveして再実行する。

## 2026-07-17T13:25:00+09:00 — Review mutants killed

Coverage correction commit=`97c37883`。そのcommitを二つの独立scratch directoriesへ`git archive`し、Opusと同じmutationsを再現した。

```text
foreign_keys ON -> OFF:
    new normalized completeness test status: 1
    marker: not ok e32-normalized-root-completeness: missing member was accepted

dependency-only closure -> dependency OR provenance:
    dependency/provenance test status: 1
    diff: object-provenance and r-provenance disappeared from GC candidates

result: 2 review mutants killed
```

F-1はcommitted runnerが13 checksを一commandで実行する。F-5のsuccess statusは同runner内でassertする。F-6は`sh -c` wrapper自体が追加isolationを証明しないとのreview observationを採用する。F-4、F-7、F-8はRESULTS limitationsへ追記済み。failed backup branchはfault injection未実装のため未coverageとして残す。

## 2026-07-17T13:35:00+09:00 — Post-remediation regression

```text
main: 178 evaluations passed
legacy: 3 cases passed
state contract: 4 checks passed
E19-E24 distributed: 6 targeted + 8 negative identities passed
E25-E30 repository kernel: 6 targeted + 11 negative identities passed
E31-E35 runner: 13 kernel prototype checks passed
shell syntax: 66 files clean
modified CS-MD: 4 files, 0 MUST errors, 15 movable-link SHOULD warnings
git diff --check: clean
```

次は同じfresh Opus processへF-1–F-3とF-5、mutant kills、limitations dispositionだけをnarrow re-evaluateさせる。初回review本文とchanges-required markerは変更しない。
