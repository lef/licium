---
Type: WORKLOG
Updated: 2026-07-16T15:30:00+09:00
Status: active
Tags: licium, model, tdd, e25, e26, e27, e28, e29, e30
Description: E25–E30 plan review、Acceptance、RED、GREEN、negative、REFACTOR、correctionをappend-onlyで保存するTDD台帳。
---

# E25–E30 TDD Ledger

## Recording rule

Entryは時系列にappendする。失敗、review finding、誤予測、actual、commit IDを削除または成功結果へ書き換えない。訂正は元記録を残してCorrectionとして追加する。

## 2026-07-16T15:30:00+09:00 — Draft authored

E19–E24の完了後、canonical semanticsをcanonical bytes／Root identityから分離する日英design hypothesisとE25–E30 PLANをfixtureなしで作成した。

```text
source.sql: absent
manifest.tsv: absent
evaluate-*.sql: absent
expected-*.tsv: absent
self-test: absent
```

次はdraft commitをfresh Opus processがread-only reviewする。

## 2026-07-16T16:15:00+09:00 — Independent plan review

Fresh Opus 4.8 high-effort processがcommit `3cb35f5a`をfixture前にcritical reviewし、797-line reviewを専用CS-MD fileへ保存した。

```text
81b5ae5c Record independent E25-E30 plan review
verdict: VALID AFTER CHANGES
blocking: F-E25a, F-E26a, F-E28a, F-E29a, F-E29b
```

中心findingはgeneric bare `member_key`の未定義、merge parent欠落、E28／E19重複とre-encoding反例欠落、E29 retry signature矛盾、fixture-declared winnerだった。required／optional findingsを全て採用する。

## 2026-07-16T16:45:00+09:00 — Revision 1 authored

PLANを削除編集せずRevision 1でsupersedeした。typed Root inventory、diamond merge DAG、E27二negative axes、exact representation／semantic projection E28、two-variant exact E29 traces、E30 required 3／present 2／missing 1、layer tags、method classes、static-harness disclaimer、independent recount、Selection Exclusion scopeを固定した。

Spanner mappingはexperiment外のunverified design noteへ移した。fixture、Acceptance、expected、manifest、evaluator、self-testは依然存在しない。次は同じreviewerのnarrow re-evaluationである。

## References

- [Plan](PLAN-E25-E30.md)
- [Repository Kernel design](../docs/repository-kernel-and-backend-contract.ja.md)
- [Independent Plan Review](reviews/e25-e30-plan-review.md)

## 2026-07-16T23:40:36+09:00 — Acceptance and RED oracle authored

Revised PLANとaccepted review findingsからAcceptance Contractを先に固定し、そのfixture constraintsから24 expected TSV filesを手で導出した。SQL source、manifest、evaluator、negative scripts、self-testはまだ存在しないため、これはGREENではなくRED前のoracle固定である。

```text
expected files: 24
E25/E26/E27/E28/E29/E30: 4/5/3/4/4/4
planned negative identities: 11
planned main additions: 24
planned main total: 178
source.sql: absent
manifest.tsv: absent
evaluate-*.sql: absent
self-test: absent
```

E26 fullとdeltaはAcceptanceのdiamond DAG記述から独立導出するreview gateを置いた。E28 `object-a2`は別`[RK] Object`、E29は静的な二trace分類、E30 inventoryは三members全件を明記した。次はfresh independent reviewでexpectedをfixture textから再導出し、循環性とcountsを検査する。

## 2026-07-16T23:55:00+09:00 — Acceptance review changes required and Correction 1

Fresh Opus reviewは24 TSVの本文とのbyte一致、24／178 arithmetic、実装物不在を確認した一方、marker `ACCEPTANCE_EXPECTED_REVIEW_CHANGES_REQUIRED_E25_E30`を返した。F-A1／F-A2はE27 difference 1とE28 semantic difference 1を導くfact sets／measureが未固定で、fixtureをexpectedへfitできる循環性だった。F-A3／A4／A10はE29 loser facts、E29/E30 premises、E27 parent provenance不足、F-A5／A6はsort／schema不足、F-A7–A9はprefix／method classification／negative markerの鋭利化だった。

全findingをAcceptance Correction 1へ追記した。24 relation schemas、全sort keys、E27/E28 exact fact setsとsymmetric-difference measure、E27 parents、E29 complete trace/factsとresolved fact counts、E30 normalized/packed/corrupt mechanism、全negative marker templateを固定した。E29 retained-rootsだけを二列から三列へ訂正したが、file count 24とplanned total 178は不変。fixture、source、manifest、evaluator、self-testは依然未作成である。

## 2026-07-17T00:10:00+09:00 — Acceptance re-evaluation accepted

同じOpus processがcommit `e4be926e`をF-A1–F-A10ごとに再評価し、初回CHANGES REQUIREDを削除せずreview末尾へ334 linesのre-evaluationを追記した。

```text
verdict: ACCEPTANCE_EXPECTED_REVIEW_ACCEPTED_E25_E30
findings resolved: 10/10
expected files: 24
non-expected experiment files: 0
planned main additions: 24
planned main total: 178
planned negative identities: 11
CS-MD review: pending final local check
```

reviewerはE27／E28 countsをpinned fact setsから再導出し、E29 retained fact counts、E29/E30 complete premises、24 schemas／sort keys／arities、optional findingsを確認した。これによりfixture/source/manifest/evaluator/self-test authoring gateは開いたが、実験自体はまだ未実行である。

## 2026-07-17T02:25:00+09:00 — RED, GREEN, negatives, and regression

24 source/evaluator/manifest rowsをaccepted oracleに対して実装した。初回targeted runはE25–E29とE30前三relationsの23／24が一致し、E30 diagnosticだけが次のREDとなった。

```text
expected: corrupt-packed missing-member occurrence occ-b - -
actual:   corrupt-packed missing-member occurrence occ-b alice role:operator
```

missing occurrence diagnosticはopaque occurrence IDだけをdetailに置くcontractなので、evaluatorをkind-awareにし、occurrence caseのid/valueを`-/-`へ正規化した。expectedは変更していない。再実行で178／178 greenとなった。

11 broken evaluatorsを6 outer self-test scriptsへ実装し、全てvalid SQL、inner status 1、固有`output mismatch` markerで失敗した。全26 standalone self-tests、legacy 3、state 4、E19–E24 suite 6 targeted／8 negativesもgreen。実測と限界をRESULTSおよび日英design resultへ記録した。

## Correction 2 — 2026-07-17T03:00:00+09:00 — Commit granularity deviation

Final review F-F1を採用する。PLAN l.92の「各EをRED、GREEN、negative、REFACTORで個別commit」は実行されず、E25–E30のsource、GREEN、negative、docsは単一commit `09457776`へまとめられた。これはE19–E24の到達可能な段階別履歴と異なる、記録contract上の逸脱である。後から履歴を書き換えて架空のRED commitsを作らない。

E25–E29は初回実行でgreen。batch唯一のREDはE30 diagnosticsで、expectedのtyped occurrence detailに対しactualが`alice/role:operator`を余分に返した。RED commitは存在しないが、kind-aware `CASE` normalizationを外すことでreviewerがbyte-identicalに再現した。run commit=`09457776`、final changes-required review commit=`29d2e543`。Exit Auditは「段階別commitが到達可能」と主張せず、この逸脱とdispositionを明記する。

F-F2に従いE29初期Currentを`e29_current` relationへ実体化し、step 1も後続stepと同じconditional comparisonで導出する。F-F3に従いE30 physical IDs／row countsはfixture constraintとして意図的にdischargeし、observable evidenceへ数えない。F-F4のtrace-independent retained-fact CROSS JOINはtrue-by-construction demonstration、F-F7のE28 bare role vocabulary inversionはaccepted oracleどおり実験内に閉じる。F-F5、F-F6、F-F8はevaluator／docs／sortを鋭利化した。

## 2026-07-17T03:20:00+09:00 — Final countersign accepted

同じOpus processがcommit `74878c8f`をF-F1–F-F8ごとに再評価し、元のCHANGES REQUIREDを保持したまま294 linesをfinal reviewへ追記した。E29 initial Current mismatch mutationでstep 1がstaleへ変わること、E30 missing-as-empty controlがmutationで非空になることを確認し、全8件resolved、marker `FINAL_COUNTERSIGN_ACCEPTED_E25_E30`となった。Exit Auditをsingle-commit deviation込みで作成する。
