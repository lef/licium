---
Type: SPEC
Updated: 2026-08-11T00:00:00+09:00
Status: active
Tags: licium, acceptance, semantics, semver, list, context, delegation, archive, e156, e164
Description: Licium 0.0.1 public-candidate semantics batchのexpected-first受入条件。
---

# E156–E164 Acceptance

## Ordering and history

1. Plan、Acceptance、version policyをfixtures、expected、runnerより先にcommitする。
2. independent requirements reviewを実装前に行い、findingは削除せずCorrectionとして反映する。
3. E1–E155のPlan、Acceptance、Results、expected、negative controlsを削除またはsilent rewriteしない。
4. 既存14 living-test assetsはparity evidenceなしにsupersede／retireしない。
5. E156–E164は最後のpre-Rust batchまたは`0.0.1` release済みとは記述しない。

## Version binding

6. release、Core Contract、Evaluation Semanticsを別axesとして記録し、初期candidate値をそれぞれ`0.0.1`、`0.0.1`、`licium-evaluation-semantics/0.0.1`とする。
7. `Core Contract v0`／`Core v1 Integration`をSemVerと解釈しない。
8. Evaluation Request、Receipt、Result、replayはSemantics family、exact version、immutable Object ref、validated closureへbindする。
9. exact matchだけがeligibleであり、`latest`、range、nearest、version-only、object-only fallbackを拒否する。
10. same version／different Object bytesをcollisionまたはbinding mismatchとして拒否し、既存bytesを変更しない。
11. wrong Definition、Semantics、validator revision、shape、capability Receiptを別typed reasonへ写す。
12. SemVer textだけをhistorical integrityまたはcontent identityとして扱わない。

## Evaluation Semantics

13. candidate capabilitiesはselection、projection、composition、set union、stratified difference、typed predicates、finite monotone least fixed pointから開始する。
14. 各retained primitiveはE159–E163の少なくとも一positive witnessと一deletion mutationを持つ。
15. witnessを失わない能力はprimitiveとして残さず、削除またはderived operationへ分類する。
16. `emit_diagnostic`をrelation operatorへ暗黙追加せず、Result envelopeとの比較をexpectedへ固定する。
17. accepted Definitionはfinite、set-based、active-domain preserving、deterministic、effect-free、evaluation-order independent、witness-bearingである。
18. positive recursionはfinite monotone least fixed point、negationはstratifiedとし、negative cycleをEvaluation前に拒否する。
19. resource limitはtyped failureだけを返し、partial semantic Result、Prepared artifact、Receiptを公開しない。
20. SQLiteとPOSIX executorはindependentで、同じaccepted／rejected set、relations、diagnostics、provenanceを返す。

## List decision

21. E157は計画した九use-case classesを全て実relation fixturesとしてinstantiateする。
22. unordered、typed sequence、sequence graphをorder、duplicate、occurrence、element provenance、concurrent divergence、replayで比較する。
23. representation／presentation／protocol-local orderをsemantic Identity orderへ昇格させない。
24. native Listなしの採用は、required semantic informationをunordered relationsまたはsequence graphが保持できる場合だけ許す。
25. sequence graphでもrequired informationを保持できないcaseがあればtyped Listを自動採用せず、`0.0.1` public-candidate gateをBLOCKEDとする。
26. List decisionはKV／Pair physical Kernel、canonical encoding、distributed sequence merge ruleを暗黙決定しない。

## Context and delegation

27. 同じEntity／Root／Authority Domainからemployee、father、SOC operator Contextが異なるIdentity relationsを返す。
28. Contextはexplicit purpose、relationship、acting role、audience bindingsを持ち、opaque labelだけでnear-missを受理しない。
29. missing／substituted Contextはtyped failureまたはexactly different Resultとなり、ambient Contextを代入しない。
30. non-selected secret ValueはView、Result、diagnostic payload、provenance outputへ現れない。
31. Human、LLM Agent、workload delegationを同じordinary relation machineryで評価する。
32. scope、audience、acting role、validity、retractionの一軸違いがdelegated relation inclusionを変える。
33. retractedまたはout-of-scope delegationをResultへ含めないが、Source evidenceを削除しない。
34. final authorization permit／deny、legal agency、Trust correctnessをCore Resultとして主張しない。
35. explicit mappingなしにco-resident domainsの同値literalを同一Entityへ収束させない。
36. selected domain外のValue／provenanceを出力へ混入させない。

## Definition evolution and backend symmetry

37. Definition／schema v1、v2、unknownを同じRepositoryへ保持する。
38. unknown DefinitionはStored／retainedだがValidated／Prepared／Resultなしである。
39. new validatorは同じpinned unknown Objectを後日acceptでき、old Receipt／findingを上書きしない。
40. v1 historical replayはv2存在後もv1 Semantics／Definition／Contextで同じResultを返す。
41. identical logical cutをSQLite／flat-fileへ双方からingestし、portable Result、diagnostics、provenanceがbyte-identicalである。
42. backend-local cache、binding、capability、transfer stateはportable comparisonへ混入しない。

## Distribution, Evidence, and archive

43. offline branchesはambient winnerなしで複数Headsを保持し、explicit merge Resultとaccepted Publicationだけで一Headへ減る。
44. OIDCとM2M Evidenceはexplicit mappingで同じsemantic associationへ収束できるが、occurrence、producer、binding、provenanceを分離する。
45. protocol、crypto、token、signature vocabularyはCore selected relationsへ現れない。
46. archive cutはRoot、Definition、Context、Semantics、Receipt closure、Evidenceのcomplete replay closureを持つ。
47. verified archive後のactive replica releaseはcanonical deleteまたはforgetとして記録しない。
48. fresh restoreはpre-archive Identity View、delegation relations、diagnostics、provenanceへbyte一致する。
49. restoreはCurrent、Publication、HeadSetを変更しない。
50. wrong／missing archive、missing historical inputをcurrent stateまたはnearest versionで代替しない。

## Falsification

51. Planで列挙した11 mutation classesをactual decision sitesへ一件ずつ置く。
52. 各detectorはactual illegal View、Result、Receipt、provenance、HeadSet、archive relationを読む。
53. mutation flag、control name、case ID、generic nonzero、aggregate `cmp`だけをkill evidenceに使わない。
54. normal expectedはmutation実装後のoutputへ追従させない。
55. all mutationsはdedicated frozen markerへ一致し、unrelated failureではGREENにならないpositive preconditionを持つ。

## Living tests and gates

56. living-test manifestは既存14 entriesとE156–E164 capstoneのclaim／witness／decision／postcondition／tierを閉包する。
57. quickはCore semantics、List decision、portable Context／Delegation、mutationをOIDCなしで実行できる。
58. integrationはactual OIDC／M2Mを実行し、protocol-neutral boundaryを検査する。
59. impact manifestは各changed pathから既存living-test entrypointへのdependency closureとexact hashを記録する。
60. closure hashが既存accepted evidenceから不変のsuiteは再実行せず、evidence inheritanceを明示する。
61. changed closureへ到達するsuiteだけをleaf entrypoint単位で実行し、全extended／heavy aggregateを作成または実行しない。
62. Plan／Acceptance、review、expected-first、component実装中はheavy suiteを実行しない。
63. yash、dash、BusyBox sh、ShellCheck、pinned dev-sh profileがGREENである。
64. 実行が必要なlong leafはresource guardのreason、SID、終了statusを記録し、wait後remaining process 0を確認する。
65. Results日英、Exit Audit、version manifest、claim-to-evidence mapを作る。
66. CS-MDは0 MUST、Contextusは`cs-md-only` bindingだけを主張する。
67. independent final implementation reviewがall blocking findings resolvedと判定する。

## Public-candidate boundary

68. Acceptance 6–67の未決、FAIL、evidence欠落が一件でもあれば`0.0.1`をpublic candidate eligibleとしない。
69. eligibilityはpublic sibling preparation、commit、push、tagをauthorizeしない。
70. candidateはRust、Spanner、production durability／performance、real Trust、Byzantine／DoS、formal proofを支持しない。
71. public preparationはexact manifest、rights／data、secret、private provenance、absolute path、relative link、deterministic rebuildを検査する。
72. public `main` pushとannotated `v0.0.1` tagはexact reviewed commitに対する別々の明示authorizationを必要とする。

## Correction 1 — 2026-08-11 — Requirements Review Binding

以下はAcceptance 1–72を削除せず補足するnormative criteriaである。Acceptance 68の
public-candidate gateはAcceptance 6–67だけでなくC01–C08も全て閉じる必要がある。

C01. Acceptance 14は、positive witnessをE159–E163、primitive deletion mutationとretention decisionをE158に要求する。

C02. E157は九caseそれぞれについて、semantic order、duplicate multiplicity、occurrence identity、element provenance、concurrent divergence、historical replayのrequired／not-requiredをexpected-firstで固定し、各required fieldへpositive dataとexact loss detectorを持つ。

C03. sequence graphがC02の全required observationsを保持し、not-required semantic orderを発明しない場合だけnative Listなしを選べる。一件でも失えばtyped Listを自動採用せずcandidateをBLOCKEDとする。

C04. `emit_diagnostic`比較は同一inputのFinding reason、witness refs、provenance、portable Result relationsを検査する。envelopeだけで全て保持できる場合はprimitiveを残さず、保持できない場合は追加能力を実装する前にrequirementsを再reviewする。

C05. delegation validityはpinned explicit evaluation instant／intervalに対して評価し、ambient clockを読まない。provenanceはrequired traceability inputだが、それ単独の差でdelegated relation inclusionを変更しない。

C06. backend byte comparisonはrelationごとのcolumns、escaping、header、`LC_ALL=C`全sort keyを固定したportable comparison artifactsへ限定し、Core canonical encodingを主張しない。

C07. evidence inheritance closureはentrypoint、transitive scripts、fixtures、expected、profile、tool／runtime locks、prior evidence bindingを含み、current treeから独立再計算したpath setとexact bytesで検証する。manifest／algorithm／lock changeの影響を受けるleafは継承不可とする。

C08. public済みSemanticsのbreaking／additive semantic changeは既存versionをsilent rewriteせず次patch versionを作る。observable Core Contract changeも次patch versionを作り、release manifestはrelease／Core／Semantics axesとchange classificationを明記する。

## References

- [Plan](PLAN-E156-E164.md)
- [Semantic Versioning Policy](../docs/semantic-versioning-policy.ja.md)
- [Semantic Versioning Policy (English)](../docs/semantic-versioning-policy.en.md)
- [E148–E155 Acceptance](ACCEPTANCE-E148-E155.md)
- [Public Sample Promotion Contract](PLAN-PUBLIC-SAMPLE-CONTRACT.md)
- [Independent Requirements Review](reviews/e156-e164-plan-acceptance-review.md)
