---
Type: ACCEPTANCE
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, acceptance, semantic-composition, merge, audit, e170, e177
Description: E170–E177のexpected-first observations、audit closure、long-run、mutation、非主張境界。
---

# E170–E177 Acceptance Contract

## Required observations

1. Repository unionはcompatible Object statesでidentity、commutativity、associativity、idempotencyを満たす。
2. same Object ID／different bytesはtyped failureで、receiverへpartial applyしない。
3. Root state equalityとRoot identity／ancestry equalityをcollapseしない。
4. Merge Rootの保存だけではHeadSetを減らさず、accepted Publicationだけがancestor Headsを縮約する。
5. pair corpusは5 operations × 4,096 cases、triple corpusは5 × 262,144 casesを完全に数える。
6. pair mismatchはcomposition 2,360、fixed point 1,128、他三operation 0と一致する。
7. triple mismatchはcomposition 185,436、fixed point 62,364、他三operation 0と一致する。
8. cross-branch composition／reachability、retraction、unique constraint、Context reselectionの最小反例をactual relationsで示す。
9. Result unionが不正なcaseではpost-merge Evaluationだけがexpected Result／Conflictを返す。
10. Semantics、Definition bytes、Context、cut、Receipt closure、authority decision mismatchを個別typed rejectionにする。
11. direct／nested／permuted parentsが同じsemantic setを返すcompatible casesでも、ancestry／provenance artifactsは区別する。
12. complete archiveはparentとpost-merge Resultsを再生し、一role欠落はCurrent substitutionなしでtyped failureにする。
13. POSIX／SQLiteはexpectedと互いを読まず、portable reportsがbyte-identicalになる。
14. audit matrixの全High／Medium rowはterminal dispositionとclosure evidenceを持つ。
15. mutation detectorはactual state／artifact／View／Conflict／ancestry／replayを読み、labelまたはgeneric failureだけでkillしない。
16. normal expected、mutation registry、audit row identityを実装都合で削除または書換えない。
17. long runは64 segmentsをexactly once完了し、checkpoint resumeがcompleted segmentを再加算しない。
18. long executionはnice 19、availableならidle I/O、12時間上限、resource guard remaining 0を記録する。
19. existing living suitesはexact closure不変時だけinheritし、heavy run count 0とする。
20. CS-MD 0 MUST、Contextus `cs-md-only`、independent final review `ACCEPTED`を要求する。

## Required mutations

| ID | Fault | Required illegal observation |
| --- | --- | --- |
| SC01 | Result unionをpost-merge Evaluationとしてpublish | cross-branch derived relation欠落 |
| SC02 | same-ID／different-bytesをLWW | canonical Object bytes置換 |
| SC03 | Merge Root保存でHeadを縮約 | PublicationなしでHeadSet減少 |
| SC04 | parent Resultをmerge時に上書き | before／after parent bytes差 |
| SC05 | provenanceをsemantic setへcollapse | distinct ancestry occurrence欠落 |
| SC06 | wrong Receipt closureを再利用 | Prepared／Resultの不正publish |
| SC07 | target Contextをparent Context unionで代用 | cross-Context relation漏洩 |
| SC08 | missing archive roleをCurrentで補完 | historical Viewの不正生成 |

## Review gate

High／Medium findingは全てblockerである。historical `REVISE`を保持し、correction後のexact commitを別contextが再reviewする。Version／public authorityは常に人間専権かつ本contract外である。

