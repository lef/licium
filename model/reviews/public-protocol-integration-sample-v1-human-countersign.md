---
Type: REVIEW
Updated: 2026-07-30T22:20:46+09:00
Status: confirmed
Tags: licium, public, protocol-integration, sample, owner, countersign, authorization
Description: Public Protocol Integration Sample v1のrights／data確認とexact artifact owner approvalを別のrepository mutation権限から分離して記録するhuman countersign。
---

# Public Protocol Integration Sample v1 Human Countersign

## Current State Before Owner Decision

```text
record state:                  DRAFT
technical verifier:           ACCEPTED
implementation review:        ACCEPTED
English cold reader:          ACCEPTED
Japanese cold reader:         ACCEPTED
rights human countersign:     NOT STARTED
exact artifact owner review:  NOT STARTED
local preparation:            NOT AUTHORIZED
local commit:                 NOT AUTHORIZED
public push:                  NOT AUTHORIZED
```

このdraftの存在はowner decision、public sibling mutation、local preparation、
commit、pushをauthorizeしない。

## Exact Source and Target Boundary

```text
technical and review record:
e06c56417f9f1fb68e9292629c4b99fb573d975b

candidate source revision:
4833c3377cedcd44e6a69034d15e9bef3c901f2e

inventory revision:
70c60e464d07896ba27254de0907538fe613b8c4

profile revision:
0298d8cffa0a4e70a6bf340d1a86c87aa0eabad6

profile Git blob:
215527e911447b02223efa27a111c1dcf92c52ea

profile SHA-256:
5a7342883dd480f39062d31458d89b1584c753b90eee55a11c587f7382eb1dc9

target repository:
https://github.com/lef/licium.git

target ref:
refs/heads/main

decision-preparation live baseline:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec
```

decision時にlive remoteが上記baselineと異なる場合、このdraftを承認せず、baseline、
diff、tree、Profile、reviewsを更新する。

## Paired Exact Inventory

ownerはmanifestとsource lockを不可分な一つのinventoryとして確認する。

```text
manifest.tsv
Git blob: 3ece049ef315fe300496b91c7b3f758f9e0687e5
SHA-256: dba3dc353c78ae73cda12688f964d1cf2c18ba4b7b44526c9d9ca04a9d059a8d
rows / fields: 770 / 3

source-lock.tsv
Git blob: f3e7220179df3e6ddfa78e4c40d36bba96c3d23c
SHA-256: 3135b80b8be7c3cfbab6c4162a409c3cd457ccfca3ef93dc3a13eb8f41a95261
rows / fields: 770 / 6

first-three-field join:
byte-identical
```

## Candidate and Diff

```text
regular files / other kinds:
770 / 0

mode 100644 / mode 100755:
436 / 334

aggregate bytes:
3575323

candidate and final overlay Git tree:
82fddbb178d54aee740ec3ce93358c4332e5f393

live baseline Git tree:
d3f9b20caa0985c7d5cb59e5297d1e75d138b303

canonical binary diff bytes:
3744231

canonical binary diff SHA-256:
9564f5f43e86678ea2fd5565833084612083e7278e8904ab62be8b6dd608071a
```

binary diffは同じtemporary Git object databaseで両treeを作り、次のcanonical
command shapeで生成した。

```text
git diff-tree --binary --full-index --no-renames --no-commit-id -r BASELINE_TREE CANDIDATE_TREE
```

live unionはadded 690、byte-identical 77、modified 3、retained-unlisted 0、
mode-change 0である。parent Roadmap 609 pathsは全て保持し、161 additions、
README一件のmodification、deletion／rename／mode change 0である。

## Rights, Data, Dependencies, Claims, and Safety

```text
rights.tsv
Git blob: f7b005073d348bac2723e0bc3265cbaac039fc34
SHA-256: 5a13ddfd9d245dec7373bf04178abb8e0f011b4444b5e53a0def155b2ae62fc3
rows: 770

claims.tsv
Git blob: d4b41f8dd8fe547fd32b717a247780e435d240a4
SHA-256: 68ed2f8bc925aca6b95faf7bba415f926b3dcdef465617de747161c500f243ff
rows: 176

supported-claims.tsv
Git blob: 6baece5620bcf3146b818c782fcf0ef7188bd31d
SHA-256: a356bd21c801891b595fa9509080bd8cd396726eec50a9768d75e48f915b82a0
rows: 28

candidate-claims.tsv
Git blob: b28bee0d96eec77358378ef918dfd3ca83a7db9c
SHA-256: 9dd5c9ddf606127c042aaf323b42d429a16707267886343e4e7a384d4cc496a1
rows: 113

claim-locations.tsv
Git blob: 0304048e106595228b2002c50ab47d179272fd9e
SHA-256: c73022c51f3a7f1331cdb316b06707a6c6aebb2f6b5fbdf9ed414d10fa32bbf7
rows: 441

safety-patterns.tsv
Git blob: 22fedb06e12cd4447937cc6d1316646f2ed34dd6
SHA-256: ff68a9d4f87282c30cc3179c9f677b606f9b6f89fe5e8965a91f7b0769db61d2
rows: 12

safety-exceptions.tsv
Git blob: d9c672666302c8aef7be9a3470bdb92d20bf5316
SHA-256: 5677a539c92e8b409ec63009ef38fcb6607069411b3d6710ad260f1a882f116b
rows: 158

dependency-licenses.tsv
Git blob: bea57969ac2832967a0a8fc729b07e4bb7436001
SHA-256: 8491af4305441b6efb8679b32e0692221c695a1ae1f857c3ce8c162a27f57008
rows: 49
```

rightsは全770 sourceをexactly once coverする。licenseはMIT、noticeは`LICENSE`、
redistribution authorityは全件`first-party-approved`である。originは
first-party-approved 435、synthetic 287、generated-test-evidence 47、
public-dependency-metadata 1である。PII／customer／production flagsは全件`no`。
copied dependency package bytesはなく、lock上のdeclared licenseはMIT 47／ISC 2。

material claimsはsupported 28、candidate 113、hypothesis 12、open 8、
not-implemented 15である。finite sampleはproduction IdP、Core OIDC、
certification、backend一般、Spanner、Rustを支持しない。artifact bytesは現在の
authorization stateを記録せず、future pushへのstanding authorizationを与えない。

unbound private path、private repository marker、credential／PAT、customer／production
identity、binary kind、vendored `node_modules`は0である。

## Technical and Reader Evidence

```text
deterministic build:
ACCEPTED

isolated verifier:
ACCEPTED — 770 files / tree 82fddbb1... / 63 suites / stderr 0

publication self-test:
ACCEPTED — PIS-N01–PIS-N21 / stderr 0

implementation review:
High 0 / Medium 0 / Low 0 / ACCEPTED

English cold reader:
High 0 / Medium 0 / Low 0 / PIS_EN_READER_ACCEPTED

Japanese cold reader:
High 0 / Medium 0 / Low 0 / PIS_JA_READER_ACCEPTED
```

## Direct-gate Binding Correction

上記21-control technical bindingはTDD L033のexit-audit findingによりstaleとなった。
削除せずhistorical evidenceとして保持し、owner decisionには次のcurrent binding
だけを使用する。

```text
technical and review record:
979872200214172925d5557b8af7f8f294afffeb

technical evidence revision:
acfcc98461f12162d50bc56075194629c0f7f414

publication controls revision:
5e71e4333efa60efc5361883229901a136862a8d

profile Git blob:
9d529bf63442ec63efba349e30a9eba4bef50a1c

profile SHA-256:
d516ba3382f89d2a3314126d83b3f14d8c6eefd68b2bd682825063b3a9832229

isolated verifier:
ACCEPTED — status 0 / 770 files / tree 82fddbb1... / 63 suites / stderr 0

publication self-test:
ACCEPTED — status 0 / PIS-N01–PIS-N24 / stderr 0

implementation review:
High 0 / Medium 0 / Low 0 / ACCEPTED

English cold reader:
High 0 / Medium 0 / Low 0 / PIS_EN_READER_ACCEPTED

Japanese cold reader:
High 0 / Medium 0 / Low 0 / PIS_JA_READER_ACCEPTED
```

PIS-N22／N23／N24はall-file NUL、candidate JSON parse、live baselineからの
baseline inventory recomputationを直接fail-closedにする。candidate source
revision、inventory revision、770-file candidate tree、live baseline、binary diff、
rights、claims、safetyは上記旧bindingから変化していない。

このCorrectionもowner decisionを先取りしない。decision-time live remoteが
`6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec`と異なる場合は承認せず、再bindingする。

## Owner Decision Receipt

2026-07-30T22:20:46+09:00にproject owner `lef`から次のexact responseを受領した。

```text
rights/dataとexact artifactを承認
```

decision-timeのread-only `git ls-remote`は
`6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec`であり、reviewed baselineと一致した。
このresponseを、770-row rights／data inventoryとcandidate tree
`82fddbb178d54aee740ec3ce93358c4332e5f393`へのowner approvalとして記録する。

承認範囲はrights／data countersignとexact artifact approvalだけである。local
preparation、local commit、public pushは明示的に含まれず、引き続き`NO`である。

## Owner Decision Checklist

owner自身が次を確認した後だけdecisionを記録する。

- [x] paired inventory、digests、counts、joinを確認した。
- [x] exact Profile revision、blob、digestを確認した。
- [x] 770-row rights／data inventoryとorigin assertionsを確認した。
- [x] dependency metadataとnon-vendoring boundaryを確認した。
- [x] material claims、claim ceiling、locationsを確認した。
- [x] safety patterns／exceptionsと0件のunbound forbidden materialを確認した。
- [x] candidate tree、live baseline、binary diff digestを確認した。
- [x] technical／implementation／英日reader evidenceがterminal acceptedである。
- [x] decision-time live remoteがreviewed baselineと一致する。
- [x] artifact approvalがlocal preparation、commit、pushをauthorizeしないと理解した。

```text
owner:
lef

decision timestamp:
2026-07-30T22:20:46+09:00

exact response:
rights/dataとexact artifactを承認

decision:
APPROVED

authorization scope:
rights/data countersign and exact artifact approval only

local preparation authorization:
NO

public push authorization:
NO

notes:
No local preparation, local commit, or public push authorization was granted.
```

## Local Preparation Authorization Receipt

2026-07-30T22:24:21+09:00にproject owner `lef`から次のexact responseを受領した。

```text
public siblingへのlocal preparationを承認
```

このresponseは、承認済みcandidate tree `82fddbb1…`のbytesを
`$HOME/repos/licium`のclean working treeへ展開し、未commit差分として検証する
local preparationだけをauthorizeする。既存local commit
`13428b5be3a6774bf49e9222f5c5deaf1dee41fa`を破棄、rewrite、pushしてはならない。

local commitとpublic pushはこのauthorizationに含まれず、引き続き`NO`である。

## Bilingual Roadmap Artifact and Push-through Authorization

旧approved treeのlocal preparation後、ownerはpublic READMEに英日Roadmapを要求した。
このrequirementにより旧tree `82fddbb1…`のartifact approval／preparationはhistorical
stateへsupersedeされた。

new candidate tree `ff664be6b331888bbc0bb39dfc79710373b5be54`、770 files、
Profile SHA-256 `6f884ddb…`が会話中に提示された後、project owner `lef`から次のexact
responseを受領した。

```text
gh public repo pushまで進めていいよ。手続きにしたがって、だけど。
```

このresponseを、required technical／reader／rights gatesがGREENであることを条件に、
new exact artifactのlocal preparation、local commit、commit review、decision-time
baseline再確認、GitHub public push、post-push verificationまで進めるworkflow
authorizationとして記録する。

```text
candidate source revision:
a3ef161cb9481a5f3b76833874ee4aded06ea703

inventory revision:
b9a59d87c8c35b7c2d960bdfeccdb89db8596dbc

rights SHA-256:
42bd71b8a562a87dc190a25bf05791c32e79937a8f2c467a88642f59d5b57ae0

exact artifact tree:
ff664be6b331888bbc0bb39dfc79710373b5be54

reviewed live baseline:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec

decision:
APPROVED, conditional on recorded procedure gates
```

authorizationはこのexact treeとbaseline relationshipに限定する。tree、rights、
claims、baseline、commit treeのいずれかが変わればpush前に停止して再承認を要求する。

## Delivery Receipt

全required gatesとexact local commit review後、authorized workflowに従ってpublic
GitHubへfast-forward pushした。

```text
delivered commit:
43981d31f324481779d7c094e20b6a402d5385c9

delivered tree:
ff664be6b331888bbc0bb39dfc79710373b5be54

previous remote:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec

post-push:
PIS_POST_PUSH_VERIFIED
```

fresh cloneは770 files、exact source-lock mode／blob、英日Roadmap、clean status、
CS-MD 0 MUSTを再現した。このreceiptは将来の別artifactまたは別pushへのstanding
authorizationではない。

## References

- [Implementation Review](public-protocol-integration-sample-v1-implementation-review.md)
- [Cold-reader Review](public-protocol-integration-sample-v1-cold-reader-review.md)
- [Acceptance](../ACCEPTANCE-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md)
- [TDD Ledger](../TDD-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md)
