---
Type: RESULT
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, experiment, protocol-neutrality, evidence, oidc, m2m, identity
Description: actual OIDCとEd25519 M2Mから同じIdentity associationへ収束しつつEvidence provenanceを保持したE118–E124結果。
---

# E118–E124 Detailed Results

## Executed Result

既存actual OIDC Authorization Code + S256 PKCE broker flowと、OpenSSL Ed25519で署名検証したM2M
envelopeを二つの上位adapterとして実行した。両adapterは外部identityを明示mappingし、固定された同じ
eleven-role consumerへ次のprotocol-neutral associationを渡した。

```text
entity-lef : display-name : text/lef
```

OIDC／M2MそれぞれのRootから得たselected Identity Viewはbyte-identicalだった。combined inputでは
associationは一件へ集合化されたが、Evidence、occurrence、Binding、input Root、Definition、executor、
provenanceは二件のまま保持された。

## Meaning Converges, Evidence Remains Distinct

同じliteral `lef`を異なるexternal Entity refsへ置いたunmapped controlは二行のViewを返した。したがって
consumerはValue bytesだけからEntity同一性を推論していない。二producerの情報が同じ`entity-lef`へ
収束した理由は、fixtureの明示mappingが同じsemantic Entity ref、predicate、type、Valueを選んだからである。

これは次の区別を支持する。

```text
same literal != same Entity
same semantic association != same Evidence occurrence
```

## Protocol and Crypto Remained Above the Consumer

actual OIDC側では`openid-client`がprotocol検証を完了した後の出力だけをadapterが読んだ。M2M側では
adapter自身が署名を検証し、改変envelopeではnon-zero、empty stdoutとなった。missing explicit mappingも
Evidenceを出さなかった。

JWT、issuer URL、PKCE、Ed25519、signature、public key等はselected Viewに現れなかった。固定consumerの
語彙、logic、checksumはadapter追加前後で不変だった。したがってcrypto operationの使用は観測したが、
crypto algorithmまたはprotocol typeをCore primitiveへ採用していない。

`VerificationObservation`、`Attestation`、`TrustResult`も新しいCore classとして追加しなかった。上位
producerの処理結果はgeneric Evidence recordsとなり、consumerはEntity、Value、Relation相当のsemantic
rolesとprovenanceだけを評価した。

## Replay and Invariance

mapping v1によるM2M recordはmapping v2を配置した後も、v1を明示指定すればbyte-identicalに再生成された。
v2を明示指定した場合は`entity-other`と別Definition／provenanceへ導出された。adapter順序の逆転はC locale
canonical row orderのViewを変えなかった。二fresh actual runsの全保持artifactsと七reportsはbyte-identical
だった。

consumer SHA-256はadapter実装前に固定され、contextus-dev-sh annotation correction後の
`4ecd2045e1d58a9815bd96cd0ea3b5cd2de0d58dba668bbd764417ceb50ae3a2`と一致した。

## Supported

- 異なる上位producerは、固定protocol-neutral consumerが同じIdentity associationとして扱えるEvidence graphへ明示的に写像できる。
- semantic associationの集合化とEvidence provenanceの保持を同時に行える。
- protocol／crypto検証を上位adapterへ閉じ、Core候補のschema、type vocabulary、consumer logicを変更せずにproducerを追加できる。
- mapping Definitionとinput revisionをambient latestにせず明示すれば、過去derivationを再実行できる。

## Not Supported

- external identitiesを同じEntityへ写すmappingの現実世界での正しさ。
- SAML、mDoc、WebAuthn、IoT、全M2M／NHIを含む一般的protocol neutralityの証明。
- production OIDC、crypto strength、key custody、algorithm agility implementation、Trust Framework correctness。
- stable Evidence schema、canonical bytes、final Core API、Rust types、performance、network security。

## Evidence

- [Plan](PLAN-E118-E124.md)
- [Acceptance](ACCEPTANCE-E118-E124.md)
- [TDD ledger](TDD-E118-E124.md)
- [Exit Audit](EXIT-AUDIT-E118-E124.md)
- [Executable aggregate](protocol-neutral-evidence/verify-exit.sh)
