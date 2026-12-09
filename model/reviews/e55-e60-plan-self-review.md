---
Type: REVIEW
Updated: 2026-07-17T21:20:00+09:00
Status: confirmed
Tags: licium, model, e55, e60, review, trust, temporal
Description: E55–E60初稿PLANの時間軸、Trust相対性、rotation／revocation、結果保存、false-green riskに対するcritical self-review。
---

# E55–E60 Plan Critical Self Review

## Verdict

実験分解とscopeは妥当だが、Acceptanceへ進む前に九点のCorrectionが必要である。特にknowledge cutとobservation timeの混同、二種類のhistorical questionの混同、Trust Resultの状態遷移evidence化欠落はhigh severityである。

## Findings

### SR1 — high — `observed_at/cut`がsnapshot membershipと時刻を混ぜる

第4節は`observed_at/cut`を一行に置くが、knowledge cutは「どのEvidence Objectが評価可能だったか」を示すopaque snapshotであり、必ずしもtimeまたはtotal orderではない。`cut-before`というfixture labelを時間順としてSQLが解釈すると、E55自身が警戒するlexical latestを別名で導入する。

Correction：`knowledge_cut_ref`、`observation_receipt`、`evaluation_time`を別axisにする。cut membershipは明示relationから導出し、cut IDまたはreceipt sequenceをsemantic timeとして使わない。

### SR2 — high — historical questionが二種類ある

初稿はhistorical validityとcurrent acceptanceを分けるが、次の二queryを明示していない。

```text
as-known-then: 当時のknowledge cutで当時何を判断できたか
retrospective: 後から得たEvidenceを使って過去時点をどう評価するか
```

同じ過去`evaluation_time`でもknowledge cutが違えば両者は異なる。late revocationでprior Resultを保存するだけでは、この問いの違いを説明できない。

Correction：E55とE58に両queryを同じfixtureで並置し、Resultへevaluation timeとknowledge cutを両方残す。

### SR3 — high — Result materializationとPublication state transitionが未接続

E51R議論ではpure readが毎回writeする必要はない一方、ConflictまたはTrust ResultがPublication rejection、Head受理、Resolution等の状態遷移へ使われた場合はpinned inputsとevidenceを保存する方向へ収束した。E60はResult graphを挙げるだけで、ephemeral evaluationとrecorded decision evidenceを分けない。

Correction：E60に`Evaluate`と`RecordTrustObservation`を分けるcandidateを追加する。ordinary readの必須writeは採用せず、state transitionに使用したTrust Resultの保存要否をfinite caseで比較する。

### SR4 — high — RotationEvidence storageをcontinuity acceptanceへ直結し得る

K3／K4はold BindingまたはAuthority statementがnew Bindingを指すが、old Bindingがそのcut／time／Trust Definitionで受理可能だったかを評価しなければcontinuityにならない。単に`successor` edgeを置くfixtureはtrue-by-constructionになる。

Correction：rotation statement自体をEvaluation対象にし、issuer Binding、scope、evaluation time、knowledge cut、selected Trust Definitionをpinする。stored rotation statementをaccepted continuityとするnegativeを追加する。

### SR5 — high — temporal bindingのauthorityが不足

初稿はsecure clockを非結論にするが、`evaluation_time`をcaller parameterとして与えるだけではvalidity／revocation境界を任意に選べる。少なくとも「query parameterとしてのtime」と「Evidenceが主張するtime、そのAuthority」を区別しないとAcceptanceがtimestamp比較の実演になる。

Correction：E55で`evaluation_time_binding`のsource／authority／confidenceをopaque refsとして比較する。ただしtrusted time protocolを設計せず、不足時はindeterminate candidateへ進める。

### SR6 — medium — signature verificationとrevocation後のTrust acceptanceを再分離する必要

Bindingがrevokeされても、保存済みsignature bytesの数学的検証結果まで過去へ遡って`failed`になるわけではない。E58のscope比較だけでは、VerificationObservationとTrust acceptanceを一statusへ潰す余地がある。

Correction：E58とE60で`verification outcome`、`binding applicability`、`trust disposition`を別relations／Result edges候補にし、一booleanへcollapseするnegativeを要求する。

### SR7 — medium — E59のcross-Authority acceptanceが単一edgeで成立し得る

`explicit cross-Authority evidence追加後だけ受理`だけでは、そのedgeをqueryが直接読む循環fixtureになり得る。Repository write capabilityとAuthorityを分ける主張にも、誰がそのevidenceを提示し、どのDefinitionが受理したかが必要である。

Correction：cross-Authority evidenceをAttestation／Binding／selected Trust Definition／cutの組合せで評価し、raw relation existenceだけでは受理しないnegativeを追加する。

### SR8 — medium — E60 status候補が早期taxonomy固定に見える

accepted、rejected、failed、indeterminate等は必要な情報差だが、一enumを採用するDecision Gateがない。E51Rのuniform Derived graphから離れ、Trust専用Result typeを作る危険がある。

Correction：statusはcomparison outputとし、複数orthogonal edgesか一statusかをAcceptanceで比較する。Trust専用Core schemaまたはRust enumを採用しない。

### SR9 — medium — Local／Peer equivalenceの独立性が弱い

E51Rの既知limitと同様、同じSQLへexecutor labelを二つ付けただけではimplementation equivalenceを示さない。E60 predictionはLocal／Peer insertion order差に限定されているが、Acceptanceが同じsource loadを再利用するとvacuousになる。

Correction：物理的に別SQLite filesまたは少なくとも異なるsource scripts／delivery orderを要求し、semantic symmetric differenceだけを比較する。独立codebase equivalenceは非結論に残す。

## Additional Low-severity Checks

- `effective_at`は信頼済み事実ではなくEvidence claimとして扱う。
- malicious Bindingの`newest` labelは他fixtureと文字列順が偶然一致しないようにする。
- overlap caseは同一Publicationに二verified Attestationsが実在するnon-vacuity assertionを持つ。
- diagnostics non-leakageはsignature bytes、key material、private Identity valuesを別sentinelsにする。
- E55–E60のsource transportはE51R同形候補を使っても、Core schema adoptionを意味しない。

## Required Plan Corrections

1. temporal axesをcut、receipt、evaluation timeへ分離する。
2. as-known-thenとretrospective queryを追加する。
3. ephemeral Resultとstate-transition evidenceを分ける。
4. rotation statementを評価対象にする。
5. evaluation time bindingのauthority不足を表現する。
6. verification、binding applicability、trust dispositionを分ける。
7. cross-Authority evidenceの循環fixtureを防ぐ。
8. Result taxonomyをcandidate comparisonへ格下げする。
9. Local／Peerを別physical sourceへする。

これらを旧PLAN本文の削除またはsilent rewriteではなく、末尾Correctionとして反映した後にAcceptanceへ進む。

## Review Scope

read-onlyで初稿`a9d36fed`を評価した。fixture、expected TSV、evaluator、runnerは作成していない。

## Correction Disposition

PLAN Correction 1はSR1–SR9をすべて明示的に反映した。temporal axes、二historical queries、Result recording、rotation evaluation、time authority、verification分離、cross-Authority evaluation、Result shape comparison、Local／Peer independenceをAcceptance requirementsへ追加した。Acceptance作成へ進める判定は妥当である。

## Plan-stage Verification

Correction後、fixture、expected TSV、evaluator、runnerが未作成であることを確認した。main 178、state 4、distributed 6＋8、repository 6＋11、prototype 13、publication 7＋10、identity 8＋32、Pair／Tuple全stage、epoch 4＋21はstatus 0だった。

Plan、review、Design index、model indexはCS-MD MUST 0。SHOULDは既存方針と同じrelative-link preferenceだけである。range whitespaceはclean、public repositoryも`main...origin/main`でcleanだった。

## References

- [E55–E60 Plan](../PLAN-E55-E60.md)
- [E51R Final Self Review](e51r-final-self-review.md)
- [E41–E47 Results](../RESULTS-E41-E47.md)
