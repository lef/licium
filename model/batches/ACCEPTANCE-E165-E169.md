---
Type: SPEC
Updated: 2026-08-12T00:00:00+09:00
Status: active
Tags: licium, acceptance, semantics, version-authority, multi-head, definition, context, replay, e165, e169
Description: E165–E169 cross-product semantic coherenceのexpected-first受入条件。
---

# E165–E169 Acceptance

## Ordering and Authority

1. PlanとAcceptanceをfixtures、expected、runnerより先にcommitする。
2. independent requirements reviewを実装前に行い、findingは削除せずCorrectionとして残す。
3. E156–E164のPlan、Acceptance、expected、runtime behavior、reviewをsilent rewriteしない。
4. machine componentはVersion番号、Version/Object binding、freeze、releaseを制定しない。
5. actual Version freezeはfamily、Version、immutable Object、manifest、evidence、reviewへbindしたhuman countersignだけが行える。
6. synthetic authority fixtureは`synthetic-human-authority`と明示し、actual countersignと混同しない。
7. Version freeze、public preparation、local public commit、push、tag、releaseを別authorization statesとする。

## E165 — Candidate Difference

8. candidate AとBは別immutable Object refsを持ち、Aは既存observable baseline、Bは一つのadditive witness差を持つ。
9. same Object refのbytesまたはobservable behavior差を`OBJECT_REPRESENTATION_CHANGED`として報告する。
10. different Objectsのadded、removed、changed relationsを完全列挙する。
11. classification proposalは`unchanged／additive／breaking／ambiguous`だけを返し、Version番号を割り当てない。
12. ambiguousな差を自動でpatch-compatibleにしない。
13. synthetic decisionにないVersion/Object pairをeligibleにしない。
14. synthetic freeze後のsame-Version rewriteを`FROZEN_VERSION_BINDING_MISMATCH`とする。
15. candidate B存在後もcandidate A Resultはbyte-identicalである。
16. actual `VERSION-MANIFEST.tsv`は`initial-candidate / not-released`のままである。

## E166 — Mixed-Semantics Heads

17. left、right、unknownを同じHeadSetへ保持し、ambient winnerを選ばない。
18. per-Head ResultはHead、Semantics Object、Definition、Receipt、Contextへexact bindする。
19. unpinned evaluationは`SEMANTICS_PIN_REQUIRED`となる。
20. labelまたはproposed version差だけでRepository conflictを生成しない。
21. unknown Headはtyped unsupported statusとなり、left／right valid Resultsを消さない。
22. merge requestはtarget Semantics Object、Definition、Contextを全て明示する。
23. merge bindingはsynthetic decisionから得て、ambient latestまたはVersion番号比較をしない。
24. explicit mergeだけがnew Resultを作り、parent Resultsを変更しない。
25. merge後もleft／right Resultを元のpinsで再生する。

## E167 — Definition-as-Data

26. Identity Definition、validator Definition、constraints、requestsをordinary graph dataとして保持する。
27. privileged Meta class、Level field、hard-coded target Definition IDを要求しない。
28. validationはDefinition Object、Semantics Object、validator revision、shape、capabilities、closureへbindしたactual Receiptを生成する。
29. generated accepted ReceiptだけがIdentity evaluationをeligibleにする。
30. unknown predicate、missing ref、negative cycle、unsupported capabilityはStoredのみで、Validated／Prepared／Resultは0である。
31. changed Definition bytesへのold Receipt reuseは`DEFINITION_OBJECT_MISMATCH`となる。
32. synthetic Version decisionだけでvalidationを迂回できない。
33. POSIX／SQLiteのvalidation、Receipt、Identity Resultがportable expectedとbyte-identicalである。

## E168 — Context／Delegation Branch Replay

34. employee、father、SOC branchesは同じEntityでも別Head、Context、Semantics pinsを持つ。
35. purpose、relationship、acting role、audience、evaluation instant、Authority Domainをexact pinする。
36. employee、father、SOC relationsを別branchへ漏洩させない。
37. retractionは所属branchだけに効き、別Headへambient伝播しない。
38. merge前の三Result、Receipt、provenanceを保持する。
39. merge Resultはsynthetic decisionとexplicit Contextから生成し、parent artifactsを変更しない。
40. archive closureは全parent／merge inputs、Definitions、Semantics Objects、Receipts、Contexts、provenanceを含む。
41. fresh restoreはparent三Resultとmerge Resultをbyte-identicalに再生する。
42. restoreはCurrent、HeadSet、actual Version authority stateを変更しない。

## E169 — Falsification

43. Planの13 mutation classesをactual decision sitesへ一件ずつ置く。
44. 各mutationはnormal positive preconditionを先に確認する。
45. detectorはactual difference、decision、Receipt、Result、View、archive、state artifactの指定illegal observationを読む。
46. mutation flag、name、case ID、generic nonzero、aggregate mismatchだけをkill evidenceに使わない。
47. normal expectedをmutation outputへ追従させない。
48. 全mutationはdedicated frozen markerへ一致する。

## Gates and Evidence

49. expected-first relationはcandidate difference、classification proposal、synthetic decision、per-Head Result、Definition Receipt、merge、replay、mutation markerを含む。
50. POSIX／SQLite evaluatorは独立で、expectedまたは相手のoutputをruntimeで読まない。
51. quick gateはE156–E169のsemantic componentsをOIDCなしで実行する。
52. actual OIDC／M2M integrationは変更が到達する場合だけ既存non-heavy leafを再実行する。
53. changed-path impactはentrypoint、transitive scripts、fixtures、expected、profile、tool locks、evidence bindingのexact bytesを検証する。
54. unchanged heavy leafはexact closureから継承し、heavy leaf／aggregateを実行しない。
55. ShellCheck、yash、dash、BusyBox sh、pinned dev-sh profileがGREENである。
56. Results日英、TDD、Exit Audit、Version authority ledger、claim-to-evidence mapを作る。
57. CS-MDは0 MUST、Contextusは`cs-md-only`だけを主張する。
58. independent final implementation reviewがall blocking findings resolvedと判定する。

## Completion and Non-claims

59. Acceptance 1–58の未決、FAIL、evidence欠落が一件でもあればcross-product coherenceをGREENとしない。
60. GREENはVersion freezeまたはactual Version assignmentを意味しない。
61. GREENはpublic preparation、copy、commit、push、tag、releaseをauthorizeしない。
62. Rust、canonical encoding、実暗号、Trust、Spanner、production durability／performance、Byzantine／DoS、formal proofを支持しない。
63. completed batchは次の作業候補として`0.0.1 Public Semantic Sample Preparation`を提示できるだけである。

## Correction 1 — 2026-08-12 — Independent Requirements Review

以下はAcceptance 1–63を削除せず補足するnormative criteriaである。Completionには
Acceptance 1–63とC01–C14の全てが必要である。

C01. inherited E156 `semantics-002-a / 0.0.2 / bound`はlegacy test bindingであり、actual
Version authorityとして使わない。別のunversioned candidate inventoryを使う。

C02. legacy bindingだけでは`HUMAN_VERSION_DECISION_REQUIRED`となり、eligibleにならない。

C03. independently authored `synthetic-human-authority` decisionだけが実験内Version/Object
pairをeligibleにする。machine proposalからdecisionを生成しない。

C04. actual E156 `VERSION-MANIFEST.tsv`は全normal／mutation実行の前後でbyte-identicalである。

C05. candidate outputs、compatibility obligations、added／removed／changed relation observationsを
classificationより先に固定し、unchanged／additive／breaking／ambiguousの全caseを検査する。

C06. classifierはcandidate ID、proposed Version、synthetic decision、expected classificationを
inputにせず、proposal axisとSemVer policy change-classification axisを別に記録する。

C07. fresh validation runはReceiptなしで始まり、ordinary graph dataからactual Receiptを生成・
publishし、同じrunのHead evaluatorがそのartifactをconsumeする。

C08. generated ReceiptはSemantics family、synthetic exact-Version decision、Semantics Object、
exact Definition Object／bytes、validator revision、shape、capabilities、closureへbindする。
missing／pre-seeded／forged／stale／modified Receiptはtyped failureでPrepared／Result 0となる。

C09. employee／A、father／B、SOC／B、unknown／unsupportedを一つのfour-Head topologyとして
評価し、三valid Resultsと一typed statusを同時に保持する。

C10. 各Head envelopeとarchive closureはCorrection Planで列挙したexact pins、decision、
validator inputs、Receipts、Contexts、provenance、merge artifactsを閉包する。

C11. 十三mutationのexpected-first registryはsource decision、injection point、positive
precondition、produced artifact、illegal observation、detector input、frozen markerを一rowずつ持つ。
report substitutionは禁止し、auto-freezeはactual manifestを書かない。

C12. impact baselineをCorrection込みexact commitへbindし、全changed pathのobject bytesと
leaf closureを独立再計算し、dirty driftを拒否する。manifest／algorithm／profile／lock／
evidence binding changeはinheritance不可とする。

C13. independent requirements re-reviewがC01–C12を閉じるまでexpected-first artifactを作らない。

C14. CompletionはCorrection Planのadditional non-claimsを全て保持し、synthetic proposal／
decisionをgeneral SemVer correctnessまたはactual human authorityとして表現しない。

## Correction 2 — 2026-08-12 — Exact Mutation and Impact Rows

C15. expected-first mutation registryはCorrection 2 PlanのMX01–MX13をexactly once含み、各rowの
source decision、injection point、positive precondition、produced artifact、illegal observation、
detector input、frozen markerを変更または省略しない。

C16. MX02はdisposable synthetic authority stateだけを変異し、actual E156
`VERSION-MANIFEST.tsv`を全実行前後でbyte-identicalに保つ。

C17. baselineからfinal candidateまでの全changed pathはexact object／bytes、reachable leaf
closure、reason、`RUN／INHERIT／BLOCKED`のexactly-one dispositionを持つ。未列挙、重複、
evidenceなしdispositionはFAILとなる。

## References

- [Plan](PLAN-E165-E169.md)
- [E156–E164 Acceptance](ACCEPTANCE-E156-E164.md)
- [E51R Definition Graph Results](RESULTS-E51R.md)
- [E132–E139 Results](RESULTS-E132-E139.md)
- [Public Sample Promotion Contract](PLAN-PUBLIC-SAMPLE-CONTRACT.md)
- [Independent Requirements Review](reviews/e165-e169-plan-acceptance-review.md)
