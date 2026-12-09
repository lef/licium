---
Type: REVIEW
Updated: 2026-07-18T14:45:00+09:00
Status: changes-requested
Tags: licium, model, review, e73, spark, tdd, retention, witness
Description: Sparkが進めたE73 Retention Witness実装をTDD順序、Acceptance coverage、negative controls、claim boundary、回帰で監査する。
---

# E73 Spark Implementation Audit

## Provenance and Scope

- Subject commit: `589ef59` (`Add E73 retention witness experiment and harness fixtures`)
- Auditor: GPT-5.6 Codex
- Audit mode: read-only inspection and disposable SQLite mutation; subject filesは変更しない。
- Scope: PLAN／Acceptance／expected／fixture／evaluator／runner／TDD ledger、main experiment regression。

本reviewはE73の設計問い自体を棄却しない。commitが宣言するt-wada式TDDとAcceptance completionを満たしたかだけを判定する。

## Reproduced Results

```text
$ sh model/test-e73-retention-witness.sh
ok e73-live-objects
ok e73-prune-candidates
ok e73-reclaim-denials
ok e73-conflict-protection
ok e73-availability-by-policy
5 evaluations passed

$ sh model/run-experiments.sh
183 evaluations passed
```

positive expected relationsは再現し、既存main experiment regressionもGREENである。`DELETE`、semantic `rowid`、wall-clock functionはE73 evaluatorから検出されなかった。

このGREENは以下のfindingを解消しない。

## Findings

### F-E73-1 / high / TDD orderingがGit evidenceに存在しない

PLAN、Acceptance、TDD ledger、五expected TSV、source、evaluators、manifest、runnerはすべてcommit `589ef59`で同時に追加された。

```text
COMMIT 589ef59 Add E73 retention witness experiment and harness fixtures
A PLAN-E73.md
A ACCEPTANCE-E73.md
A TDD-E73.md
A expected-*.tsv
A source.sql
A evaluate-*.sql
A manifest.tsv
A test-e73-retention-witness.sh
```

Acceptanceはexpectedをimplementation前に固定すると宣言し、ledgerはmissing-runner RED → GREEN → negativeを要求する。しかしGit上にpre-fixture Acceptance commit、expected-only commit、missing-runner RED commit、negative commitがない。

さらにledger L005は`expected-prune-candidates.tsv`のinitial order mismatchを「corrected and rewritten」とするが、旧expected bytes、failure diff、訂正commitは保存されていない。`過去記録は削除せず追加のみ`というnoteだけでは失われたexpectedを復元できない。

Impact: expectedがevaluatorから独立に導出されたか、GREENへ合わせて書かれたかを監査できない。t-wada式TDD完了とは認定できない。

Minimal correction: 過去のREDを捏造しない。`589ef59`をexploratory combined prototypeとして記録し、E73Rまたは後続cycleでAcceptance／expectedを先にcommitしてから実在するRED→GREEN履歴を作る。

### F-E73-2 / high / 五negative identitiesが未実装

Acceptanceは次のrequired markersを固定する。

```text
witness-bypass
conflict-not-protected
inflight-unpublished
missing-reconstruction-witness
policy-window-ignored
```

E73 directoryとstandalone runnerにはmarker、mutant evaluator、negative wrapper、inner non-zero assertionが一件も存在しない。manifestの五rowsはすべてpositive evaluatorである。

Impact: positive outputを写経する、witness branchを落とす、policy boundaryを無視する等の誤実装を、各negative identityとして独立に検出した証拠がない。ledgerが要求する`negative controls pass`は未達である。

Minimal correction: Acceptanceを変更せず、各mutationがpositive expected mismatchを起こし、required marker、inner failure、outer harness successを別々に観測する五negative controlsを後続の正規TDD cycleで実装する。

### F-E73-3 / high / Source RequirementsとCompletion Conditionsがfixtureにない

Acceptance Section 3が要求する次のsource factsが存在しない。

- `R0`基底Rootと`R1`派生Rootまたは同等のancestry／transition。
- `forget` event。
- policy単位のwindow変更event。
- policy transitionのbefore／after observation。

schemaは`root`、`root_witness`、`root_object`、static `policy`、static `policy_allow`、`publication`の六tablesだけであり、event、window、transitionを表すrelationがない。

Completion Conditionの「物理削除命令自体の有無を変えてもreclaim eligibilityが同一」も比較fixtureを持たない。単にDELETEを実装しなかったことは、DELETE有無のmetamorphic equivalenceを観測したことではない。

Impact: policy window、forget transition、physical deletion independenceに関するE73 conclusionを出せない。特にE73-N5 `policy-window-ignored`は現在のsource shapeでは実装不能である。

Minimal correction: static two-policy comparisonをpolicy transitionと呼ばない。symbolic before／boundary／afterまたはexplicit policy eventをAcceptance expectedへ先に固定し、physical deletion absence/presenceはsemantic outputsが同じになる比較として別relationにする。

### F-E73-4 / high / conflict／inflight protectionが入力eventから導出されない

fixtureはpublication stateと別に、答えとなるwitnessを直接投入する。

```text
('r-conflict', 'conflict', 'active')
('r-inflight', 'inflight', 'active')
```

`evaluate-reclaim-denials.sql`は`e73_publication`を一切読まず、witness labelだけから`unresolved-conflict`／`pending-publication`を返す。

disposable mutationで次を観測した。

1. pending publicationを残して`r-inflight` witnessだけ削除すると、inflight protectionが消えた。
2. publication rowsをすべて削除してwitnessを残すと、reclaim denialsは元と同じ三rowsを返した。
3. publication stateを`resolved`へ変更しても、`evaluate-conflict-protection.sql`はfallback referenceを使って二Rootsをprotectedとして返した。

```text
publication retained, inflight witness removed:
    conflict rows only

all publication rows removed, witnesses retained:
    original conflict and inflight denial rows

publication states resolved:
    r-conflict ... conflict:r-conflict
    r-inflight ... inflight:r-inflight
```

Impact: 「unresolved conflictとin-flight publicationが保護を与える」ことではなく、「conflict／inflightと名付けたactive witnessをqueryが読み返す」ことしか示していない。source stateとderived witnessの循環的自己正当化である。

Minimal correction: publication pending／resolved、およびcontradiction unresolved／resolvedをsource factsとして固定し、protection witnessをそれらから導出する。derived witnessをfixture inputとして与える場合は、derivation equivalenceを別relationで検証する。

### F-E73-5 / medium / root policy assignmentとpolicy comparisonの意味が分離されていない

`e73_root.policy_id`は全evaluatorで未使用である。一方、prune evaluatorは全Rootsと全Policiesを`CROSS JOIN`し、availability evaluatorも全objectsと全Policiesを比較する。

これは「同じsourceを二candidate policiesで比較する」fixtureとしては有用だが、各Rootへ保存された`policy_id`に基づくretention判定ではない。

Impact: `root.policy_id`をauthoritative assignmentと読むとfalse confidenceになる。static policy comparisonとapplied policy evaluationが混同される。

Minimal correction: `root.policy_id`をfixtureから除くか、assigned-policy outputとcounterfactual-policy comparisonを別relationsにする。policy transition experimentではbefore／after assignmentを明示する。

### F-E73-6 / medium / ResultsとExit Auditが未存在

Acceptanceは実装成果を`RESULTS-E73.md`へ移行し、`EXIT-AUDIT-E73.md`でclaim boundaryを再確認することをcompletion conditionにする。両fileは存在しない。

Impact: positive GREENを、何がsupported／unsupportedかに変換する最終裁定がない。

Minimal correction: 上記high findingsを解消するまでResultsでE73 completionを宣言しない。現状を記録する場合は`exploratory positive prototype`、`Acceptance incomplete`とする。

## What Is Currently Supported

`589ef59`から支持できるのは狭い。

- static active witness rowsを持つRoots／Objectsを列挙できる。
- static candidate policy allow-listの違いを同じobjectsへ適用し、retained／restricted／orphanを比較できる。
- directly asserted conflict／inflight witnessをdenial／protection outputへ投影できる。
- physical DELETEを実行せず五positive relationsをSQLiteで再現できる。
- main experiment runnerの既存183 evaluationsを壊さない。

次はまだ支持されない。

- t-wada式TDDを完了した。
- negative identitiesを検出した。
- conflict／inflight stateからprotectionを導出した。
- forget、policy window、policy transitionを検証した。
- physical deletion有無からsemantic eligibilityが独立であると比較した。
- E73 AcceptanceまたはExit Gateを完了した。

## Spark Handoff Boundary

SparkへE73 remediationを再委譲する場合、次の境界なら有効である。

1. GPT-5.6／Opusまたはuserがrevised Acceptanceとexpected bytesを先にreview／commitする。
2. Sparkには一cycle分の許可filesとrequired markerを明示する。
3. 最初のtaskは実在するmissing-runnerまたはmissing-mutant REDだけにする。
4. Sparkはexpected、Acceptance、claim boundaryを変更しない。
5. SparkはGREEN implementationと実行ledgerだけを追加する。
6. 各cycle後にGPT-5.6がsource-independent derivation、negative mechanism、overclaimを監査する。

SparkへPLAN、Acceptance、expected、source、evaluator、Resultsを一括生成させない。

## Verdict

```text
positive-fixture execution: PASS
main experiment regression: PASS
TDD ordering evidence: FAIL
negative controls: FAIL
source requirement coverage: FAIL
derivation non-circularity: FAIL
Results／Exit Audit: MISSING
```

E73はexploratory positive prototypeとして保持できるが、Acceptance-complete experimentとしてはchanges requiredである。

FINAL_AUDIT_CHANGES_REQUIRED_E73_SPARK_IMPLEMENTATION
