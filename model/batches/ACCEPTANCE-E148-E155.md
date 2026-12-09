---
Type: ACCEPTANCE
Updated: 2026-08-11T00:00:00+09:00
Status: active
Tags: licium, acceptance, core-v1, integration, oidc, tdd
Description: E148–E155 Core Contract v1 integrationの実行可能な受入条件。
---

# E148–E155 Acceptance

## Contract and Fixtures

1. CC01–CC12を変更せず、CC13–CC20のclaim、precondition、failure、effect、retry、provenance、non-conclusionをtraceできる。
2. A=SQLite、B=flat file、C=SQLiteが別physical storesとして開始する。
3. 二source occurrencesは一semantic associationへ収束するが、二provenance rowsを保持する。
4. `SECRET-E148`はSourceに存在し、View、Result、OIDC surfacesへ出ない。
5. local-only／synchronizedは同じcommon/domain Objects、Roots、Definitions、requests、Effectsを使い、synchronizedだけがReceipt closure ObjectsをRepositoryへ追加する。

## Validation and Evaluation

6. invalid／unknown／unsupported Definitionはtyped statusを返しpartial Resultを残さない。
7. accepted Receiptはcomplete validator-produced closureを持ち、Definition／Semantics／revision／shape／capabilityへbindする。
8. Receipt同期だけではCのlocal capability不足を埋めない。
9. synchronized Cはcapability追加だけでsynced Receiptを再利用する。local-only Cはexplicit local revalidation後もcapability不足であり、capability追加後にeligibleになる。いずれのlocal変更もRepository inventoryを変えない。
10. ordinary EvaluationはRepository、Result store、Observationを変更しない。
11. Result persistenceだけではEffect、Transition、Root、Publicationを作らない。

## Effect, Publication, and Distribution

12. accepted EffectはTransition、Decision Observation、new complete Rootをindivisibleに作る。
13. stale／incomplete／duplicate／failpoint Effectはpartial persistent artifactsを残さない。
14. `root-left`と`root-right`は同期後も両方保存され、HeadSet cardinalityは2である。
15. multi-Head Viewはper-root resultsとtyped conflictを返し、ambient winnerを返さない。
16. explicit merge Resultへのaccepted Effectは`root-merge`を保存するがHeadSetを変えない。別のaccepted PublicationだけがHeadSetを1へ減らし、rejected Publicationは変えない。
17. duplicate、reverse、prefix-resumeはObject inventoryを増幅せず、same-ID／different-bytesは既存bytesを変えない。
18. peer-local binding、capability、Prepared cache、TransferReceiptはRepository exportに現れない。

## Replay and OIDC

19. restart後、空Prepared cacheからbase／left／right／merge Viewsとprovenanceを再現する。
20. historical requestはcurrent Headへ読み替えない。
21. actual Authorization Code + S256 PKCE、ID Token validation、UserInfoがpinned Core v1 projectionで完了する。
22. direct Core projectionとOIDC claims mapping直前のprojectionが、それぞれ独立にfrozen oracleへ一致し、invocation pathsを区別できる。
23. raw OIDC／token／nonce／state／cookie／PKCEがCore request、Source、Result、provenance relationsへ現れない。
24. invalid proof、wrong nonce／state／audience、subject substitutionをpositive precondition後の対象branchで拒否する。
25. OIDC engineを除いたCore quick suiteが独立してGREENである。

## Mutation and Living Tests

26. duplicate、collision、Root completeness、Definition validation、Receipt authority、local export、secret leakage、read write、implicit Effect、partial Effect、implicit Publication、LWW、historical substitution、OIDC leakage／driftのdeclared mutantsを専用markerでkillする。
27. detectorはmutant flagやgeneric final mismatchでなく指定illegal observationを読む。
28. living-test inventory universeがaccepted Results／Exit Auditsから明示され、全entryがcurrent／proposed disposition、claim、witness、target decision、failure postconditionを持つ。
29. refactored／superseded testは旧testと同等以上のpositive／negative witness、decision reachability、mutation kill、postconditionを示す。
30. retired testはclaim撤回またはboundary変更の明示理由を持つ。

## Exit Gates

31. quick、integration、relevant extended suitesがfresh outputでGREENになる。
32. yash、dash、BusyBox sh、ShellCheck、pinned dev-sh profileがGREENになる。
33. CS-MDは0 MUST、Contextus bindingは`cs-md-only`でGREENになる。
34. independent requirements reviewとfinal implementation reviewがACCEPTEDになる。
35. 各guarded sessionはwait後remaining process 0を報告する。
36. Results日英とExit Auditはunsupported claimsとtest migrationを記録する。
37. public／remote promotionを暗黙実行しない。
38. Root members／parents、Publications、Receipt closure、local relations、Effect identities、sync sessions、replay rows、mutation matrixがfrozen fixtures／expectedに一致する。
