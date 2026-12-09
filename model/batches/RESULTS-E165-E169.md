---
Type: RESULTS
Updated: 2026-08-12T00:00:00+09:00
Status: draft
Tags: licium, experiment, semantics, version-authority, multi-head, definition, context, replay, e165, e169
Description: E165–E169 cross-product semantic coherence実験の観測結果と非主張境界。
---

# E165–E169 Cross-Product Semantic Coherence 結果

## 結論

E156–E164で別々に検証した意味論を、次の一本の実行経路へ接続できた。

```text
ordinary Definition graph
  -> validation
  -> generated Receipt
  -> exact Semantics-pinned evaluation
  -> mixed-Semantics four-Head Results
  -> explicit merge
  -> detached archive replay
```

有限fixtureの範囲では、candidate Bが存在してもcandidate A Resultは変化せず、各Headは自身の
Semantics／Definition／Receipt／Contextへ閉じ、unsupported Headはvalid siblingsを消さず、
明示merge後もparent Resultsを保持し、detached archiveから同じbytesを再生成できた。

これはVersion freezeではない。`0.0.1 / semantics-001-a`を含むactual
`VERSION-MANIFEST.tsv`は全実行前後でbyte-identicalであり、Versionの制定権限は人間だけに
残した。

## E165 — candidate差分とVersion authority

三candidateから四比較を導出した。

- A対Aはobservable差分なし。
- A対Bは`selection-witness`一件のadditive差分。
- B対Aは同じ一件のremovalでbreaking proposal。
- 同じ`semantics-001-a`を名乗るdifferent bytesは
  `OBJECT_REPRESENTATION_CHANGED`でambiguous proposal。

proposalは`unchanged／additive／breaking／ambiguous`に閉じ、Version番号を返さない。
synthetic authority fixtureにexact Version／Object pairがある場合だけ実験内eligibleとなる。
candidate Bの存在前後でcandidate Aを二回実評価し、Result refとliteral bytesが一致した。

## E166 — mixed-Semantics four-Head

一つのHeadSetにemployee/A、father/B、SOC/B、unknown/unsupportedを同時に置いた。結果は三つの
`VALID_RESULT`と一つの`UNSUPPORTED_SEMANTICS`である。ambient latestやVersion番号比較はなく、
各Result envelopeはHead、Semantics Object、Definition、同runで生成したReceipt、Context、
provenance、synthetic decisionへexact bindする。

mergeはtarget Semantics／Definition／Context／synthetic decisionを明示した一requestだけが
行う。三parent relation集合のexact-pair set unionをC-orderで評価し、新しいmerge Resultを
生成した。四parent/status artifactとmerge artifactは同じinventoryに残る。

## E167 — Definition-as-DataからIdentityへ

Definitionとvalidator入力はordinary graph dataである。valid Definitionから四つのReceiptを
fresh生成し、それぞれSemantics family、synthetic decision、exact Version、Semantics Object、
Definition Object／bytes、validator revision、output shape、capabilities、七member closureへbindした。

missing reference、negative cycle、unknown predicate、unsupported capabilityはStoredだけに留まり、
Prepared／Resultを生成しなかった。missing、pre-seeded、forged、stale、modified Receiptも別々の
typed statusになった。stale ReceiptはDefinition refが同じでもbytes差で拒否された。

POSIXとSQLiteは互いもexpectedもruntimeで読まず、十一reportを独立導出した。全reportはfrozen
expectedおよび相互でbyte-identicalだった。

## E168 — Context／Delegationとdetached replay

同じEntity `lef`でもemployee、father、SOCは別Head／Contextで評価される。employeeのactive
delegation、fatherのlocal retraction、SOCのactive LLM-agent delegationは別々のViewに残り、
Identity relationsは別Contextへ漏れなかった。

archiveは53個のbyte-bearing Objectを持ち、Roots、Heads、Contexts、inputs、Semantics Objects、
Definitions、validator inputs、Receipts、provenance、parent Results、merge request／Resultを閉包する。
complete replayは三parent Resultとmerge Resultをbyte-identicalに再生した。input欠落とReceipt
欠落は別typed failureであり、Current、HeadSet、actual Version authority stateは変化しなかった。

## E169 — 反証

十三mutationを一件ずつactual faulty decisionとして実行した。detectorは各normal positive
preconditionを先に確認し、その後に実際のdifference、disposable authority state、eligibility、
Prepared／Result store、Head inventory、Context／Delegation View、parent Result store、archive
resolutionを読んだ。十三件すべてが専用markerへ到達した。

重要なのは、mutation名やgeneric failureを数えた結果ではないことである。たとえばMX04では
A-pinned HeadのResult bytesへB witnessが実際に入り、MX09では異なるDefinition bytesを持つold
ReceiptからResultが実際にpublishされ、MX13ではmissing historical inputの解決元としてCurrent
が実際に記録された。

## 実行証拠

現在の軽量component evidenceは次である。

```text
E165_E168_NORMAL_VALID reports=11 executors=2
PASS mutation-markers.tsv
E169_MUTATIONS_VALID mutations=13
E156_E169_QUICK_VALID
DEV_SH_TOOLS_VALID
DEV_SH_PROJECT_VALID
DEV_SH_TESTS_PRESENT 1
E165_E169_DEV_SH_PROFILE_VALID
yash / dash / BusyBox sh: 4 examples, 0 failures
ShellCheck: 0 warning-or-higher findings
```

exact final commit、component manifest、changed-path impact、final static、CS-MD／Contextus、独立最終
reviewのcurrent evidenceはExit Auditで閉じるまでpendingである。heavy leaf／aggregateは実行しない。

## 支持しない主張

この結果はstable API／specification、arbitrary topology／consensus、general validator
soundness／termination、production resource policy、archive integrity／durability、backend-general
portability、authentication／authorization、managed tenant isolation、legal delegation、retention、
GC、general SemVer correctness、actual human Version authorityを支持しない。

また、Version assignment／freeze、public preparation、copy、commit、push、tag、releaseを承認しない。

## References

- [Plan](PLAN-E165-E169.md)
- [Acceptance](ACCEPTANCE-E165-E169.md)
- [TDD record](TDD-E165-E169.md)
- [English Results](RESULTS-E165-E169.en.md)

## Current exact evidence — executable commit `e01c3c84`

上のpending表現は実行前の履歴として残す。current authorityとなる実行証拠は次である。

```text
E165_E169_MANIFEST_VALID files=62
yash / dash / BusyBox sh: 4 examples, 0 failures each
E165_E169_STATIC_VALID
E169_IMPACT_CHANGED_PATHS_VALID rows=70
E169_IMPACT_INHERITANCE_VALID suites=15 heavy_runs=0
E169_IMPACT_VALID run=1 inherit=15 blocked=0
E165_E169_VERIFY_VALID
E140_RESOURCE_GUARD_VALID sid=749245 remaining=0
E165_E169_GATED_VALID mode=all
CS_MD_STATUS=0 MUST=0 SHOULD=30 FILES=10
contextus-binding-check: ok: binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/
```

実行closureに変更はなく、残るcompletion gateは独立最終reviewだけである。reviewが
`ACCEPTED`になるまでoverall E165–E169 completionは主張しない。Version／public
authorization境界は変わらない。

## `cf8d2971` review後のcorrection status

上のcurrent evidenceはreview前の履歴であり、独立reviewは`REVISE`を返した。byte parityだけでは
SQLiteのReceipt／Context消費とdetached replayの因果性、未pin branch、MX08／MX12／MX13の
decision-site到達を証明できていなかった。

correction後は、固定四Head topologyの外に未pin、Receipt closure mismatch、Context audience
mismatchの三controlを置いた。両executorはそれぞれtyped statusを返し、Prepared／Resultは0である。
SQLiteはgenerated Receiptをいったんmaterializeして完全なbinding predicateで消費し、archive
closureのbyte-bearing Objectsだけから三parentとmergeを再構築する。MX08は同じaccepted Definition
Object／bytesへbindし、MX12は実before／after Result store、MX13はdeficient archive、別Current
store、そこから生成したactual replay Viewを検査する。

```text
E165_E168_POSIX_VALID reports=12
E165_E168_SQLITE_EVALUATION_VALID reports=12
PASS head-consumption-controls.tsv
E165_E168_NORMAL_VALID reports=12 executors=2
PASS mutation-markers.tsv
E169_MUTATIONS_VALID mutations=13
E156_E169_QUICK_VALID
```

これはcorrection componentのGREENであり、最終acceptanceではない。新exact commitのmanifest、impact、
static／document gatesと独立再reviewが残る。Version assignment／freezeは人間専権のまま
`NOT_STARTED`で、public actionはauthorizeされていない。

## Guarded correction evidence

exact executable correction commit `034581fd6508780e484eb891a3b62ae71cb45dbe`は、non-heavy
`all` gateをguard下で完了した。current evidenceは12 reports、13 mutations、manifest 64 files、
changed paths 72、inherited suites 15、heavy runs 0である。yash／dash／BusyBox shは各4 examples／
0 failuresだった。

```text
E165_E169_VERIFY_VALID
E140_RESOURCE_GUARD_VALID sid=1217299 remaining=0
E165_E169_GATED_VALID mode=all
CS_MD_STATUS=0 MUST=0 SHOULD=30 FILES=10
contextus-binding-check: ok: binding=licium-cs-md lifecycle=active scope=cs-md-only flow-root=docs/
```

このevidenceはcorrectionの実行を閉じるが、独立再review前なのでoverall completionはまだ主張しない。
Version freezeは人間専権で未実施、public actionはunauthorizedである。

## 二回目の独立review後のcorrection

`b87397ab` reviewは、正常系のbyte parityとは別に、negative controlが同じpublication
predicateを通ることと、archiveのmerge closure全体を消費することを要求した。修正版では、
HEAD01 baselineとHC01–HC03を同一のReceipt／Context predicateへ入力し、Prepared／Result数を
actual private artifact relationから数える。さらにMX14–MX16で三predicateを一つずつ除去すると、
両executorが対象caseだけにPrepared／Resultを各1件publishする。

archive replayはmerge Receipt、validation closure、Context、Semantics、Definition bytes、validator、
authority decisionを必須消費する。merge Receipt／Context／Semanticsを個別に欠落させたAR168-04–06は
いずれも`ARCHIVE_CLOSURE_MISMATCH`になる。MX13のCurrent不変性もbefore／after storeのbyte比較から
導出される。

```text
E165_E168_NORMAL_VALID reports=12 executors=2
E169_MUTATIONS_VALID mutations=16
E156_E169_QUICK_VALID
```

これはlightweight correction evidenceでありfinal acceptanceではない。manifest／impact／static、
current CS-MD receipt、独立再reviewが残る。Version freezeは人間専権で`NOT_STARTED`、public actionは
unauthorizedのままである。

## Guarded second-correction evidence

exact commit `78d8b304c19792921893015cd61bbad680f334da`のnon-heavy `all` gateは
GREENだった。12 reports、16 mutations、manifest 64 files、changed paths 72、inherited
suites 15、heavy runs 0であり、yash／dash／BusyBox shは各4／0である。component guardは
SID `1619817`、outer guardはSID `1619800`で、双方`remaining=0`だった。CS-MDはcurrent
10 files／0 MUST／33 SHOULD、Contextusは`cs-md-only`だけGREENである。

これは以前の30 SHOULD receiptを訂正し、二回目correctionの実行を閉じる。独立exact-commit
re-reviewはなおpendingである。Version assignment／freezeは人間専権で未実施、heavy testと
public actionは実行されていない。
## Third-review correction — actual Head publication artifacts

第三回exact-commit reviewは、従来のMX14–MX16がshared predicateを通るように見えても、
観測対象がsummary countに留まるため、actual publication artifactを直接証明していないと
指摘した。この指摘は妥当だった。

POSIXとSQLiteの両executorで、通常Headと三つのnegative controlを同じrequest／eligibility／
Receipt binding／Context binding／publication経路へ統合した。さらに、その経路が生成した
Prepared／Resultを`head-control-artifacts.tsv`として直接観測する。通常時はheaderだけであり、
MX14–MX16では対象controlのPreparedとResultが各一行だけ現れる。無関係なcontrolや通常Headの
artifactは変化しない。`head-consumption-controls.tsv`のcountは二次証拠に格下げした。

軽量component evidenceは13 reports、16 mutationsでGREENである。exact manifest、impact、
non-heavy aggregate、current CS-MD／Contextus、独立再reviewはこの時点ではpendingである。
Version assignment／freezeは人間専権であり未実施、public actionもunauthorizedのままである。
## Third-correction exact evidence

actual Head control artifact relationを含むexact commit `789601c4`で、non-heavy
`all` gateはGREENになった。current authoritative countsはreports 13、mutations 16、
manifest files 65、changed paths 73、inherited suites 15、heavy runs 0である。
yash／dash／BusyBox shは各4 examples／0 failures、guardはSID `1900859`、
`remaining=0`だった。CS-MDは10 files、0 MUST、33 SHOULD、Contextus bindingは
`cs-md-only`でGREENだった。

このevidenceはbounded model validationだけを支える。Version manifestは変更しておらず、
Version assignment／freezeは人間専権で未実施である。独立exact-commit reviewはpending、
public preparation／copy／push／tag／releaseはいずれもauthorizeされていない。
## Final independent verdict

exact commit `2fe38d87`の独立reviewは`ACCEPTED`を返した。Acceptance 1–59と
C01–C17は、明記された有限model-validation境界の中でGREENである。第三reviewのF1は、
shared actual publication decision、直接観測するartifact relation、三predicateの単独 omission、
通常Head isolationによって閉じた。

これはVersion freezeではない。Version assignment／freezeは人間専権で`NOT_STARTED`、
public preparation／copy／push／tag／releaseはunauthorizedのままである。
