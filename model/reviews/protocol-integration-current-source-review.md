---
Type: REVIEW
Updated: 2026-07-30T23:55:00+09:00
Status: confirmed
Tags: licium, authentication, oidc, adapter, review, exact-source
Description: Protocol Integration Proofのcurrent exact sourceに対するfresh independent reviewと後続裁定を保持する。
---

# Protocol Integration Proof Current-source Review

## Reviewed Revision

```text
b7f52ba7547a07bf408b48301aa9cabeac32c0ce
```

reviewerはread-onlyでPlan、Acceptance、TDD ledger、tracked adapter review、
engine selection、current adapter／integration／provider／gate sourcesを確認した。
long 63-suite matrixはreviewer自身では再実行せず、short static gatesだけを実行した。

## Initial Verdict

```text
High:   0
Medium: 3
Low:    0
Verdict: CHANGES_REQUIRED
```

### M1 — Tracked exact-source review is stale

tracked adapter reviewはrevision `60dd525…`と旧source hashesへbindしたままである。
engine-selection record自身がboundary変更後の自動継承を禁止するため、current sourceへの
replacement review／adjudicationが必要である。

### M2 — BR04 shared-source manifest is incomplete

`verify-oidc-backend-parity.sh`はobsolete `subject-mapping.tsv`を含む一方、actual
`map-request.mjs`、`mapping-policy.tsv`、`subject-policy.mjs`／`.tsv`、
`select-login-subject.mjs`をbindしていない。

したがって既存GREEN outputだけでは、current engine／adapter／mapping／subject closureが
provider切替前後でbyte-stableだというBR04 claimを直接支持しない。

### M3 — OI12 dynamic coverage is narrower than its terminal wording

actual OIDC `pairwise-a`／`pairwise-b`は各一回だけである。Bob二回はpublic subject
determinismを、PI-N16はcollision／reassignment rejectionを支持するが、same-sector
pairwise rerunとreassignment controlがOI12 terminal verifierへ直接bindしていない。

## Bound Current Core Hashes

| Source | SHA-256 |
| --- | --- |
| `authenticate.mjs` | `6d67ac6710e3ea3a941e9461b8cc1d652e3877b08d912123e1ff58539843f5c0` |
| `map-request.mjs` | `c2d3116a9a4861af74d77108145e13c5ef4fca7ea012e014a307088d1efac15b` |
| `mapping-policy.tsv` | `69efed5734da9166589ec87797f21ee737026c0efb66524dbb462641acd6c6b5` |
| `subject-policy.mjs` | `42fcabd2cb4795309f34cf238654938784ce3863274edc60929d9f0cc71048e5` |
| `subject-policy.tsv` | `0e100aeaa48edb3e00b688fbad7931724fb053fafdc9b7986338dc24e257bf12` |
| integration `server.mjs` | `9ffd27972105ea3fa887c0bc2be3e45de3f67925f1b6ebec831569d973da6fc9` |
| `select-login-subject.mjs` | `4a1cfee53d560b5beb3f99e185f9a147ff71fe4c9bf30a4b0d7e8ce6b1c45677` |
| integration `verify-token.mjs` | `4f11940ecf21926fe49ce0947ef5d0ad1c6330f44ea97b5b28fb56015917a697` |
| `run-oidc-integration.sh` | `ec94cc021c71763bf2aeaa1bad96d8fb57f22e89a3f9269fdfe279f805ed421d` |
| `auth-backend-v1.sh` | `342e31142bdfed442c62761aaf2131be89a371903fc93b65e08bfa2b783d86a8` |
| `run-protocol-neutral.sh` | `a4d71913b04f61998b0e1e2146ad5a81b939d1331aca793b69c03063a7c74d49` |
| SQLite provider `run.sh` | `7c112ff0240ef7dfb76bab03fbe1ee002ccef653e26654e3f1b0bb766a1703a2` |
| flat-file provider `run.sh` | `aff2d9e1f6681b08f89f34223f405cbf7dbff5267fbe7c300c067cd70f0d0421` |
| `package-lock.json` | `f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28` |

## Bound Gate Hashes

| Gate | SHA-256 |
| --- | --- |
| backend parity | `90209b372e90feb523906f1c1be5350f361cf54fe3797cf28e0b11ce7d311e8c` |
| OI09 | `356008916011a6b8f0488f478947ec6f385e19b47ca3b4186a0159eeca07c519` |
| OI11 | `3e3ecfde380aef2836c83c213b610d029634429e66732c278e70adcf5dfb51bd` |
| subject scenarios | `7fc0ab857ae6f315d0ea29f94c6e5fe69f49ba362971c92e0a9b9d979ad37b9a` |
| OI12 | `fa7511d89d41a8629f3cde4ebc5dfd40944322bdb9fb34e52f77006d31399d16` |
| forced reauthentication | `b8c35e048b27b18dd910458950558456441c07367331de6880b5a0e67b0968f7` |
| protocol non-leakage | `b8052a8e4c64d901829ca76627e401031c8de79fb0dd7ffba667b478fcae0e43` |
| request vocabulary | `e3a229ad74ce0d603681f9ff7d2f5eaa9440ca6c9b030b72acdb4008a3eed582` |
| raw alias | `5580bf42a5aba02b9846cbff04615fab8dee435bf3558cc55efc10690c57987d` |
| full suites manifest | `3454e112ecfbdcd1a7a12ecccf4e6bfd2a76d54d3a006e45b5995716d9efbfec` |

## Boundaries That Held

- adapterはprovider／schema neutralである。
- engineがtoken／signingを所有し、RPがartifactを検証する。
- persistent canonical engine user recordを作らない。
- neutral ten-role requestとsource modeがbackendへ届く。
- credential-bound subjectがengine decoyに優先する。
- raw OIDC vocabularyはbackend／providerへ漏れない。

## Non-conclusions

production readiness、OIDC／security certification、general engine support、
Core dependency、general subject／migration semantics、flat-file Published Head、
general session／reauth lifecycle、Rust replacement、durable evidence、publication
authorizationは支持しない。

## Pending Adjudication

M2／M3をsource／dynamic evidenceで訂正し、その後M1をcurrent exact sourceのfresh
re-reviewとengine-selection Correctionで閉じる。initial findingsは削除しない。

## Correction Re-review

exact reviewed revision:

```text
b7a7cd765aa08a0dbf6faa6189b0a875d7ff652f
```

fresh read-only re-reviewはM2／M3 Corrections、post-correction aggregate receipt、
current adapter／engine boundaryを再検査した。

```text
High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED FOR PROTOCOL INTEGRATION PROOF ONLY
```

- M2はactive五sourcesがBR04 shared manifestへ追加されresolvedとなった。historical
  `subject-mapping.tsv`の保持はadditive scopeでありfalse positiveを作らない。
- M3はpairwise A／Bの各二actual runs、same-sector byte equality、pre-SUT oracle
  comparison、terminal OI12からのPI-N16 control bindingによりresolvedとなった。
- M1はcurrent exact sourceへのreplacement adjudicationでresolvedとなった。
  adapterのprovider／schema neutrality、engine token／signing ownership、RP
  verification、canonical engine user不在、ten-role／source-mode transport、
  credential-bound subject authority、protocol non-leakageは維持された。

reviewerはlong 63-suite matrixを独立再実行していない。project runnerのfresh
post-correction receiptはstatus 0、stderr 0、stdout SHA-256
`30c5dd5212c066b5535b0b6d688b0f43aa67ed6f83a0485e89396a17804c2d14`
である。reviewerはexact source inspectionと`sh -n`を実行した。

このacceptanceはproduction、OIDC／security certification、general engine support、
Core dependency、general subject／migration／session semantics、Rust、durable evidence、
secret transport、publication authorizationへ広がらない。
