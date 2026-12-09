---
Type: ACCEPTANCE
Updated: 2026-08-21T00:00:00+09:00
Status: active
Tags: licium, acceptance, causality, observation, resolution, cache, federation, e186, e193
Description: E186–E193の因果coverage、Observation、resolution、cache、algebra、分散／Federation、restart、cold-startの受理条件。
---

# E186–E193 Acceptance Contract

## Causal and Executor Boundary

1. base `8b644c17b897`のexact four-fixture authority inventoryと、本batchのsemantic fixturesをpath／blob identityへbindする。legacy fourのcausal fieldsはexisting exact executable evidenceへbindし、新規fixtureの全columnはcausal、semantic identifier、presentation、metadataのいずれかにexactly once分類する。
2. display labelの単一点renameと、semantic identifier closure全体のconsistent alpha-renamingを分け、どちらもnormalized meaningを変えない。
3. 新規causal fieldはfieldごとに一つのactivating witnessを持ち、その単一点変更はactual predicate、state transition、generated artifact、typed failureのいずれかを変える。fixture単位の代表witnessだけでは受理しない。
4. 未観測のcausal field、case IDによるanswer lookup、report後編集、expected／peer executor runtime readを拒否する。
5. POSIX／SQLiteは独立にactual stateを構築し、portable reportsがbyte-identicalになる。
5a. Observation、cache、restartはfixture boolean／case descriptionからreportを直接構成せず、flat-file stateとSQLite transaction stateを実際にcreate／mutate／reopenして観測する。

## Observation Materialization

6. collision OutcomeはObservation保存成否に関係なくcallerへ返る。
7. persisted Observationはordinary dataとしてexplicit audit Rootへ入り、triggering Identity Sourceへ自動混入しない。
8. 後続Definitionがexplicitに選択した場合だけObservation dataをEvaluationできる。
9. Observation保存失敗はpersistence attempts 1、recursive attempts 0で停止し、元Outcomeを失わない。
10. Observation自身のsame-ID／different-bytesはraw audit candidatesを両方保持し、eligible audit Viewをtyped representation collisionにする。そのcollisionを再帰Observationへ変換しない。
11. six peersはduplicate replay後もper-peer occurrence provenanceを失わずObservation inventoryへ収束する。

## Resolution Algebra

12. 2、3、4 candidatesと二つの独立colliding IDsをraw inventoryで保持する。
13. 一方のIDのresolutionは他方のcollisionを暗黙解消しない。
14. 同じparents／same choice／same exact Rootは冪等、different opaque Rootsはcontentsが同じでも別Headsである。
15. same parents／different choicesのconcurrent resolutionsはmulti-Headとなる。
16. `{A,B,C}`にparents `{A,B}`のaccepted resolution `R`を加えたHeadSetは`{C,R}`である。後からAだけをparentにするstale accepted Root `S`を加えてもR／Cを消さず、exact DAGから`{C,R,S}`を導く。
17. accepted explicit resolution PublicationだけがそのAuthority Domainのdeclared ancestorsを縮約する。
18. resolution後のaccepted new conflicting candidateは新しいHead／collisionを再び導き得る。
19. resolution-of-resolutionは全競合Headsをexact parentsへ含む場合だけsingle Headへ進める。
20. 全candidate、branch Roots、intermediate Results、resolution Rootsを全historical cutsでreplayできる。

## Result Cache and Stale Reads

21. exact old snapshotをpinしたcached Resultはhistorical Resultとして利用できる。
22. new Headを要求するreadへold Resultをambient fallbackしない。
23. knowledge cut、Definition、Profile、Context、Semantics、authority decision、Receipt closure、evaluator semanticsの各mismatchはE178–E185のexact inherited regressionとして別typed missを維持する。
24. cache eviction後のlocal reevaluationは同じlogical Resultを返す。
25. deterministic typed collisionをcacheする場合はephemeral Outcomeでなく、full pins付きexplicit Result recordを保存する。保存しない候補はlocalに再評価し、どちらもpinsを省略しない。
26. same Authority Domainだけではreuseせず、complete tupleとlocal capabilityを検証する。
27. foreign Resultはcopyせず、protocol-neutral Evidenceからlocal Resultを再評価する。

## Algebra, Sequence, Distribution, and Federation

28. `7 primitives × {root-a, root-b, explicit merged Source}`の21 cellsはprimitiveごとのexact relationまたはtyped statusを持ち、per-Head Resultsのunconditional unionを行わない。
29. stratified differenceのpost-merge反例はunion-of-Resultsとの差をactual relationで示す。
30. selectionとprojectionは異なるrelation shapeを生成する。
31. sequence graphはorder、duplicate occurrence、element provenanceを保持する。
32. concurrent insertとconcurrent reorderは別fixturesを持ち、implicit total orderへcanonicalizeせずbranch／merge obligationとして残る。
33. 同一Authority Domainのdistributionは30 exact payload rowsをforward／reverse deliveryし、candidate 6、Root 8、Publication 13、HeadSet 1、verified cached Result 1、Observation occurrences 2、total occurrences／provenance各30とexact inventory digestへ各peerで収束する。
33a. 一つのactual sessionでpeer-1–3はflat-file、peer-4–6はSQLiteであり、各edge deliveryはsender storeからexportしreceiver storeへimportする。backend columnの表示だけを変更した実験をmixed-backend evidenceに数えない。
34. Federation Evidenceだけではforeign Root／Head／Resultをlocal authority stateへ昇格させない。
35. actual OIDCとsigned M2Mは二Evidence occurrencesとprovenanceを保ち、一logical associationをlocalに再評価する。
36. selected Core outputのprotocol vocabularyは0である。

## Restart, Archive, and Public Cold-Start

37. flat-file／SQLiteの各caseで、commit済みcandidateはRoot前fault後も残る。commit済みRootはPublication前fault後も残る。Publication transaction失敗はaccepted Publication／Headを変えない。Result、Observation、cacheは独立optional persistenceであり、自身より前のcommit済みstateをrollbackしない。Epoch rotation failureはold Epoch visible／new Epoch invisibleである。
38. retry／restartはsame attemptをreopen越しに同じoperation handlerへ再投入し、completed attemptを二重適用せず、Effect保存後／completion publish前でinterruptedなattemptを一度だけ完了する。`COMPLETED`はEffectが一件存在する状態としてのみ観測可能である。completed checkpointを再加算しない。
39. detached archive replayはCurrent decoyを読まず、complete closureをhistorical replayし、missingとcorrupt closureを別typed unavailableにする。
40. flat-file private staging／renameとSQLite transactionはphysical rollback手段でなく、candidate／Root／Publication／Result／Observation／cacheの同じlogical visibilityを返す。
41. temporary public candidateはprivate path、transcript、secret、customer／production dataを含まない。
42. declared dependenciesだけでCore sampleとactual OIDC sampleをcold-start再現できる。
43. README／DESIGN／concept guide／Resultsの英日navigationとclaim boundaryが一致する。
44. cold-start GREENをpublic authorization、Version assignment、tag、releaseへ読み替えない。

## Mutation, Runtime, and Review Gate

45. Acceptance-to-witness-to-mutation relationは各新規decision predicateをcoverし、normal positive witnessとactual decision-site mutantを一件以上持つ。
45a. A28はcomposition、fixed-point、projection、selection、set union、stratified difference、typed predicateを個別trace rowsへbindする。rejected Publication、partial-parent resolution、protocol binding omission、required delivery omissionを専用mutantで反証する。
46. mutation detectorはactual predicate output、state、artifactを読み、labelまたはgeneric exitだけでkillしない。
47. checkpoint bindingはfixtures、expected、executors、verifiers、runnersを含む。
48. guarded long receiptはeffective cgroup CPUQuota one-core-equivalent、CPUWeight 1、nice 19、idle I/O、MemoryHigh 2 GiB（throttlingでありhard killではない）、concurrent executors最大1、12時間leaf timeout、preflight／mid-run load・swap・PSI disposition、checkpoint preservation、remaining 0を記録する。I/O controllerがuser sliceへdelegateされている場合はIOWeight 1も実測する。controller自体が存在しないhostでは`io-controller-unavailable`を明示し、ionice idleを必須fallbackとする。requested propertyだけをeffective evidenceに数えない。
49. 完全resumeはexecuted 0、executor invocations 0になる。
50. requirements時点の19 suite IDs、entrypoints、claim ranges、tiers、RUN／INHERIT dispositionをexactly once分類し、path＋claim range重複を拒否し、actual OIDC entrypointsを保持する。
51. existing expectedをexecutor outputに合わせて変更せず、変更が必要ならexpected-first correctionとして実装前にreviewする。
52. requirements review、causality-focused adversarial review、exact-commit final reviewのHigh／Mediumを全てblockerとする。
53. CS-MD 0 MUST、Contextus `cs-md-only`、ShellCheck、yash／dash／BusyBox shと三shellのnew ShellSpec behavior examplesをcurrent exact treeで通す。
54. Version assignment／freezeとpublic preparation／copy／push／tag／releaseを実行しない。

## Required Fault Classes

| ID | Fault | Required illegal observation |
| --- | --- | --- |
| ST01 | causal payloadを無視 | field sensitivity欠落 |
| ST02 | case IDでoutcome lookup | payload不変のままlabelでsemantic output変化 |
| ST03 | Observationをtriggering Sourceへ自動混入 | Identity Viewへのaudit relation漏洩 |
| ST04 | Observation failureを再帰記録 | recursive attempt／Observation増幅 |
| ST05 | equivalent opaque resolutionsをcanonicalize | exact Root identity欠落 |
| ST06 | concurrent resolutionをLWW | Headまたはcandidate欠落 |
| ST07 | stale resolutionでunrelated Headを除去 | undeclared ancestor縮約 |
| ST08 | old cached Resultをnew Headへambient reuse | false cache hit |
| ST09 | Result cache keyから一axis除外 | mismatched Result採用 |
| ST10 | per-Head Resultsをunion | post-merge relation誤生成 |
| ST11 | sequence occurrence／provenance collapse | duplicateまたはlineage欠落 |
| ST12 | foreign Resultをlocal Resultへcopy | local Evaluation欠落 |
| ST13 | Federation Evidenceでlocal Headを変更 | authority state汚染 |
| ST14 | fault後にpartial publication | staged artifact漏洩 |
| ST15 | archive replayでCurrent fallback | historical View改変 |
| ST16 | cold packageへprivate path／secret混入 | isolation／rights failure |
| ST17 | 一方のcollision resolutionを他IDへ適用 | independent collision locality欠落 |
| ST18 | third／fourth candidateを破棄 | raw candidate欠落 |
| ST19 | unpinned negative recordをreuse | negative cache false hit |
| ST20 | composition inputを無視 | composition relation欠落 |
| ST21 | fixed-pointを一stepで停止 | transitive relation欠落 |
| ST22 | projectionでbinary shapeを保持 | output arity誤り |
| ST23 | selectionで非選択rowを保持 | selector violation |
| ST24 | set unionで一Rootをdrop | merged Source欠落 |
| ST25 | stratified differenceでdenyを無視 | post-merge false allow |
| ST26 | typed predicateでtypeを無視 | wrong-type acceptance |
| ST27 | protocol vocabularyをCoreへ残す | neutrality violation |
| ST28 | truncated checkpointをcomplete扱い | executor skip |
| ST29 | Observation candidatesをLWW | raw audit data欠落 |
| ST30 | evicted Resultを再評価せず使用 | cache lifecycle violation |
| ST31 | concurrent sequenceへ暗黙total orderを付与 | branch／merge obligation欠落 |
| ST32 | Observation保存失敗時に元Outcomeを抑止 | caller Outcome欠落 |
| ST33 | 後続Definitionのexplicit audit selectionを無視 | selected audit relation欠落 |
| ST34 | distribution時にObservation provenanceをcollapse | occurrence lineage欠落 |
| ST35 | resolution後のnew candidateをdrop | collision／Head再開欠落 |
| ST36 | Effectのないattemptへ`COMPLETED`をpublishしretryをinertにする | interrupted retryのEffect欠落 |
| ST37 | complete checkpointをresume時に再実行 | executor invocation非zero |
| ST38 | rejected Publicationをaccepted扱い | HeadSetの不正縮約 |
| ST39 | competing Headsの一部だけをparentにしたresolutionをsingle winner扱い | unresolved Head欠落 |
| ST40 | explicit protocol-neutral bindingを消費せずEvidenceをmapping | unbound Evidence採用 |
| ST41 | required delivery edgeを一件drop | peer inventory非収束 |
| ST42 | local capabilityなしでsame-domain Resultをreuse | capability gate bypass |
| ST43 | producer source provenanceを検証せずmapping | provenance near-miss acceptance |
| ST44 | checkpoint binding不一致をcompleteとしてskip | stale binding acceptance |
| ST45 | requested resource値をeffective observationとして記録 | resource receipt forgery |
| ST46 | living inventoryのmissing／duplicate entrypointをaccept | inventory closure loss |

55. interrupted／truncated checkpointとdigest mismatchはcompletedにせず、bound executorを再実行する。resource guard stopはGREEN／semantic failureでなくresume-pending statusである。

## Authority Boundary

本contractのGREENは有限tool boundaryにおけるsemantic saturation候補であり、OIDC／OAuth conformance、authentication correctness、cryptographic trust、legal rights completenessを支持しない。Semantic Versionのassignment／freezeおよびpublic operationは人間の別権限であり、本contractは認可しない。
