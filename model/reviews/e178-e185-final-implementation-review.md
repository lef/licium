---
Type: REVIEW
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, review, collision, result-transport, e178, e185
Description: E178–E185 implementationの追記型adversarial review ledger。
---

# E178–E185 Final Implementation Review

## Initial self-adversarial review — `REVISE`

normal reportsはGREENだったが、次の三点をblockerとして修正した。

| ID | Finding | Correction |
| --- | --- | --- |
| H1 | evaluatorが`criteria_passed`／`design-candidate`を直接出し、model decisionが自己成就した | evaluatorを観測事実だけに限定し、別verifierが六基準をactual POSIX／SQLite reportsから導出 |
| H2 | Functionalの`ROOT_INCOMPLETE`が固定文字列で、remote Root closureを読んでいなかった | first admitted representationと`root-b` exact pinを照合してreplay statusを導出 |
| M1 | POSIX evaluatorが`ARGIND`、`length(array)`、whole-array deleteへ依存した | filename routing、明示counter、element deletionへ置換 |
| H3 | six-peer backend種別がfixture labelだけでもlogical simulatorがGREENになった | 三flat-file inventories／三SQLite storesをtopology edgeで実同期するgateを追加 |

## Current correction evidence

- nine normal relations: expected／POSIX／SQLite byte parity;
- 720 exact schedule identities and classifications;
- four fixture-field sensitivities across both evaluators;
- twelve actual artifact mutations killed;
- actual OIDC／M2M integration GREEN;
- three mixed-backend topologies、six actual stores;
- three shells、five ShellSpec examples／zero failures each;
- existing 15 suites inherited、heavy runs 0。

## Pending independent verdict

Guarded long／resume、manifest、CS-MD／Contextus、current exact revisionが確定するまでfinal verdictは`PENDING`とする。reviewはstable Object model、production、Version enactment、public promotionを判断または認可しない。

## Pre-commit runtime re-review — `PENDING exact commit`

guarded longは64／64 fresh segments、SID `2245857`、`remaining=0`、nice 19、idle I/Oで完了し、resumeは0 executed／64 skippedだった。current manifestは47 files、三shellは各5 examples／0 failuresである。H1–H3／M1のcorrectionsと12 decision-site mutationsに新しいruntime blockerは見つからない。

ただしこれはdirty working treeに対するpre-commit reviewである。current CS-MD／Contextus receiptsとexact committed artifact reviewが閉じるまで最終verdictは`PENDING`を維持する。Version assignment／freeze、public preparation／copy／push／tagを認可しない。

## Exact-commit adversarial review — `REVISE`

対象はexact commit `db5fc0155a81da50c515f4c5d436270fd6aae33c`である。read-only source reviewとfresh
lightweight aggregateを実行した。aggregateは三shell各5 examples／0 failures、normal relations、720 rows、三mixed
topologies、12 mutation、preservation、actual protocol integrationの全てでGREENだった。しかしHigh／Medium findingは
全てblockerであるため、final verdictは`REVISE`とする。

| ID | Severity | Finding | Required correction |
| --- | --- | --- | --- |
| H1 | high | 720-schedule executorsは`deliveries.tsv`を読まず、delivery names、representations、accepted/trusted membershipをscriptへhard-codeする。`verify-long.sh`もこの生成物を毎回使うため、fixtureやcandidate selectionが変わっても同じ720 classificationsを生成できる。 | 両schedule executorをactual fixture recordsから独立に構成し、delivery membership、representation、acceptance、trustの変更がpermutation rowsとlong ledgerへ到達するsensitivityを追加する。 |
| H2 | high | actual mixed-backend gateが同期するのはdelivery inventoryだけである。flat-file／SQLiteのRoot store、Root exact pins、Publication、HeadSetは作成も同期もされない。logical convergence reportの`root_inventory_variants=1`は定数であり、`objects=6` markerも実際は六unique deliveriesである。 | 六actual storesへcandidateとRootを別relationsとして格納・同期し、Root exact representation、Publication-derived HeadSet、untrusted non-interferenceを各peerのterminal stateから検査する。 |
| H3 | high | Result transportは`evaluation-source.tsv`に既成の`logical_result`を置き、tuple keyでlookupするだけである。producer peer/locationは評価に使われず、equal tupleを二peerで実評価する経路、same-domain cache consumption、foreign Evidenceからのlocal evaluationは存在しない。protocol integrationも既存consumer View生成後にawkで`local_evaluation=1`／`copied_foreign_result=0`を付記する別経路である。 | 二peerのactual evaluatorを同じSource／pinsへ通してlogical parityを観測し、verified cached Resultのactual consumer pathと、foreign Evidenceをactual local evaluatorへ渡すpathを同じtransport decisionへ接続する。 |
| H4 | high | Observation contractはfixture booleansを列演算して一reportを作るだけで、Outcome、Result store、Effect、Observation store、receiptの別state／relationsを操作しない。CM11はそのreport rowを後段awkで直接書換えるため、Observation保存失敗からのrecursive writeをmutationしていない。 | disposable stores／relationsへResult、Effect、Observation、receiptを別々にstage/publishし、Observation write failureを実行する。CM11はそのfailure handlerだけをrecursive writeへ変異させ、actual Observation store増幅を検出する。 |
| H5 | high | history reportはbefore/afterのcandidate count、Root count、old replay、resolved Viewを大半定数で印刷する。CM12もactual candidate／Root／old Result storeを削除せず、report numbersだけを減らす。そのためresolution後historical replayとhistory-delete mutationは因果的に未検証である。 | resolution前後の同一disposable Repository stateを作り、candidate、branch Roots、pre-resolution collision Resultを参照してreplayする。CM12はそのstateからobjectsを削除し、replay failureをactual lookupから検出する。 |
| H6 | high | checkpoint resumeはsegment ledgerを検査する前に、両720-row schedule executorsを毎回全件再実行する。したがって`executed=0 skipped=64`はledger再追加が0という意味に限られ、TDDの「zero recomputation」およびAcceptance 26のcompleted segmentを再計算しないcontractを満たさない。 | segment evaluatorをsegment単位にし、valid completed ledgerを確認してから未完segmentだけを実行する。resume controlはexecutor invocation count 0とledger bytes不変を観測する。 |
| M1 | medium | Functional／Multivalue comparisonの`eligible_count`、information loss、remote replayはactual candidate／eligible relationsまたはreceiver stateではなく、一回のfixture scanとfirst-row selectionからsummaryへ直接計算される。atomic receiverは別scenarioで、comparison decisionへ接続されない。 | 同じdelivery transactionを両candidate state machinesへ投入し、raw inventory、eligible View、rejected inventory、Root replayをactual relationsからdecision verifierへ渡す。 |
| M2 | medium | `history.tsv`、`observations.tsv`、`protocol-result.tsv`を含むnormal parityは同じfixture factsから同じsummaryを出す証拠ではあるが、backend-independent causal equivalenceを支持しない。Results／Exit Auditはこれらを「actual decision-site」「local re-evaluation」と表現しており強すぎる。 | 上記causal correctionsを実装するか、該当claimsをreport-level finite demonstrationへdowngradeする。 |

### Acceptance 1–28 disposition

| Acceptance | Disposition |
| --- | --- |
| 1–5 | `GREEN, bounded`。delivery／candidate／occurrence taxonomy、collision class、Functional atomic rejection、Multivalue candidate retention、winner非採用は有限fixtureで支持される。M1によりtwo-model state-machine比較の強い読みは保留する。 |
| 6–9 | `GREEN, bounded` for standalone Root／Publication fixtures。exact pin、two Heads、store-only非縮約、accepted resolution縮約は支持されるが、H2によりdistributed actual storesへの一般化は不可。 |
| 10 | `REVISE` — H5。resolution後のactual historical replayがない。 |
| 11 | `GREEN, bounded` for standalone HeadSet evaluation。H2によりmixed-backend terminal PublishedViewの証拠ではない。 |
| 12 | `REVISE` — H1／H2。720 hard-codeとRoot inventory未同期。raw delivery inventoryの三topology収束だけはGREEN。 |
| 13 | `REVISE` — H1／M1。normal summaryの一部はfixture-derivedだが、schedule corpusはsame fixtureから導出されず、両modelのactual statesも未接続。 |
| 14–15 | `REVISE` — H4。Outcome／Result／Effect／Observation／receiptのactual separated storesとfailure recursionがない。 |
| 16 | `REVISE` — H3。equal complete tupleを二peerのactual evaluatorで比較していない。 |
| 17–18 | `GREEN, bounded`。八axisのtyped mismatchとdomain-only rejectionはfixture-level decisionで支持される。 |
| 19–20 | `REVISE` — H3。verified reuse／foreign local re-evaluationのactual transport pathがない。 |
| 21 | `GREEN, bounded` for actual producer mapping and protocol-neutral selected View。`local_evaluation=2`というtransport claimはH3で未閉鎖。 |
| 22 | `GREEN` for byte parity and runtime expected isolation。因果同値性は非結論。 |
| 23 | `GREEN`。六基準decisionはexecutor外に分離された。M1のinput-strength correctionは必要。 |
| 24 | `REVISE` — H3–H5。12 markersは揃うが、Result／Observation／history mutationsの一部がactual state decisionを変異していない。 |
| 25 | `GREEN`。manifestとhistoryからcurrent fixture／expected／registryは固定され、fresh lightweight gateも一致した。 |
| 26 | `REVISE` — H6。guard／nice／idle I/O／remaining 0は記録済みだがzero-recompute resumeではない。heavy rerunは本reviewで行っていない。 |
| 27 | `GREEN`。15 inherited suites、heavy runs 0、unchanged closure。 |
| 28 | `REVISE`。CS-MD 0 MUSTとContextus `cs-md-only`はGREENだが、independent final reviewが`REVISE`である。 |

### Claim and authority boundary

有限fixtureは、raw multivalue inventoryを保持してeligible Object Viewでcollisionを導く方式が有力なdesign candidateである、
という方向性を引き続き支持する。しかし現在の証拠はdistributed Root／Head／Result transport／Observationまでを一つの
actual causal systemとして閉じていないため、Acceptance 1–28完了またはpublic-candidate eligibilityは宣言できない。

Version assignment／freezeは人間の権限であり、本reviewは行わない。public preparation／copy／push／tag／releaseも別の
明示authorizationなしには許可されない。

## Correction exact-commit re-review — `REVISE`

対象はexact commit `322c2221000d6814ad1013016dcd857d7683f9b7`である。前sectionのH1–H6／M1–M2を
再検査した。heavyは再実行していない。fresh lightweight aggregateはclean exact treeから開始したが、実行中に共有working
copyへ後続correctionが入りShellSpec途中でsource driftしたため、そのrunをexact-commit evidenceには採用しない。以下は
committed sourceと提示済みcurrent receiptsに対する判定である。

| Finding | Disposition | Evidence |
| --- | --- | --- |
| H1 — schedule fixture authority | resolved | POSIX／SQLite schedule executorsはactual `deliveries.tsv`から六unique deliveries、representation、accepted／trusted eligibilityを読む。accepted flagを変えるsensitivityは両executorの720 rowsを`RESOLVED`へ変える。longも同じfixture-derived executorsへbindする。 |
| H2 — actual mixed Root／Publication state | resolved | 三flat-file／三SQLite storesがdelivery、8 Roots、13 Publicationsを別relationsとしてedge同期し、各peerのactual relationsをfixture inventoryと比較する。各peer fixtureからHeadSetを再評価し、全topologyで同じexpected HeadSetを要求する。 |
| H3 — actual Result transport | **open, high** | Sourceは既成Result文字列でなくselected semantic relationとなり、foreign OIDC／M2M由来ViewもRT09 local-evaluation decisionへ接続された点は改善した。しかしRT00はstored／cached Result artifactを生成・検証・consumeせず、同じselected Source relationから得た値を`reuse=1`と分類する。equal complete tupleを二peerのactual evaluatorsへ投入するcaseもなく、`producer_peer`はdecisionで未使用である。Acceptance 16と19のlocation independence／verified Result reuseは未閉鎖。 |
| H4 — separate Observation state／CM11 | resolved | POSIXは別filesystem artifacts、SQLiteは別tablesへOutcome、Result、Effect、Observation、receiptを格納する。CM11はOB03 failure branchでactual Observation／recursive Observation artifactsを作り、detectorはstore-derived countsを読む。 |
| H5 — actual history／CM12 | resolved, bounded | candidate、branch Root、pre-resolution Resultをdisposable stateへ格納し、resolution後も存在確認する。CM12はactual filesを削除し、old replay、candidate、Root countsをstateから失わせる。これは内容再評価による一般replay proofではなく有限existence／closure controlである。 |
| H6 — zero-invocation resume | resolved | valid bindingの64 ledgersをschedule executorより先に確認し、全件存在時は`executor_invocations=0`となる。current guarded receiptはbinding `29d887aa...30b4`、SID `3033793`、remaining 0、resume 0／64／invocations 0である。 |
| M1 — actual two-model state comparison | **open, medium** | `model-comparison.tsv`生成部は従来どおりdelivery fixtureの一回scan、`first_rep`、candidate countからFunctional／Multivalue summaryを直接作る。Functional atomic receiverは別`transactions.tsv` scenarioのままで、同じdeliveriesを両state machinesへ投入したraw／eligible／rejected statesはdecision verifierへ接続されていない。 |
| M2 — causal overclaim | **partial, medium** | schedule、mixed stores、Observation、history、foreign local evaluationのcausal evidenceは強化された。H3とM1が残るため、`verified same-domain Result reuse`、二peerlocation independence、`actual two-model states`という強い表現はまだ受理できない。 |

### Current Acceptance disposition

- Acceptance 1–15、17–18、20–27は、記載された有限boundary内で`GREEN`とする。Acceptance 20はforeign Evidenceからの
  local Result生成に限りGREENであり、same-domain cache reuseを含めない。
- Acceptance 16と19はH3により`REVISE`。
- Acceptance 13と23のmodel comparison／design-candidate dispositionはM1により`REVISE`。個別のraw observationsと
  independent decision-verifier分離はGREENだが、六基準の入力が要求されたactual two-model statesではない。
- Acceptance 24はH3に対応するCM08／CM10がactual cached Result consumptionをmutateしていないため`REVISE`。
- Acceptance 28はcurrent CS-MD 0 MUST、Contextus `cs-md-only`、manifest 47、三shell5／0がGREENでも、final reviewが
  `REVISE`のため未閉鎖である。

したがってcorrectionは六Highのうち五件を閉じたが、H3、M1、M2がblockerとして残り、exact-commit verdictは
`REVISE`である。Version assignment／freezeとpublic preparation／copy／push／tag／releaseは引き続き人間の別権限であり、
本reviewは認可しない。

## Final correction exact-commit re-review — `ACCEPTED`

対象はexact commit `a4ea9f88f0106f9ed21736b260e70eb062716b6b`である。前sectionで残ったH3、M1、M2を
committed source、current runtime receipts、fresh lightweight normal／schedule／mutation evidenceに対して再検査した。
heavyは再実行していない。

| Finding | Disposition | Evidence |
| --- | --- | --- |
| H3 — actual Result transport | resolved | `peer-a`／`peer-b`のselected Source relationsを各backend evaluatorがactual Resultへ変換する。両peerのcomplete tupleを比較した`evaluation-parity.tsv`は`peer_count=2`、`result_variants=1`を要求する。`peer-a` ResultはPOSIX `result-cache/peer-a.tsv`／SQLite `cached_result_artifact`へmaterializeされ、RT00はproducer peerと全pinsを含むkeyでそのartifactをconsumeする。RT09は`peer-b` local evaluationを読む。actual OIDC／M2M-derived semantic valueも同じSource→evaluation→transport pathへ入り、別の付記経路ではない。 |
| M1 — actual two-model state comparison | resolved, bounded | 同一delivery streamからPOSIX filesystemのFunctional admitted／rejectedとMultivalue candidates、SQLiteの対応三tablesを構築する。candidate count、collision、remote replay、information lossはこれらactual statesから導出される。これは有限fixture上の二state-machine比較であり、一般的代数証明ではない。 |
| M2 — causal overclaim | resolved | H3とM1の実経路が閉じたため、文書のactual cache reuse、foreign local evaluation、finite two-model comparisonという主張とevidenceの因果境界が一致した。location independence、backend independence、convergenceはいずれも本fixture／contract内の有限観測であり、一般証明またはproduction claimとはしない。 |

H1、H2、H4、H5、H6は前correctionのresolved判定を維持する。Acceptance 1–28は、PLANとTDDが明記する有限・決定論的・
非production boundary内で全て`GREEN`と判定する。特に16は二peer actual evaluation parity、19はverified cached Resultの
actual consumption、24は12 actual decision-site mutations、28は独立reviewの本`ACCEPTED`により閉じた。

current authoritative receiptsはruntime binding
`32322952513464cb79f2b625c33e407a3a3bb4b5aa768224e6ed1393a8f171e8`、SID `3440795`、
`remaining=0`、resume `executor_invocations=0`、manifest 48 files、三shell各5 examples／0 failures、CS-MD 11 files／
0 MUST／161 SHOULD、Contextus `cs-md-only`である。過去sectionのREVISEと旧receiptは歴史的evidenceとして保持する。

以上によりexact-commit verdictは`ACCEPTED`とする。これはstable Object model、一般的分散algorithm、production readiness、
または形式証明の認定ではない。Version assignment／freezeは人間の権限であり、public preparation／copy／push／tag／releaseも
別の明示authorizationを要する。本reviewはそれらを実行または認可しない。

## Goal-completion correction exact-commit review — `ACCEPTED`

対象はexact commit `3b2c4d6fcf763f598111606b80a0a4991b505b4a`である。deltaはAcceptance 12の
mixed-store evidenceとそのevidence documentsに限定される。committed sourceのtargeted adversarial review、manifest check、
fresh `verify-mixed-peers.sh`を実行し、新規High／Medium findingはなかった。heavy／guarded longは再実行していない。

- ring／star／asymmetricごとにforward／reverseを別のfresh six-store sessionとして実行し、reverseはfixture labelだけでなく
  actual edgeのsource／targetを交換する。
- 三flat-file／三SQLite storesはdelivery、8 Roots、13 Publicationsを別relationsとして保持・同期し、全peerでfixture inventoryと
  byte比較する。terminal Root／Publicationから再評価したHeadSetもexpectedと一致する。
- terminal persisted storesのexported delivery／Root／Publication relationsをdigestした後、同じstoresへ全edgesを12 rounds再送し、
  before／after digest一致を全peerで要求する。したがってduplicate idempotencyとresume unchangedはRepositoryの論理relation stateに
  対する有限観測であり、backend file bytesの同一性または一般的crash-recovery証明ではない。
- fresh runは六sessions全てを通り、最終markerは`topologies=3 directions=2 peers=6 flat=3 sqlite=3 roots=8
  publications=13 headset_variants=1 duplicate_idempotent=1 resume_unchanged=1`だった。manifestも48 filesで一致した。

Acceptance 12はこれによりcontract記載のthree topologies、forward／reverse、duplicate／resumeをactual mixed storesで閉じる。
720 fixture-derived permutationsは既存evidenceを維持する。他のAcceptance 1–11、13–28とCM01–CM12の実装経路は本deltaで
変更されておらず、以前のfinite／bounded `GREEN`判定とH1–H6／M1–M2 resolved判定を維持する。Plan completion claimは
finite、deterministic、non-production boundary内で整合している。

current runtime authorityはbinding `7e89bffdca465614319ade80052a986e04d73e35f84530200690bf2a564f5b15`、
SID `708794`、`remaining=0`、resume `executor_invocations=0`である。static receiptsは三shell各5 examples／0 failures、
manifest 48、CS-MD 11 files／0 MUST／161 SHOULD、Contextus `cs-md-only`である。本reviewはこれらのguarded runを
再実行せず、exact commitに記録されたcurrent evidenceと今回のtargeted fresh runを区別する。

以上によりexact-commit verdictは`ACCEPTED`とする。stable model、unbounded convergence、consensus、production、Version
assignment／freezeは結論しない。public preparation／copy／push／tag／releaseも別の人間権限であり、本reviewは実行または認可しない。
