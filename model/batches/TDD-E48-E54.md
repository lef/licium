---
Type: WORKLOG
Updated: 2026-07-17T17:13:00+09:00
Status: active
Tags: licium, model, tdd, e48, e49, e50, e51, e52, e53, e54
Description: E48–E54をAcceptance固定後にRED、GREEN、negative control、REFACTORで進めるappend-only TDD ledger。
---

# E48–E54 TDD Ledger

## Rules

- initial Acceptanceと43 expected relationsはfixture前commit `b7ee8e66`にある。
- self-review Correction後のauthoritative contractはcommit `e9460739`、44 relations、26 negativesである。
- expectedをactualへ合わせない。変更が必要なら旧値、理由、影響をAcceptance Correctionへappendする。
- 各EのRED、GREEN、negative control、REFACTORをsquashしない。
- SQL error、missing expected、missing sourceをnegative successにしない。
- SQLite、POSIX sh、sed、awk、標準POSIX utilitiesだけを使う。
- Rust、public repository、外部LLM、real network／thread／cryptographyを使わない。

## E48 RED

Prediction:

```text
command: sh model/test-e48-identity-definition.sh
status:  1
stderr:  not ok e48-identity-definition: implementation missing
```

ActualはREDを実行後にappendする。

Actual:

```text
status: 1
stderr: not ok e48-identity-definition: implementation missing
```

Failureは予測したrunner不在であり、SQL errorまたはexpected欠損ではない。E48 RED accepted。

## E48 GREEN Attempt 1

```text
e48-definition-capacity: passed
e48-selected-values: passed
e48-selected-relations: output mismatch
missing actual row: human-d2 person-a employee-of company-a 1
```

sourceへ`human-d2` evaluation caseがなかった。同時にAcceptance Correction 1が「全logical casesをleak scanする」と要求したのに、`expected-secret-leak-count.tsv`にも`human-d2`がなかった。sourceだけを追加するとleak gateが不完全なままGREENになるため、Acceptance内部矛盾としてCorrection 2へ記録した。

## E48 GREEN

Acceptance Correction 2 commit=`d5f8b683`をsource実装より先に固定した。neutral Pair／Relation／ObjectField、Root membership、explicit evaluation casesから六relationsを生成した。

```text
ok e48-definition-capacity
ok e48-selected-values
ok e48-selected-relations
ok e48-definition-diagnostics
ok e48-definition-revision-comparison
ok e48-secret-leak-count
6 relations passed
```

Definition-specific source table、ambient latest ordering、source `selected`／`allowed` statusは使っていない。E48 GREEN accepted。negative controlsは次commitで追加する。

## E48 Negative Controls

```text
ok E48_VALUES_ONLY_RELATION_FALSE_GREEN
ok E48_AMBIENT_LATEST_DEFINITION
ok E48_UNSELECTED_SECRET_LEAK
3 e48 negative identities passed
```

三mutantsはreal sourceとauthoritative expectedを使用し、SQL status 0の後にoutput mismatch status 1となった。values-onlyはrelationsを失い、ambient latestはexplicit requestまで置換し、secret mutantは実在する禁止Valueをleak countへ出した。E48 negatives accepted。

## E48 REFACTOR

E48 positive／negativeを一commandで実行する`run-identity-evaluation-tests.sh`を追加した。source、evaluators、expected、observable rowsは変更していない。

```text
1 identity-evaluation targeted test and 3 negative identities passed
```

## E49 RED

Prediction:

```text
command: sh model/test-e49-context-separation.sh
status: 1
stderr: not ok e49-context-separation: implementation missing
```

Actual matched prediction。runner不在によるstatus 1であり、E49 RED accepted。

## E49 GREEN

required bindingsのcountとexact match countからvalid casesを導出し、case label、tenant、Authority Domainをselection predicateに使わなかった。

```text
ok e49-context-bindings
ok e49-context-selected-values
ok e49-context-selected-relations
ok e49-context-diagnostics
ok e49-context-candidate-comparison
ok e49-context-secret-leak-count
6 relations passed
```

E49 GREEN accepted。

## E49 Negative Controls

```text
ok E49_CONTEXT_EQUALS_TENANT
ok E49_CONTEXT_VISIBILITY_ONLY
ok E49_CONTEXT_DIAGNOSTIC_SECRET
3 e49 negative identities passed
```

tenant candidateの能力誇張、all-relations union、diagnostic secret leakをreal expected mismatchで検出した。

## E49 REFACTOR

専用suiteへE49 positive／negativeを追加し、2 targeted／6 negativesを再実行した。semantic outputsは不変。

## E50 RED

Prediction: `sh model/test-e50-delegation-agency.sh`はstatus 1、`not ok e50-delegation-agency: implementation missing`。

Actual matched prediction。E50 RED accepted。

## E50 GREEN Attempt 1

delegation facts通過後、evaluation inputsのaccountant rowだけ`scope, authority_ref`が逆順だった。Acceptance Correction 3としてexpected一rowをdeclared schemaへ訂正し、実装より先のcommitへ分離する。

## E50 GREEN

Correction commit=`6328356c`後、neutral ObjectFieldからDelegation factsをdecodeし、fixed observation、Attestation、retraction、valid-until、scope、audienceからstatusを導出した。

```text
ok e50-delegation-facts
ok e50-delegation-evaluation-inputs
ok e50-context-satisfied-authority-relations
ok e50-rejected-delegations
ok e50-delegation-lineage
ok e50-materialization-loss
6 relations passed
```

sourceに`is_valid`またはeffective permissionはない。E50 GREEN accepted。

## E50 Negative Controls

```text
ok E50_UNLIMITED_ACTS_FOR
ok E50_EXPIRED_DELEGATION_ACCEPTED
ok E50_RETRACTED_DELEGATION_ACCEPTED
ok E50_DELEGATION_EVIDENCE_IGNORED
4 e50 negative identities passed
```

四mutantsはinner SQL status 0、output mismatch status 1、固有markerを満たした。

## E50 REFACTOR

専用suiteへE50を追加し、3 targeted／10 negativesを再実行した。

## E51 RED

`test-e51-multi-head-identity.sh`はrunner不在markerとstatus 1。E51 RED accepted。

## E51 GREEN

HeadSet、per-Root results、typed conflict、explicit projection、secret count、supplied merge Rootの六relationsがpassed。M3／M4／M5を並置しwinnerは選んでいない。

## E51 Negative Controls

四markers `E51_ARBITRARY_HEAD_WINNER`、`E51_UNCONDITIONAL_HEAD_UNION`、`E51_CROSS_AUTHORITY_HEADSET`、`E51_CONFLICT_AS_COMPLETE`をinner mismatch status 1で検出した。

## E51 REFACTOR

suiteへ登録し4 targeted／14 negativesを再実行した。

## E52 RED

Correction 4=`901125dd`後、runner不在marker／status 1を確認。E52 RED accepted。

## E52 GREEN

purpose、audience、acting roleのconjunctionからmatrix、included／rejected relations、missing diagnostics、九case leak countsを導出し五relations passed。final permit／denyは出力しない。

## E52 Negative Controls

`E52_CONTEXT_NOT_AUTHORITY_BOUND`、`E52_MISSING_CONTEXT_WILDCARD`、`E52_CONTEXT_CONJUNCTION_DROPPED`をoutput mismatchで検出した。

## E52 REFACTOR

suiteへ登録し5 targeted／17 negativesを再実行した。

## E53 RED

runner不在marker／status 1を確認。E53 RED accepted。

## E53 GREEN

七relations passed。R0–R7 matrixはsource、Definition、Context、Trust、time、evaluation semanticsを別軸にし、Local／Peer semantic symmetric differenceは0。PublicationObservationはoptional diagnosisのまま。

## E53 Negative Controls

source、Definition、Trust、evaluation time、evaluation profileの五omission mutantsを固有output mismatchで検出した。

## E53 REFACTOR

suiteへ登録し6 targeted／22 negativesを再実行した。

## E54 RED

runner不在marker／status 1を確認。E54 RED accepted。

## E54 GREEN

candidate capacity、九status、source evidence、全evaluation inputs、conflict、field justification、secret counts、case field presenceの八relations passed。I6を全case常時materializationとは解釈しない。

## E54 Negative Controls

empty/failure、conflict/success、source-only replay、envelope secret leakの四collapseを固有mismatchで検出した。

## E54 REFACTOR

suiteへ登録しAcceptanceの逐語final line `7 identity-evaluation targeted tests and 26 negative identities passed`を得た。

## Batch Self-audit REFACTOR 1

初回suiteはE52 source secret不在とE54 constant-zero leak queryでもGREENになった。Acceptance non-vacuity gateを満たすため、五leak-bearing experimentsへsource sentinel count assertionを追加し、E52へ実sentinels、E52／E54へactual output-value scanを追加した。expected rowsは変更していない。

## Batch Self-audit REFACTOR 2

E50 expired／retracted／evidence mutantsがexpected-like literal base rowsを持っていたため、neutral sourceのObjectFieldとevaluation casesからpositive rows／invalid injected rowsを導出する形へ変更した。negative markersとexpectedは不変。

## Timestamp Correction

E53／E54 worklog frontmatterを作成時にそれぞれ17:55／18:00と未来時刻へ丸めていた。実clock 17:53:33以前の作業なので両方を17:53:00へ訂正した。semantic evidence、commit order、resultは変更しない。

## References

- [Plan](PLAN-E48-E54.md)
- [Acceptance](ACCEPTANCE-E48-E54.md)
- [Results](RESULTS-E48-E54.md)
- [Exit Audit](EXIT-AUDIT-E48-E54.md)
