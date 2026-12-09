---
Type: WORKLOG
Updated: 2026-08-08T00:00+09:00
Status: active
Tags: licium, experiment, conflict, convergence, tdd
Description: E74–E80のrequirements-first REDからGREENまでを追加的に保持するledger。
---

# E74–E80 TDD Ledger

## L001 — Requirements-first RED

Plan、Acceptance、39 expected relationsを実装sourceより先に固定した。

この時点で次は存在しない。

```text
model/six-peer-conflict/bin/
model/six-peer-conflict/backends/
model/six-peer-conflict/tests/
model/six-peer-conflict/verify.sh
```

したがってdev-sh project gate、E74–E80 positive relations、16 negative identities、
fresh-run determinismは全てREDである。既存E1–E73RまたはProtocol Integration Proofの
failureを意味しない。

後続のRED／GREEN／finding／Correctionは本ledgerへ追加し、L001を削除しない。

## L002 — Runner-absent RED Observed

Requirements treeでcanonical runnerを実行し、実装前failureを観測した。

```text
command: sh model/six-peer-conflict/verify.sh
status:  2
stdout:  0 bytes
stderr:  cannot open model/six-peer-conflict/verify.sh: No such file
```

expected TSVだけではGREENを生成できない。

## L003 — Command-contract ShellSpec RED

backend、scenario、profile commandのSPECと六ShellSpec examplesをsourceより先に
追加した。`shellspec --shell yash`は全六examplesをmissing commandで失敗した。

```text
examples: 6
failures: 6
status:   101
missing:  backend.sh, scenario.sh, profile-check.sh
```

SQLite／flat-fileの両parametersが同じREDを持ち、片方のbackendだけを先にoracleへ
できない状態を固定した。

## L004 — Backend Plumbing GREEN

同じten-column Object contractに対するSQLite／flat-file `init`、`ingest`、`export`、
`count`を実装した。ingestはexisting stateとbundleを一時領域で検査し、同じIDに
異なるrowがあればpersistent replacement前に停止する。

初回GREEN attemptはShellSpecのfile matcher syntax誤用を四件露出した。SUT expectedを
変更せず、fixture bytesをsetupで読み取るassertionへ訂正した。

```text
backend examples: 4 / 4 GREEN
sqlite exact replay: idempotent
flat-file exact replay: idempotent
collision bundles: both rejected before fact-new persistence
```

## L005 — Delivery, Evaluation, and Scenario GREEN

deterministic file scheduler、explicit-pin evaluator、六peer scenarioを追加した。
SQLite三stateとflat-file三stateは同じten-column Object contractを通して、全39
expected relationsと二fresh runsでbyte一致した。六ShellSpec examplesはyash、dash、
busybox shの全てでGREENとなった。

実装中、dynamic fixture生成で文字列`\t`をtab byteとして扱ってしまう二件を
ten-column検査が拒否した。expected TSVは変えず、実際のtabを生成するようsourceを
訂正した。

## L006 — Incomplete-Root False GREEN and Correction

最初のnegative runでは、incomplete Rootに対する`awk` validatorがstatus 2を返しても、
後続`sort`がstatus 0を返す`awk | sort` pipelineにより偽GREENとなった。POSIX shellは
pipeline末尾のstatusを返し、profileは`pipefail`を禁止している。

evaluatorを、validator outputを一時fileへmaterializeし、そのstatusを確認した後だけ
sortする形へ訂正した。同じ知見を`contextus-dev-sh`へ戻し、root直下scriptもprofile
対象へ追加した。更新後のdev-shは14 examplesを三shell全てで通過した。

## L007 — Negative Controls and Aggregate GREEN

`self-test.sh`は16 required negative identitiesを全て動的に到達して拒否した。
aggregate gateはprofile、static analysis、三shell behavior、39 relations、16 controls、
fresh-run determinism、BC01 SQLite contract smoke、既存63 protocol suitesを一commandで
検証した。

```text
ShellSpec:            6 / 6 under yash, dash, busybox sh
positive relations:  39 / 39
negative identities: 16 / 16 rejected
fresh runs:           identical
backend smoke:        BC01_CONTRACT_VALID
protocol regression: PROTOCOL_INTEGRATION_FULL_REGRESSION_VALID 63 suites
terminal:             E74_E80_ALL_VALID
```

## References

- [Plan](PLAN-E74-E80.md)
- [Acceptance](ACCEPTANCE-E74-E80.md)
