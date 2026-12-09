---
Type: REVIEW
Updated: 2026-08-11T23:59:00+09:00
Status: active
Tags: licium, review, semantics, public-candidate, e156, e164
Description: E156–E164実装に対する独立review、blocking findings、訂正、最終再判定の加算的記録。
---

# E156–E164 Final Implementation Review

## Review boundary

この文書はE156–E164の実装、fixture、expected relation、mutation、runtime
evidence、日英Results、Exit Audit、version manifest、claim-to-evidence mapに対する
独立reviewを、初回判定を消さず加算的に記録する。requirements reviewの
`ACCEPTED`は実装reviewを代替しない。public sibling、public GitHub、tag、releaseは
review scope外であり、実行も許可もされていない。

## Initial verdict

`REVISE`

初回reviewは、独立POSIX／SQLite評価、expected-first relation、七primitive deletion、
actual OIDC／M2M Evidence handoff、detached archiveのnormal replay、宣言root内の
Git-object inventoryを有効なbounded evidenceと評価した。一方、次のblockingまたは
claim-boundary findingsを報告した。

| ID | Severity | Finding |
|---|---|---|
| H1 | high | MV09／MV10がarchiveのactual transitionではなく最終report fieldだけを置換していた。 |
| H2 | high | MV11がactual occurrence／provenance projectionをcollapseせずmatrix flagだけを置換していた。 |
| H3 | high | resource-limit controlがResult／Prepared／Receiptのactual publication boundaryではなく計算済みcounterを出していた。 |
| H4 | high | connected protocol mappingがproducer identityとbinding refの分離を観測せず、そのcollapse controlもなかった。 |
| M1 | medium | SQLite→flat-file reverse pathはrelational evaluator exportではなくSQLite BLOBによるlogical-cut transportであり、claimをその範囲へ限定する必要がある。 |
| M2 | medium | inherited closureはGit commit objectを読むため、宣言root内のdirty filesystem driftを拒否する必要がある。 |
| M3 | medium | baselineからcurrentまでのexact changed-path集合と各pathのdispositionがなかった。 |
| D1 | high | resource訂正後のstatic／integration SIDと文書・claim mapのbindingが古かった。 |
| D2 | medium | completion、CS-MD、Exit Audit、final reviewのclaimed／pending区分が矛盾していた。 |

初回reviewは、これらを閉じる前のpublic-candidate eligibility、release、public
promotionを受理しなかった。extended／heavy testの再実行も要求しなかった。

## Corrections under review

訂正treeは次の実装方向を採用した。ここでの記載は訂正内容のledgerであり、最終
`ACCEPTED`判定ではない。

- MV09はactual `state.tsv`／`publication.tsv`を変異し、MV10はmissing historical
  inputをcurrentへ実際に代替してevaluatorを走らせる。
- MV11はactual sequence-graph projectionを二occurrences／二provenanceから一／一へ
  collapseし、そのprojectionからmatrixとblocked decisionを導出する。
- complete resource caseはResult／Prepared／Receipt artifactをprivate stagingから
  publishし、overflow caseはtyped `RESOURCE_LIMIT`だけをpublishする。SQLite reportも
  完成したprivate fileだけをrenameする。
- actual OIDC／M2M Evidence mappingからproducer、binding、occurrence、provenanceの
  exact集合とcountを導出し、producer-collapse／binding-collapseをadapter decisionへ
  注入する。
- inherited declared rootsのworktree driftを拒否し、baseline-to-currentの全changed
  pathsをGitから導出して一件ずつ`RUN`へdispositionする。
- reverse portability claimはSQLite BLOB logical-cut transportに限定し、relational
  store exportまたはproduction backend formatを主張しない。

## Final re-review

`PENDING`

exact correction commit、current quick／static／guarded integration、final CS-MD／
Contextus、日英Results／Exit Audit／claim mapの同期を確認した後、独立reviewerが
このsectionへ加算的に判定と証拠を追記する。初回`REVISE`およびfindingは削除しない。

## Exact correction re-review — `a9e63576`

`REVISE — documentation and evidence binding only`

独立reviewerはexact commit `a9e63576e919e44db8cf42abd1993fc05c2739f5`を
read-onlyで再検査し、H1–H4およびM1–M3の実装訂正を受理した。

- MV09／MV10はactual state、publication、resolution、View、statusを変異・観測する。
- MV11はactual sequence-graph projectionをcollapseし、matrixとdecisionをそこから導出する。
- resource controlはbounded二caseでResult／Prepared／Receiptを実際にstage／publishまたは
  withholdし、SQLiteの途中failureもpartial final reportを残さない。
- producer identityはEvidence名から生成せず、Evidence ref、occurrence、Binding、source tupleへ
  対する明示policy bindingから取得する。
- reverse pathの主張はSQLite BLOB logical-cut transportへ限定される。
- inherited scopeのdirty driftは拒否され、94 changed pathsはobject binding、closure、entrypointを
  持つ。自己hashと相互manifest循環は二つの明示的な例外だけに限定され、clean committed bytesと
  component manifestの相互検証で閉じる。

review時点でquick、impact、static、CS-MD、Contextus、guarded integrationの外部実行証拠は
揃っていた。しかしcommit内のResults、Exit Audit、claim map、TDD、本review自身は以前の
`PENDING`をcurrent authorityとして残していた。このためAcceptance 65、67、68の証拠bindingを
blockerとし、実装上の追加blockerなしで`REVISE`とした。

## Final exact-artifact re-review

`PENDING`

上記現行証拠を日英Results、Exit Audit、claim map、TDDへ加算的にbindし、本reviewへ最終判定を
記録し、changed-path／component manifestsを再freezeしたexact commitをread-onlyで再検査する。
public sibling preparation、push、tag、releaseは引き続き別authorizationである。

## Final verdict — exact commit `326afd82`

`ACCEPTED`

独立reviewerはexact commit
`326afd82e630f6908eb89cfecb12f8b51f687272`をread-onlyで再検査し、blocking
findingが残らないと判定した。

| Finding | Final disposition |
|---|---|
| H1 | MV09はactual restore state／publication、MV10はactual current-substitution evaluationを変異し、detectorはstate／publication／resolution／View／statusを読む。resolved。 |
| H2 | MV11はactual occurrence／provenance projectionをcollapseし、matrixとblocked decisionをそこから導出する。resolved。 |
| H3 | 両executorがbounded二caseでResult／Prepared／Receipt／statusを実際にstage／publishし、overflowではtyped status以外をwithholdする。resolved。production一般化は非主張。 |
| H4 | producerはEvidence／occurrence／Binding／source tupleへの明示policy bindingであり、producer-only／binding-only collapseとnear-miss rejectionを持つ。resolved。 |
| M1 | reverse pathはSQLite BLOB logical-cut transportに限定され、relational export／backend state portabilityを主張しない。resolved。 |
| M2 | reviewed scopeとinherited rootsのdirty driftを拒否し、commit objectをauthorityとする。resolved。 |
| M3 | 94 changed pathsすべてがexact object binding、closure、entrypoint、dispositionを持つ。resolved。 |
| D1／D2 | current Results、Exit Audit、TDD、claim mapはrows 94、manifest 83、三shell各6／0、CS-MD 10 files／0 MUST／40 SHOULD、Contextus `cs-md-only`、integration SID `3291954`／remaining 0／status 0へ同期した。resolved。 |

Acceptance 1–67およびC01–C08は、文書化された有限fixture、tool、non-production境界内で
`GREEN`である。したがってAcceptance 68のsemantic public-candidate eligibility条件は成立する。
これはrelease済み、production-ready、stable specificationを意味しない。

Acceptance 69–70の非主張境界は維持される。Acceptance 71のpublic preparationは未実施であり、
Acceptance 72のpublic `main` pushとannotated tagは別々の明示authorizationを必要とする。この
reviewはpublic sibling、push、tag、releaseをauthorizeしない。heavy leafはexact unchanged closureから
継承し、E156–E164では再実行していない。
