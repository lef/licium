---
Type: RESULT
Updated: 2026-08-10T00:00:00+09:00
Status: confirmed
Tags: licium, result, validation-receipt, six-peer, convergence, multi-head, e140, e147
Description: E140–E147で観測したValidation Receipt配置、六peer収束、historical replay、cache、mutationの詳細結果。
---

# E140–E147 Results

## Verdict

Validation Receiptをpeer-local observationに留める方式と、immutable Repository Object候補として同期する方式は、
同じversioned Repository substrateの上でどちらも実装できた。SQLite三peerとflat-file三peerを混在させたexact
six-peer fixtureでは、72 schedulesすべてが有限roundで収束した。Receiptを同期しても、それだけでauthority、
eligibility、Published Headにはならなかった。

これは、Liciumのcoreをprotocol固有IdPや特定backendではなく、immutable Objects、explicit pins、derived
evaluation、local execution conditionsを分離するIdentity Store／Evaluation Engineとして構成できるという証拠を
増やす。ただし一般multi-master consensus、Byzantine peer、暗号学的Receipt、production persistenceやDoS耐性を
証明しない。

## Placement comparison

両armは12 validation executions、12 Receipt occurrences、9 semantic groups、同じDefinition／Root／Publication／
event orderを共有した。違いはReceipt closureの配置だけである。

| Metric | local-only | synchronized |
|---|---:|---:|
| Common Repository Objects per peer | 15 | 15 |
| Receipt Repository Objects per peer | 0 | 49 |
| Peer-local Receipt rows total | 49 | 0 |
| Validation executions | 12 | 12 |
| Replay-created effects | 0 | 0 |
| Portable eligible requests | 6 | 14 |
| Capable local accepted revalidations absent from ledger | 4 | 0 |

この表はrankingではない。local-onlyはReceiptを同期しない代わりにremote利用時の再validationが必要になる。
synchronizedは再利用可能性を増やす代わりに49 Repository Objects per peerを保持する。どちらでもaccepted binding、
executor capability、PreparedDefinition、TransferReceiptはpeer-localのままである。

## Validation and eligibility

SQLiteとPOSIXの独立validatorは12 eventsについてaccepted 7、retained 2、rejected 3で一致した。独立eligibility
executorsも27 requests × 2 placementsの54 rowsすべてで一致し、eligibleは20 rowsだった。rejected／retained
Receiptがeligibleになった件数は0である。

eligibilityにはrequest pin、Receipt availability、validator-produced output、complete closure、accepted result、
exact Definition／Semantics／validator revision／shape、local accepted binding、executor capabilityの一致を要求した。
scalar-only forged Receiptとrequired capability欠落Receiptは別reasonで拒否された。Receiptが同期済みでも、Fの
binding不足やEのcapability不足はlocalな拒否として残った。

## Receipt lifecycle and replay

unknown schemaをretainedとしたold v1 Receiptを残したまま、new v2 accepted Receiptを追加できた。old closureの4
rowsはbyte不変で、exact V05 delivery replayはReceipt occurrenceもeffectも増やさなかった。同じ意味を持つV01／
V02は別occurrenceとして保存され、semantic groupingだけが同値を表した。

restart後はPrepared cacheを空として再構築し、old、new、left、right、mergeのexplicit pinsをcurrentへ読み替えず
同じeligibility／Viewへ戻せた。cache keyはReceipt、Definition、Semantics、shape、sorted capability setを含み、
wrong Receipt／Definition／Semantics／shapeはsafe miss、exact corrupt payloadはportable resultなし、明示eviction後の
retryはbaselineへ戻った。

## Six-peer schedules and publication

`topology × order × duplicate × checkpoint × placement`の72 schedulesはすべてuniqueだった。last-change／
zero-change confirmation roundは次で、全件12-round limit内だった。

| Topology | Initial | Post-merge |
|---|---:|---:|
| ring | 5／6 | 5／6 |
| star | 2／3 | 2／3 |
| asymmetric-strong | 4／5 | 4／5 |

forward／reverseで同じround数となり、exact duplicate、prefix interruption／resumeはinventoryを増幅しなかった。
prefix-oneでは先頭Object受理後のpendingはlocal-only 2／synchronized 7で、その間にcomplete TransferReceiptは
存在せず、同sessionのsuffix受理後だけcompleteになった。bounded
one-round controlはtyped `NONQUIESCENT`で失敗した。

partition中にr0から独立に作った`r-left`／`r-right`は両方保存され、pre-merge PublishedTipSetは二Headsだった。
lexical winnerやambient Headは選ばず、explicit `r-merge`だけがtip setを一Headへ収束させた。Receipt Objectはtipに
ならず、merge Definitionにはnew Receiptが必要だった。

## Physical and local boundaries

SQLite A／B／Cとflat-file D／E／Fは別physical storesとして開始した。fair drain後、各armの同期対象exportは六peerで
byte-identicalになった。local-onlyのReceipt差はRepository convergence failureに数えず、synchronizedでは49 Receipt
Objectsも一致した。

accepted binding、executor capability、PreparedDefinition、TransferReceiptをlocal observation namespaceへseedし、
actual cut／plan／transferを通した結果、remote Repository hitは全category 0だった。same Object ID／different bytesの
C01はvalid prefixを残したままwhole transferをfailし、receiver canonical bytesを変更せずcomplete receiptを作らなかった。

## Mutation evidence

RV01–RV24はliteralなsafe／illegal labelの比較ではなく、実装中の各decision pointへ一件ずつ注入した。eligibility
checks、revalidation replacement、occurrence collapse、replay amplification、local export、tip selection、cache key、
collision replacement、premature completion、duplicate append、historical reinterpretationの全24 mutantsが指定caseで
違法観測を生成し、専用markerでkillされた。generic final-report mismatchはkill evidenceに使っていない。

## Corrections observed during completion

情報を削除せず、次の訂正をTDD ledgerとjj historyに残した。

1. 初期GREENはprefix／probe／restart／dual executorなどを十分に実行しておらず、mutationもliteral labelだった。
   independent coverage auditの`REVISE`を受け、expected-firstで不足relationsを凍結してから実装した。
2. 最初のlong aggregateはprior `verify-all`を再帰的に反復しhost loadを上げた。nested aggregateを除去し、
   quick／behavior／regressionsとowned-session resource guardへ分離した。
3. duplicate controlが同一fileを読みながら追記し得る形、tips awkのarray／scalar名衝突、scenarioの誤ったliteral
   `+`引数をstatic／component testで訂正した。
4. SQLite eligibility closureがrequested Definitionのcapabilitiesを参照していたため、Receipt自身のDefinitionでclosureを
   検証してからrequest mismatchを判定するよう訂正した。bindingもReceiptの実Semanticsへ結び直した。
5. comparison集計が同じfile pathを二度指定して`FILENAME`で区別し、synchronized rowsを消費できなかった。二placementを
   一走査で別配列へ集計するよう訂正した。
6. final independent reviewはrestart再評価、data-driven pins、actual schedule sessions、一部mutation injection、
   non-accepted audit、semantic grouping、C01 sessionを不足として`REVISE`を返した。request context／binding／executor／
   Root relationsをfixture化し、Q番号分岐を除去した。reopened storeをSQLite／POSIXで再評価し、P01とTransferReceiptを
   actual session stateへ接続し、5 non-accepted requestsと9-group relationを追加し、C01をactual sync sessionへ移した。

## Executed evidence

### Post-review revalidation status

### RV02最終訂正とcurrent-tree再実行

後続のexact-commit reviewは、RV02がvalidator output／closureだけでなく後続のrevision／binding checksまで
early returnで迂回していることを新たに指摘した。これはRV02の指定predicate mutationとして不十分だった。
Q20をそれ以外の条件ではeligibleとなるfixtureへ訂正し、POSIX／SQLite両executorでvalidator output、scalar／finding
closure、capability closureだけをskipして後続判定へfall throughさせた。normal Q20は引き続き
`RECEIPT_NOT_VALIDATED`、RV02 Q20だけが両placement／両executorでeligibleとなり、専用marker
`RV02_FORGED_SCALAR_ACCEPTED`でkillされた。

この訂正後のcurrent treeでは、full behaviorが`E140_E147_BEHAVIOR_VALID`、SID `3837359`、remaining 0でGREEN。
長いaggregate regressionはcurrent behaviorとE74–E80完了後に外部pressureでguard停止したため、全体GREENとは扱わない。
代わりに同一current treeの各suiteを短い独立guard sessionで再実行し、すべて正常終了した。

- E74–E80: `E74_E80_VERIFY_VALID`、SID `139278`、remaining 0;
- E81–E87: `E81_E87_VERIFY_VALID`、SID `123534`、remaining 0;
- E88–E101: `E88_E101_VERIFY_VALID`、SID `129202`、remaining 0;
- E132–E139: `E132_E139_VERIFY_VALID`、SID `138765`、remaining 0。

実行時はoperatorの時間制約によりload平均だけをabort対象から明示overrideし、memory availability、swap delta、
memory／I/O PSI、owned tasks、TMPDIR、timeout、session isolationは維持した。既定のload thresholdは変更していない。
以下のSID `2569171`／`2720097`をcurrentと呼ぶ旧記述は、その時点の訂正段階を示す履歴であり、この節が
最終current-tree evidenceとして優先する。

SID `656582`以後のindependent final reviewで、RV01／RV21／RV23のinjection pathとE140自身のpinned dev-sh
profileを訂正した。各component、targeted independent re-review、pinned profile、post-correction guarded quickはGREEN。
その後、current corrected treeのfull behaviorもSID `2569171`でGREENとなり、両fresh-root、21 relations、RV01–RV24、
resource remaining 0を再確認した。current regressionsはSID `2720097`でcurrent behavior、E74–E101、E132–E139を
各一回通してGREENとなった。以下の旧SIDは訂正過程の履歴証拠として保持する。

- validators: 12 events、SQLite／POSIX一致、accepted 7／retained 2／rejected 3;
- eligibility: 54 rows、SQLite／POSIX一致、eligible 20、non-accepted誤昇格0;
- Receipt closure: 12 occurrences／49 Objects、9 derived semantic groups;
- schedules: 72／72 quiescent、72 control rows、bounded `NONQUIESCENT` control 1;
- physical stores: 2 placements × 6 peers、mixed SQLite／flat-file exports一致;
- restart replay: Prepared＋old／new／left／right／mergeの6 cases;
- mutants: RV01–RV24すべてactual decision mutationでkill;
- portable reports: 21 scenario relations＋1 mutation relation;
- current corrected guarded behavior: GREEN、SID `2569171`、remaining 0;
- current guarded regressions: E74–E101、E132–E139 GREEN、SID `2720097`、remaining 0;
- historical corrected guarded behavior before final mutation corrections: SID `656582`、remaining 0;
- prior guarded regressions: E74–E80、E81–E87、E88–E101、E132–E139 GREEN、SID `274605`、remaining 0;
- host safety: completion runsはswap 0、resource breach 0。

## Claim boundary

Supported:

- exact finite fixturesではReceipt placementをRepository convergenceから分離できる;
- immutable Receipt closureを同期してもlocal binding／capabilityをauthority境界として維持できる;
- duplicate、interruption、reverse order、restartを跨いでexplicit historical pinsを再現できる;
- offline multi-Headを保存し、explicit mergeだけで収束させるモデルをmixed backends上で実装できる。

Unsupported:

- arbitrary topology／unbounded liveness、consensus、Byzantine behavior、network partitions一般;
- authenticated producer identity、signature、Trust Framework、cryptographic integrity／agility;
- production storage、GC／retention、DoS resistance、performance／capacity recommendation;
- Rust types、Spanner、real network、OIDC／SAML protocol behavior、stable public API。

## References

- [Plan](PLAN-E140-E147.md)
- [Acceptance](ACCEPTANCE-E140-E147.md)
- [TDD Ledger](TDD-E140-E147.md)
- [Exit Audit](EXIT-AUDIT-E140-E147.md)
