---
Type: REVIEW
Updated: 2026-07-17T17:10:14+09:00
Status: confirmed
Tags: licium, model, acceptance, identity-definition, context, delegation, multi-head, replay, result, review
Description: fixture前commit b7ee8e66のE48–E54 Acceptanceと43 expected TSVをfalse-green、循環入力、非漏洩、replay completenessの観点で検査したself-review。
---

# E48–E54 Acceptance Self Review

## Review Target and Independence Boundary

fixture前commit `b7ee8e66b286`の[Acceptance](../ACCEPTANCE-E48-E54.md)と43 expected TSVをread-only評価した後、findingを本書へ記録した。source SQL、evaluator、runner、self-testは存在しなかった。

同じCodex sessionによるself-reviewであり、独立reviewer、Claude、Opusは使用していない。

## Review Questions

- expected outputsがcandidate definitionから構成的に出るだけなのにbehavioral evidenceとされていないか。
- opaque Context label、tenant、Authority Domainの能力を不正確に比較していないか。
- Delegation sourceへ最終statusを埋め込める余地がないか。
- multi-Head fixtureが本当にconflicting factsを持つか。
- replay input matrixにsource、Definition、Context、Trust、time、evaluation semanticsの全軸があるか。
- envelopeがstatusごとのfield presenceを検査できるか。
- leak countがdiagnostic casesとpositive casesを取りこぼしていないか。
- negative identityの数、marker、relation inventoryが一致するか。

## Findings

### AR1 — high — opaque Context labelの能力を0とした比較が不正確

`expected-context-candidate-comparison.tsv`はC1 opaque labelをfather／employeeもops purposeも区別不能とした。しかしlabelごとのlookup tableを許せばopaque labelでも有限casesは区別できる。問題は区別能力ではなく、bindingsの構成性、near-miss fieldの診断、部分再利用がないことである。

Correction:

- comparison columnsを`distinguishes_*`、`supports_near_miss_diagnostic`、`binding_compositional`へ変える。
- C1は二casesを区別できるが、diagnosticとcompositional bindingは0とする。
- tenant／Authority Domain candidatesはfixtureのsame-tenant／same-authority casesを区別できない。

### AR2 — high — Replay matrixにsource Root未固定candidateがない

全candidateが`root_or_headset_pinned=1`から始まり、source substitutionを検出するnegative identityがなかった。Replay契約の第一入力を無条件に固定しており、omission testが非対称だった。

Correction:

- `r0-unpinned-source`をinput matrix、differences、diagnosticsへ追加する。
- `E53-N0 / E53_UNPINNED_SOURCE_STATE`を追加する。
- total negativesを25から26へ訂正する。

### AR3 — high — E54はcandidate capacityだけでstatus別envelopeを検査できない

I1–I6 matrixはshape capacityを示すが、complete、conflict、unavailable等でどのsectionsがpresentになるかを検査しない。I6を「optional evidence」と呼びながら全field flagを1にしたため、すべてを常時出す巨大envelopeもGREENになり得た。

Correction:

- `expected-case-field-presence.tsv`を追加する。
- 九status casesごとにsource、evaluation inputs、values、relations、conflict、diagnosticsのpresenceを固定する。
- I1–I6 column名を`has`ではなく`supports`と解釈する。
- relation countを43から44へ訂正する。

### AR4 — high — leak count coverageがcase inventoryより狭い

E48はdiagnostic cases、E49はnear-miss diagnostics、E52はpositive included cases、E54はcomplete／complete-empty／trust-rejected casesをleak countから外していた。禁止bytesが選択されないはずのcaseでもdiagnosticsやconflict evidenceへ漏れ得る。

Correction:

- 各Eの全logical caseへleak count rowを追加する。
- source sentinel non-vacuity gateはそのまま維持する。

### AR5 — medium — E50 evaluation input schemaの列名がrowsと一致しない

Acceptanceは`delegatee_id scope purpose evaluation_time`としたが、expected rowsは`delegatee_id scope authority_ref evaluation_time`だった。たとえば`case-17 / inspect-alert`はscope／authorityの組である。

Correction:

- schemaを`delegatee_id scope authority_ref evaluation_time`へ訂正する。
- expected bytesは変更しない。

### AR6 — medium — E54 source evidenceが九status casesを覆わない

source evidenceはcomplete、concurrent、incomplete、unavailableだけだった。Context failure、Definition failure、forbidden、complete-empty、Trust rejectionも、どのsourceに対する評価だったかを失えば診断再現ができない。

Correction:

- 九casesすべてへsource evidenceを追加する。
- unavailable caseもrequested missing Root reference自体は保持する。

### AR7 — medium — post-merge `none`が一般resolution ruleに見える

E51 post-merge expectedは`delegated-authority none`を返す。これはfixture supplied merge Rootがgrant relationを含まないという内容を示すだけであり、grant／retract conflictを常にdenyまたはnoneへresolveする規則ではない。

Correction:

- Acceptance Correctionで`none`をfixture display tokenに限定する。
- queryはmerge policyを計算せず、accepted complete merge Rootのactual membershipを読む。

### AR8 — high — field presenceとevidence rowsが矛盾した

Correction初稿の`case-field-presence`は九casesすべてでevaluation inputsありとしたが、`expected-evaluation-input-evidence.tsv`はcomplete caseだけを含んでいた。このままではpresence queryがsource requestを直接数え、result envelopeはinputsを出力しないfalse greenが可能だった。

Correction:

- 九status casesすべてについてDefinition、Context bindings、Trust revision、evaluation time、evaluation profile revisionのrefsをexpected evidenceへ追加する。
- invalid／rejected inputsも「評価要求で指定されたref」として保持し、accepted inputと誤称しない。

## Accepted Without Correction

### D1–D4 capacity matrix

候補shapeから構成的に導かれるdemonstrationだが、Acceptanceはbehavioral proofと分類せず、revision substitutionとsecret leakをnegative identitiesにしている。この境界なら妥当である。

### Delegation status derivation

source shortcut列を禁止し、validity interval、retraction fact、Attestation有無から導出する要件がある。実fixture reviewで再確認は必要だがAcceptance段階のcontractは十分である。

### multi-Head candidate neutrality

M3 per-Root、M4 conflict、M5 projectionを別relationsへ置き、winner選択をRESULTSまで保留している。M1／M2はnegative candidatesであり、Acceptanceがdefaultを先取りしていない。

### Evaluation semantics revision

R6とR7の差を実際に結果へ作用させる要件がある。opaque token自体を順序比較せず、evaluator executable bytesの再現まで主張しない境界も妥当である。

## Remaining Risks for Fixture Review

- C1 opaque label lookupがsource expected statusを直接読むshortcutにならないこと。
- `ObjectField` field namesがD4／G1の答えをそのまま表すuniversal tupleにならないこと。
- E51 private-role explicit projectionがsecretをsourceに実在させた上で除外すること。
- E53 semantics revision以外のinputをR6／R7間で変えないこと。
- E54 case-field presenceがrow countだけでなくexact field setを検査すること。
- all leak queriesが全output relationsを走査し、source sentinel count 1以上を別assertionすること。

## Validation Evidence

2026-07-17T17:10:14+09:00にCorrection反映後を検査した。

```text
expected TSV count:       44
negative ID count:        26
unique marker count:      26
expected files non-empty: passed
consistent columns/file:  passed
LC_ALL=C sort -c:         44 passed
new source/evaluator:     none
new manifest/runner:      none
CS-MD frontmatter:        3 files, MUST 0, SHOULD 0
CS-MD references:         3 files, MUST 0
git diff --check:         clean
public repository:        clean

E41–E47 publication:      7 targeted + 10 negatives passed
E1–E30 main:              178 evaluations passed
state contract:           4 checks passed
distributed repository:   6 targeted + 8 negatives passed
repository kernel:        6 targeted + 11 negatives passed
kernel prototype:         13 checks passed
pair／tuple:               all PT1–PT5 stages, status 0
epoch rotation:           4 positive + 21 negatives, status 0
```

reference lintの57 SHOULDはrelative internal linksに対する`repo:blob-hash`推奨であり、broken referenceのMUST diagnosticは0だった。

## Verdict

AR1–AR8をAcceptance Correctionとexpected TSVへ反映した後、Acceptanceはfixture実装前のgateとして使用できる。修正後は44 expected relations、26 negative identitiesとなる。

SELF_REVIEW_ACCEPTED_E48_E54_ACCEPTANCE

## References

- [E48–E54 Acceptance](../ACCEPTANCE-E48-E54.md)
- [E48–E54 Plan](../PLAN-E48-E54.md)
- [Plan Self Review](e48-e54-plan-self-review.md)

## Execution Finding 1: Human D2 leak row omission

E48 GREEN attempt 1でAR4のcoverage correction自体が`human-d2`を取りこぼしていたことが判明した。[Acceptance Correction 2](../ACCEPTANCE-E48-E54.md)は既存selected relation caseへzero-leak assertionを追加する。relation count、negative count、他のexpected semanticsは変更しない。

## Execution Finding 2: Accountant input column order

E50 GREEN attempt 1でAR5のschema correctionとaccountant expected bytesが一致していないことが判明した。[Acceptance Correction 3](../ACCEPTANCE-E48-E54.md)は一rowを他casesと同じ`scope, authority_ref`順へ訂正する。

## Pre-fixture Finding 3: E52 missing-binding leak rows

E52 source作成前に、diagnostic cases二件がleak countから漏れていることを発見した。[Acceptance Correction 4](../ACCEPTANCE-E48-E54.md)で全九logical casesへcoverageを揃えた。
