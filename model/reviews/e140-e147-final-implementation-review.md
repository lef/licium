---
Type: REVIEW
Updated: 2026-08-10T00:00:00+09:00
Status: active
Tags: licium, validation-receipt, six-peer, convergence, e140, e147, implementation-review
Description: exact jj commit 30d71d8528のE140–E147実装、Acceptance、runtime evidence、claim boundaryに対する独立最終review。
---

# E140–E147 Final Implementation Review

## Verdict

`REVISE`

review対象はexact jj commit
`30d71d8528bbd942beb9baf8bc3c83ae1ddb6d88`である。実装、fixture、expected
relation、Plan、Acceptance、TDD ledger、日英Results、Exit Audit、prior regression
wiringをread-onlyで監査した。長時間gateは再実行していない。review中のwrite scopeは
本review artifact一件だけであり、public／remote operationは行っていない。

既往reviewが指摘したreopened-store評価、data-driven Root／binding／executor、actual
schedule session、P01、non-accepted audit、nine semantic groups、C01、RV01、RV21、
RV23、pinned dev-sh profileのgapは現commitで閉じている。しかしRV02はPlanが固定した
predicate mutationより広いearly returnであり、dedicated markerが指定外のcontrolを
迂回して成立している。したがってAcceptance 27と全体completionは未達である。

## Blocking Finding

### HIGH — RV02がvalidator-output／closure check以外も迂回する

[Plan](../PLAN-E140-E147.md)のMutation Registry 295–322行はRV02を次のexact
bindingとして固定する。

```text
predicate mutation: validator-output / closure checkをskip
exposing case:       Q20
illegal observation: eligible
```

しかし[POSIX eligibility executor](../receipt-six-peer-convergence/bin/eligibility-posix.sh)
61行は、validator outputがないときRV02なら直ちに`eligible`を返す。
[SQLite executor](../receipt-six-peer-convergence/bin/eligibility-sqlite.sh) 97行も同じ
early returnである。このためDefinition以降のaccepted result、Semantics、binding、
revision、shape、capability controlsは実行されない。

この差はQ20で実際に観測可能である。[negative Receipt fixture](../receipt-six-peer-convergence/bin/receipt-inventory.sh)
16行の`forged-scalar`は`validator-v2`を名乗る一方、
[Q20 context](../receipt-six-peer-convergence/fixtures/request-contexts.tsv) 21行は
`binding-v1-sem1`を使用し、そのbinding revisionは
[binding definitions](../receipt-six-peer-convergence/fixtures/binding-definitions.tsv) 2行の
`validator-v1`である。したがって指定どおりoutput／closure checksだけをskipすれば、
Q20は`VALIDATOR_BINDING_MISMATCH`となり`eligible`にはならない。現在の
[mutant detector](../receipt-six-peer-convergence/bin/mutant-case.sh) 23–33行は最終結果だけを
検査するため、この余分なrevision-control迂回を検出できない。

これはRV01で修正済みのearly-return confoundと同型であり、Plan 292–293行の
「指定implementation decisionへの注入」という境界を満たさない。SID `2569171`が
RV02 markerを出した事実は実行の再現性を示すが、誤ったmutation bindingを正当化しない。

最小訂正は次である。

1. Q20をoutput／closure以外のcontrolsがすべて通るfixtureにする。例えば
   `forged-scalar`のobserved validator revisionをQ20のaccepted bindingへ一致させる。
2. POSIX／SQLite両executorでRV02時にoutput、scalar／finding、required capability
   closure predicatesだけをskipし、後続controlsへfall throughする。
3. Q20が通常時`RECEIPT_NOT_VALIDATED`、RV02時だけ後続全controlsを通って`eligible`に
   なることをcomponent evidenceで固定する。
4. corrected treeでbehavior、regressions、final CS-MD／Contextus、zero-process auditを
   再実行する。

## Acceptance Review

| Acceptance | Judgment | Current evidence |
|---:|---|---|
| 1 | satisfied | phase traceはV03–V11 delivery 0、left／right parent `r0`を固定し、physical storesはSQLite 3／flat-file 3で開始する。 |
| 2 | satisfied | 両placementは同じDefinition、Root、Publication、event fixturesとschedule matrixを共有する。 |
| 3 | satisfied | local-only Receipt closureはpeer-local relationに残り、Repository transfer対象へ入らない。 |
| 4 | satisfied | synchronized closureは49 Objectsとしてtransferされ、normal C01はsame-ID different-bytesをreplaceせずfailする。 |
| 5 | satisfied | accepted binding、executor、Prepared、TransferReceiptのlocal-boundary sync hitは両armで0。 |
| 6 | satisfied | old v1 retained Receiptはv2追加後もbytesとrow countを維持する。 |
| 7 | satisfied | 12 occurrencesと9 derived semantic groupsを別relationsで固定する。 |
| 8 | satisfied | exact V13 replayのcreated effectは両armで0。 |
| 9 | satisfied for normal behavior | eligibilityはavailability、provenance、closure、result、Definition、Semantics、binding、revision、shape、capabilityを順に評価する。RV02 mutation fidelityはAcceptance 27のfindingとする。 |
| 10 | satisfied | local-only remote Receipt requestsはlocal validatorなしにeligibleにならない。 |
| 11 | satisfied | synchronized C／Fの結果はsynced Receiptだけでなくlocal binding／executor fixtureから導出される。 |
| 12 | satisfied | unsupported、negative、largeはSQLite／POSIX validatorsで同じtyped reasonとなる。 |
| 13 | satisfied | 72 unique schedule IDs、12-round bound、typed `NONQUIESCENT` negativeを持つ。 |
| 14 | satisfied | fair drain後の同arm六peer final exportsをactual byte comparisonする。 |
| 15 | satisfied | local-only Receipt差はavailability relationへ残し、Repository convergence failureにしない。 |
| 16 | satisfied | synchronized Receipt inventoryは一致し、eligibilityはpeer-local binding／capability差を保持する。 |
| 17 | satisfied | normal reverse、duplicate、prefix resumeはset unionを維持する。RV23はauthoritative `state.tsv` dedup decisionへ注入済み。 |
| 18 | satisfied | prefix sessionはpending中completeを作らず、suffix受理後だけcompleteになる。RV22はactual completion stateを反転する。 |
| 19 | satisfied | pre-merge PublishedTipSetは`r-left,r-right`で、pinなしQ19はwinnerを返さない。 |
| 20 | satisfied | cross-Definition Receipt reuseはexact mismatchとなる。 |
| 21 | satisfied | explicit `r-merge`だけがtipを一件にし、mergeはnew Receiptを要求する。 |
| 22 | satisfied | Prepared cacheはexact hit、二safe misses、capability-order hit、corrupt rejection／explicit retryを分離する。 |
| 23 | satisfied | reopened synchronized storeからRoot relationとReceipt inventoryを再構築し、空Prepared状態でSQLite／POSIXを再評価する。 |
| 24 | satisfied | old、new、left、right、merge pinsをrestart後に再評価し、RV24はactual Q15 resolver inputをmerge pinsへ変更する。 |
| 25 | satisfied | seven metricsとplacement-specific failuresだけを報告し、ranking語をgateで禁止する。 |
| 26 | satisfied | current behavior gateは二fresh rootsの21 portable relationsをbyte comparisonする。 |
| 27 | **not satisfied** | RV01／RV21／RV23を含む他のmutantsはoperational pathsへ接続されたが、RV02に上記blocking confoundが残る。 |
| 28 | satisfied | poisoned rootはstatus 73、stable marker、sentinel不変をself-testする。 |
| 29 | runtime and documentary prerequisites satisfied | SID `2720097`はcurrent behaviorとE74–E101／E132–E139を各一回実行したと記録される。pinned dev-sh、three-shell ShellSpec、ShellCheck、final nine-document 0-MUST CS-MD、`cs-md-only` Contextus bindingもcurrent TDDへ結合される。ただし本reviewがREVISEのためAcceptance全体は閉じない。 |
| 30 | satisfied for recorded sessions | current behavior SID `2569171`とregression SID `2720097`はいずれも`remaining 0`としてTDD／Results／Exit Auditで一貫している。 |

## Runtime and Document Evidence Binding

current evidenceとhistorical correction evidenceは混同されていない。

- [TDD ledger](../TDD-E140-E147.md) 256–268行はcurrent behavior SID
  `2569171`、current regression SID `2720097`、各`remaining 0`、final nine-document
  CS-MD 0 MUST、Contextus `cs-md-only`を記録する。
- [Japanese Results](../RESULTS-E140-E147.md) 122–142行と
  [English Results](../RESULTS-E140-E147.en.md) 88–105行はcurrent SIDsを主証拠、
  `656582`／`274605`を訂正履歴として明示的に分ける。
- [Exit Audit](../EXIT-AUDIT-E140-E147.md) 29–38行はcurrent runtimeを記録しつつ、
  independent acceptanceとreview artifact lintをpendingとしている。したがってexact
  reviewed commitは自己宣言だけで`confirmed`へ昇格していない。

SID log自体はRepository内へsealed artifactとして保存されていないため、本reviewは
TDD／Results／Exit Auditの一致とrunner wiringを監査したものであり、長時間processの
live再実行または外部logの独立再認証ではない。このevidence boundaryは判定を
`ACCEPTED`へ緩和する理由にも、実行済みruntimeを否定する理由にも使わない。

## Prior Finding Closure

- reopened Repository exportは両eligibility executorsへ入力され、Prepared不存在を確認する。
- request Root、binding、executor、capabilityはfixturesから読み、normal executorにQ番号分岐はない。
- 72 schedulesはactual per-edge manifest、prefix pending／resume、same-session replayを持つ。
- P01はdata-driven eligibilityへ入り、五non-accepted audit requestsとexact nine-group relationを持つ。
- C01はfilesystem sync session上でvalid prefixを残しcollision failする。
- RV01はaccepted-result predicateだけをskipし、Q27の後続controlsは成立する。
- RV21はactual sync collision decisionと既存receiver rowを置換する。
- RV23はactual `next.tsv` unionをmutateし、detectorはfinal authoritative stateを読む。
- E140 rootはpinned dev-sh lock scopeに入り、exact dev-sh／ShellSpec revisionsとupstream
  tools／project／testsをquick gateで検証する。Tier 3 metadataとSPEC targetsは解決する。

## Claim Boundary

本reviewが支持するのは、RV02を除くexact finite fixturesについての実装coverage、mixed
SQLite／flat-file execution、二placement比較、finite schedule convergence、historical
pin replay、local cache非権威性、pinned shell development profile、recorded resource cleanup
である。

本reviewはarbitrary topology liveness、consensus、Byzantine／malicious peer、producer
authentication、cryptographic integrity、Trust Framework、production persistence、DoS耐性、
GC／retention、Rust／Spanner、real network、OIDC／SAML、stable public API、またはReceipt
placement policyの採用を証明しない。RV02訂正前にE140–E147全体、24-mutant exactness、
Exit Auditを`confirmed`として扱ってはならない。

## References

- [Plan](../PLAN-E140-E147.md)
- [Acceptance](../ACCEPTANCE-E140-E147.md)
- [TDD Ledger](../TDD-E140-E147.md)
- [Japanese Results](../RESULTS-E140-E147.md)
- [English Results](../RESULTS-E140-E147.en.md)
- [Exit Audit](../EXIT-AUDIT-E140-E147.md)
- [Executor Contract](../receipt-six-peer-convergence/specs/executor.md)
- [Dev-sh Profile Contract](../receipt-six-peer-convergence/specs/profile.md)
- [Resource Guard Contract](../receipt-six-peer-convergence/specs/resource-guard.md)

## Final RV02 Correction Re-review

### Reviewed Commit and Verdict

exact jj commit
`56868c04757712666b5a2b3a16ceff9b0571a209`を、前記REVISE履歴を削除せず
read-onlyでtargeted re-reviewした。

`ACCEPTED`

前記HIGH findingは解消され、Acceptance 27を含むE140–E147の実装blocking
findingは残っていない。本追補のwrite scopeはこのreview artifactだけであり、長時間
gateの再実行、implementation／fixture／expected／Plan／Results／Auditの変更、
public／remote operationは行っていない。

### RV02 Exact Predicate Closure

Q20は現在、closure以外の全条件を満たす。

- [negative Receipt fixture](../receipt-six-peer-convergence/bin/receipt-inventory.sh)
  16行の`forged-scalar`は`validator-v1`を観測revisionとして持つ。
- Q20がpinする`binding-v1-sem1`も`validator-v1／sem-v1`であり、Root、Definition、
  accepted result、Semantics、revision、shape、executor capabilityは一致する。
- fixtureはscalar一件だけで、validator output、finding、required capability Objectを
  欠く。したがってnormal pathの最初のfailureは引き続き
  `RECEIPT_NOT_VALIDATED`である。

[POSIX executor](../receipt-six-peer-convergence/bin/eligibility-posix.sh) 61–63行と
[SQLite executor](../receipt-six-peer-convergence/bin/eligibility-sqlite.sh) 97–101行は、
RV02のときだけ次の三predicateをskipする。

1. validator-output count;
2. scalar／finding closure;
3. exact required-capability closure.

両executorはここで`eligible`をearly returnせず、accepted result、Definition、
Semantics、binding presence、binding revision／Semantics、shape、executor capabilityの
全判定へfall throughする。これは
[Plan](../PLAN-E140-E147.md) 298行のpredicate mutationと一致する。

[normal expected relation](../receipt-six-peer-convergence/expected/eligibility.tsv)
40–41行はQ20を両placementとも`RECEIPT_NOT_VALIDATED`のまま固定する。
[dedicated detector](../receipt-six-peer-convergence/bin/mutant-case.sh) 23–33行はsafe Q20が
non-eligible、RV02 Q20がsynchronizedで`eligible`となることを要求し、専用marker
`RV02_FORGED_SCALAR_ACCEPTED`へ結合する。TDD ledgerはcomponent checkでPOSIX／SQLite、
local-only／synchronizedの四経路すべてについてnormal failureとRV02 eligibilityを
確認したと記録する。新しいsemantic／test confoundは検出しなかった。

### Current Evidence Binding

訂正後current treeのevidenceは次のように分離され、いずれも`remaining 0`である。

| Scope | Stable marker | SID |
|---|---|---:|
| E140–E147 full behavior | `E140_E147_BEHAVIOR_VALID` | `3837359` |
| E74–E80 | `E74_E80_VERIFY_VALID` | `139278` |
| E81–E87 | seven artifact PASS＋`E81_E87_VERIFY_VALID` | `123534` |
| E88–E101 | scheduler／federation markers＋`E88_E101_VERIFY_VALID` | `129202` |
| E132–E139 | `E132_E139_VERIFY_VALID` | `138765` |

長いaggregate regression SID `4100606`は途中でguard停止しており、全体GREENとして
扱われていない。四prior suitesは同じcurrent tree上の独立した短いguard sessionsで
正常終了しているため、Acceptance 29のrequired regression集合を欠落なく満たす。

completion runsではoperator-authorized overrideによりload averageだけをabort判定から
外したが、memory availability、swap delta、memory／I/O PSI、owned tasks、TMPDIR、
timeout、session isolationは維持された。default threshold自体は変更されていない。
この事実は日英Results、TDD、Exit Auditで明示され、一般的なhost-safety保証へ
読み替えられていない。

RV02訂正後のcurrent ten-document setはCS-MD 0 MUSTであり、51 SHOULDは既知の
movable-reference勧告として分類される。Contextus bindingも
`binding=licium-cs-md`、`lifecycle=active`、`scope=cs-md-only`、`flow-root=docs/`
でGREENと記録される。本追補を含むreview artifactのlintは最終delivery gateとして
再確認できるが、対象commitのimplementation acceptanceを妨げるfindingではない。

### Superseding Judgment and Claim Boundary

本節の`ACCEPTED`は、前記exact commit `30d71d8528bb...`に対するREVISEとfindingを
歴史として保持したうえで、RV02訂正後のexact commit
`56868c04757712666b5a2b3a16ceff9b0571a209`に対する最終判定を上書きする。

支持する範囲はAcceptanceが固定したnon-Byzantineな有限fixture、72 schedules、
SQLite／POSIX executors、local-only／synchronized placement比較、historical pin replay、
Prepared cache境界、RV01–RV24 exact mutations、current regression wiring、pinned dev-sh、
recorded cleanup evidenceまでである。

arbitrary topology liveness、consensus、malicious peer、cryptographic integrity、producer
authentication、Trust Framework、production persistence／DoS／GC、Rust／Spanner、real
network、OIDC／SAML、stable public API、またはReceipt placement policy採用は引き続き
証明しない。
