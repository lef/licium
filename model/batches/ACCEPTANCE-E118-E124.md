---
Type: ACCEPTANCE
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, acceptance, protocol-neutrality, evidence, e118, e124
Description: E118–E124の事前固定Acceptanceとnegative identities。
---

# E118–E124 Acceptance

## Required Evidence

1. frozen expected TSVはadapter implementationより前に存在する。
2. protocol-neutral consumerはhand-written recordsで単独GREENになり、checksumを固定する。
3. OIDC adapterは既存actual Authorization Code + S256 PKCE flowが生成した検証済みoutputだけを入力にする。
4. M2M adapterはOpenSSLによるactual Ed25519 verification成功時だけrecordを生成する。
5. OIDC-onlyとM2M-onlyのselected Identity Viewはbyte-identicalである。
6. combined inputのselected associationは一件、Evidence provenanceは二件である。
7. 同じliteralを持つunmapped external Entitiesは二Entityのままである。
8. protocol／crypto sentinelはselected Identity Viewに一件も出ない。
9. explicit mapping revisionとinput Root revisionをpinし、同じpinsのreplayをambient dataで変更しない。
10. invalid signature、missing mapping、malformed adapter inputはstdoutへpartial Evidenceを出さない。
11. adapterの実行順を逆転してもcanonical row orderのResultは一致する。
12. 二fresh runsは全reports、selected Views、Evidence projectionsについてbyte-identicalである。
13. adapter追加後もfrozen consumer checksumが一致する。
14. E102–E110とE111–E117のtargeted regressionsがGREENである。

## Negative Identities

| ID | Mutant | Required detection |
|---|---|---|
| PN1 | literal equalityだけでEntityをmergeする | unmapped View mismatch |
| PN2 | occurrence／provenanceをsemantic associationと共にdeduplicateする | Evidence count mismatch |
| PN3 | OIDC issuer、JWT、PKCE等をselected Viewへ出す | sentinel leak |
| PN4 | M2M algorithm、signature、key materialをselected Viewへ出す | sentinel leak |
| PN5 | invalid signatureでもEvidenceをemitする | non-empty stdout／success |
| PN6 | missing explicit mappingをexternal subject自己申告で補う | unexpected Evidence |
| PN7 | ambient mapping revisionをhistorical replayへ代入する | replay mismatch |
| PN8 | adapter追加のためconsumerを変更する | checksum mismatch |
| PN9 | row arrival orderをResult orderとして使う | reverse-order mismatch |
| PN10 | adapter failure後にassociationだけを残す | partial Evidence detection |

## Claim Boundary

GREENは、二つの異なる上位producerが一つの固定protocol-neutral consumerへ写像可能であることだけを
支持する。external identityが同一Entityである正しさはmapping Definitionが仮定する。Coreは文字列一致、
protocol validation、cryptographic trust、Authority、AALを推論しない。

