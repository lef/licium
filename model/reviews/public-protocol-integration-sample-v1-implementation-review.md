---
Type: REVIEW
Updated: 2026-07-30T19:55:00+09:00
Status: active
Tags: licium, public, protocol-integration, sample, implementation, review
Description: Public Protocol Integration Sample v1のexact candidate、publication controls、公開後authority安定性をfreshに検査する。
---

# Public Protocol Integration Sample v1 Implementation Review

## Initial Scope and Binding

fresh read-only reviewはrequirements reviewをacceptance evidenceとして再利用せず、
次のexact technical stateを検査した。

```text
reviewed private revision:
1d2282f3dec6552a4a861dc9ed98de485cef3e60

candidate source revision:
86f184ddffb2d5e4698588cf3132bbbbe9c6b654

profile SHA-256:
4c0c824092ba253efe3310031721296d09ce7b4cb61d6c263068fb3b68741689

candidate / final overlay tree:
492bf07314508a370da8a342090248dacd864b92

live public baseline observed by git ls-remote:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec

files / Markdown:
770 / 27

formal self-test:
20 / 20 controls rejected, status 0, stderr 0
```

candidateはfresh isolated directoryへbuildし、expected tree、file count、Markdown
countを独立再観測した。公開repositoryはread-onlyで観測し、mutationしていない。

## Initial Finding

```text
High:   0
Medium: 1
Low:    0

Verdict:
CHANGES_REQUIRED
```

### M1 — Public authority becomes false at the act of publication

root READMEの英日current authorityは、sampleがまだpublic repositoryに存在せず、
public pushも未承認であるとartifact本文で断言する。さらにexact candidateの公開が
今後のowner approvalを必要とすると記す。

しかしProfileはcandidate treeとfinal overlay treeを同一
`492bf07314508a370da8a342090248dacd864b92`へ固定する。owner approval後にこのtreeを
publicへpushすると、push成功の瞬間にREADMEのcurrent statusが偽になる。push前に
文言を変えればtreeとartifact approvalが失効するため、現行contract内に矛盾を避ける
遷移がない。

これはauthorization分離の原則自体への反対ではない。問題はmutable operational
stateをimmutable public artifactのcurrent proseへ埋め込んだことである。

## Required Correction

- sampleの存在とfinite technical boundaryだけをartifact本文に記す。
- artifact review、repository mutation、push authorizationはartifact外の
  operational recordで判定されると記す。
- artifactの存在は将来の別pushへのstanding authorizationを与えない、と時間に依存
  しない形でauthorization分離を維持する。
- 英日cold-reader matrixから`not-public-yet`という一時状態を除き、external
  operational record／no-standing-authorizationを復元させる。
- source revision、inventories、safety binding、baseline union、candidate tree、
  Profile、verifier、formal self-testをfreshに再固定する。

初回findingは削除しない。Correction後に同じreview recordへterminal re-reviewを
加算する。

## Correction and Terminal Re-review

M1をacceptedし、Acceptance Correction 3、英日root authority、runtime
claim-ceiling oracle、cold-reader matrix、PIS-N21を加算した。reviewerは旧artifactを
terminal evidenceとして再利用せず、次のexact corrected stateをfresh isolated
directoryへbuildして再検査した。

```text
reviewed private revision:
0298d8cffa0a4e70a6bf340d1a86c87aa0eabad6

candidate source revision:
4833c3377cedcd44e6a69034d15e9bef3c901f2e

inventory revision:
70c60e464d07896ba27254de0907538fe613b8c4

profile SHA-256:
5a7342883dd480f39062d31458d89b1584c753b90eee55a11c587f7382eb1dc9

candidate / final overlay tree:
82fddbb178d54aee740ec3ce93358c4332e5f393

live public baseline observed by git ls-remote:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec

files / mode-644 / mode-755 / bytes:
770 / 436 / 334 / 3575323
```

fresh candidateにはvolatile publication-state wording、private path、private
repository marker、PAT markerが0件だった。英日root authorityはsampleがtreeに
含まれる事実と、review／authorization stateが外部operational recordであること、
bytesがfuture pushへのstanding authorizationを与えないことを同じ強さで記す。

Profileはmanifest／source lock／rights／claims／safety／baseline／dependency
licensesに加え、reader-visible／cold-reader／commandsもdigest-bindする。rightsは
770 sourcesをexactly once coverし、unknown／PII／customer／production flagsは0。
claimsは176を28 supported、113 candidate、12 hypothesis、8 open、15
not-implementedへexactly once分類する。

final verifierはstatus 0、stderr 0、tree `82fddbb…`、63 suitesだった。formal
self-testはPIS-N01–PIS-N21を全件expected failure identityでrejectし、status 0、
stderr 0だった。PIS-N21はM1回帰を`PIS_VOLATILE_PUBLICATION_STATE`で拒否する。

```text
High:   0
Medium: 0
Low:    0

Required Corrections:
none

Verdict:
ACCEPTED
```

M1をresolvedとする。このverdictはtechnical artifactだけをacceptし、human rights
countersign、owner approval、public sibling mutation、local commit、public pushを
authorizeしない。

## Direct-gate Correction and Terminal Re-review

Acceptance A–Mの逐条exit auditは、上記21-control verdict後にouter verifierの
direct evidence gapを三件検出した。candidateにNUL／malformed JSON／baseline row
driftが存在したというfindingではなく、verifierがそれらを別gateの間接証拠に依存
していたというfindingである。Acceptance Correction 4、PIS-N22／N23／N24、TDD
L033–L036を削除せず加算した。

fresh re-reviewは次のexact technical stateを対象にした。

```text
reviewed technical evidence revision:
acfcc98461f12162d50bc56075194629c0f7f414

publication controls revision:
5e71e4333efa60efc5361883229901a136862a8d

Profile SHA-256:
d516ba3382f89d2a3314126d83b3f14d8c6eefd68b2bd682825063b3a9832229

candidate source revision:
4833c3377cedcd44e6a69034d15e9bef3c901f2e

inventory revision:
70c60e464d07896ba27254de0907538fe613b8c4

candidate / proposed final overlay tree:
82fddbb178d54aee740ec3ce93358c4332e5f393

live public baseline:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec
```

Profile 102 rowsは二列、unique keyであり、verifier／self-test／mutator blobsと
24-control countへexact bindする。all-file NUL scan、exact二JSON parse、live
baseline＋source lockからのbaseline inventory row recomputationをverifier内で
直接実行する。三つのfocused mutantと全PIS-N01–PIS-N24はexpected failure identity、
nonzero、stdout 0で拒否された。formal baselineはstatus 0、stderr 0、770 files、
tree `82fddbb1…`、63 suites、formal self-testはstatus 0、stderr 0、24 controls
rejectedだった。

`shellcheck`と`sh -n`は三publication control scriptsで0。decision-timeの
`git ls-remote`はreviewed baselineと一致した。candidate source、inventories、
candidate tree、rights、claims、safety、英日reader-visible bytesは21-control
reviewから変化していない。

```text
High:   0
Medium: 0
Low:    0

Required Corrections:
none

Verdict:
ACCEPTED
```

旧21-control verdictは当時のevidenceとして保持するが、current technical verdictは
この24-control bindingである。このreviewもhuman decisionまたはrepository mutation
をauthorizeしない。

## Bilingual Roadmap Supersession Review

owner local-preparation reviewでroot README Roadmap欠落が検出されたため、旧tree
`82fddbb1…`のACCEPTED verdictをhistorical evidenceへsupersedeした。Acceptance
Correction 5、TDD L039–L044、PIS-N25を加算し、次のexact stateをfreshにreviewした。

```text
reviewed technical revision:
d3bab77359871849b62f5cf5c72171fc57e2e238

candidate source revision:
a3ef161cb9481a5f3b76833874ee4aded06ea703

inventory revision:
b9a59d87c8c35b7c2d960bdfeccdb89db8596dbc

Profile SHA-256:
6f884ddb118177c335f030b454232eb80bf8094832ce4f9a3463db2293020b67

candidate / proposed final overlay tree:
ff664be6b331888bbc0bb39dfc79710373b5be54

live public baseline:
6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec

binary diff SHA-256:
97e5051e3074f5d2a4331e59f9a802acf0f94d1cb033ee31c79fc0b9823059f4

files / mode-644 / mode-755 / bytes:
770 / 436 / 334 / 3576979
```

root READMEはEnglish／Japaneseそれぞれで、pre-Rust toy IdP slice、generic OIDC
engine／protocol adapterのCore外ownership、one-provider replacement、
SQLite／flat-file oracle＋third Rust provider、production／stable API／Spanner／
runtime／ORM／transport non-conclusionsを同じ順序と強さで記す。

Roadmap materialはPIS-RM01／PIS-RM02としてcandidate分類され、英日locationsとCR07へ
bindされた。178 claims、115 candidate claims、445 locations、14 cold-reader rowsは
shape／coverageがexactである。

baseline verifierはstatus 0、stderr 0、tree `ff664be6…`、63 suites。formal self-testは
PIS-N01–PIS-N25を全件expected identityでrejectし、status 0、stderr 0だった。
PIS-N25はEnglish Roadmap heading deletionを
`PIS_BILINGUAL_ROADMAP_MISSING`で拒否した。

```text
High:   0
Medium: 0
Low:    0

Required Corrections:
none

Verdict:
ACCEPTED
```

このverdictはnew exact artifactをtechnicalにacceptする。旧tree approvalをnew treeへ
移植せず、ownerのartifact-bound workflow authorization recordを別に要求する。

## Authorization Boundary

このreviewはpublic sibling mutation、owner approval、local preparation、commit、
public pushをauthorizeしない。

## References

- [Plan](../PLAN-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md)
- [Acceptance](../ACCEPTANCE-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md)
- [TDD Ledger](../TDD-PUBLIC-PROTOCOL-INTEGRATION-SAMPLE-V1.md)
- [Formal Cold-reader Review](public-protocol-integration-sample-v1-cold-reader-review.md)
