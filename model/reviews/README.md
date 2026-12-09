---
Type: REFERENCE
Updated: 2026-07-30T01:47:03+09:00
Status: active
Tags: licium, model, review, documentation, consistency
Description: model/reviewsの役割、authority boundary、横断reviewの読み方を定める入口。
---

# Design Review Records

## Purpose

このdirectoryはPLAN、Acceptance、expected outputs、Results、design hypothesesに対するreview evidenceを保存する。

Reviewは問題を発見し、反例、過剰結論、scope risk、修正候補を記録する。Review単独ではLiciumのcurrent specification、design decision、experiment resultを変更しない。

```text
Review finding
    -> adjudication
    -> accepted Correction／Decision／new PLAN
    -> current design index
```

## Authority Boundary

- `REVIEW`は評価記録であり、仕様ではない。
- `REVIEW-REQUEST`は依頼と検査scopeであり、review verdictではない。
- findingは`accepted`、`partially-accepted`、`false-positive`等の裁定を受けるまでunresolved observationとして扱う。
- reviewが既存claimを自動的にsupersedeすることはない。
- Correctionは対象文書または明示的なDecision／current contract indexから参照されて初めてcurrent designへ作用する。
- historical finding、誤読、棄却された提案も削除せず、後続adjudicationを追記する。

## Repository-wide Consistency Review

[Repository-wide Design Consistency Review](repository-wide-design-consistency-review.md)は、Geminiが抽出した五つの横断findingを原文のまま保存する。[Follow-up Adjudication](repository-wide-design-consistency-adjudication.md)は、それらをGit chronology、experiment scope、append-only Correctionsと照合したGPT-5.6の裁定を保存する。

[Independent Adjudication Review](repository-wide-design-consistency-adjudication-review.md)は、Claude Opus 4.6が原文、fixture evidence、Git chronology、後続Correctionsを再検査し、五dispositionとreview authority boundaryを妥当と判定した記録である。

[Document Consistency Plan Review](document-consistency-plan-review.md)は、fresh Claude Opus 4.6がCurrent Contract Index、五Acceptance Questions、KISS boundary、Correction workflowを検査し、五つの精度改善付きでPLANを妥当と判定した記録である。

[Document Consistency Acceptance Review](document-consistency-acceptance-review.md)は、fresh Claude Opus 4.6がD1–D5のexpected answerとfixture evidenceを再検査し、`Not Supported`、Decision Observation、Spanner disposition、Context／knowledge cut、E73 statusのprecision correctionsを要求した記録である。採用結果はAcceptanceのCorrection 1に保持する。

[Document Consistency Cold-Reader Review](document-consistency-cold-reader-review.md)は、PLAN／AcceptanceとGit historyを見ず、`docs/DESIGN.md`から辿れるlinkだけでD1–D5を再構成できるかをfresh Claude Opus 4.6が検査した記録である。五問ともauthority、evidence、history、open boundaryへ到達し、`COLD_READER_ACCEPTED`となった。

[Document Consistency Exit Audit](../EXIT-AUDIT-DOCUMENT-CONSISTENCY.md)は、Acceptance順序、append-only Corrections、cold-reader、runtime regression、original reviewのbyte保存、public repository非変更を監査する。

[E73 Spark Implementation Audit](e73-spark-implementation-audit.md)は、Sparkが一commitで追加したE73 positive prototypeをTDD順序、negative controls、source coverage、derivation non-circularity、回帰で監査し、Acceptance completionにはchanges requiredと判定した記録である。

[Public-interest Package Inventory](public-interest-package-inventory-spark.md)は、Sparkがpublic／private repoの現物、実行可能model、Rust不在、三段階の公開候補を棚卸しした非決定的inventoryである。Curator boundaryはheuristic countsと未採用E5 candidateを明示する。

[E67–E72 Publication Package Manifest](public-e67-e72-package-manifest-spark.md)は、公開候補となるEnd-to-End Reference Execution Sliceの64-file executable closureと七つのevidence documentsを列挙する。隔離directoryで全六targeted experimentsと25 negative identitiesを再実行済みだが、public向けlink repairと採否は別gateである。

[Public-Interest Package Closure Refresh](public-interest-package-closure-refresh-spark.md)は、Sparkがcurrent revisionで64-file closure、45109 bytes、isolated GREEN、private link／path／secret riskを再計算したmechanical evidenceである。public candidate採否は行わない。

[Public-Interest Package Acceptance Review](public-interest-package-acceptance-review.md)は、fresh Claude Opus 4.6がP1–P7、package minimality、manifest determinism、private evidence exclusion、promotion authorization、overclaim riskをimplementation前に検査した記録である。

[Public-Interest Package Cold-Reader Review](public-interest-package-cold-reader-review.md)は、generated 73-file treeだけを読み、P1–P7と六misreading testsを検査し、runnerを独立実行して`PUBLIC_INTEREST_COLD_READER_ACCEPTED`と判定した記録である。

[Public-Interest Package Exit Audit](../EXIT-AUDIT-PUBLIC-INTEREST-PACKAGE.md)は、ordering、candidate digest、isolated execution、static／safety gates、cold-reader、promotion overlay、public非変更を監査する。

[Public-Interest Overlay Rehearsal Review](public-interest-overlay-rehearsal-review.md)は、fixed public baselineへのoverlayをread-onlyで再検査し、69 additions、3 replacements、zero deletion／mode change、75-file link closure、E67–E72 GREENを確認した。無印で残る二つの旧文書はcurrent GC-free方針と実装範囲を誤読させるため、public promotion前のblockerと判定した。

[Historical Banner Cold-Reader Review](public-interest-historical-banner-cold-reader-review.md)は、generated 75-file candidateだけを読んだfresh reviewである。二つの旧文書をcurrent design／roadmap／implementationと誤読せず、三current-authority documents、実装境界、全link、E67–E72を正しく再構成して`BANNER_COLD_READER_ACCEPTED`と判定した。

[Local Public Commit Pre-Push Review](public-interest-local-public-prepush-review.md)は、sibling public repoのlocal commit、actual GitHub parent、75-row manifest、committed treeをread-onlyで照合した。69 additions／5 modifications／0 deletion、manifest scope、historical body、authentication tag、runtime／static gates、remote未変更を確認し、`PUBLIC_PREP_ACCEPTED`と判定した。

[Public i18n Claim-Parity Review](public-i18n-parity-review.md)は、README英日sectionと六つのdocument pairを比較し、初回の二minor wording findingを記録した。Correction後のrerunはclaim strength、counts、commands、limitations、linksを一致と判定し、`PUBLIC_I18N_PARITY_ACCEPTED`となった。

[Public i18n Japanese-Only Cold-Reader Review](public-i18n-japanese-cold-reader-review.md)は、初回にhistorical bannerから日本語authorityへ戻れないblockerを検出して`PUBLIC_I18N_REJECTED`とした。Correction後のfresh rerunはREADME日本語sectionからhistorical復帰を含む全日本語pathとA8を再構成し、`PUBLIC_I18N_ACCEPTED`となった。

[Public i18n Local Commit Pre-Push Review](public-i18n-local-prepush-review.md)は、follow-up local public commit、live GitHub parent、80-path manifest、committed tree、bilingual navigation、historical body、runtime／static gatesをread-onlyで照合し、`PUBLIC_I18N_PREP_ACCEPTED`と判定した。

[Protocol Integration Roadmap Overlay Inventory](protocol-integration-roadmap-overlay-inventory-spark.md)は、README-only follow-upでも609-file full-candidate closureが必要であることを確認し、v3 sourceを直接更新する案を棄却してadditive overlay境界を固定したmechanical reviewである。

[Protocol Integration Roadmap Requirements Review](protocol-integration-roadmap-requirements-review.md)は、Roadmap-only follow-upのimplementation前requirementsを検査し、608-row complete-schema inheritance、全material-claim closure、RM-N01–RM-N12のnon-vacuity不足を指摘した。三findingはAcceptance Section 16へ採用済みである。

[E73R Final Review](e73r-final-review.md)は、old E73のfalse-greenから新しいAcceptance-first cycleを作り、archive claim、same-DB inventory、accepted forget consumption、wall-clock scanのfindingを採用した後、二つのfresh reviewが`E73R_ACCEPTED`と判定した記録である。

[BC02 SQLite Requirements Closure Review](sqlite-conformance-v0-bc02-requirements-review.md)は、case／inventory／normalized semantics、10 scenarioからsix assertionsへのaggregation、mandatory gate evidence、fault registry closureのfalse-greenとCorrectionを保存する。最新closureは43 contract mutations、4 closure mutations、safety／scope／日本語traceabilityの三観点で`ACCEPT`された。

[BC11 SQLite Runtime Review](sqlite-conformance-v0-bc11-runtime-review.md)は、replay pinning、五missing-role omissions、cross／dangling Findings、silent repair inventory、mutation identity、72／83 combined custodyを独立read-only reviewした記録である。二つのstale／surface-level findingsをcurrent filesの再読とCorrectionで解消し、最終`REVIEW_ACCEPTED`、high 0、medium 0、low 1を保持する。

[BC12 SQLite Requirements Review](sqlite-conformance-v0-bc12-requirements-review.md)は、placement release requirementsの三protection subcasesとactive-protection conjunctionを独立read-only reviewした記録である。初回二mediumをCorrectionし、再レビューのlow反例も20件目のstatic controlへ採用したうえで、最終`REVIEW_ACCEPTED`を保持する。

[BC12 SQLite Runtime Integration Review](sqlite-conformance-v0-bc12-runtime-integration-review.md)は、combined 83／83 runtime、current-source closure、session四bindings、profile availabilityのclaim boundaryをseparate read-only reviewer subagentが検査した記録である。初回high 1／medium 1のfalse-greenをCorrectionし、再レビューのhigh 0／medium 0／low 0、`ACCEPTED`を保持する。外部third-partyまたは最終exact-report reviewではない。

[SQLite Conformance v0 Exact-report Review](sqlite-conformance-v0-exact-report-review.md)は、fixed-revision二sealed sessionsのresult文書をmachine evidenceと照合した。初回high 1／low 1のevidence-placement finding、requirements bytesを変更しないCorrection、fresh re-reviewのhigh 0／medium 0／low 0、`ACCEPTED`を保持する。current result authorityは[SQLite Results](../RESULTS-SQLITE-CONFORMANCE-V0.md)と英日resultであり、このreview単独ではSQLite一般またはpublic promotionを認証しない。

[SQLite Conformance v0 Authority-binding Review](sqlite-conformance-v0-authority-binding-review.md)は、initial RED／`UNTESTED` historyを残したままaccepted exact SQLite resultをDESIGN、Backend英日、model Results、index、TDDへbindingしたdiffを監査した。high 0／medium 0／low 0、`ACCEPTED`であり、Spanner、production、public promotionへの非結論も確認した。

[Public Reviewer v3 Plan and Acceptance Review](public-reviewer-v3-plan-review.md)は、初回481／618-file算術review、9-doc link blockerとevidence provenanceを含むcritical findings、472／609-file KISS Correction、final exact-byte re-reviewを保存する。最終high 0／medium 0／low 0、`ACCEPTED`はrequirements freezeだけを受理する。

[Public Reviewer v3 Paired Inventory Review](public-reviewer-v3-paired-inventory-review.md)は、3-field manifestと6-field source lockの不可分なbinding、609-row exact join、successor static qualificationを独立に確認する。[Cold-reader Preflight](public-reviewer-v3-cold-reader-preflight.md)はtechnical gate前の非formal英日reader検査であり、formal acceptanceを代替しない。

[Public Reviewer v3 Execution Deviations](public-reviewer-v3-execution-deviations.md)は、operator interruption、obsolete requirements、wrapper defect、environment precondition rejectionとterminal receiptをsemantic failureから分離して加算的に保持する。[Human Artifact Countersign](public-reviewer-v3-human-countersign.md)は全technical／formal gate後にownerへ提示する未承認draftである。[Countersign Draft Review](public-reviewer-v3-countersign-draft-review.md)はprofile revision bindingのMedium findingとhistorical `ACCEPTED_DRAFT`を保持する。その後のself-test Correctionsでprofile bindingが変わったため、current dispositionsは`STALE_PENDING_TECHNICAL_FINAL`／`REVIEW_REQUIRED_AFTER_TECHNICAL_FINAL`である。これらはいずれもlocal preparationまたはpublic pushをauthorizeしない。

[Public Reviewer v3 Self-test Hook Review](public-reviewer-v3-selftest-hook-review.md)は、evidence-source substitution controlのshell quoting REDに対する最小修正、POSIX dependency、control lock／profile／verifier binding、TDD非過剰主張を独立read-onlyで検査し、high 0／medium 0／low 0、`ACCEPTED`と判定した。focused controlとfresh 1+31は別のruntime gateである。

[Public Reviewer v3 Exit Audit](../EXIT-AUDIT-PUBLIC-REVIEWER-V3.md)は、exact candidate、technical gates、formal reviews、owner countersign、local preparation、pre-push reviewをrequirement単位で追跡する。terminal gate完了までは`PUBLIC_REVIEWER_V3_EXIT_PENDING`である。

[Public Reviewer v3 Final Review Request](public-reviewer-v3-final-review-request.md)は、全technical gate terminal GREEN後にだけ開始するindependent implementation reviewと英日formal cold-readerのexact scope、禁止参照、terminal markerを固定する。self-test Corrections後はrequirements revisionとprovisional executable／profile revisionを分離し、current dispositionを`TECHNICAL_FINAL_PENDING`としている。

[Public Reviewer v3 Formal Cold-reader Review](public-reviewer-v3-formal-cold-reader-review.md)は、exact 609-file candidateだけを読むfresh English-only／Japanese-only readerが、maturity、exact SQLite tuple、472／47-file evidence境界、candidate contract、open Identity semantics、authorization statesを独立に復元した記録である。Acceptanceのactual five forbidden-answer probesを加算的follow-upで明示し、両readerともHigh 0／Medium 0／Low 0、exact formal markerでacceptedとなった。

[Public Reviewer v3 Formal Implementation Review](public-reviewer-v3-formal-implementation-review.md)は、preliminary reviewへ依存せず、candidate tree、paired inventory、baseline diffs、472／47-file closures、rights／claims／safety、technical receipts、language parity、authorization境界を独立再計算した記録である。High 0／Medium 0／Low 0、required Correctionなし、`ACCEPTED`となった。

[Protocol Integration Engine Candidate Inventory](protocol-integration-engine-candidate-inventory.md)は、Protocol Integration Proofでengineを選定する前に、Ory Hydra、Dex、ZITADELのexternal login、user-store coupling、claims path、再利用可能性を一次資料から同一観点で比較した非決定的inventoryである。Hydraを最初のfull-matrix候補とするが、exact version、license、local reproduction、runtime observationが揃うまで採用decisionとは扱わない。

[Protocol Integration Proof Plan and Acceptance Review](protocol-integration-proof-plan-review.md)は、initial Plan／Acceptanceのsame-SQLite comparisonがbackend replaceabilityを検査しないHigh blockerと、protocol leakage、credential authority、subject tuple、Outcome／Result、oracle、control non-vacuity、overclaimのfindingsを保持する。全findingをCorrection 1／2へ採用し、二回のre-reviewを経たcurrent exact Plan／AcceptanceはHigh 0／Medium 0／Low 0、`ACCEPTED`である。engine selection、runtime、public promotionは未完了である。

[Protocol Integration Proof Roadmap Cold Review](protocol-integration-proof-roadmap-cold-review.md)は、Correction後Plan／Acceptanceのexact hashesに対し、英日Roadmapのclaim parity、planned／implemented、Core／protocol、Rust未実装、production non-claim、Roadmap-only publication、push別承認をfresh readerが検査した記録である。High 0／Medium 0／Low 0、`ACCEPTED`だがfull requirementsまたはruntimeをacceptしない。

[Protocol Integration Current-source Review](protocol-integration-current-source-review.md)は、finite proofのcurrent exact sources、BR04 source closure、OI12 dynamic controls、adapter／engine境界を検査する。initial Medium 3をadditive Correctionsで閉じ、exact revision `b7a7cd765aa08a0dbf6faa6189b0a875d7ff652f`へのfresh re-reviewはHigh 0／Medium 0／Low 0、`ACCEPTED FOR PROTOCOL INTEGRATION PROOF ONLY`である。

[Protocol Integration Bilingual Consistency Review](protocol-integration-bilingual-consistency-review.md)は、英日Proof／Rust gate、Results／Exit Audit、DESIGN／model indexを照合する。意味論とclaim parityは一致したが、Exit AuditのTDD closure rangeとhistorical pending-state dispositionにLow 2件を検出し、additive adjudicationを要求した。

[Public Protocol Integration Sample v1 Requirements Review](public-protocol-integration-sample-v1-requirements-review.md)は、Roadmap successorとしてfinite runnable proofを公開候補化するPlan／Acceptanceを実装前に検査する。High 0／Medium 3／Low 0で、inherited reader-visible authority、runtime network／ports、immutable candidateとdependency-installed execution copyのstate分離をCorrection前のblockerとした。

Correction — 上記v3 index中の`STALE_PENDING_TECHNICAL_FINAL`、
`REVIEW_REQUIRED_AFTER_TECHNICAL_FINAL`、`TECHNICAL_FINAL_PENDING`は、それぞれの
historical sectionを説明した当時のdispositionである。current stateではtechnical
gates、formal implementation review、formal EN／JA readersがすべてGREENで、
owner draft `fc615ee`もindependent High 0／Medium 0／Low 0、
`ACCEPTED_DRAFT`となった。owner decisionはまだblank、local preparation／commitと
public pushは未承認である。

このreviewは次のdocumentation problemを露出した。

- 文書単位の`Status`だけではclaim単位のcurrent／supersededを表せない。
- experiment固有の非結論がrepository全域の棄却に見える場合がある。
- initial本文と後段Correctionの優先関係を横断的に追いにくい。
- historical evidenceとcurrent normative policyを区別する索引がない。

これらへの恒久対応は別PLANで扱う。現時点では[Licium Design Documentation](../../docs/DESIGN.md)を設計文書のstart nodeとし、review findingをcurrent decisionとして直接引用しない。

## Naming

- experiment batchに閉じたreviewは`eNN-eMM-<phase>-review.md`を基本とする。
- repository全域または複数batchを横断するreviewは対象を表すdescriptive nameを用いる。
- review依頼は`*-review-request.md`、実際のreviewは`*-review.md`として分離する。
- agent名は必要ならfrontmatter、Provenance、Adjudicationへ記録し、file nameをagent固有にしない。

## E194–E197 Correction Review

[Adversarial re-review](e186-e193-adversarial-rereview.md) records four gaps in
E186–E193. [Independent correction review](e194-e197-implementation-review.md)
records two additional Medium findings, their expected-first corrections and
bounded ACCEPTED re-review. The old acceptance is preserved, not silently erased.
