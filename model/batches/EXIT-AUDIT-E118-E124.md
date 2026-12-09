---
Type: REVIEW
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, exit-audit, protocol-neutrality, evidence, oidc, m2m
Description: E118–E124のAcceptance coverage、TDD lineage、full gates、残余境界。
---

# E118–E124 Exit Audit

## Coverage

七expected reportsは二fresh actual runsとbyte比較される。OIDC側は既存Authorization Code + S256
PKCE flowを完了し、M2M側はactual Ed25519 verificationを行う。combined association／Evidence counts、
unmapped same-literal control、mapping revision、tamper、missing mapping、protocol sentinel、reverse order、
consumer checksumをrunner自身がassertする。

## TDD Lineage

Plan、Acceptance、expected reportsを最初にcommitした。consumer／adapter不在で5 examples／5 failuresを
観測した後、hand-written recordsでconsumerだけをGREENにしchecksumを固定した。その後二adapterを追加
した。contextus-dev-shのSPEC path correctionは未pushのconsumer freeze commit自身へ入れ、descendantsを
jjでrebaseした。Correctionと旧／新checksumはTDD ledgerへ残した。expected relationsは変更していない。

## Gates

- pinned contextus-dev-sh、Node 22.22.2、OpenSSL 3.5.5 profile;
- yash 2.55、dash、busybox shで各5 ShellSpec examples;
- shellcheckと三shell syntax;
- actual OIDC／Ed25519を含む二fresh runs;
- protocol-neutrality mutantとconsumer checksum;
- E81–E87、E102–E110、E111–E117 predecessor gates。

full exit aggregateはstatus 0で終了した。

```text
E118_E124_VERIFY_VALID
E118_E124_SELF_TEST_VALID
E118_E124_ALL_VALID
E81_E87_VERIFY_VALID
E102_E110_ALL_VALID
E111_E117_ALL_VALID
E118_E124_EXIT_VALID
```

## Residual Boundary

OIDCはloopback development servers、in-memory adapter、development signing keysである。M2M keyと
signatureはtest fixtureであり、key custodyまたはcrypto strengthを示さない。explicit mappingはfixtureが
正しいと仮定し、現実世界のEntity resolutionを証明しない。eleven-role mapping、failure names、checksum
choiceはexperiment-localである。

protocol artifactsをretained outputへ複製しないことは確認したが、一般的information-flow、side channel、
adapter compromise、malicious producerを証明しない。SAML等の第三protocolは未実行である。
