---
Type: RESULTS
Updated: 2026-08-21T00:00:00+09:00
Status: draft
Tags: licium, causality, observation, resolution, cache, distribution, federation, restart, e186, e193
Description: E186–E193 semantic saturation batchの実store、mixed backend、因果性、restart、cold-start結果。
---

# E186–E193 Semantic Saturation Results

[English](RESULTS-E186-E193.en.md)

## 一言でいうと

「同じTSVが出た」から一段進み、どの入力fieldがどのpredicateと実state transitionを変えたのかを追い、Observation、cache、restart、3 flat-file＋3 SQLiteの分散同期をactual storesで再現できるところまで来た。

## 各実験でできたこと

| Batch | 一言 |
| --- | --- |
| E186 | 20 fixture paths／158 columnsを分類し、新規causal input 61件を個別witnessとsemantic detectorへ結んだ。 |
| E187 | collision Outcomeを失わず、Observationをordinary multivalue dataとして保存し、後続Definitionが選んだ場合だけViewへ入れた。 |
| E188 | rejected Publication、partial-parent resolution、stale resolution、concurrent resolutionsをexact Root DAGから区別した。 |
| E189 | cached Resultをcomplete tupleで照合し、old snapshotの明示reuseとambient stale read、eviction、foreign Evidence再評価を分けた。 |
| E190 | 七primitiveを二Rootsとmerged Sourceへ交差させ、post-merge evaluationとsequence occurrence／provenanceを別々に観測した。 |
| E191 | 一つのsessionで3 flat-file＋3 SQLite peersをexport／importし、actual OIDC／M2M EvidenceをBinding後に30-row payloadへ接続して収束させた。 |
| E192 | candidateからcacheまでのcommit境界、Epoch、archive、checkpointを実file／transactionへfault injectionし、再open後のvisibilityを比較した。 |
| E193 | temporary public candidateのexpected-first設計中。public sibling、Version、tag、releaseは操作していない。 |

## 実storeへ移した意味

最初のevaluatorはObservation、cache、restartのfixtureからportable reportを直接計算していた。これは期待した値を再現できても、stageされたfileが漏れた、SQLite transactionがrollbackされなかった、Current decoyを読んだ、といった実装境界の誤りを検出できない。

修正版ではPOSIX側がprivate stage fileをrenameし、SQLite側がtransactionをcommit／rollbackする。双方をreopenしてからreportを作った。normal quickではObservation stores 10、cache stores 28、restart stores 48を検査した。O05はsame-ID／different-bytes candidatesを二行保持し、O04は元Outcomeを返したままpersistence attempt 1／recursive attempt 0で停止した。

## DistributionとFederationは同じではない

同一Authority DomainのDistributionではcandidate、Root、Publication、Result、ObservationをRepository stateとして同期した。peer-1–3はflat-file、peer-4–6はSQLiteであり、各edge deliveryはsender storeのportable exportをreceiver backendへimportした。forward／reverseとも30 rows、30 occurrences、30 provenance、derived Head 1へ収束し、duplicate replay後も変わらなかった。

Federationではforeign Root／Head／Resultをlocal authority stateへcopyしない。actual OIDC Authorization Code＋PKCEとsigned M2Mから生成したprotocol-neutral Evidenceをexact Bindingへ照合し、二occurrences／二provenanceをlocal evaluationへ渡した。Bindingだけが違うnear missは`BINDING_UNAVAILABLE`となった。

## Resolutionの小さな規則

accepted Publicationだけがdeclared ancestorsを縮約する。rejected `R`は`{A,B}`を変えない。`D1`／`D2`に対して`D1`だけをparentにする`FP`は`{D2,FP}`のままであり、single winnerにはならない。同じcontentsでも異なるopaque Root IDsはcollapseしない。

これは一般merge algorithmではない。現在支持するのはfinite Root DAG、exact parents、同一Authority Domain、明示accepted Publicationに限定したHeadSet導出である。

## Causality test

旧testは61 fieldのいずれかを変えてreport bytesが変わることだけを見ていた。修正版はcase label、backend label、inventory digestなど、意味変化を偽装できる列を除いてもportable relationが変わることを要求する。payload bytesのようにcountを変えない入力は、report digestではなくactual receiver-state rowを比較する。

full 61-field checkpointed runはpendingである。targeted inventory bytesとObservation predicateはcomponent GREENだが、ここではfull coverageを先取りして主張しない。

## 現在のruntime evidence

- normal POSIX／SQLite: 12 reports byte-identical;
- actual lifecycle: Observation 10、cache 28、restart 48 stores;
- mixed backend: peers 6、flat 3、SQLite 3、directions 2、payloads 30、duplicate replay unchanged;
- actual protocol binding: Evidence 2、occurrences 2、provenance 2、protocol vocabulary 0;
- resource mechanism-only test: synthetic completed 61 ledgersを`executed=0`／`skipped=61`／`executor_invocations=0`でresumeし、guard remaining 0。

最後のsynthetic receiptはrunner mechanismの証拠であり、actual 61-field completionではない。

## Pending gates

full 61-field guarded run、40 decision-site mutants、E193 cold-start、19-suite living closure、current manifest／三shell／ShellSpec、CS-MD／Contextus、independent final reviewsはpendingである。

## 支持しない結論

stable specification、canonical encoding、wire protocol、OIDC／OAuth conformance、authentication correctness、cryptographic trust、unbounded convergence、consensus、Byzantine／DoS、production durability／capacity、GC、native List、Rust、Spanner、formal proofを支持しない。

Semantic Versionのassignment／freezeとpublic preparation／copy／push／tag／releaseは人間の別権限であり、この結果は認可しない。

## Current correction boundary（後続authority）

上の20 paths／158 columns／61 fields、40 mutants、binding near missだけの記述はhistorical pre-review snapshotである。current implementationは21 fixture paths／172 columns／62 causal witnesses、17 actual rename corpora＋4 inherited-exact fixtures、45 decision-site mutantsへ更新された。

追加で実体化したのは次である。

- complete Result tupleとlocal evaluator capabilityを別storeで照合し、capabilityなしのsame-domain reuseを拒否した。
- producer Evidenceのsource provenanceまでBinding tupleへ含め、Bindingだけ／provenanceだけの二near-missを別々に拒否した。
- display renameとsemantic identifier alpha-renamingをactual fixture corporaとして両backendへ再投入し、OIDC／M2M Evidence mapperも同じclosureで比較した。
- 62 field detectorをreport＋row key＋required changed predicateへ限定し、digestだけの差をcausal evidenceから外した。
- expected、fixture、spec、requirements、dev-sh lockの52 authority pathsをexact Git blobsへ固定した。
- living inventoryを19 unique suites／entrypoints、RUN 1／INHERIT 18へ解決し、actual OIDC routesを三件保持した。

current component markersは`E186_RENAMING_VALID executed_fixtures=17 inherited_exact=4 backends=2 protocol_mapper=1`、`E186_E193_NORMAL_VALID reports=12 backends=2 rename_gate=1`、`E186_AUTHORITY_VALID ... paths=52`、`E193_LIVING_INVENTORY_VALID suites=19 run=1 inherit=18 unique_entrypoints=19 oidc_routes=3`である。

full guarded 62-field、checkpoint final九case、45-mutant aggregate、cold candidate、三shell static、final reviewsはこの節の時点でpendingである。Version assignment／freezeとpublic operationは引き続き実行も認可もしていない。

## Final current authority — component／runtime closure

この節が本書のcurrent authorityである。上の`12 reports`、`48 restart stores`、`40／45 mutants`、`52 authority paths`、cold／long／static pendingという記述は、修正経緯を残すhistorical ledgerであり、現在状態ではない。

| Batch | 最終的にできたこと |
| --- | --- |
| E186 | 21 fixture paths／172 columnsを分類し、62 causal fieldsを個別のinput変更、row-keyed semantic detector、POSIX／SQLite artifactへ接続した。54 authority blobsと17 actual rename corpora＋4 inherited-exact fixturesが入力境界を閉じた。 |
| E187 | collision OutcomeとObservation保存を分離し、ordinary multivalue audit dataをexplicit Root／Definition selectionだけでIdentity Viewへ入れた。persistence failureは元Outcomeを抑止せず再帰保存しない。 |
| E188 | candidate、Root、Publicationのactual DAGから2–4 candidates、independent collisions、stale／partial-parent／concurrent resolutions、rejected Publicationを区別した。 |
| E189 | persisted cache、actual eviction／reopen、complete eight-axis tuple、local evaluator capability、negative Result recordを分け、ambient stale reuseとforeign Result copyを拒否した。 |
| E190 | 七primitive×三Sourcesの21 cells、post-merge counterexample、selection／projection shape、sequence duplicate／provenance／branch obligationをfinite relationとして評価した。native Listは採用していない。 |
| E191 | 3 flat-file＋3 SQLite peersへ30 payload rowsをforward／reverse export／importし、duplicate replay後も収束させた。actual OIDC／M2M EvidenceはBindingとsource provenanceを検証後、二local Evaluationsへ接続した。 |
| E192 | 52 actual restart stores、same-attempt retry四cases、26 archive replay rows、九checkpoint controlsを検査した。Effectのない`COMPLETED`を禁止し、detached archiveはCurrent decoyを読まずhistorical Viewを再構築した。 |
| E193 | 18 exact overlay rowsをprivate `/tmp` candidateへcold-startし、英日navigation六paths、Coreとactual OIDCの二runtimeを再現した。public／Version操作は各0である。 |

### 実行証拠

- normal POSIX／SQLite: 14 portable reports byte-identical;
- actual lifecycle: Observation 10、cache 28、restart 52 stores、retry 4、archive replay 26;
- mixed Distribution: peers 6、flat 3、SQLite 3、directions 2、payloads 30、duplicate replay unchanged;
- protocol integration: producers 2、occurrences 2、provenance 2、local Evaluations 2、Core protocol vocabulary 0;
- decision-site mutation: 46／46 killed after nine checkpoint controls;
- exact component: manifest 80 files、yash／dash／BusyBox sh各6 examples／0 failures、warning-level ShellCheck GREEN;
- living inventory: 19 unique suites／entrypoints、RUN 1／INHERIT 18、actual OIDC routes 3;
- cold candidate: delta 18、navigation 6、runtime 2、public operations 0、Version operations 0;
- full field corpus: first pass `executed=62 / skipped=0 / invocations=62`、SID `3804518`／remaining 0;
- same-state resume: `executed=0 / skipped=62 / invocations=0`、SID `746937`／remaining 0。

long runnerは全semantic fixtures、expected、specs、executors、verifiers、runnersをbinding `6334305db391e1c35bf7c8307c4449516182843d42fdd81d2e8692ba229e960a`へ結び、各segmentのretained artifactsからdigestを再計算した。旧bindingのcheckpointはquarantineして再実行し、current evidenceへ混入させていない。

### 設計上の結論

有限なcurrent candidateでは、Observationを専用の魔法objectへ逃がさずordinary dataとして保持し、Selection、Root／Publication、Result cache、post-merge Evaluation、Distribution、Federation Evidence、restart／archiveを同じ小さなstate-transition境界へ置けた。とくに「同じoutput bytes」ではなく、入力fieldからactual predicate／state／artifactまでの因果pathを個別に反証できる形になった。

これはstable specificationまたはSemantic Version確定ではない。canonical encoding、wire protocol、OIDC／OAuth conformance、authentication correctness、cryptographic trust、unbounded convergence、consensus、Byzantine／DoS、production durability／capacity、GC、native List、Rust、Spanner、formal proofを支持しない。Semantic Version assignment／freezeは人間の権限であり、public preparation／copy／push／tag／releaseも別の明示authorizationを要する。本batchはどれも実行または認可していない。

## CS-MD correction後の最終実行証拠

上のbinding `633430…e960a`、SID `3804518`／`746937`はCS-MD correction前のhistorical receiptである。contractへPlan、Acceptance、Domain BindingのReferencesを追加したことでlong bindingが変化したため、旧checkpointをcurrent evidenceへ継承せず、authority、manifest、static、全62 fieldsを再実行した。

- authority: revision `3c8ba40e4c18898dd9c23018fa4876c2830083cf`、54 exact blobs;
- component: manifest 80 files、yash／dash／BusyBox sh各6 examples／0 failures、ShellCheck GREEN;
- current binding: `f5f4e44ff5232326ebbe594626b9f11f97f1bf55c5a0371bf4c886ec1b1b4e69`;
- first pass: `executed=62 / skipped=0 / invocations=62`、SID `972222`、remaining 0;
- same-state resume: `executed=0 / skipped=62 / invocations=0`、SID `2094102`、remaining 0;
- decision-site faults: 46／46 killed after nine checkpoint controls;
- current normal rerun: 14-report parity、actual lifecycle `10 / 28 / 52 / 4 / 26`、mixed peers 6、actual protocol Evidence 2、living 19、cold runtime 2;
- documentation gate: 15 files、CS-MD 0 MUST／246 SHOULD、Contextus `cs-md-only` GREEN。

これはfinite model-validation candidateの因果閉包を強めるが、Semantic Versionをassign／freezeしない。Versionは人間の権限である。public preparation／copy／push／tag／releaseも別権限であり、今回の実行件数は0である。

independent exact-commit final reviewはtarget `5515c22a1f83`を`ACCEPTED`とし、High 0／Medium 0／Low 0、Acceptance 1–55を有限な明示境界内でGREENと判定した。この判定もSemantic Versionまたはpublic promotionを認可しない。

## Correction — 2026-09-08 Re-review

上記ACCEPTEDとlong receiptは当時のexact revisionに対する歴史的記録として保持する。
[後続の再レビュー](reviews/e186-e193-adversarial-rereview.md)でmapperの失敗隠蔽、
重複pairでのbackend差、実処理を通らない一部mutant、sequenceの件数のみの観測を確認した。
さらに独立reviewでsource Evidence collisionとPOSIXの入力失敗隠蔽を確認した。
これらを閉じる[E194–E197](RESULTS-E194-E197.md)は別の修正・検証batchである。
旧「near miss拒否」「全mutationがactual decision site」「sequence順序保持」の記述を、
後続反例を無視したcurrent保証として引用してはならない。旧expectedは変更していない。
