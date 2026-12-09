---
Type: RESULTS
Updated: 2026-07-16T07:47:00+09:00
Status: archived
Tags: licium, model, experiments, tdd, sqlite, shadow-read, state-root, publication
Description: E16–E18のTDD履歴、実観測、支持されるstate contract、支持されない主張を統合した結果記録。
---

# E16–E18 State Contract Results

## Verdict

事前に固定したexpected outputを変更せず、E16、E17、E18はGREENになった。E18の部分公開negative controlは固有のoutput mismatchをstatus 1で検出した。

このbatchが支持する最小contractは次である。

```text
write:
    complete stateを構成してからrootをcurrentとしてatomicにpublishする

read:
    一つのpublished stateへbindし、同じlogical read中にstateを混ぜない

selection:
    current、exact root、write receiptをopaque root handleへ解決する
```

これはSQLite WAL reference implementation上の観測であり、distributed atomic commit、lock-free progress、root encoding、retentionを証明しない。

## TDD Evidence

TDD cycleはsquashせず個別commitとして保存した。

```text
115e7dda Define E16-E18 TDD acceptance contract
7bac6f1f RED E16 shadow read requires a runner
3799d43e GREEN E16 bind reads to one SQLite snapshot
7e5ffe33 REFACTOR share TDD output assertion
f57ca860 RED E17 opaque root selection requires a runner
0e1476d4 GREEN E17 resolve selectors through opaque root handles
134e74d7 REFACTOR separate E17 fixture from selector evaluation
89ab75b4 RED E18 atomic publication requires a runner
3b080d2e GREEN E18 publish complete state atomically
9098a89d TEST E18 detect partial publication counterexample
80859394 REFACTOR compose state contract test suite
```

E16の最初のGREEN実装はSQLite `.shell` markerをnamed pipeへ送れず停止した。この失敗、partial output、原因、修正方法も[TDD Ledger](TDD-E16-E18.md)と[worklog](worklogs/e16-shadow-read.md)に残した。

## E16: Shadow-read Snapshot Consistency

Actual:

```text
reader-before\tr0\tx\told
reader-after\tr0\tx\told
new-reader\tr1\tx\tnew
```

同一reader transactionはr0を最初に読んだ後、別connectionがr1をcommitしてもr0へbindした。commit後に始めたreaderはr1を読んだ。

Supported: 一logical read中にCommitted Stateを混ぜないcontractを、SQLite WAL snapshotへ写像できる。

Unsupported: stale-read時間、freshness SLO、全backendのMVCC挙動、formal lock-free property。

## E17: Opaque Root Handle

Actual:

```text
current-available\tr1\tx\tnew
exact\tr0\tx\told
receipt\tr1\tx\tnew
```

current、explicit root、commit receiptの三selectorを、同じopaque `root_handle` interfaceへ解決できた。

Supported: selector semanticsとrootの物理encodingを分離できる。

Unsupported: text、integer、hash、timestamp、manifest、MVCC tokenのいずれかの採用。handle単独によるhistoryまたはexact-byte retention。

## E18: Atomic Publication

Actual:

```text
during-build\tr0\tassociation\told-value
during-build\tr0\trelation\told-target
after-publish\tr1\tassociation\tnew-value
after-publish\tr1\trelation\tnew-target
```

writerがr1のassociationだけをuncommitted transactionへstageした時点で、別readerはpublished r0の二componentを読んだ。relationをstageしcurrentをr1へ更新して同じtransactionをcommitした後、readerはr1の二componentを読んだ。

Broken publisherがassociationだけをcommitしてcurrentをr1へ進めると、harnessは次を検出した。

```text
not ok e18-negative-partial-publication (output mismatch)
inner status=1
```

Supported: state constructionとroot publicationを同じSQLite transactionへ置くことで、fixtureのpartial stateを非公開にできる。

Unsupported: distributed transaction、multi-writer conflict、Spanner schema、production manifest、reader-safe collection。

## Regression Snapshot

2026-07-16T07:46:41+09:00以降に次を同時実行し、すべてstatus 0だった。

```text
E1–E15:             132 evaluations passed
legacy:               3 cases passed
existing self-tests: 13 passed
E16–E18 suite:         3 positive + 1 negative-control check passed
```

## Design Consequence

E16–E18により、E1–E15後に議論していたCommitted Stateの境界を、物理root形式を決めずに実行可能なcontractとして表せた。

```text
Immutable or otherwise stable state contents
    + opaque handle
    + atomic publication of current
    + read binding to one published handle
```

`immutable`はこのfixtureの論理的な扱いを説明する語であり、content addressingや永久保存を採用する語ではない。retention、conflict、collection、backup/auditは引き続き別の未決事項である。

## References

- [Plan](PLAN-E16-E18.md)
- [Acceptance Contract](ACCEPTANCE-E16-E18.md)
- [TDD Ledger](TDD-E16-E18.md)
- [E16 Worklog](worklogs/e16-shadow-read.md)
- [E17 Worklog](worklogs/e17-opaque-root-handle.md)
- [E18 Worklog](worklogs/e18-atomic-publication.md)
