---
Type: REVIEW
Updated: 2026-07-17T20:05:08+09:00
Status: completed
Tags: licium, model, acceptance, rereview, e61, e66, evaluation-kernel
Description: Correction 1反映後のE61–E66 Acceptance／35 expected relationsに対するread-only再評価。
---

# E61–E66 Acceptance Re-review

## Required Checks

### 1. E66 non-transition casesがzero linkageを直接固定したか

解消。

linkage-completeness.tsvは五行に拡張された。成功transition二行（transition-head-1、transition-reject-1）に加え、effect-stale、effect-incomplete、effect-retryの三行がresult_link_count=0、observation_link_count=0、disposition=not-applicableとして追加された。

Acceptance Section 11.1に「stale、incomplete、retryが新しいtransition／Observationを作らないことを直接固定」「link counts 0を要求する」と明記されている。

column名もAcceptance L214で`transition_or_effect_ref`へ変更され、transition以外のeffect refも含む命名になっている。

### 2. E63 diamond pathsとapplication countが分離されたか

解消。

dependency-walk.tsvに`via_ref`列（四列目）が追加され、五列になった。diamond行は:
- `definition-diamond  definition-shared  1  definition-left  ok`
- `definition-diamond  definition-shared  1  definition-right  ok-shared`

via_refがdefinition-left/definition-rightとなり、二つの到達経路が明示的に区別される。shared-application-counts.tsvのapplication_count=1は別relationのままであり、到達経路の記録と適用回数の判定が分離された。

Acceptance Section 11.2に「via_refを追加し、left／right parentsから二回到達することと、別relationでapplication count 1を要求することを分離する」と明記されている。Acceptance L110のcolumn定義も`definition_ref dependency_ref depth via_ref path_status`に更新済み。

### 3. E64 candidate relationが採否winnerでなくoperation coverageを観測するか

解消。

role-candidate-comparison.tsvは四列（candidate_id、covered_operation_count、uncovered_operation_count、unjustified_role_count）に変更された:
- candidate-one: covered=1, uncovered=1, unjustified=0
- candidate-two: covered=2, uncovered=0, unjustified=0
- candidate-three: covered=2, uncovered=0, unjustified=1
- candidate-four: covered=2, uncovered=0, unjustified=2

yes/noの直接判定ではなく、operationのcoverageとunjustified rolesの数値を観測する構造になっている。candidate-twoがcovered=2、uncovered=0、unjustified=0であることは「全operationをcoverし余分なroleがない」ことを示すが、これは観測値であり、fixture実装がこの数値を確認する。「supportedかどうか」という判定はexpectedに含まれない。

Acceptance Section 11.3に「Correction後はcandidate IDごとのcovered operations、uncovered operations、operationを持たないunjustified rolesだけを観測する。採用role setはexpectedへ格納しない」と明記されている。

identity-role-matrix.tsvのresult-reference行もpersistence_required=`when-observed-effect`に変更され、無条件yes/no/conditionalではなく具体的条件が示されている。Acceptance Section 11.3に「Decision Observationを残すobserved effectで必要になる。matrix valueをwhen-observed-effectへ具体化する」と明記されている。

### 4. E61 missing closure absenceの解釈がstatus relationへ結び付いたか

解消。

Acceptance Section 11.4に「missing Binding graphはresolved closure rowsを生成しない。absenceだけではcomplete-emptyと区別できないため、closure-completenessのunavailableとmissing_count=1を必ず併用して判定する」と明記されている。

resolved-closure.tsvにr-missing行がないこと自体は変更されていないが、その解釈がclosure-completeness.tsvのunavailable/missing_count=1と結び付けられた。

### 5. E66 evaluation-side-effectsが全fixture classesを覆うか

解消。

evaluation-side-effects.tsvは六行に拡張された:
- evaluation-ordinary-read: 0/0/0
- evaluation-head-effect: 0/1/0
- evaluation-publication-reject-effect: 0/1/0
- evaluation-stale-effect: 0/1/0
- evaluation-incomplete-effect: 0/1/0
- evaluation-retry: 0/0/0

E66のfixture shape六cases（ordinary read、Head acceptance、Publication rejection、stale precondition、retry、unavailable/incomplete Result）に対応する。全行でstate_change_count=0、observation_count=0であり、evaluation段階がstateとObservationを変更しないことが固定されている。

evaluation-retry行のresult_write_count=0は、Acceptance Section 11.5の「retryは既存Resultを再利用して新Resultも書かない」に対応する。stale/incomplete effectのresult_write_count=1は、evaluation段階でResultをpersistするが、effect適用は別（effect-attempts.tsvで記録）であることを示す。

### 6. secret sentinel non-vacuity requirementが明示されたか

解消。

Acceptance Section 11.6に「E61／E65は各一sentinelで十分とする代わりに、source assertionがsentinelの実在を数え、E61ではclosure外、E65ではcache内部に到達可能であることを検査する。zero leakだけのvacuous passを許さない」と明記されている。

### 7. corrections後も35 relations、28 negatives、sort／columnsが整合するか

整合する。

全35 expected filesが確認済み:
- 全files非空。
- 全filesが`LC_ALL=C sort -c`を通過。
- 全filesのrow内column数が一致（column-consistent）。
- 重複rowなし。
- file count = 35。
- Acceptance Section 11末尾に「Correction後のrelation file count 35、negative identity count 28は不変である」と明記。

schema変更された三files:
- E63 dependency-walk.tsv: 4列→5列（via_ref追加）。Acceptance L110と一致。
- E64 role-candidate-comparison.tsv: 3列→4列（column全変更）。Acceptance L148と一致。
- E66 linkage-completeness.tsv: column名変更（transition_ref→transition_or_effect_ref）。Acceptance L214と一致。行数2→5。

---

## 初回finding解消確認

| Finding | Severity | Disposition | 確認 |
| --- | --- | --- | --- |
| E66 linkage non-transition | high | Correction 11.1 | ✓ 三行追加、disposition=not-applicable |
| E63 diamond walk ambiguity | medium | Correction 11.2 | ✓ via_ref列追加 |
| E64 candidate winner先取り | medium | Correction 11.3 | ✓ coverage数値化 |
| E61 missing closure解釈 | medium | Correction 11.4 | ✓ status併用を明記 |
| E66 side-effects網羅性 | medium | Correction 11.5 | ✓ 六行に拡張 |
| E65 sentinel数 | low | Correction 11.6 | ✓ non-vacuity検査を明記 |
| E62 unsupported observation | low | 変更不要 | ✓ requirement-resolution.tsvで判定可能 |
| E64 conditional value | low | Correction 11.3 | ✓ when-observed-effectに具体化 |

---

## 新規矛盾・scope creep・false-greenの確認

```
確認 / E66 evaluation-side-effects.tsvのstale/incomplete result_write_count
observation:
evaluation-stale-effect と evaluation-incomplete-effect は
result_write_count=1 である。これは「evaluationはResultをpersistする」
ことを意味するが、effect-attempts.tsv では effect-stale は
stale-expected、effect-incomplete は rejected として記録される。
evaluationがResultを書くことと、effectが拒否されることは矛盾しない。
evaluation段階でのResult persist（入力として使うため）と、
effect段階でのtransition拒否は別phaseである。
判定: 矛盾なし。Acceptance Section 11.5の「evaluation段階はstateと
Observationを変更せず」とも整合する（state_change_count=0、
observation_count=0）。
```

```
確認 / E64 role-candidate-comparison.tsvのfalse-green可能性
observation:
candidate-two (covered=2, uncovered=0, unjustified=0) は数値的に
「最良候補」に見える。しかしexpectedに「採用」とは書かれておらず、
数値の意味付けはfixtureが持つoperation定義に依存する。fixture実装で
operationが増えればcoverage数値も変わり得るため、winner先取りでは
ない。candidate-four (unjustified=2) のunjustified rolesは四role中
二つがoperationを持たないことを示し、E64 negative identity E64-N5
「Change-ID型継続identityを必須化」と整合する。
判定: false-greenリスクなし。
```

```
確認 / scope creep
observation:
Correction 11.1–11.6は全て既存relation内の行追加またはcolumn変更であり、
新しいrelation、negative identity、Source Requirement、Claim Boundaryの
追加はない。35 relations / 28 negativesが不変であることはSection 11末尾で
確認されている。
判定: scope creepなし。
```

---

## 総合判定: 妥当

初回reviewの全findingがCorrection 1として反映され、35 relations / 28 negativesの構造的整合性が維持されている。新規矛盾、scope creep、false-greenは検出されない。fixture実装へ進められる。

---

## 既存ファイルの変更

本re-reviewはread-only reviewとして実施した。ACCEPTANCE-E61-E66.md、35 expected TSVファイル、PLAN-E61-E66.md、およびその他の既存ファイルを一切変更していない。
