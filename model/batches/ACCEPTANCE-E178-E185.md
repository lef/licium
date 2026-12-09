---
Type: ACCEPTANCE
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, acceptance, collision, distribution, federation, e178, e185
Description: E178–E185の比較観測、分散収束、Result transport、mutation、review境界。
---

# E178–E185 Acceptance Contract

## Required observations

1. same delivery replayは一delivery、same bytes／distinct occurrencesは二occurrencesとして観測する。
2. Representation identity collisionとsemantic constraint conflictは別status、別decision pathになる。
3. Functional方式はcollision transactionをatomic rejectionし、eligible receiverへpartial applyしない。
4. Multivalue方式は両candidateを保持し、derived Object Viewをtyped collisionにする。
5. raw candidate inventoryとeligible Object Viewを混同せず、LWW／arrival-order winnerを生成しない。
6. Functional方式がremote branch bytesを保持しない場合、remote Rootはtyped incompleteとなることを隠さない。
7. 各Rootはexact representationをpinし、ID-only membershipを許さない。
8. accepted conflicting Publicationsは二Headsを導き、Root保存だけではHeadを縮約しない。
9. explicit resolution Rootのaccepted Publicationだけがancestor Headsを縮約する。
10. resolution後も両candidate、branch Roots、pre-resolution collision Resultをhistorically replayできる。
11. untrusted／unaccepted RootのcandidateはPublishedViewへcollisionを注入しない。
12. 六peerはring／star／asymmetric、forward／reverse、duplicate／resume、720 delivery permutationsで同じraw inventory／Root inventoryへ収束する。
13. Functional／Multivalueの差は同じfixtureからactual stateとして導出し、case ID lookupで生成しない。
14. collision Outcomeのpersist失敗は元Outcomeを消さず、再帰Observationを生成しない。
15. persisted Result、Decision Observation、executor receiptは別counts／relationsになる。
16. equal complete pins＋equal evaluator semanticsはpeerを跨いで同じlogical Resultを返す。
17. knowledge cut、Definition、Profile、Context、Semantics、authority decision、Receipt closureの各mismatchは別typed rejectionになる。
18. same Authority DomainだけではResult再利用を許可しない。
19. verified same-domain Resultはcache／evidenceとして再利用でき、local full evaluationとlogical parityになる。
20. foreign-domain Resultはlocal Resultへcopyせず、protocol-neutral Evidenceからlocal Resultを再評価する。
21. actual OIDC／M2M producerからCore inputへのmapping後にprotocol vocabularyが0である。
22. POSIX／SQLiteはexpectedと互いを読まず、portable reportsがbyte-identicalになる。
23. comparisonは六固定基準を全てreportし、採用／open判断をexecutorへhard-codeしない。
24. mutation detectorはactual inventory、View、Root、HeadSet、Result、Observationを読み、labelやgeneric failureだけでkillしない。
25. fixtures、expected、mutation registryはexecutor outputへ追随して変更しない。
26. checkpoint resumeは完了segmentを再加算せず、nice 19、idle I/O、resource guard remaining 0を記録する。
27. existing living suitesはexact closure不変時だけinheritし、heavy run count 0とする。
28. CS-MD 0 MUST、Contextus `cs-md-only`、独立final review `ACCEPTED`を要求する。

## Required mutations

| ID | Fault | Required illegal observation |
| --- | --- | --- |
| CM01 | same-ID異bytesをLWW | candidateまたはeligible bytesのarrival-order winner |
| CM02 | conflicting candidateを破棄 | raw inventory／historical Root closure欠落 |
| CM03 | same bytesの独立occurrenceをcollapse | provenance occurrence欠落 |
| CM04 | collision transactionをpartial apply | unrelated incoming Objectだけreceiverへ混入 |
| CM05 | RootがIDだけをpin | branch representationを取り違えたreplay |
| CM06 | Root保存でautomatic merge／Head縮約 | PublicationなしのHeadSet減少 |
| CM07 | untrusted candidateをPublishedViewへ混入 | accepted Source外のcollision注入 |
| CM08 | same-domain Resultをpins未検証で採用 | wrong-pin Result reuse |
| CM09 | foreign Resultをlocal Resultへcopy | local re-evaluation欠落 |
| CM10 | Resultからpin一軸を除外 | false cache hit |
| CM11 | collision Observation保存失敗を再帰記録 | observation count増幅 |
| CM12 | resolutionでhistoryを削除 | branch Root／candidate／old Result欠落 |

## Review and authority gate

High／Medium findingは全てblockerとする。requirements review、adversarial implementation review、exact-commit final reviewを分離し、歴史的`REVISE`を削除しない。Semantic Versionのassignment／freeze、public preparation／copy／push／tagは本contract外の人間専権である。
