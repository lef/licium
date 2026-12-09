---
Type: WORKLOG
Updated: 2026-07-16T07:50:00+09:00
Status: archived
Tags: licium, model, experiment, exit-gate, audit, tdd, e16, e17, e18
Description: PLAN-E16-E18とACCEPTANCE-E16-E18をTDD履歴、実行結果、negative control、全回帰、静的検査へ対応づけた完了監査。
---

# E16–E18 Exit Audit

## Recording Rule

この監査は2026-07-16T07:50:00+09:00時点のappend-only completion snapshotである。誤りは既存本文を消さず、timestamp付きCorrectionとして末尾へ追加する。

## Scope and Verdict

[Plan](PLAN-E16-E18.md)と[Acceptance Contract](ACCEPTANCE-E16-E18.md)が固定したE16 shadow read、E17 opaque root handle、E18 atomic publicationを、SQLite/POSIXによる捨てられるreference implementationとして検証した。

Verdict: accepted within the stated boundary。

受け入れるのは「readは一つのpublished stateへbindし、writeはcomplete stateをatomicにpublishし、selectorはopaque handleを介せる」という候補contractである。root encoding、retention、conflict、distributed transaction、lock-free progress、product architectureは受け入れない。

## Environment

```text
SQLite 3.46.1
sqlite source id c9c2ab54ba1f5f46360f1b4f35d849cd3f080e6fc2b6c60e91b16c63f69aalt1
LC_ALL=C
tools: sqlite3, POSIX sh, POSIX utilities, mkfifo
```

Runtime databaseとFIFOはtemporary directoryだけに作成し、repository artifactとして残していない。

## TDD History Gate

Contract、各RED、各GREEN、各REFACTORはsquashせず到達可能である。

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
44a654d0 Document E16-E18 state contract results
```

各REDはpre-authored expected TSVとtestだけを持ち、runner missing、inner status 2、outer status 1で失敗した。GREENでexpected TSVを変更していない。

E16の最初のGREEN同期方式が停止した事実も[TDD Ledger](TDD-E16-E18.md)へ残した。失敗を削除して成功履歴へ畳み込んでいない。

## Targeted Results

```text
$ sh model/run-state-contract-tests.sh
ok e16-shadow-read
ok e17-opaque-root-handle
ok e18-atomic-publication
ok e18-atomic-publication-self-test
4 state contract checks passed
```

E16 actual:

```text
reader-before\tr0\tx\told
reader-after\tr0\tx\told
new-reader\tr1\tx\tnew
```

E17 actual:

```text
current-available\tr1\tx\tnew
exact\tr0\tx\told
receipt\tr1\tx\tnew
```

E18 actual:

```text
during-build\tr0\tassociation\told-value
during-build\tr0\trelation\told-target
after-publish\tr1\tassociation\tnew-value
after-publish\tr1\trelation\tnew-target
```

## Negative-control Gate

Broken E18はr1 associationだけをcommitしてcurrentをr1へ進める。shared assertionはcorrect expected TSVとの差を検出した。

```text
not ok e18-negative-partial-publication (output mismatch)
inner status=1
ok e18-atomic-publication-self-test
```

SQL error、missing runner、任意non-zeroではなく、意図したoutput mismatchと固定markerの論理積でouter self-testがgreenになる。

## Regression Gate

2026-07-16T07:46:41+09:00以降の同時実行はすべてstatus 0だった。

```text
sh model/run-experiments.sh         -> 132 evaluations passed
sh model/verify.sh                  -> 3 cases passed
existing negative self-test scripts -> 13 passed
sh model/run-state-contract-tests.sh -> 4 checks passed
```

既存self-test 13本はE18 self-testを含めないpre-batch集合として明示的に列挙し、count 13を再確認した。

## Static and Documentation Gate

2026-07-16T07:49:30+09:00の再実行結果:

```text
CS-MD: 10 relevant files, 0 MUST errors, 38 SHOULD warnings
git diff --check c725731d3e73 <working result>: status 0
all E16–E18 shell files: sh -n status 0
semantic rowid in E16–E18 executable files: absent
Python/Perl/Ruby/Node/Rust execution: absent
existing self-test recount: 13
```

CS-MD SHOULD warningsはrepositoryの既存方針と同じmovable relative linksだけである。最初のstatic runはRESULTSの非標準statusもSHOULDとして報告したため、supported `archived`へ訂正して再実行した。

Exit Auditとcompletion snapshotを含むexpanded final passは14 files、0 MUST errors、95 SHOULD warningsでstatus 0だった。warning増加は検査対象へ既存のdesign indexとmodel READMEを加えたためで、すべて同じmovable-link preferenceである。

最初に`jj diff --check`を試したが、jjにそのoptionはなくstatus 2だった。これはrepository inspection failureとして台帳に保存し、Gitの正しいrange checkへ置き換えた。最初のGit checkが検出したPLAN/AcceptanceのEOF extra blank lineもformat-onlyで除去した。

## Gate-by-gate Judgment

1. E16: satisfied。SQLite WAL readerは最初のreadでr0へbindし、writer commit後も同じtransactionではr0、新readerではr1を返した。
2. E17: satisfied。current、exact、receiptは同じopaque handle interfaceで異なるstateを選んだ。encodingは未決定のままである。
3. E18: satisfied。build中readerは完全r0、commit後readerは完全r1を返した。
4. E18 sensitivity: satisfied。partial publicationは固有mismatchとinner status 1を生じた。
5. Boundary: satisfied。SQLite observationをbackend-neutral proofと呼ばず、timing、rowid、thread、network、queue、Spanner simulationを判定に使っていない。
6. Regression: satisfied。132、3、既存13、新4の全checkがgreenである。
7. Documentation: satisfied。actual、supported、unsupported、失敗、correction、follow-upをGit管理下の日英文書とworklogへ保存した。
8. History: satisfied。contract、各RED/GREEN/REFACTOR、negative test、results、final auditが個別commit系列にある。

## Accepted Design Consequence

```text
Committed State contents
    -> opaque State Root handle
    -> atomic current publication
    -> one-root read binding
```

State contentsを論理的にstableとして扱うことは、永久保存やcontent addressingを意味しない。Exact handleが解決可能かはretention policyに依存する。multi-writer conflict、retention witness、reader-safe collection、backup/audit preservationは次の独立した設計問題である。

Risk-based authenticationとLLMの関係は別の後続議論として記録したが、このbatchのacceptance scopeへ混ぜていない。

## References

- [Results](RESULTS-E16-E18.md)
- [Completion Snapshot](worklogs/e16-e18-completion.md)
- [TDD Ledger](TDD-E16-E18.md)
- [Japanese Design Summary](../docs/state-contract-experiments-e16-e18.ja.md)
- [English Design Summary](../docs/state-contract-experiments-e16-e18.en.md)
