---
Type: REVIEW
Updated: 2026-07-30T16:00:44+09:00
Status: confirmed
Tags: licium, oidc, adapter, protocol-integration, review
Description: Protocol Integration Proof用oidc-provider adapterのexact source、責務境界、finite acceptance、残存制約をレビューする。
---

# Protocol Integration Adapter Review

## Decision Boundary

このreviewはProtocol Integration Proofだけを対象にする。Licium Core dependency、
production authentication、OIDC conformance、security certification、supported-engine
list、Rust APIのacceptanceではない。

review source revisionは
`60dd525a3b816152704a291df217d4a245594bd1`である。selection spikeは変更せず、
integration sourceはそのexact dependency closure配下の別subtreeにある。

## Exact Reviewed Sources

| Role | Path | SHA-256 |
| --- | --- | --- |
| backend adapter | `adapters/oidc-provider-v1/authenticate.mjs` | `9a7993e219821670a4653b575457d5afd454f3e1d4400bd5e9a50cb8813f54b6` |
| protocol mapping | `adapters/oidc-provider-v1/map-request.mjs` | `c2d3116a9a4861af74d77108145e13c5ef4fca7ea012e014a307088d1efac15b` |
| mapping policy | `adapters/oidc-provider-v1/mapping-policy.tsv` | `69efed5734da9166589ec87797f21ee737026c0efb66524dbb462641acd6c6b5` |
| subject mapping | `adapters/oidc-provider-v1/subject-mapping.tsv` | `a0ed35b56726d610e4acf638d8b09ddaf475f39b6545749327b9c961c2f9abb1` |
| custom interaction | `engine-selection/oidc-provider/integration/server.mjs` | `4ad6cae509fe386ae412b81a7f80a5ac7f560270c1f1c038eb734bc0a160b473` |
| RP token verifier | `engine-selection/oidc-provider/integration/verify-token.mjs` | `b12eaa99e3e901ec91fa18da1b3892c5bacf4cb64a53c9294b6af11fe3fa0f4f` |
| vertical runner | `run-oidc-integration.sh` | `2581ff604c126be2e0783626bb418372806498ca5d6615a9db1bd233e1261044` |
| boundary verifier | `verify-adapter-boundary.sh` | `d9280639e7ccc3e2c6fd08e43ae20eb1cf8337538f361ef66ce1c46ad9221760` |
| PI-N01 self-test | `self-test-pi-n01.sh` | `fd537837a75c084fa80bc17003f823cddcc9d03bbe350037f470691894a9fbf2` |
| engine-removal verifier | `verify-engine-removal.sh` | `b4710e0d154477677f0eddebfb3be45d90bf822be3e412f3387fba10b411dbff` |
| exact dependency lock | `engine-selection/oidc-provider/package-lock.json` | `f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28` |

pathsはすべて`model/protocol-integration-proof/`からの相対pathである。

## Responsibility Review

| Component | Owns in this fixture | Does not own |
| --- | --- | --- |
| `oidc-provider` | Authorization Code、PKCE、server session、authorization state、Grant、token、signing、Discovery、JWKS | credential Source、Licium evaluation、subject policy Source |
| RP runner／verifier | code verifier、state、nonce、issuer、audience、signature、selected claim checks | backend authentication、token signing |
| custom interaction | challenge lifecycle、adapter invocation、ephemeral claim handoff、sanitized receipt emission | canonical user／password row、backend schema、Repository transition |
| authentication adapter | configured `auth-backend-v1` command invocation、TSV Outcome parsing | provider selection branch、database path／query、token／session |
| mapping adapter | exact raw protocol tupleからpinned protocol-neutral refsへのmapping | raw bytesのbackend転送、Core field creation |
| subject mapping | finite stable account keyからpublic subjectへのfixture policy | Entity identity、general pairwise subject algorithm |
| backend providers | synthetic proof、pinned evaluation、selected projection | OIDC client／scope／acr、token issuance |

adapterはcanonical data ownerではない。server内`ephemeralOutcomes`はtoken／UserInfo
生成中のprocess-local handoffであり、canonical engine user storeではない。

## Executable Evidence

| Evidence | Result |
| --- | --- |
| SQLite OIDC semantic run | `d98177d3923ec5a6b04aadd36baa587927028f77262554e7ef7d33d5abd17128` |
| two-provider OIDC parity | `d205b09cfd0c044961df6b990e89ed7c0ba27eb64c25c8b1506aa65e78f982ec` |
| OI06／PN15 evidence surfaces | `b39ca2a004785b1d3cffa92b380e8c5b8a2a9db1e6d1fc7d4f0d8b807b5f6cd4` |
| positive adapter boundary | `38b6bfcae1be9c817a022f4c98512154b7eaff55e0cec8c25131de21ad34dfa9` |
| reachable PI-N01 rejection | `f67444bb7dca4852e9537b24db88d7e794275b7bded37f7f1d7735e7a0380f32` |
| engine／adapter removal | `94d26b5b25bd989a230ad1cbc5097add4437090fabca5f21d42ce55487259eb6` |

PI-N01 mutantはvalid authentication pathでschema probeを実行した後、
`ADAPTER_BACKEND_SCHEMA_COUPLING` exactly onceで拒否された。dead-source scanではない。

## Findings

### High

0.

### Medium

0 for the finite Protocol Integration Proof boundary.

### Low／Explicitly Accepted Limits

1. synthetic proofはprocess argumentとしてbackend commandへ渡る。production secret
   transport、memory hygiene、process inspection resistanceを設計していない。
2. custom interactionはprocess-local memory、development signing keys、loopback HTTPを
   使う。restart、horizontal scaling、key lifecycle、TLS postureを確立しない。
3. `ephemeralOutcomes`のeviction、bounded capacity、concurrent-session semanticsは
   fixtureにない。
4. subject mappingは一public subject tupleだけであり、pairwise sector、migration、
   collision policyはOI07／OI08／OI12で未検証である。
5. external runtime receiptはunsigned temporary TSVであり、audit durabilityまたは
   tamper evidenceを持たない。
6. declared-license inventoryはpackage metadata closureであり、Node runtimeまたは
   全fileのredistribution certificationではない。

これらはpublic／synthetic／disposable fixtureではaccepted limitsだが、production
designへ昇格する場合はblockerへ戻る。

## Verdict

```text
High:    0
Medium:  0
Low:     6 accepted finite-fixture limits
Verdict: ACCEPTED FOR PROTOCOL INTEGRATION PROOF ONLY
```

exact reviewed adapterはES06、PI-N01、two-provider replacement、engine-removalの
finite gatesを満たす。これは残るOI observations、PI-N02–PI-N19、production
security、またはpublic promotionをauthorizeしない。

## References

- [Engine Selection](protocol-integration-engine-selection.md)
- [Protocol Integration Proof Acceptance](../ACCEPTANCE-PROTOCOL-INTEGRATION-PROOF.md)
- [Protocol Integration Proof TDD Ledger](../TDD-PROTOCOL-INTEGRATION-PROOF.md)

## Correction — Current Exact Adapter Boundary

上のreviewはrevision `60dd525…`時点のexact historical reviewとして保持する。その後、
request envelope、source mode、subject policy、forced reauthentication、actual
OI11／OI12が追加され、旧hashesとLow item 4はcurrent boundaryをcoverしなくなった。

fresh replacement reviewはexact revision
`b7a7cd765aa08a0dbf6faa6189b0a875d7ff652f`を確認し、
[Current-source Review](protocol-integration-current-source-review.md)に記録した。

```text
High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED FOR PROTOCOL INTEGRATION PROOF ONLY
```

current core source bindings:

| Role | SHA-256 |
| --- | --- |
| authentication adapter | `6d67ac6710e3ea3a941e9461b8cc1d652e3877b08d912123e1ff58539843f5c0` |
| request mapper | `c2d3116a9a4861af74d77108145e13c5ef4fca7ea012e014a307088d1efac15b` |
| mapping policy | `69efed5734da9166589ec87797f21ee737026c0efb66524dbb462641acd6c6b5` |
| subject mapper | `42fcabd2cb4795309f34cf238654938784ce3863274edc60929d9f0cc71048e5` |
| subject policy | `0e100aeaa48edb3e00b688fbad7931724fb053fafdc9b7986338dc24e257bf12` |
| integration server | `9ffd27972105ea3fa887c0bc2be3e45de3f67925f1b6ebec831569d973da6fc9` |
| login subject selector | `4a1cfee53d560b5beb3f99e185f9a147ff71fe4c9bf30a4b0d7e8ce6b1c45677` |
| RP token verifier | `4f11940ecf21926fe49ce0947ef5d0ad1c6330f44ea97b5b28fb56015917a697` |
| OIDC runner | `ec94cc021c71763bf2aeaa1bad96d8fb57f22e89a3f9269fdfe279f805ed421d` |
| backend command | `342e31142bdfed442c62761aaf2131be89a371903fc93b65e08bfa2b783d86a8` |
| dependency lock | `f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28` |

current evidence additionally covers public／pairwise subjects、migration required、
distinct account actual tokens、same-sector reruns、forced reauthentication、
Exact Root／Published Head、actual pre-claims projection equivalence、PI-N02–PI-N19。
旧Low limits 1、2、3、5、6は引き続きfinite-fixture limitsである。subject mapping一般、
production lifecycle、durable evidenceは支持しない。
