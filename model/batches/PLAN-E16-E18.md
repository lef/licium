---
Type: PLAN
Updated: 2026-07-16T07:34:11+09:00
Status: active
Tags: licium, model, experiment, tdd, sqlite, snapshot, state-root, publication
Description: Committed State、shadow read、opaque root handle、atomic publicationをt-wada式RED-GREEN-REFACTORとGit履歴で検証するE16–E18計画。
---

# Cheap State Contract Experiments E16–E18

## Goal

E1–E15と[Committed State、Retention、Runtime Boundary](../docs/committed-state-retention-and-runtime-boundaries.ja.md)から得た次の仮説を、SQLiteとPOSIX shellによる捨てられるreference implementationで検証する。

> writeは完全なCommitted Stateを公開し、readは一つのCommitted Stateへbindする。rootはbackend固有表現を隠すopaque handleで足り得る。

このbatchはState Root encoding、content addressing、Spanner transaction、queue、thread、process topology、GCを採用しない。SQLiteの具体的挙動とbackend-neutralな論理contractを区別する。

## TDD Discipline

各Eをt-wada式の小さいcycleで進める。

```text
RED:
    expected behaviorをtestとして先に書く
    意図した理由で失敗することを実行して記録する
    failing testをGit commitする

GREEN:
    testを通す最小実装だけを書く
    targeted testと既存回帰を実行する
    green stateをGit commitする

REFACTOR:
    意味を変えず重複または構造を整理する
    targeted testと既存回帰がgreenのままか確認する
    refactorまたは「変更不要」の判断をGitへ記録する
```

test failure、command output、予測修正、設計判断は[TDD Ledger](TDD-E16-E18.md)と各WORKLOGへappendする。過去entryを削除または書き換えない。Git historyはRED commitを含めて保持し、squashしない。

## Tool and Publication Boundary

使用するものは`sqlite3`、POSIX `sh`、POSIX utilities、`sed`、`awk`、`mkfifo`に限定する。実並行性は複数の`sqlite3` processとFIFOで決定的に同期し、thread、Python、Perl、Rust、networkを使用しない。

- SQLite WALはreference backendの観測対象でありLicium仕様ではない。
- outputは`LC_ALL=C`と明示的`ORDER BY`で比較する。
- `rowid`、暗黙の挿入順、wall-clock timingを意味論に使わない。
- public repositoryへcopy、commit、pushしない。
- private Git historyへ全TDD stateを個別commitとして残す。

## E16: Shadow-read Snapshot Consistency

### Question

readerがtransaction開始後に一つのCommitted Stateを読んだ場合、writerが新stateをcommitしても同じreaderは旧stateへbindし、新readerだけが新stateを見るか。

### Pre-execution prediction

SQLite WAL上で次を期待する。

```text
reader-before  r0  x  old
reader-after   r0  x  old
new-reader     r1  x  new
```

readerとwriterの同期はFIFO signalで行う。sleep時間、scheduler順、query途中のcurrent再取得に依存しない。

### RED identity

`model/tdd/e16-shadow-read/test.sh`を先に作る。implementation runnerが存在しないため、testはrunner missingでnon-zeroになる。expected TSVは実行前に固定する。

### GREEN scope

WAL databaseを作り、reader transactionの最初のSELECT後にwriterをcommitし、同じreaderと新readerの結果をexpectedへ比較する最小runnerだけを実装する。

### Rejectable overclaims

- 全backendがSQLite WALと同じ内部実装を持つ。
- stale boundまたは60秒SLOが決まった。
- formal lock-free progressが証明された。

## E17: Opaque Root Handle

### Question

State Rootを特定manifest/hashへ固定せず、opaque handleだけで`CurrentAvailable`、`Exact(root)`、read-your-writes receiptを区別できるか。

### Pre-execution prediction

currentがr1へ進んだ後も、r0 handleを指定すれば旧stateを読める。

```text
current-available  r1  x  new
exact              r0  x  old
receipt            r1  x  new
```

### RED identity

testとexpectedを先にcommitし、missing runnerでnon-zeroになることを記録する。

### GREEN scope

opaque text labelをfixture handleとして使い、current selector、exact selector、commit receipt selectorを同じstate tableへ適用する最小SQLite evaluatorを作る。

### Rejectable overclaims

- text label、integer sequence、hash、timestampのいずれかをroot encodingとして採用する。
- root handleだけでhistoryまたはexact bytesが保存される。
- backend-native MVCC tokenを永続handleとして使用できると一般化する。

## E18: Atomic Publication and Mixed-state RED

### Question

新stateを構成中にcurrent pointerを公開しなければ、readerは旧完全stateまたは新完全stateだけを観測し、mixed/partial stateを観測しないか。

### Pre-execution prediction

writerがr1のassociationをstageし、relationをまだstageしていないtransaction中でも、別readerはr0を読む。commit後のreaderはr1の完全な二componentを読む。

```text
during-build  r0  association  old-value
during-build  r0  relation     old-target
after-publish r1  association  new-value
after-publish r1  relation     new-target
```

### RED identity

testとexpectedを先にcommitし、missing runnerでnon-zeroになる。GREEN後のharness sensitivityとして、broken publisherがassociationだけをcommitしてcurrentをr1へ進めるnegative controlを追加し、`relation`欠落を固定markerで検出する。

### GREEN scope

SQLite WALでwriter transactionをFIFO停止し、transaction中のreaderとcommit後のreaderを比較する。writerは全componentをstageした後にcurrentを更新してcommitする。

### Rejectable overclaims

- general distributed atomic commitが証明された。
- Spanner schemaまたはtransaction boundaryを採用した。
- State Rootの物理manifest形式が決まった。

## Regression and Completion

各GREEN/REFACTOR時にtargeted testを実行する。batch終端では次を要求する。

```text
E16 targeted test: green
E17 targeted test: green
E18 targeted test: green
E18 broken publication negative control: inner mismatch + fixed marker
E1–E15 main runner: 132 retained
legacy verify: 3 retained
existing 13 self-tests: retained
CS-MD: 0 MUST errors
git diff --check: clean
```

Git auditはPLAN/Acceptance commit、各RED/GREEN/REFACTOR commit、final audit commitが親子関係を保ち、squashされていないことを検証する。

## References

- [E1–E15 Consolidated Results](../docs/semantic-experiments-e1-e15.ja.md)
- [Committed State、Retention、Runtime Boundary](../docs/committed-state-retention-and-runtime-boundaries.ja.md)
- [E10–E15 Exit Audit](EXIT-AUDIT-E10-E15.md)
