---
Type: REVIEW
Updated: 2026-07-17T13:51:02+09:00
Status: confirmed
Tags: licium, model, review, e41, e42, e43, e44, e45, e46, e47, final
Description: E41–E47 implementation、RESULTS、Exit Auditのoverclaim、false green、layer leakage、record completenessに対するfinal self-review。
---

# E41–E47 Final Self Review

## Scope

E41–E47 implementation、35 expected relations、ten negative identities、TDD history、RESULTS、日英result docs、Exit Auditを次の観点で評価した。

- expectedへactualをfitしていないか。
- static fixtureから必ず出るdemonstrationをdistributed proofと呼んでいないか。
- Local／Peer equivalenceが固定zero outputを読むだけになっていないか。
- Root ancestryとAuthority、storageとtrust、ViewAtとPublishedViewを再結合していないか。
- missing relation、same-cardinality set、result envelope欠落によるfalse greenがないか。
- `PublicationObservation`案を実験以上に確定していないか。

外部LLM reviewerは使用していない。

## Findings Addressed Before This Review

### F1 — high — E46 stored-object coverage was incomplete

初版comparisonはRootParent、RootMember、Attestationを比較していなかった。`54b2c205`で双方向`EXCEPT`へ追加し、expected zeroを維持した。

### F2 — high — E47 set comparison used cardinality only

同数で異なるobserved Head setsをfalse equalにするため、`d3fa2524`でaware／unaware setsのexact symmetric differenceへ変更した。

### F3 — medium — E46 Published result compared only Head handles

HeadSet equalityとRoot View equalityから結果同値を推測していた。`584b584e`でfinal HeadとState Viewをjoinし、`root,id,value`を直接比較した。

### F4 — low — Three worklog timestamps were in the future

手入力metadataをactual clockへ訂正し、TDD ledgerへ理由を残した。commit graphをauthoritative orderingとした。

## Review Findings

### R1 — accepted — E44/E46 use physically separate database files

E44はA/B、E46はLocal/A/Bの異なるpathsへSQLite databasesを作成し、SQLite CLIが各fileを作る。Peer labelだけを一tableへ付けるfixtureではない。real process concurrencyはなく、sequential transport simulationと明記されている。

### R2 — accepted — E46 equivalence is not true-by-fixed-output

transition ledgerとfixturesは有限だが、final comparison countsはattached databasesのactual relationsを双方向`EXCEPT`して導出する。untrusted Local mutantがnon-zeroを作るため、全0 rowsを直接SELECTする実装ではない。

### R3 — accepted with limitation — E47 remains a demonstration

observed Headsを保存すれば情報が残り、dropすれば失われることは構成的である。RESULTSはこれをcapacity demonstrationと呼び、optional object案をprovisionalとする。mandatory schemaまたはdistributed correctness proofにはしていない。

### R4 — accepted — Trust claims remain opaque

TrustRule、Binding、Attestationはtokensであり、real cryptographic acceptanceを主張していない。storage／evaluation stage separationだけを結果にしている。

### R5 — accepted — Non-leakage has a direct sentinel oracle

E42はzero-byte expectedに加え、negative actualが二sentinelsを両方含むことをouter testで確認する。別の偶然のmismatchだけではnegative controlがpassしない。

## Remaining Risks

- recursive ancestry viewはcycleに対してSQLite `UNION`でfinite closureを作るが、malicious huge DAGのresource limitsを評価していない。
- export/importはcrash midway、duplicate conflicting object、retry interruptionを扱わない。
- E46 equalityは一fixed traceであり、全operation sequencesのbisimulation proofではない。
- optional `PublicationObservation`のprivacy、retention、Attestation、consistency policyは未設計。
- multi-Head Identity Viewは`require-single-head` diagnostic fixtureだけで、unionまたはconflict semantics一般を決めていない。
- Trust revisionとProfile revisionはpinned tokensであり、rotation／revocation historyを実装していない。

## Verdict

RESULTSと日英summaryは実測範囲に収まり、Exit Auditのevidence chainは再実行可能である。final CS-MD lint、全regression、private remote一致確認後にGoalをcompleteにできる。

SELF_REVIEW_ACCEPTED_E41_E47_FINAL
