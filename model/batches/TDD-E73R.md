---
Type: WORKLOG
Updated: 2026-07-26T19:20:00+09:00
Status: active
Tags: licium, model, e73r, tdd, retention, placement
Description: E73RのAcceptance-first RED、GREEN、negative、REFACTOR履歴をappend-onlyで保持する。
---

# E73R TDD Ledger

## L001 — Acceptance Freeze

E73のexploratory prototypeとchanges-requested監査を保持したまま、E73R Plan、
Acceptance、五expected relations、六negative identitiesをsource／evaluator
実装前に固定した。

この時点では`model/experiments/e73r-placement-release/`、targeted runner、
mutantsは存在しない。

## Next Required Entries

1. expected filesとtest wrapperを追加し、missing implementation REDを記録する;
2. minimal source／evaluatorで五positive relationsをGREENにする;
3. 六negative wrappersを先にREDとして追加する;
4. mutantsを追加してouter negative suiteをGREENにする;
5. static assertionとaggregate registrationをREFACTORとして追加する;
6. Results、Exit Audit、final review、private deliveryを記録する。

過去のE73 REDを捏造せず、E73Rで実際に観測したcommand、status、marker、
correctionだけを後続entryへ追記する。

## L002 — Missing Implementation RED

Acceptance freeze commit `5e19ab6c`の後、五expected TSV、manifest、targeted
wrapperだけをcommit `e2713fb2`で追加した。sourceとevaluatorは存在しない。

```text
$ sh model/test-e73r-placement-release.sh
fixture not found: .../e73r-placement-release/source.sql
status: 2
```

expected bytesをsourceまたはqueryから生成せず、実在するmissing implementation
REDを確認した。

## L003 — Minimal Positive GREEN

commit `4b42a850`でsourceと五evaluatorsだけを追加した。expected、manifest、
Acceptanceは変更していない。

```text
$ sh model/test-e73r-placement-release.sh
ok e73r-derived-protections
ok e73r-placement-decisions
ok e73r-forget-consequences
ok e73r-archive-reconstruction
ok e73r-canonical-inventory
5 evaluations passed

$ sh model/test-e73-retention-witness.sh
5 evaluations passed
```

Conflict protectionは`conflict_state = unresolved`、in-flight protectionは
`publication_state = pending`から導出し、ordinary witness inputに
`conflict`／`inflight`を置いていない。

## L004 — Missing Mutant RED

commit `52d6b7e0`で六required markers、mutant paths、対応するpositive oracleを
negative harnessへ固定した。mutant SQLはまだ存在しない。

```text
$ sh model/self-test-e73r-placement-release.sh
required file not found: .../evaluate-negative-witness-bypass.sql
negative identity failed: E73R_WITNESS_BYPASS status=2
outer status: 1
```

negative suiteがmutant不在を成功扱いしないREDを確認した。

## L005 — Negative GREEN

commit `15cfa9fc`で六mutant SQLを追加した。positive expectedは変更していない。
placement decisionを一つのViewへ抽出したが、targeted positive relationは
同じexpected bytesを維持した。

```text
$ sh model/test-e73r-placement-release.sh
5 evaluations passed

$ sh model/self-test-e73r-placement-release.sh
ok E73R_WITNESS_BYPASS
ok E73R_CONFLICT_NOT_PROTECTED
ok E73R_INFLIGHT_NOT_PROTECTED
ok E73R_FORGET_IS_DELETE
ok E73R_POLICY_WINDOW_IGNORED
ok E73R_UNVERIFIED_ARCHIVE_RELEASE
6 e73r negative identities passed
```

各mutantはinner relation mismatch status 1として検出され、outer suiteは
status 0となった。

## L006 — Tool Boundary Correction

独立監査は旧E73のallowlistをliteralに読むと、共通runnerが使う`cat`、
`dirname`、`rm`等も違反になると指摘した。Acceptance Correction 1はsemantic
SQL dependencyとshell plumbingを分離し、application language禁止を維持する。

## L007 — Source Assertion REFACTOR

commit `f06ea4b2`でquery expectedを変えず、独立source assertionを追加した。

```text
ok e73r-source-non-circularity-and-purity
188 evaluations passed
CS-MD MUST: 0
```

assertionはordinary witnessに`conflict`／`inflight`がないこと、resolved／
unresolved Conflict、pending／accepted Publication、verified／unverified
archive、forget対象canonical inventoryの非空性を検査する。またpositive
evaluatorにwrite、semantic `rowid`、wall-clock functionがないことを検査する。

## L008 — Independent Review Finding

exact review target `450b80a7`は`E73R_CHANGES_REQUIRED`となった。

- positive fixtureにreleased witness stateがない;
- declared verified flagをreconstruction availabilityと呼びすぎている;
- fresh DBごとのrunnerだけでは全評価前後のinventory不変を直接観測しない;
- static write／wall-clock scanが不完全で非portableである;
- negativesは主にimplementation mutantsではなくcounterfactual source states。

findingを採用し、Acceptance Correction 2を追加した。positive fixtureへreleased
stateを加え、portable `tolower()` scanをsource／runner／positive evaluatorsへ
適用し、一つのSQLite fileで全positive evaluators前後のinventoryを比較する。
expected 30 rowsは変更していない。

## L009 — Forget Consumption Negative RED

mutation auditはaccepted forget eventをrejectedにしてもplacement outputが同一に
なるfalse-greenを検出した。Acceptance Correction 3と
`E73R_FORGET_EVENT_IGNORED` harnessを追加し、mutant SQL不在のREDを要求する。

commit `18154d1e`後の実行は先行六identitiesを通過した後、次で停止した。

```text
required file not found: .../evaluate-negative-forget-event-ignored.sql
negative identity failed: E73R_FORGET_EVENT_IGNORED status=2
outer status: 1
```

## L010 — Forget Consumption GREEN

placementの`after` candidateをaccepted forget eventとcanonical objectのjoinから
導出した。before／boundary comparisonもaccepted `forget-root`が存在する場合
だけ生成する。eventをrejectedへ変えるcounterfactual SQLを追加した。

```text
5 evaluations passed
7 e73r negative identities passed
ok e73r-source-non-circularity-and-purity
ok e73r-same-database-inventory
```

accepted 30 rowsは変更していない。

## L011 — Wall-clock Scan and Negative Classification Correction

mutation re-reviewは`unixepoch()`と`timediff('now', ...)`がstatic wall-clock
scanを通過すること、N4がsource-state mutationではなくoutput-filter mutantで
あることを検出した。SQLite date/time function集合とliteral `'now'`をscanへ
追加し、Resultsの七negative controlsを六source-state tests＋一output-filter
mutantと訂正した。

## References

- [Plan](PLAN-E73R.md)
- [Acceptance](ACCEPTANCE-E73R.md)
- [E73 TDD Ledger](TDD-E73.md)
