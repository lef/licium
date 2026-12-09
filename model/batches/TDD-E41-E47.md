---
Type: WORKLOG
Updated: 2026-07-17T13:30:00+09:00
Status: active
Tags: licium, model, tdd, e41, e42, e43, e44, e45, e46, e47
Description: E41–E47をt-wada式RED、GREEN、negative control、REFACTORで進めるappend-only ledger。
---

# E41–E47 TDD Ledger

## Rules

- [Acceptance](ACCEPTANCE-E41-E47.md)と35 expected TSVはcommit `9fd40af4`でfixtureより先に固定済み。
- 各EはRED、GREEN、negative control、REFACTORを別commitとして残す。
- actualへexpectedを合わせない。訂正はAcceptance Correctionとして履歴を残す。
- terminal outputだけを記録にせず、command、status、marker、判断、commitを本ledgerとworklogへ追記する。
- 使用toolはSQLite、POSIX sh、sed、awk、標準POSIX utilitiesに限定する。

## E41 RED

Prediction:

```text
command: sh model/test-e41-root-receipt-view.sh
status:  1
marker:  not ok e41-root-receipt-view: implementation missing
```

ActualはRED commit前に追記する。

Actual:

```text
status: 1
stderr: not ok e41-root-receipt-view: implementation missing
```

FailureはSQL error、expected欠損、sqlite3欠損ではなく、予測したrunner不在である。E41 RED accepted。

## E41 GREEN

Implementation:

- required／present Root membersからcompletionを導出。
- receiptが指すcomplete Rootだけを`ViewAt`対象にする。
- accepted PublicationはAttestationとpinned `trust-v1`から導出。
- missing memberはbare association fieldsを分けたdiagnosticとして返す。

Actual:

```text
ok e41-root-completion
ok e41-receipt-resolution
ok e41-view-at-root
ok e41-published-view
ok e41-diagnostics
5 relations passed
```

Acceptanceの五expectedは変更していない。E41 GREEN accepted。negative controlsは次commitで追加する。

## E41 Negative Controls

Actual:

```text
ok e41-negative-stale-only-view
ok e41-negative-partial-root-view
2 e41 negative identities passed
```

両mutant SQLはstatus 0で実行され、real sourceとfixed `expected-view-at-root.tsv`のcomparisonだけがinner status 1になった。前者はreceiptを無視して`r0/old`を返し、後者はincomplete `rbroken`のpresent memberを返す。E41 negative controls accepted。

## E41 REFACTOR

negative wrapperのstatus／marker検査を`publication-view/assert-negative-relation.sh`へ抽出した。source、evaluators、expected、observable outputは変更していない。positive五relationsとnegative二identitiesを再実行してgreenを維持した。

## E42 RED

Prediction and actual:

```text
command: sh model/test-e42-unaccepted-root-non-leakage.sh
status:  1
stderr:  not ok e42-unaccepted-root-non-leakage: implementation missing
```

Failureは予測したrunner不在であり、E42 RED accepted。

## E42 GREEN

Actual:

```text
ok e42-stored-roots
ok e42-accepted-publications
ok e42-headset
ok e42-view-at-root
ok e42-published-view
ok e42-published-secret-leaks
6 relations passed
```

explicit Root readは二sentinelsを返す一方、accepted Publicationから導くPublishedViewとsecret-leak relationには現れない。zero-byte expectedもskipされず比較された。E42 GREEN accepted。

## E42 Negative Control

stored complete Rootsを無条件unionするmutantはreal sourceに対してSQL status 0で実行され、PublishedView expectedとのcomparisonだけがstatus 1になった。outer testは固有markerに加え、actual diff内の`must-not-leak-unpublished`と`must-not-leak-unaccepted`を別々に確認した。

```text
ok e42-negative-unaccepted-root-union-leak
1 e42 negative identity and 2 leak sentinels passed
```

E42 negative control accepted。

## E42 REFACTOR

E41／E42 positiveとnegativeを一commandで回す`run-publication-view-tests.sh`を追加した。source、evaluators、expected、result semanticsは変更していない。

```text
2 publication/view targeted tests and 3 negative identities passed
```

## E43 RED

Prediction and actual:

```text
command: sh model/test-e43-publication-trust.sh
status:  1
stderr:  not ok e43-publication-trust: implementation missing
```

Failureは予測したrunner不在であり、E43 RED accepted。

## E43 GREEN

Actual:

```text
ok e43-delivery-ledger
ok e43-stored-publications
ok e43-stored-attestations
ok e43-trust-diagnostics
ok e43-accepted-publications
ok e43-order-equivalence
6 relations passed
```

PublicationとAttestationはdeliveryから別relationsへmaterializeし、`trust-v1` joinだけがaccepted relationを生成した。Attestation-firstもpending objectを保持するためfinal accepted setが一致した。E43 GREEN accepted。

## E43 Negative Controls

```text
ok e43-negative-store-equals-trust
ok e43-negative-drop-attestation-first
2 e43 negative identities passed
```

第一mutantは全stored Publicationsをacceptedへ混入した。第二mutantはAttestationのstepがPublicationより後の場合だけ評価し、attestation-first traceのvalid Publicationを失った。両方ともSQL status 0、inner output mismatch status 1で検出した。

## E43 REFACTOR

E43 positive／negativeを専用suiteへ追加した。query、expected、observable outputは変更していない。

```text
3 publication/view targeted tests and 5 negative identities passed
```

## E44 RED

Prediction and actual:

```text
command: sh model/test-e44-offline-multi-head.sh
status:  1
stderr:  not ok e44-offline-multi-head: implementation missing
```

Failureは予測したPeer runner不在であり、E44 RED accepted。

## E44 GREEN

Actual:

```text
ok e44-headset-by-observation
ok e44-exchange-manifest
ok e44-accepted-publications
ok e44-view-at-root
ok e44-published-diagnostics
ok e44-diagnostic-heads
6 e44 peer relations passed
```

runnerは`peer-a.sqlite`と`peer-b.sqlite`を別pathsへ作成し、各fileのoffline HeadSetを先に評価した。Root、parent、state object、Publication、AttestationをSQL export/importした後、両filesから`{r1,r2}`、Root Views、typed diagnosticを独立に再導出した。E44 GREEN accepted。

## E44 Negative Control

Root IDの`MIN`をwinnerにするmutantはoffline observationsでは一致するが、post-syncの各Peerで`r2`を失う。mutant SQLはstatus 0で実行され、fixed HeadSet expectedとのcomparisonがstatus 1になった。

```text
ok e44-negative-arbitrary-lww
1 e44 negative identity passed
```

E44 negative control accepted。

## E44 REFACTOR

E44 two-file positive／negativeをsuiteへ追加した。test seamはHeadSet evaluatorとlabelだけを差し替え、production query pathの他relationsを変更しない。

```text
4 publication/view targeted tests and 6 negative identities passed
```

## E45 RED

Prediction and actual:

```text
command: sh model/test-e45-accepted-merge-reduction.sh
status:  1
stderr:  not ok e45-accepted-merge-reduction: implementation missing
```

Failureは予測したrunner不在であり、E45 RED accepted。

## E45 GREEN

Actual:

```text
ok e45-headset-by-observation
ok e45-ancestry-status
ok e45-retained-roots
ok e45-historical-view-at-root
4 relations passed
```

Root、Publication、Attestationのavailability stagesを分け、`r3` Root保存とPublication保存だけではHeadSetを変えず、Attestation受理後だけmain Headsを`r3`へreduceした。other Authorityのdescendantはmain reductionへ入らない。E45 GREEN accepted。

## E45 Negative Controls

```text
ok e45-negative-ancestor-accumulation
ok e45-negative-global-cross-authority-reduction
2 e45 negative identities passed
```

第一mutantはaccepted ancestorsを全てHeadsへ残す。第二mutantはAuthority predicateを外し、other Authorityのdescendantによってmain `r3`を消す。両SQLはstatus 0で実行され、fixed HeadSetとのmismatchだけがstatus 1になった。

## E45 REFACTOR

E45 positive／negativeをsuiteへ追加した。source、queries、expectedは変更していない。

```text
5 publication/view targeted tests and 8 negative identities passed
```

## E46 RED

Prediction and actual:

```text
command: sh model/test-e46-executor-equivalence.sh
status:  1
stderr:  not ok e46-executor-equivalence: implementation missing
```

Failureは予測したLocal／Peer runner不在であり、E46 RED accepted。

## E46 GREEN

Actual:

```text
ok e46-transition-ledger
ok e46-published-observations
ok e46-final-comparison
ok e46-evaluation-input-revisions
4 e46 executor relations passed
```

Localは一SQLite fileで各Publisher actionを同期合成し、Peerは二files間でbranches、untrusted proposal、mergeを段階交換した。両pathのconcurrent／final snapshotsを保存し、七semantic relationsのsymmetric differenceをSQLで計算して全0を得た。E46 GREEN accepted。

## E46 Negative Control

Local DBのstoredだがunacceptedなPublicationを数え、その件数をtrust stageを省いたbroken Local resultsへ反映するmutantを比較した。`e46-px/rx`が一件あるため、accepted Publications、HeadSet、intermediate diagnostic、Published result、trust diagnosticsがPeer pathと不一致になる。

```text
ok e46-negative-fused-store-and-accept
1 e46 negative identity passed
```

mutant SQLはstatus 0、fixed final comparisonとのinner mismatchはstatus 1。E46 negative control accepted。

## E46 REFACTOR

E46 Local／Peer positiveとnegativeをsuiteへ追加した。temporary three-database lifecycle、queries、expectedは変更していない。

```text
6 publication/view targeted tests and 9 negative identities passed
```

## E47 RED

Prediction and actual:

```text
command: sh model/test-e47-publication-observation.sh
status:  1
stderr:  not ok e47-publication-observation: implementation missing
```

Failureは予測したrunner不在であり、E47 RED accepted。

## E47 GREEN

Actual:

```text
ok e47-observation-preserving
ok e47-parents-only-projection
ok e47-observation-classification
ok e47-projection-variants
4 relations passed
```

同じproposed Root／parentsを持つ二Publicationsはobserved Headsを保持すれば二case、parents-only projectionでは一shapeになった。unknown observed Headは他のstale分類へ重ねずsnapshot-relative warningにした。E47 GREEN demonstration accepted。

## E47 Negative Control

Root parentsをobserved Headsとして再利用するmutantは、aware caseの`observed-not-parent`を`not-observed`へ変え、unknown observationを完全に失う。

```text
ok e47-negative-parents-equal-observation
1 e47 negative identity passed
```

mutant SQLはstatus 0、fixed classificationとのinner mismatchはstatus 1。E47 negative control accepted。

## E47 REFACTOR

E47 positive／negativeをsuiteへ追加し、35 relationsと10 negative identitiesのdedicated entry pointを完成した。source、queries、expectedは変更していない。

```text
7 publication/view targeted tests and 10 negative identities passed
```

## E46 Post-REFACTOR Audit Strengthening

final documentation前のself auditで、`stored-objects` differenceがRoots、State Objects、Publicationsを比較する一方、RootParent、RootMember、Attestationを比較していないことを発見した。expected zeroと他queriesは変更せず、三relationsの双方向`EXCEPT`を追加した。

E46 positive、negative、全dedicated suiteを再実行してgreenを維持した。この追加前の「stored objects equivalence」は対象列挙が不完全であり、本sectionがsupersedeする。

## E47 Post-REFACTOR Audit Strengthening

初版`projection-variants`はobserved Head setのmember countだけを比較していた。今回fixtureの1対2は区別できるが、同数で異なるsetsをfalse equalにする。aware／unawareのobserved HeadsとRoot parentsをそれぞれ双方向`EXCEPT`し、exact set differenceの有無からcase countを導出するよう訂正した。

expected outputは変更せず、E47 positive／negativeと全suiteを再実行してgreenを維持した。初版queryから集合一般の識別力を主張しない。

## E46 Final Published Result Strengthening

final review用の語義照合で、`published-result` differenceがfinal Head Rootだけを比較し、Rootから選択される`id,value`を直接比較していないことを発見した。final snapshot HeadとState Viewをjoinし、`root,id,value`の双方向`EXCEPT`へ訂正した。expected zeroは変更しない。

## Timestamp Correction

E45、E46、E47 worklog作成時に、実clockより未来の`Updated`値を手入力した。frontmatterを2026-07-17T13:51:02+09:00へ訂正した。TDD順序と実時刻のauthoritative sourceはjj commit graphであり、訂正前metadataはGit historyに残る。
