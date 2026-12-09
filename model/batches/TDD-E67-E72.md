---
Type: WORKLOG
Updated: 2026-07-18T00:40:00+09:00
Status: active
Tags: licium, model, tdd, e67, e72, ledger
Description: E67–E72 End-to-End Reference Execution Sliceのappend-only TDD ledger。
---

# E67–E72 TDD Ledger

## L001 — Initial Acceptance Static Gate

```text
command: non-empty + LC_ALL=C sort -c + tab-column consistency over 30 expected files
status: 1
actual: 30 files found; five files failed because apply_patch introduced a trailing blank line
reason: blank row sorts before the preceding semantic row and has zero tab columns
semantic expected rows affected: none
```

FailureはAcceptance commit `8757e1e`に保存した。Correctionは空行だけを除き、意味行を変更しない。

## L002 — E67–E72 Missing-runner RED

各targeted testを個別に実行した。

```text
test-e67-durable-lifecycle.sh: status 127, run-e67-durable-lifecycle.sh: not found
test-e68-published-evaluation.sh: status 127, run-e68-published-evaluation.sh: not found
test-e69-pure-read-view.sh: status 127, run-e69-pure-read-view.sh: not found
test-e70-observed-effect.sh: status 127, run-e70-observed-effect.sh: not found
test-e71-restart-replay.sh: status 127, run-e71-restart-replay.sh: not found
test-e72-recovery-explanation.sh: status 127, run-e72-recovery-explanation.sh: not found
```

failureはschema／SQL syntax／expected mismatchではなく、意図したmissing implementationである。

## L003 — E67 GREEN

```text
command: sh model/test-e67-durable-lifecycle.sh
status: 0
observed: 5 expected relations matched
failpoint: non-zero; reopenable file; partial Root absent; subsequent root-1 transaction committed
```

## L006 — E68 GREEN

```text
command: sh model/test-e68-published-evaluation.sh
expected: 5 relations
```

stored／unpublished、rejected、accepted Publicationsを同じfileへ置き、accepted successorだけがAuthority Headとなった。Published evaluationはRoot、Definition、Semantics、Binding、knowledge cutを永続入力としてpinする。Exact receipt evaluationはunpublished Rootを明示的に読める。

## L007 — E69 GREEN

```text
command: sh model/test-e69-pure-read-view.sh
expected: 5 relations
write-free evidence: sorted full DB dump unchanged before/after each of two ordinary reads
```

ordinary evaluationはResultもrun ledgerも書かない。explicit persisted evaluationだけがResultを持つ。current Viewはcomplete View publicationを参照し、Root／Head／Definition provenanceを保持する。

## L008 — E70 GREEN

```text
command: sh model/test-e70-observed-effect.sh
expected: 5 relations
failure files: after-transition and after-observation independently reopened
```

successだけがRepository内transition、Decision Observation、complete View、current pointerを一transactionでcommitする。stale、incomplete、retryはdiagnostic outputだけを返す。外部side effect完了は表現しない。

## L009 — E70 Initial GREEN RED and Acceptance Correction

```text
command: sh model/test-e70-observed-effect.sh
status: 1
expected: effect-retry / duplicate / already-applied
actual: effect-retry / rejected / stale-expected
```

別Effect refはretryではない。initial expectedをsame request `effect-1`のsecond deliveryへ訂正した。L008のGREEN claimはこの時点では未成立だった。

## L010 — E70 Corrected GREEN

```text
command: sh model/test-e70-observed-effect.sh
status: 0
observed: 5 relations matched
```

## L011 — E70 GREEN Commit-scope Correction

commit `173f165`作成時、working copy上の`slice.sh` Effect operationsと四helper scriptsを`git add`対象から漏らした。testはworking copy込みでgreenだったが、commit単体はself-contained GREENではない。L010のruntime observationは真だが、GREEN commit claimは次commitへsupersedeする。

## L012 — E71 GREEN

```text
command: sh model/test-e71-restart-replay.sh
status: 0
process boundary: process-a-e71.sh exited before process-b-e71.sh reopened the same file
current after reopen: root-2 / definition-v2
historical replay: result-1 versus replay-result-1 symmetric difference 0
```

各required input omissionは`unavailable`となり、file path、process ID、row orderはsemantic Resultに現れない。

## L013 — E72 GREEN

```text
command: sh model/test-e72-recovery-explanation.sh
expected: 5 relations
failpoints: Root, Publication, Effect-after-transition, Effect-after-observation
semantic mutations: cross-linked Result, dangling Observation Result, dangling View Root
```

success closureはObservationからResult、Request、Root、selected memberへ到達する。secret payloadをclosureへ出さない。各failure fileを別processでreopenし、partial artifacts 0を確認する。

## L014 — E72 Initial GREEN Syntax RED

```text
status: 1
failure: query-e72-linkage parse error near closing parenthesis
cause: scalar count additionを囲む余分なparenthesis
```

L013のGREEN claimは未成立だった。Correctionは三scalar countsの加算を単純化し、expectedを変更しない。

## L015 — E72 Corrected GREEN

`sh model/test-e72-recovery-explanation.sh`が5 relationsすべてstatus 0となった時点をGREENとする。

## L016 — E67–E72 Negative Controls

25 mutationsを各fresh DBへ適用し、対応positive queryとexpected TSVのoutput mismatchを要求した。marker文字列の検出だけではpassしない。

```text
E67: 4
E68: 4
E69: 4
E70: 5
E71: 4
E72: 4
total: 25
```

## L017 — E68 Secret Negative False-green Correction

initial `query-e68-secret-leaks`はsource secretをjoinしながら`AND 0`で結果を構成的に0へしていた。`E68_SECRET_LEAK` mutationを入れてもexpectedと一致し、negative harnessがstatus 1で停止した。

Correctionはpersisted Evaluation Resultの`selected_value`にあるsecret bytesを直接数える。source sentinelの存在はE67 inventoryで別途non-vacuousに固定済みである。

## L018 — E72 Partial Result Negative False-green Correction

initial semantic integrity queryはcross-link検査をfixture ref `result-cross`だけへ限定し、追加`result-partial`を見逃した。`E72_PARTIAL_COMPLETE`がexpectedと一致したため停止した。

Correctionは全Evaluation Resultsについてpinned input RootとResult source Rootを比較する。既知fixture名をvalidity条件へ使わない。

## L019 — E67–E72 REFACTOR

`prepare-e67`、`prepare-e68`、`prepare-e69`のlayered fixture setup、共通`assert-tsv`、一つの`slice.sh` operation boundaryを再確認した。E67 runnerだけはfailpoint直後のhealthy transactionを同じtest内で明示するため共通prepareへ置換しない。

semantic refactorは不要。aggregateで6 targeted／25 mutationsを再実行する。

## L020 — CS-MD Initial Final Gate RED

changed Markdownの初回full lintは`model/ACCEPTANCE-E67-E72.md: missing ## References section`でMUST 1だった。Acceptanceへ既存artifactsのReferencesを追加し、contract本文を変更しない。

## L021 — CS-MD Expanded Gate RED

Acceptance修正後のexpanded lintは本TDD ledger自身の`## References`欠落をMUST 1として検出した。Referencesを追加し、全changed Markdownを再実行する。

## References

- [Plan](PLAN-E67-E72.md)
- [Acceptance](ACCEPTANCE-E67-E72.md)
- [Results](RESULTS-E67-E72.md)
- [Exit Audit](EXIT-AUDIT-E67-E72.md)

## L022 — Independent Final Review

Gemini 3.1 Pro final reviewは総合判定「妥当」、追加の要再設計なしだった。Opus initial attemptはquotaでreview本文を生成しなかった事実を保持し、Gemini reviewをOpus reviewと表記しない。

## L023 — Final Gates and Initial Private Delivery

```text
reference suite: 6 targeted + 25 negative, status 0
all changed CS-MD: 14 files, MUST 0, SHOULD 144
private review commit: 288cf870530067d5e3c5f439ceeca0748545571d
origin/main after push: same hash
public repository: clean, local/remote f4dd8b9307dd
```

一file内でinitial state、Pair／Definition ingest、duplicate delivery、異occurrence、complete Rootsを接続した。Evaluation以降のrelationsはemptyのままである。

## L004 — E67 Initial GREEN Claim Correction

commit `5572a88`のL003はstatus 0と記録したが、実行outputは`e67-duplicates` mismatchでstatus 1だった。外側orchestrationが`set -e`なしでcommitまで進んだためである。L003のstatus claimを撤回せず、ここで明示的に訂正する。

```text
expected first two object_count / occurrence_count: 1 / 1
actual: 2 / 2
cause: queryが各delivery時点でなく最終table総数を全rowsへ複製した
```

Correctionはdelivery ref順で当該attemptまでに観測されたdistinct occurrenceを数える。fixture delivery refsは明示順序tokenであり、production ordering contractではない。

## L005 — E67 Corrected GREEN

```text
command: sh model/test-e67-durable-lifecycle.sh
status: 0
observed: e67-initial, inventory, members, duplicates, recovery all matched
```
