---
Type: RESULT
Updated: 2026-08-11T00:00:00+09:00
Status: confirmed
Tags: licium, result, core-v1, integration, repository, receipt, oidc, mutation, living-tests, e148, e155
Description: E148–E155 Core Contract v1統合のcomponent観測、訂正、未完了gate、支持範囲を保存する日本語canonical Results。
---

# E148–E155 Core Contract v1 Integration Results

## 暫定判定

E67–E147で個別に検証してきたRepository、Validation Receipt、pinned Evaluation、Result、Effect、Publication、
multi-Head、sync、restart replayを、一つのbackend-neutralな実験lifecycleへ接続できた。A=SQLite、B=flat file、
C=SQLiteという三つのfresh physical storesで、`local-only`と`synchronized`の二つのReceipt placementを同じ
common/domain fixturesに対して実行した。placement-neutralなportable relationsはplacement間で一致し、eligibilityの差は
Receiptの所在とそれに伴うlocal revalidationとして明示された。

これはcomponent-levelの暫定判定である。final guarded gates、living-test extended regressions、CS-MD、Contextus、
final implementation reviewはまだ完了証拠がなく、E148–E155全体をacceptedまたはconfirmedとはしない。

## 接続されたlifecycle

実装したexperiment-local envelopeは次の境界を維持した。

```text
Objects -> complete Root -> Definition validation -> Validation Receipt
        -> pinned Evaluation -> optional Result persistence
        -> accepted Effect -> Transition / Decision Observation / new Root
        -> separate Publication -> HeadSet -> synchronization
        -> explicit merge -> restart / historical replay
```

ordinary EvaluationはRepository、Result store、Observationを書き換えない。`record-result`はlocal Resultだけを保存し、
Effectを暗黙適用しない。accepted Effectはassociation、Transition、Decision Observation、complete Rootの四Objectsを
一まとまりとして追加するが、Publicationは含まない。stored Root、rejected Publication、accepted Publicationを別々に
観測でき、HeadSetが変わるのは最後のaccepted Publicationだけだった。

Resultからassociation、Transition、Decision Observation、new Rootへ到達し、さらに別のPublicationへつながる追跡関係を
本実験では英語のまま`causal path`と呼ぶ。`effect-left`、`effect-right`、`effect-merge`の各pathはfrozen relationで
個別IDに結び付けられた。merge pathだけはfixture-localな`merge-choice`として`assoc-language-ja`を明示し、arrival、
lexical order、ambient priorityからwinnerを推測しなかった。

## 二つのReceipt placement

`local-only`ではA、B、Cがそれぞれ`receipt-main-A／B／C`をpeer-localに作る。Bはexplicit local validation後に
eligibleとなる。Cはexplicit local validation後も`CAPABILITY_MISSING`であり、local capability追加後に初めてeligibleに
なる。

`synchronized`ではAが作った`receipt-main` closureをRepository ObjectsとしてBとCへ同期する。Bは同期後にeligibleだが、
CはReceiptを持っていても`CAPABILITY_MISSING`のままであり、local capability追加後にeligibleになる。Receiptの同期は
authorityやcapabilityの同期ではない。

両placementとも、local binding、executor capability、Prepared cache、TransferReceiptはRepository exportへ現れない。
Cへのcapability追加前後でRepository exportはbyte不変だった。Definition mismatch、Semantics mismatch、validator mismatch、
output-shape mismatchはそれぞれ固有statusとなり、missing／incomplete Root、missing／wrong-kind Definition、unsupported
Semanticsはprecedenceに従うtyped failureだけを返し、partial Resultを残さなかった。

## Identity View、分岐、replay

二つのsource occurrencesは一つの`entity-lef : display-name : lef` associationへ収束した一方、source occurrences二件と
provenance links二件を保持した。Sourceに存在する`SECRET-E148`はselected View、Result、OIDC surfacesへ出なかった。

Bの`root-left`は`preferred-language=ja`、Cの`root-right`は`preferred-language=en`を持つ。同期後も両Rootを保存し、
HeadSetは二Headsとtyped `PREFERRED_LANGUAGE_CONFLICT`を返した。`root-merge`を保存しただけ、またはそのPublicationを
rejectしただけでは二Headsのままであり、explicit accepted Publication後だけ`root-merge`一Headへ減った。

duplicate ingest、reverse transfer、prefix-oneとsame-session resumeはinventoryを増幅しなかった。same-ID／different-bytes
transferはvalid prefixを保持しつつsessionをfailし、receiverの既存bytesを変更しなかった。Repository exportをfresh
SQLite peerへ再ingestし、fresh processとempty Prepared cacheから`root-base／left／right／merge`をexplicit pinで再評価した。
historical `root-left`はcurrent Headへ読み替えられず、同じViewと二provenance occurrencesへ戻った。

## actual CoreからOIDCまでの境界

integration tierはpinned Node 22.22.2、`oidc-provider` 9.11.1、`openid-client` 6.8.4を用いて、loopback上でactual
Authorization Code + S256 PKCE、ID Token validation、UserInfoを実行した。

direct Core pathはactual Core kernelでSQLite peerを初期化し、`root-base`を構築、Definitionをvalidationし、
`effect-left`から`root-left`を作り、pinned EvaluationのViewを`subject／display-name／preferred-language`へprojectする。
OIDC pathはそのdirect outputを入力として再利用しない。frozen identity bindingと同じbase/effect inputsから
credential -> account -> Entityを解決し、claims mapping直前のprojectionを独立に生成する。二つのprojectionをそれぞれ
independently authored `expected/oidc-projection.tsv`へ比較するため、相互比較だけで成立するcircular oracleではない。

invalid proof、wrong state、wrong nonce、wrong audience、subject substitutionは、各branchのpositive preconditionへ到達後、
固有markerとpostconditionで拒否された。redirect、token response、decoded claims、UserInfo、engine log、Core outputsを含む
検査surfaceで`SECRET-E148`を拒否し、Core relationsではOIDC、JWT、token、nonce、state、cookie、PKCE、client ID等の
protocol vocabularyを拒否した。これはOIDC semanticsをCoreへ導入したことを意味しない。

## Mutation evidence

`fixtures/mutations.tsv`は16のdecision mutation、exposing case、illegal observation、dedicated markerを固定する。
component runでは次を全てkillした。

| IDs | 壊す境界 | 検出した違法観測 |
|---|---|---|
| IV01–IV02 | ingest／collision | duplicateによるraw inventory増加、canonical bytes置換 |
| IV03–IV04 | Root／Definition validation | incomplete Root受理、unsupported DefinitionからResult生成 |
| IV05–IV06 | Receipt closure／local authority | forged Receiptのeligible化、capability前のeligible化 |
| IV07–IV08 | local export／selected closure | local row export、`SECRET-E148`漏洩 |
| IV09–IV10 | Evaluation／Result境界 | ordinary Evaluationのpersistent write、Result保存による暗黙Effect |
| IV11–IV12 | Effect／Publication境界 | partial Effect bundle、stored Rootの暗黙publish |
| IV13–IV14 | multi-Head／historical pin | ambient LWW、historical requestのcurrent置換 |
| IV15–IV16 | OIDC adapter／projection | CoreへのOIDC vocabulary漏洩、frozen oracleからのprojection drift |

IV01–IV14はportable quick側、IV15–IV16はOIDC integration側で実行する。detectorはmutant IDそのものを結果として読まず、
各mutationが作ったpersistent state、View、HeadSet、export、projectionの違法観測を専用markerへ変換する。

## Living tests

既存test assetは削除も置換もしていない。14-entry inventoryは各suiteのclaim、positive／negative witness、target decision、
failure postcondition、current／proposed disposition、parity evidence、tierを持ち、全参照が存在することをverifierで確認した。
current dispositionは全件`retained`である。

一部suiteのproposed dispositionは`refactored`だが、parity evidenceはまだ`pending`である。したがって現時点では
supersession、retirement、または同等以上のsemantic coverageへのmigration完了を主張しない。extended regressionsの
fresh executionもpendingである。

## 実装中に残した訂正

TDD ledgerは次の訂正を削除せず保持する。

1. requirements reviewはEffectとPublicationのcollapse、placement別eligibility、OIDCのcircular oracle、fixture／mutation
   不足、premature test migration、implicit merge priority等を指摘した。exact fixturesとindependent oracleを追加した後、
   exact commit `44920d3a`のrequirements re-reviewが`ACCEPTED`となった。
2. `validator-mismatch`が別failureに遮蔽されないよう、実在するwrong validator bindingをlocal fixturesへ追加した。
3. initial Receipt bindingはDefinition mismatchをReceipt unavailableと誤分類した。Receipt存在確認とbinding判定を分離した。
4. initial Effect reportはnegative validation用`root-incomplete`をaccepted Effect deltaへ誤算入した。Effect identitiesに属する
   `root-left／right／merge`だけを数えるよう訂正した。
5. IV09の`cmp`診断がmarker relationへ混入したため、persistent diffの判定をsilent comparisonへ訂正した。
6. initial direct projectorはfrozen fixturesを直接読んでいた。actual Core kernel、accepted Effect、pinned Evaluationを通る
   `root-left` projectionへ置き換えた。

## 現在のevidence status

観測済みcomponent evidence:

- both placement scenarios、validation precedence、Receipt binding、Effect negative controls、sync replay／collision controls;
- independent `expected/` relationsとのbyte equality;
- fresh SQLite reopenとempty Prepared cacheからのhistorical replay;
- 14-entry living-test manifest validation;
- IV01–IV14 portable mutations;
- actual OIDC positive flow、五negative controls、二independent projections、IV15／IV16。

まだpendingであり、GREENと記録しないevidence:

- final guarded quick／integration／all runsとowned-process remaining 0;
- relevant extended living-test regressionsとrefactoring parity;
- yash／dash／BusyBox sh、ShellCheck、pinned dev-shをまとめたfinal portability gate;
- CS-MD 0 MUSTとContextus `cs-md-only` binding evidence;
- independent final implementation reviewとExit Audit。

このため、実行count、guard session ID、final acceptance verdictは本書へ記録しない。

## Claim boundary

Supported at component scope:

- finite fixtures上で、SQLite／flat-fileを跨ぐ一つのCore lifecycleを二Receipt placementsで実行できる;
- synchronized Receiptをauthorityとせず、peer-local binding／capabilityを維持できる;
- Evaluation、Result persistence、accepted Effect、Publicationを別observationsとして追跡できる;
- offline二Headsをwinnerなしで保存し、explicit mergeとPublicationだけで一Headへ減らせる;
- explicit historical pinsからfresh reopen後に同じViewとprovenanceを再現できる;
- actual OIDC adapterをCore vocabularyへprotocol stateを逆流させず接続できる。

Unsupported:

- arbitrary topologyまたはunbounded liveness、consensus、Byzantine behavior、DoS resistance;
- crypto、authenticated producer identity、Trust Framework correctness、real network／TLS一般;
- production durability、performance、capacity、GC／retention;
- stable algebra、List、surface syntax、stable CLI／API／wire format;
- Rust types、Spannerその他production backendのconformance;
- final acceptanceまたはproduction readiness。

## Final gate closure

fixture authority補正後のexact commit `3420bb0924aa`で、guarded quickはSID `885238`、actual OIDC
integrationはSID `890955`、staticはSID `917327`でGREENとなり、全sessionがremaining 0を報告した。
staticはyash／dash／BusyBox shで各4 examples／0 failures、ShellCheck、exact dev-sh／ShellSpec revisionを確認した。

relevant living regressionsは別の逐次guarded session SID `751111`でE67、E74–E101、E118–E124、
E132–E147をGREENとし、`CORE_V1_EXTENDED_VALID`、remaining 0で終了した。全14 assetsの
current dispositionは依然`retained`であり、proposed refactoringのparity完了は未主張である。
CS-MDは0 MUST、Contextus bindingは`cs-md-only`でGREEN。独立final implementation reviewだけが
Exit Audit確定前の残るgateである。この節が上記の暫定pending記述に優先する。

## Initial final review後の訂正

exact commit `557286439644`に対する初回final implementation reviewは`REVISE`だった。H1はsubject substitutionが
actual adapter inputへ注入されず、wrong nonce／audienceがunrelated failureでもGREENになり得ることを検出した。
M2はIV15がactual loginを通らないsynthetic pathであることを検出した。訂正後はvalid tokenとcorrect expectationの
positive preconditionを先に確立し、対象inputだけを変更してexact error class／messageを検査する。subject substitutionは
actual adapter mappingで拒否され、case-local accepted mapping、UserInfo、Core relationが0件である。IV15もactual
Authorization Code + PKCE login後のadapter-to-Core relationへ注入する。

H2はmerge choice、source／provenance count、conflict、causal path、Effect deltaがfixtureまたはliteralを再出力して
false GREENになり得ること、M1はmerge Effectがfirst parentだけを検証することを検出した。訂正後はpinned choiceを
actual Repository associationへresolveし、source／provenance、conflict、causal fields、before／after Effect deltaを
actual stateから導出する。全base RootsをEffect ingest前に検証し、missing second parentはtyped failureかつRepository
delta 0となった。

normal-path訂正だけではwrong decisionの到達性を示さないため、IV01–IV16とは別に三つのtargeted controlsを追加した。
`occurrence-collapse`はactual Evaluation countを2から1へ変え、source reportの1とRepository provenance linksの2を直接読む。
`wrong-merge-choice`は実在する`assoc-language-en`を選び、producer-local Result languageの`en`とcausal report
merge choiceの`assoc-language-en`を読む。
`wrong-causal-link`はmerge Decision Observationのactual `used-result`を`result-right`へ変え、Repository Objectと
actual-field-derived causal reportの双方で読む。三件は専用expected markerへ一致し、generic exit status、control flag、
report後編集をevidenceに使わない。

H3は14件を`retained`としながら7 entrypointsしかaggregateから実行されないことを検出した。訂正後はliving-test
inventory自身が唯一のrouting authorityとなり、`quick=1`、`integration=1`、`extended=10`、`extended-heavy=2`を各tierで
exactly once実行するrouteを持つ。proposed dispositionが`refactored`でもparity `pending`のassetはretainedのままであり、代替完了とは
扱わない。初回reviewとこの訂正履歴は削除せず、同じreview artifactの最終re-reviewへ渡す。

## Post-review evidence status

この節が旧`Final gate closure`と、それ以前のpending／GREEN記述に対する現行status authorityである。旧節は
初回final review前の実行履歴として残す。

- guarded quick: exact commit `89779a473b74`、retained `core-v0` invocation 1、三derived controls、
  `CORE_V1_QUICK_VALID`、SID `1907316`、remaining 0;
- guarded static: 同commit、pinned dev-sh、ShellCheck、yash／dash／BusyBox sh各4 examples／0 failures、
  `CORE_V1_STATIC_VALID`、SID `1906522`、remaining 0;
- guarded integration: exact commit `a6b9872118cc`、actual OIDC四relations、prior protocol proof 63 suites、
  retained invocation 1、`CORE_V1_INTEGRATION_VALID`、SID `2148128`、remaining 0;
- guarded extended: exact commit `1805594154e1`、10 retained entrypoints各invocation 1、
  `CORE_V1_EXTENDED_VALID`、SID `1256473`、remaining 0。後続実装変更はこのtierのrouting／entrypointsへ影響しない;
- extended-heavy: 4時間guarded run内でbackend-conformanceがsealed session、full gate、negative self-testsを完了し、
  retained `PASS invocation=1`を得た。同runはreceipt開始後にtimeoutしたため、receiptだけをfresh guardでresumeし、
  behavior gateと三shellをGREEN、SID `2496820`、remaining 0で完了した。二entrypointsはsuccessful evidenceを持つが、
  単一aggregateの`CORE_V1_EXTENDED_HEAVY_VALID`は得ていない;
- refactoring parityは全該当assetで`pending`のままであり、migration完了を主張しない;
- post-review文書10 filesはCS-MD 0 MUST／26 SHOULD、Contextus `cs-md-only` bindingでGREEN。independent
  correction re-reviewだけがpendingである。

したがって、14 retained entrypointsすべてにfresh successful evidenceがあるが、heavyの分割resume boundaryとfinal reviewが
残るため、E148–E155全体のfinal acceptanceはまだ主張しない。

## Final acceptance

independent correction re-reviewはexact commit `ca9571ac43fe`についてH1–H3／M1–M2を全件resolved、Acceptance
1–38を全件`ACCEPTED`と判定した。split heavy evidenceは、一つのaggregate markerを捏造せず、二つのmanifest
entrypointsそれぞれにfresh successful evidenceがあるため受理された。本Resultsのstatusを`confirmed`とする。

## References

- [Plan](PLAN-E148-E155.md)
- [Acceptance](ACCEPTANCE-E148-E155.md)
- [TDD Ledger](TDD-E148-E155.md)
- [English Results](RESULTS-E148-E155.en.md)
