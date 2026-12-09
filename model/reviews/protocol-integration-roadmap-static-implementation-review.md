---
Type: REVIEW
Updated: 2026-07-30T13:04:15+09:00
Status: active
Tags: licium, public, roadmap, implementation, review, i18n, self-test
Description: Protocol Integration Roadmap candidate 5414a633の独立static implementation reviewと採否。
---

# Protocol Integration Roadmap Static Implementation Review

## Reviewed Boundary

```text
exact implementation commit:
5414a63356c28cc2cf7cb3dc89ec8ef6c80cbeda

Acceptance SHA-256:
3ff82fc377d2aff385917a01889b1bbf66cd715beab8edb99aff50aa2474f69d

TDD SHA-256:
889acfaca5aa08e2f5319c6bd82c5f748e04f34ff382bc5efd09764caaf11b79

long verifier / self-test:
NOT REVIEWED
```

reviewerはread-onlyでbuilder、profile、full inventories、verifier、self-test、
mutator、Roadmap READMEをAcceptance Sections 11、15–17へ照合した。dynamic
evidenceは主agentの別receiptまでunprovenとした。

## Findings

```text
High:   0
Medium: 1
Low:    1
Verdict: CHANGES REQUIRED
```

### Medium — bilingual semantic parityが全claimsでgateされない

claim-location rowsの存在は検査されるが、各authority sectionが対応するstatementを
含むことまでは検査されない。Authorization Code + PKCE、pinned engine、
replaceable adapter、disposable backend、Core boundary、staged authorizationの
positive chainは英語だけを検査していた。

特に「LiciumはOIDCを再実装しない」は英日どちらにもexplicit positive checkがない。
RM-N06は日本語section全体を削除するだけなので、日本語sectionを残したまま一claimだけ
弱化または削除するregressionを反証しない。

現candidate READMEの英日bytes自体は正しい。しかし将来のbound candidateで日本語
sectionを残したまま複数claimsが欠落しても、verifierが受理できる余地がある。

required Correction:

- current十二claim IDsをrequired English／Japanese wordingへbindingする;
- structured semantic oracleまたは同等のgateで両authority locationsを検査する;
- no-OIDC-reimplementationを含むone-sided semantic-parity mutationを追加する。

### Low — credential receiptが観測なしに`not-accessed`を宣言する

self-testはambient `git ls-remote`を使う一方、credential helper、HOME／Git config、
prompt、authorization inputを隔離せず、`credentials=not-accessed`を無条件表示した。

required Correction:

- public remote readをisolated Git configuration、disabled prompt／helperで実行する;
  または
- receiptを実際にevidenceされたdispositionへ弱める。

## Accepted Parts

次はstaticにcoherentと判定された。

- profile digestsとscript blobs;
- 608-row inheritance logic;
- 12 controls／14 invocations dispatch;
- mutation before／after hashes;
- jj detached-HEAD clone repair;
- private／public／live ref state assertions;
- rights／claims／safety inventories;
- exact parent／child trees;
- authorization non-escalation。

## Adjudication

MediumとLowを両方採用する。旧candidateと本reviewは削除しない。
Acceptanceへadditive Correctionを追加し、Correction requirementsをfresh reviewした
後にwording oracle、RM-N06、remote-read isolationを実装する。

このreviewはowner countersign、local preparation、public commit、public pushを
authorizeしない。

## Correction Requirements Re-review

Acceptance Section 18をimplementationと分離したcommitでfresh read-only
requirements re-reviewへ渡した。

```text
exact requirements commit:
e66c0510c39f4ad4099f7cd3dc88f5b0ea1c5b63

Acceptance SHA-256:
e948322aac1dc269e0338da3c16b3068abf43dbce5ecb3d82dda9d2306c9dfe0

TDD SHA-256:
b60051602dc3c5f0e547118be92d7f706026ecd7b777c83caffb87462a0f8e05

High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED
```

reviewerは32 rowsのarithmetic、12 claim-language pairs、ownership／certificationの
additional fields、oracle-first／profile-bound ordering、RM-N06 supersession、
heading gateの継続、12 controls／14 invocations不変、isolated Git receiptのclaim
ceiling、authorization non-escalationを確認した。

このverdictはCorrection requirementsだけをacceptする。current scriptsの実装、
verifier／self-test GREEN、Roadmap candidate acceptanceを意味しない。

## First Corrected Implementation Re-review

Section 18のfirst implementationをexact commit
`99c536f61704fbd691488a116ebef949010cc385`でfresh static re-reviewした。

```text
High:   0
Medium: 1
Low:    1
Verdict: CHANGES REQUIRED
```

Mediumはoracle shape gateが32 rows、任意の12 IDs、16＋16 language rowsだけを検査し、
current十二claim ID setへのjoin、全24 claim-language pairs、二special claimsの
exact field setsを強制しないことだった。current oracle bytesは正しいが、構造gateが
Section 18全部を実装していなかった。

Lowはisolated Git processがcaller current directoryから実行され、repository-local
`.git/config`のURL rewriteまたはHTTP headerを発見できる余地だった。

両findingを採用した。verifierはwording IDsをfrozen current
`claims-roadmap.tsv`のexact ID setへjoinし、全pairs、ordinary 1 field／language、
二special claims 3 fields／language、required field namesを検査する。
self-testはtemporary non-repository Git HOMEへ`-C`し、同pathを
`GIT_CEILING_DIRECTORIES`に設定する。

updated implementationはfresh static re-reviewとdynamic receiptsまでunprovenである。

## CS-MD Worktree Correction Review

exact commit `374b227cf1454d3b7d1b24a3aa490329b63540d7`のtemporary CS-MD
Git worktree correctionだけをfresh read-only reviewした。

```text
High:   0
Medium: 0
Low:    1
Verdict: CHANGES REQUIRED
```

`GIT_DIR`／`GIT_WORK_TREE`によりcurrent `cs-lint`のGit-worktree requirementは
満たされる。Git metadataはcandidate外にあり、通常構成ではcandidate closure／treeを
変更しない。

Low findingはsystem／global Git configとinherited `GIT_CONFIG_*`が隔離されて
いないことだった。`git init`、`git add README.md`、`cs-lint`内部Gitはambient
attributes／clean filter等を継承できる。

findingを採用し、empty HOME／XDG、system／global config無効化を持つisolated
environmentへ閉じる。exact commitのfull positive verifier status 0は別TDD receipt
として保持するが、このstatic verdictをACCEPTEDへ読み替えない。

## CS-MD Git Environment First Re-review

exact commit `c0cf67cb4e8bbd653da5965322227e86cfa0f6b7`をfreshに再検査した。

```text
High:   0
Medium: 0
Low:    1
Verdict: CHANGES REQUIRED
```

system／global configとinherited `GIT_CONFIG_*` injectionは解消した。一方、
system-wide Git attributesは別boundaryであり、`GIT_ATTR_NOSYSTEM=1`がないため
index conversionまたはfailureへ影響できた。

findingを採用し、三isolated invocationsへ`GIT_ATTR_NOSYSTEM=1`を追加する。
candidate closure／expected treeは引き続き不変である。

## CS-MD Git Environment Second Re-review — Accepted

exact commit `61a4aa3fbc92fa5f6dcc81b4b048acf6610ff276`をfreshに再検査した。

```text
High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED
```

`GIT_ATTR_NOSYSTEM=1`はtemporary Gitの全三invocationsに適用され、system-wide
attributes riskを解消した。verifier blob
`94ba9cd25f53d2a9c232f0d6d22ab6554b36c1d6`はprofile bindingと一致する。
temporary Git metadata／indexはcandidate closure外にあり、expected candidate tree
`0af478e1d17cff6b6d023791103367d475219928`は不変である。

このverdictはCS-MD Git environment correctionのstatic acceptanceだけであり、
full Roadmap self-test、updated toy IdP Roadmap candidate、public authorizationを
完了しない。

## First Toy IdP Roadmap Implementation Review

Acceptance Section 19に対するfirst implementationをexact commit
`7032746fc5d2e8d9bfed168628e6bdda4df90c8e`でfresh read-only reviewした。

```text
High:   0
Medium: 2
Low:    0
Verdict: CHANGES REQUIRED
```

### Medium 1 — Flow oracleがrequired semanticsの後半を固定しない

PR09はadapter mappingに加え、project-authored synthetic credentialが
Authentication Evidenceとselected Identity projectionを生成し、それらをadapter経由で
engine側へ戻すことを要求する。

current third-field oracleは英日ともadapter mappingの先頭句だけを検査した。READMEの
credential／Evidence／projection／return linesを削除しても他gateがrejectしない。

findingを採用し、38 rows／three-field structureを保ったまま、第三field literalを
complete flow sentenceへ強める。

### Medium 2 — source inventory revisionがhistorical bytesを指す

profile、verifier、self-test、receiptは
`813665bee10120b32667a33b4204046177204ba5`をsource inventory revisionとして
固定していた。そのrevisionのREADMEとRoadmap inventoriesはcurrent candidateと
異なる。

findingを採用する。corrected sourceとfull inventoriesを一つのexact commitへ固定した
後、profile、verifier、self-testとscript blobsをそのcommitへbindingする。

### Accepted Parts

次はstaticにcoherentだった。

- 13／10／3 claim arithmetic、26 locations、38-row shape;
- 13 controls／15 invocations;
- RM-N13 actual mutation、dedicated marker ordering、non-vacuity design;
- README rights／safety、candidate tree、profile digests;
- future engine、non-IdP、authorization non-escalation;
- historical RM-N01–RM-N12 preservation。

full verifier status 0はTDD ledgerへ別記するが、二Medium解消前のcandidate acceptanceを
意味しない。

## Corrected Toy IdP Roadmap Implementation Re-review — Accepted

exact corrected commit `33894d1a31d42e47e7a8ef1ce94d44e2b41c1d4e`をfresh
read-only reviewした。

```text
High:   0
Medium: 0
Low:    0
Verdict: ACCEPTED
```

二Mediumは次のとおり解消した。

- English／Japanese第三fieldはcomplete
  challenge → synthetic credential → Authentication Evidence／selected projection
  → adapter → engine flowを一つのrequired literalとして検査する;
- `source_inventory_revision`は
  `a64830d5c986a31fbb28a11c979eac4eaf313149`へbindingされ、そのrevisionのsource、
  full／subset inventories、rights／safety、oracle、controlsはcurrent authority
  bytesと一致する;
- verifier、self-test、receiptも同revisionを使用する。

candidate treeは独立再計算で
`27db4f4daf5ced7e94cc829169e8441bb69c2f25`だった。172／122／425、
Roadmap 13／10／3／26、oracle 38（19＋19）、controls 13／15、profile digests、
script blobs、authorization `no`に新しいstatic regressionはなかった。

### Final Bilingual and Control-focused Reviews

同exact commitへのEnglish／Japanese cold readerはHigh 0／Medium 0／Low 0、
`ACCEPTED`だった。current／planned、qualified pre-Rust toy slice、round trip、
future engine、non-IdP、exact-artifact authorizationにambiguityはなかった。

RM-N13／control-focused reviewもHigh 0／Medium 0／Low 0、`ACCEPTED`だった。
complete-flow oracle後もEnglish sequence mutation、post-safety dispatch、dedicated
marker、13／15 arithmetic、state receipts、script syntaxは維持されていた。

full positive verifierはstatus 0だったが、full self-testのdynamic receiptは別に必要
である。本reviewはlocal preparation、public commit、public pushをauthorizeしない。

## References

- [Acceptance](../ACCEPTANCE-PROTOCOL-INTEGRATION-PROOF.md)
- [TDD Ledger](../TDD-PROTOCOL-INTEGRATION-ROADMAP.md)
