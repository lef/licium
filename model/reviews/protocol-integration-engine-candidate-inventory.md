---
Type: REVIEW
Updated: 2026-07-30T12:30:00+09:00
Status: draft
Tags: licium, review, oidc, integration, hydra, dex, zitadel
Description: Protocol Integration Proofのengine選定前に、Hydra、Dex、ZITADELの外部login境界を一次資料だけで比較した非決定的inventory。
---

# Protocol Integration Engine Candidate Inventory

## Scope

これはengine adoption decisionでも、Licium conformance evidenceでもない。
[Protocol Integration Proof Plan](../PLAN-PROTOCOL-INTEGRATION-PROOF.md)の同一matrixへ
候補を掛ける前段として、一次資料から明らかな接続shapeと初期riskを記録する。

exact version、immutable image／source revision、license、redistribution、local
reproduction、claims fixtureは未固定である。したがってAcceptance Section 4はまだ
満たさない。

## Candidate Summary

| Candidate | External authentication shape | Canonical-user coupling | Initial fit | Unresolved blocker |
| --- | --- | --- | --- | --- |
| Ory Hydra | Login and Consent AppへHTTP redirectし、login challengeをaccept／rejectする | Hydra自身はend-user DBを持たないと公式flowが説明する | strongest first candidate | adapter HTTP implementation、exact version／license／local fixture |
| Dex | upstream IdPへconnectorで委譲する。AuthProxyはheaderでidentityを受ける | local connectorはDex storageへcredentialを持つ。external connectorはupstream systemを正本にする | secondary | generic direct backend hookが弱い。AuthProxyはexperimentalかつrefreshなし |
| ZITADEL | custom login／Session API、external IdP、JWT IdP等 | external loginはZITADEL account作成／linkを基本journeyに含む | useful counterexample／fast federation candidate | user duplication、JWT bridge、Session tokenとOIDC tokenの非交換 |

## Ory Hydra

公式のcustom login／consent flowは、Ory OAuth2／OIDC componentがend-user databaseを
持たず、browserを設定済みlogin endpointへredirectして認証を別applicationへ
委譲すると説明する。login endpointは`login_challenge`からrequestを取得し、
external authentication後にsubjectを指定してacceptまたはrejectする。consent
endpointは許可scopeとtoken session dataを渡せる。

このshapeは次と直接対応する。

```text
Ory server-side protocol state
    -> Login / Consent App
    -> Licium adapter contract
    -> fixed Root evaluation
```

Positive:

- end-user DBをengineへ複製しない境界を一次資料で説明できる;
- login subjectをexternal appが供給できる;
- consent sessionからID Token／access token claims materialを渡せる;
- official Node.js exampleがあり、protocol UI全部をゼロから書く必要がない。

Risk:

- Login／Consent AppはHTTP applicationであり、POSIX shellだけでは完結しない;
- exampleのidentity lookupをLicium contractへ置換するcodeが必要;
- exact open-source artifact、version、license、container rights、configurationを
  別途固定する必要がある;
- first-party consent skip等はOIDC certification claimへ影響し得るため、有限fixtureの
  成功をupstream certificationへ混同しない。

Initial disposition:

```text
FIRST CANDIDATE FOR FULL MATRIX
NOT SELECTED
```

## Dex

DexはclientへOIDCを見せ、LDAP、SAML、GitHub等のupstream user-management systemを
connectorで問い合わせるshimとして説明される。

二つのcheap pathがあるが、どちらも第一候補には弱い。

1. built-in local connectorはDex storageへpassword recordを持つため、Liciumを
   backendにするproofにならない。
2. AuthProxy connectorはfront proxyが認証してidentity headersを渡せるが、
   experimentalでありrefresh tokenをsupportしない。公式文書が扱うidentity shapeも
   email／groups中心で、汎用Identity Result envelopeのproofには狭い。

LDAP connectorへLicium Directory Viewを接続する案は可能性があるが、それは
「Licium backend contract」ではなく「LDAP projection」を主に検証する別experimentに
なる。

Initial disposition:

```text
SECONDARY COMPARISON
DO NOT USE LOCAL PASSWORD DB AS LICIUM PROOF
AUTH-PROXY REQUIRES EXPLICIT EXPERIMENTAL / NO-REFRESH BOUNDARY
```

## ZITADEL

ZITADELはOIDC／OAuth endpointsに加え、custom login向けv2 APIs、external IdPs、
JWT IdPを提供する。

JWT IdPは、external systemが署名したJWTをauthentication proofとしてZITADELが
検証し、その後Authorization Code flowを継続する。これはbrowser-visible demoを
早く作れる一方、Licium側にJWT issuer、key endpoint、external-session bridgeを
追加する。Protocol Integration Proofの「adapterはtokenへ署名しない」という
negative boundaryと衝突する。

generic external IdP journeyは、external identityが未登録ならZITADEL accountの
作成または既存accountへのlinkを行う。これはZITADEL user objectをprojection
cacheとして厳密に制約できるかを別途証明しない限り、canonical-user duplicationを
招く。

Session APIはcustom login UIには利用できるが、公式guideはSession API tokenをOIDC
ID／access tokenと区別し、現時点でtoken exchangeできないと説明する。OIDC request
details APIだけでLiciumを完全なexternal backendにできるかは追加調査が必要である。

Initial disposition:

```text
COUNTEREXAMPLE / OPTIONAL FAST FEDERATION SPIKE
NOT THE CLEANEST BACKEND-REPLACEMENT PROOF
```

## Provisional Comparison

| Criterion | Hydra | Dex | ZITADEL |
| --- | --- | --- | --- |
| external login without engine user DB | explicitly documented | connector-dependent | external login still links／creates user account in common flow |
| inject subject | login accept contract | connector identity | external IdP／JWT mapping |
| inject selected claims | consent session | connector-limited claims | custom claims／external mapping; exact path unresolved |
| avoids Licium-issued protocol token | yes candidate | yes for connectors | no for JWT IdP path |
| avoids backend-private schema access | plausible via HTTP app | plausible via connector／proxy | plausible via APIs, but user coupling remains |
| reusable reference UI／app | official Node example | built-in connectors | hosted／custom login guides |
| current first-proof disposition | proceed to exact matrix | retain comparison | retain counterexample |

この表はdocumentation readingの結果であり、runtime observationではない。

## Required Next Evidence

Hydraを選定する前にも次が必要である。

1. exact open-source version／source revision／image digest;
2. exact license and public-sample redistribution decision;
3. local run commandとnetwork／secret boundary;
4. Authorization Code + PKCE supportのversion-bound evidence;
5. subject、ID Token claims、UserInfo claimsのexact injection contract;
6. official reference appの再利用範囲とLicium-specific diff;
7. engine storageへcanonical identityが複製されないstatic／runtime observation;
8. negative candidateとしてDexまたはZITADELを同じfixtureへ掛けない理由。

これらを満たすまで`Hydra selected`、`OIDC integration ready`とは書かない。

## Correction — Time-bound Hydra Artifact Inventory

2026-07-30に公式GitHub refs、release、tag-bound source、Ory documentationを
read-onlyで再調査した。初期Scopeの「exact version／licenseは未固定」は、この
sectionの範囲だけ部分的にsupersedeする。採用decisionとruntime evidenceは
引き続き存在しない。

### Hydra

```text
latest GitHub release observed:
v26.2.0

release publication:
2026-03-20T13:23:05Z

tag object:
861ec56b040c02ec4852548276cbe515e54e1e3a

peeled source commit:
0b84568fffccf151dc5e6c7955fdfb738555bf4b

tag-bound LICENSE:
Apache License 2.0

LICENSE SHA-256:
c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4
```

official tag-bound `quickstart.yml`は次のimage tagsとportsを記述する。

```text
oryd/hydra:v26.2.0
public / admin ports: 4444 / 4445

oryd/hydra-login-consent-node:v26.2.0
example app port: 3000
```

GitHub releaseはbinary assetsと`checksums.txt`を公開するが、この調査でofficial
container manifest digestの固定documentは確認できなかった。image tagをimmutable
digestとして扱わない。実験開始時にregistryからplatform-specific manifest／index
digestを取得し、取得時刻、platform、registry、digestを別receiptへ固定する必要がある。

### Login／Consent Example

```text
tag:
v26.2.0

tag object:
a6ead3c433a99a4d0a8394c855683f7f25d5dacb

peeled source commit / observed master / HEAD:
9995fe234bf4744ae03b8b3377de3de957ed3967

tag-bound LICENSE:
Apache License 2.0

LICENSE SHA-256:
c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4

package.json version at tag:
2.4.0-pre.3
```

tag nameと`package.json` versionは一致しない。reference artifact identityには
Git tag＋peeled commitを使い、npm package versionをtag identityとして使わない。
Dockerfileは`node:23-alpine3.21`をbaseに`npm ci`／TypeScript buildを行うため、
sourceがApache-2.0であることだけからcontainer全体のredistribution rightsを
結論しない。dependency／base-image license inventoryは、imageを同梱する場合だけ
別途必要である。単にofficial imageを取得してruntime fixtureへ使う場合も、
exact digestと取得commandを記録する。

### Current artifact disposition

```text
Hydra source version / commit:             VERIFIED
Hydra source LICENSE:                      VERIFIED
Login-consent source version / commit:     VERIFIED
Login-consent source LICENSE:              VERIFIED
Official tag-based local image names:      VERIFIED
Immutable container digest:                UNRESOLVED
Container redistribution closure:          UNRESOLVED
Authorization Code + PKCE runtime fixture: NOT RUN
Licium adapter runtime:                    NOT IMPLEMENTED
Hydra selection:                           NOT DECIDED
```

この結果はHydraをfull matrixへ進められるsource candidateにするが、Acceptance
Section 4をまだ満たさない。特にimmutable runtime artifact、claims injection、
local reproduction、Licium-specific diff、canonical-user non-duplicationが未検証である。

## Correction — Exact Two-candidate Runtime Matrix

2026-07-30に`oidc-provider` 9.11.1とOry Hydra v26.2.0を同じ
Acceptance Section 4 matrixで実行した。このsectionは直前の
`Authorization Code + PKCE runtime fixture: NOT RUN`と
`Hydra selection: NOT DECIDED`のうち、runtime fixtureだけをsupersedeする。
Licium backend、adapter、selection、conformanceはまだ実装または確立していない。

### Exact artifacts

| Field | `oidc-provider` | Ory Hydra |
| --- | --- | --- |
| version | `9.11.1` | `v26.2.0` |
| source commit | `c0d92478248999ab9e44fbb8ed9ed2db32aca084` | `0b84568fffccf151dc5e6c7955fdfb738555bf4b` |
| distribution | npm package | official Linux arm64 SQLite release asset |
| distribution binding | npm SHA-512 `kLv6D1zV4kgJuUqawh/3ewcfQsqIoZAx4rUo7+Iqiimoenany80ozZVGKwcE0DlLSDfQAergY4Yb2nDuFiiAvw==` | asset SHA-256 `18e73ac632d2081b76fbceb03130803a63bdb9b8e2ecc3f06f4a6e6820cabe26` |
| license | MIT; LICENSE SHA-256 `4cede26713cb397575e3dcf844b098ad3a879e6688899b1be0c26b205403e810` | Apache-2.0; LICENSE SHA-256 `c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4` |

`oidc-provider`のannotated tagにsignatureはなかった。Hydraのextracted SQLite
binary SHA-256は
`3ae75e02eb5dd20f6dc0ef4729007f77ffcd925d816b9a8e25f9152d6bf7d529`
で、binary自身がversion `v26.2.0`、Git hash
`0b84568fffccf151dc5e6c7955fdfb738555bf4b`を報告した。

### Acceptance matrix

| Field | `oidc-provider` 9.11.1 | Ory Hydra v26.2.0 |
| --- | --- | --- |
| standards surface | tagged sourceとactual flowでDiscovery、JWKS、Authorization Code + S256 PKCEを確認した | tagged API specとactual flowでDiscovery、JWKS、Authorization Code + S256 PKCEを確認した |
| external login | deploymentの`interactionDetails`／`interactionFinished` hook。development interactionでsynthetic accountを選択した | separate Login／Consent challengeのAdmin accept／reject API。engine user rowなしでsubjectをacceptした |
| claims | `findAccount().claims()`から`name`／`preferred_username`をID Token／UserInfoへ渡した | consent sessionから同じclaimsとsynthetic provenanceをID Tokenへ渡した |
| state ownership | engine libraryがprotocol flow／adapterを所有し、deploymentがauthenticationとaccount lookupを所有する | Hydraがprotocol DB、session、token、signing、public／admin APIを所有し、外部appがauthenticationを所有する |
| local execution | Node `v22.22.2`、exact npm package、loopback | official arm64 SQLite binary、temporary protocol DB、public／admin loopback ports |
| coupling | actual loginにengine user rowは不要。最小fixtureではengineとinteractionが同一Node processになり得る | actual loginにengine user rowは不要。HTTP boundaryは明確だが、別binary／DB／services／adapter appを要する |
| rights | source／packageはMIT。public sampleはpackageをvendorせず、lockfileと取得を分ける | source／binary bundleはApache-2.0。非採用binaryをLiciumへ同梱しない |
| deletion | Node fixtureを除去してもRepository／backendを保持できる設計候補 | Hydra binary／protocol DBを除去してもRepository／backendを保持できる設計候補 |

### Actual flow receipts

`oidc-provider`:

```text
package-lock SHA-256:
b56e3b5d6c78f53cdb2e4374c54f32a9e18d8587215f6c8a0d334290f346017c

Discovery SHA-256:
ea98785a898d08aa11cad2734457ce9f4397a0ed6d222360cda19c2d5aefe995

JWKS SHA-256:
3b5bd4fd66b1a39ae0f5a8721c58b6ea7fd544783664e6f59a1bf024f0ab60a8

token response SHA-256:
cda4d6c1440aca615811fc05809773d96e424e6a17d7581890dd577865e58695

UserInfo SHA-256:
21ca959540bf0e91fcf132ffb245b4de839020cefe07ae19b381a0101f45d4a9
```

S256 verifierを使ったcode exchangeはHTTP 200となり、ID Tokenをloopback JWKSで
issuer `http://127.0.0.1:56000`、audience `toy-rp`、nonce
`synthetic-nonce-v1`に固定して検証した。UserInfoはsubject `account-alice`、
`Synthetic Alice`、`alice.synthetic`を返した。PKCEなしrequestはconfigured
policyが`invalid_request`として拒否した。

exact installed package metadataは49 package-version rowsで、declared licenseは
MIT 47、ISC 2、undeclared 0だった。inventory SHA-256は
`8491af4305441b6efb8679b32e0692221c695a1ae1f857c3ce8c162a27f57008`
である。これはpackage metadataの有限inventoryであり、Node runtimeまたは全fileの
redistribution closureではない。

Hydra:

```text
Discovery SHA-256:
b798229d2d00dcb49dfd60f69c663575626131baeeca6775f5250ebfdf526a33

JWKS SHA-256:
3fa3db2014a959c565c1bac2fa3e89e10ec8e892ade0897bf9ba351b664aa6c9

token response SHA-256:
fa9b42a2070d26c2fb5ac89e4ecaffd7af1f8d9cb0a227e1abc7a6ef035c4602

verified ID-token receipt SHA-256:
1b1b9adaf6fe9cfab77ff4be9f22bffb1683d52bc2f57043f75998496c9bb247

negative callback SHA-256:
5a0c8810a7566963221e89cfddc3829b3c2e355266a1f65284f00cb6a37c30ec
```

external adapter相当のAdmin API呼出しはsubject `account-alice`をacceptし、
`openid profile` consentとselected claimsを渡した。ID TokenはRS256、issuer
`http://127.0.0.1:55444/`、audience `hydra-toy-rp`、同じnonce、subject／claimsを
cryptographically検証した。別login rejectionは`access_denied`と元のstateを返し、
callbackにsynthetic account valuesまたはsystem-secret labelは観測されなかった。
これは有限surfaceの観測であり、一般的non-leakage proofではない。

Hydra同梱の`perform authorization-code` demo helperは、v26.2.0 Admin APIの
error objectをstring fieldへdecodeしようとしてHTTP 500になった。engine flowは
version-pinned Admin APIを直接呼んで完了した。このhelper incompatibilityを
engine failureとは扱わないが、adapter costから除外もしない。

exact default configでは`oauth2.pkce.enforced`と
`oauth2.pkce.enforced_for_public_clients`がともに`false`だった。no-PKCE requestは
login challengeへ到達した。S256 supportのadvertisementはmandatory PKCEの証拠では
ないため、Hydraを使うsampleはenforcement設定とnegative testを別途必要とする。

### Current disposition

```text
two-candidate exact matrix:              OBSERVED
two actual Authorization Code + PKCE:    OBSERVED
canonical engine user duplication:       NOT REQUIRED IN EITHER SPIKE
Licium P1 adapter:                       NOT IMPLEMENTED
backend replacement proof:               NOT IMPLEMENTED
reference engine selection:              PROVISIONAL RECORD REQUIRED
```

actual spikesはupstream development behavior、synthetic secret、temporary state、
loopback HTTPだけを使った。production security、restart、Licium integration、
OIDC certificationを確立しない。

### Reproducible selected-candidate spike

後続Correctionは`oidc-provider`側のad-hoc receiptをexact lockとcommitted runnerへ
置換した。

```text
source:
model/protocol-integration-proof/engine-selection/oidc-provider/

Node:
v22.22.2

package-lock SHA-256:
f0073e4364c60b2385630cda8659193500d41e8f630946aec055f26caf2a4a28

runner status:
0

semantic stdout SHA-256:
1815f236122dd62cf09b0042d478d31be62279adb7a264f1353e60664dff971b

stderr SHA-256:
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
```

runnerはAuthorization Code + S256 PKCE、JWKSに対するID Token検証、UserInfo
selected claims、no-PKCE rejectionを再実行した。runtime tokens、keys、cookies、
sessions、logs、`node_modules`は保持しない。これは選定候補のreproducibilityを
強化するが、Licium P1 adapterまたはES06をGREENにしない。

## Primary References

- [Ory Hydra v26.2.0 release](https://github.com/ory/hydra/releases/tag/v26.2.0)
- [Ory Hydra v26.2.0 source](https://github.com/ory/hydra/tree/v26.2.0)
- [Ory Hydra v26.2.0 LICENSE](https://github.com/ory/hydra/blob/v26.2.0/LICENSE)
- [Ory Hydra v26.2.0 quickstart](https://github.com/ory/hydra/blob/v26.2.0/quickstart.yml)
- [Login and Consent Example v26.2.0](https://github.com/ory/hydra-login-consent-node/tree/v26.2.0)
- [Login and Consent Example v26.2.0 LICENSE](https://github.com/ory/hydra-login-consent-node/blob/v26.2.0/LICENSE)
- [Ory user login and consent flow](https://www.ory.com/docs/oauth2-oidc/custom-login-consent/flow)
- [Ory Hydra overview](https://www.ory.com/hydra)
- [Dex connectors](https://dexidp.io/docs/connectors/)
- [Dex AuthProxy connector](https://dexidp.io/docs/connectors/authproxy/)
- [Dex local connector](https://dexidp.io/docs/connectors/local/)
- [ZITADEL API overview](https://zitadel.com/docs/apis/introduction)
- [ZITADEL user authentication options](https://zitadel.com/docs/guides/integrate/login/login-users)
- [ZITADEL JWT IdP](https://zitadel.com/docs/guides/integrate/identity-providers/jwt_idp)
- [ZITADEL external identity providers](https://zitadel.com/docs/guides/integrate/identity-providers/introduction)
- [`oidc-provider` v9.11.1 source](https://github.com/panva/node-oidc-provider/tree/v9.11.1)
- [`oidc-provider` v9.11.1 documentation](https://github.com/panva/node-oidc-provider/blob/v9.11.1/docs/README.md)
