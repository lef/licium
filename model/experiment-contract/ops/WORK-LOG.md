---
Type: LOG
Updated: 2026-09-13T00:47:00+09:00
Status: active
Tags: licium, experiment-contract, evidence, continuity
Description: 実験契約作業の追加のみの判断・checkpoint記録。訂正も新しい項目として残す。
---

# Experiment-contract work log

## Current routing — 2026-09-13

The current task is [conformance-pilot](../../conformance-pilot/PLAN.md).
The entries below retain the earlier shell-infrastructure planning chronology.
The final entry explains the subsequent pause and change of investment.

各項目は日時、packet、入力checkpoint、担当/許可path、実施内容、evidence、
結果、次の一手を含める。未実施を成功欄へ書かない。誤記は削除せず訂正を追記する。
現在地の短い索引は [RESUME.md](../RESUME.md)、段階の範囲は [PLAN.md](../PLAN.md)。

## 2026-09-13 — P0 preparation

User intent: 今回の手戻りで得た「testの正しい作り方」を、小さな契約と
決定論的検査へ移す。主要programmerがLLMであることを前提に、今後のreview、
refactor、bugfixの繰返しを減らす。主担当自身のcompactionも前提に計画する。

Input checkpoint: `69a9c3c4ae0ac1e81171ed69c1971594f6d66745`。
Lunaによるread-only確認ではHEADはこのcommit、Git/jjで残存変更は
pre-existing `.codex/config.toml` のみ。内容は読んでいない。
この確認は計画編集前の状態であり、future checkpointを保証しない。

Recall: `.contextus/runtime/bin/cs-query` でS8/harness/dev-shをrecallし、
PLANのreference表にあるblobをresolveした。`continuity` tagのrecallは0件だったが、
private CS-Repoの `<private-cs-repo>:5fb8c9a` は忘却を前提にGit-backed文書へ復帰する
根拠を提供した。Domain Bindingのcontinuity未採用は変更しない。

Main reviewed S8 PLAN、現行runner/assertor、ASTRA-REVIEW、completion audit、
却下runner/observerの記録。Lunaはsource所在と機械化候補、軽量lint commandを確認。
これは独立した意味論review二名の合格を意味しない。

Decisions:

- 最初はretained-evidence auditor。実行共通化はその後にする。
- 対象の意味論的不一致と、実験証拠が無効であることを分ける。
- 却下sourceの欠陥をM01–M12として最小meta-testへ対応させる。
  一般的な誤り全てを機械検出できると主張しない。
- 旧S8の13 distinct / 39 executionと正常/fault/control観測を保持する。
- PLAN / RESUME / このlogを分離。過去の実行・会話記憶を新runの成功へ流用しない。
- task-localな連続性を整備し、Core、Contextusのprofile、publicを拡張しない。

Owned paths: `model/experiment-contract/` と `docs/DESIGN.md` の入口追記のみ。
Old S7/S8/source/expected/run、user config、public siblingは編集しない。

Execution evidence: この項目の作成時点では新たなtest実行なし。
新auditorのPASS、meta-test RED/GREEN、再開試験の成功はまだない。
CS-MD/refs/whitespace検査、review、commit/pushは別項目へ追記する。

Next: P0文書の境界・再開手順をreviewし、軽量検査とprivate checkpointを閉じる。
その後P1で最小契約と独立expectedを作る。

## 2026-09-13 00:51 JST — P0 validation boundary

The first preparation check (`ops/preparation-check-001/`) was run while the
main-owned planning snapshot was still changing. Its raw outputs are retained,
but its `git diff --check HEAD` did not cover the untracked planning files and
therefore is not final all-four-file whitespace evidence. The final snapshot
requires a new scoped check after the review edits; no test, guard, runtime,
TLC, or behavioral execution is implied.

P0 preparation and review are complete. P0 final validation and private
checkpoint remain pending until the scoped check and remote readback finish.
The next packet is P1 reuse-first contract/independent expected construction.

## 2026-09-13 00:47 JST — P0 reuse-first clarification

User question: 「その中にそういうtest frameworkはあったりしないのかな」。
新しいframeworkを作る前提に見える計画を補正する。

既存S8の `spec/retained-output_spec.sh` を実際に読んだ。ShellSpecで現在確認するのは、
case集合/件数、四つのcontrol記録、旧claim不変性の三つの集約検査。
完全relation比較や実行の組立ては別のhandwritten scriptにある。
この構成から「ShellSpecに能力がない」とは言えない。

採用済みShellSpec revisionの公式README/referenceでParameters、custom assertion、
helpersなどを確認した。まず既存framework上の契約assertion/helperとして組み、
新しいdiscovery、reporter、汎用runnerを作らない方針をPLANへ追記した。
Hypothesis stateful testing、cargo-mutantsの公式資料も系統確認のため読んだが、
今回の導入候補にはしていない。Python/Rust/tool更新は行わない。

Lunaのframework discovery返答末尾の「repo状態は変更なし、configのみ」は、
主担当が既に追加したP0文書を含めていない古い確認だった。
本項目で訂正する。Luna自身が編集していないことと、共有worktree全体が
変更されていないことは別。最終closureでは実際のstatusを再確認する。

No new behavioral execution. P1–P5は引き続き未着手。
Next: local pinned sourceの対応確認、P0文書検査、private checkpoint。

## 2026-09-13 — P0 local framework source confirmation

Lunaがlocal sourceをread-onlyで確認し、次の一致を報告した。

- `$HOME/repos/contextus-dev-sh` HEAD:
  `a49228aa3c5691299c5597eeeed1024f6c5994c8`。
- `$HOME/.local/lib/shellspec` HEAD:
  `f2d13f991885ef44e6b54e571e0842222251b111`。
- ShellSpec `lib/libexec/grammar/dsls` にParametersの各form、
  `helper/spec_helper.sh` と `helper/support/custom_matcher.sh` にhelper/matcher例、
  `lib/core/matchers/satisfy.sh` に関数statusによる判定がある。
- `lib/core/subjects/path.sh` / `lib/core/matchers/be/stat.sh` にpath種別の検査、
  `lib/libexec/optparser/parser_definition.sh` にreporter/generatorのoptionがある。
- `lib/core/subjects/stdout.sh` の通常stdout subjectはchompする。
  `entire stdout` のvariantはあるが、今回のraw file証拠は引き続き `cmp` を基準とする。

Pinned `bin/dev-sh-profile-check.sh` の責任はtool存在/revision、project内scriptの
metadata/syntax/ShellCheck、指定pathのShellSpec test存在である。
Liciumのexpected relation、claim shape、before/after不変性、resource guardまでを
このcheckerが検証すると言ってはいけない。

特にcheckerのtest探索は `tests/shellspec/*_spec.sh`、script探索は
`bin/` / `lib/` / `scripts/` であり、S8の `spec/` をそのまま置けば
新rootもprofile適合になるとは限らない。P1で既存consumer側の適用方法を照合し、
最小layoutを決める。ここでは既存profile/lockの改変や新rootのconformance宣言をしない。

Result: 「frameworkが存在しない」という前提は採用しない。
共有候補は既存engineの上のassertion/fixture/証拠保存規約である。
これでP0のlocal source照合を閉じ、P1で新しい仕組みが必要な部分だけを選ぶ。

## 2026-09-13 — P0 bounded planning review

Native Luna `s8_runner` にPLAN/RESUME/WORK-LOGとDESIGN入口のread-only reviewを依頼。
これは実装実行や独立したCore意味論reviewではなく、計画の境界確認である。
五つの指摘を受領し、主担当が以下のように扱った。

1. P0準備中という現状は整合するが、push前に完了扱いしない。RESUMEの更新と
   actual checkpoint/readbackの区別をclosure時にも維持する。
2. P3の新runをexperiment-contract adapter evidenceと命名し、過去S8 REPORT/runを
   変更・追加実行として再解釈しないことを明記した。
3. P2のcheckごとにrawからの直接照合、既存assertionへの委譲、review義務を
   分けるgateを追加。既存codeを呼んだ回数を独立性と数えない。
4. P1でlocal ShellSpecの探索/config/profile bindingとexample集合を固定する。
   skip/pending/focus/filterによる脱落をexit 0で見逃さない。
5. P4再開試験のtask/checkpoint/owner/scope/run/uncertainty/next/prohibited fieldsと
   期待decision tableを事前に固定する。もっともらしい文章だけで合格にしない。

これらは計画の補強であり、meta-testが検出した欠陥やGREENには数えない。

## 2026-09-13 — Owner-approved change of investment

The owner separated language-specific unit tests from language-neutral test
logic, questioned a shell-first framework investment, and approved the
model-based conformance direction with Astra/Sol/Luna delegation. DDD alone
does not establish model correctness. The useful next asset is a small
explicit model, its distinguishing traces and independent expected
observations, plus a reviewed implementation correspondence. ShellSpec is a
consumer of that contract, not its semantic source of truth.

This supersedes the next-P1 statements above without deleting M01–M12 or the
preparation evidence. No new shell framework, auditor or behavioral run had
been implemented under P1–P5. The first pilot reuses S4 B1/B3 and a declared
S5 input-slice projection; it does not relabel S5's 6/7 rows as S4's 14/19
Need facts. S8 stays unchanged and its restricted fragment is not promoted
to general Core semantics. Details and fresh continuation are in
[the pilot plan](../../conformance-pilot/PLAN.md).

Preparation-check-002 raw files remain retained. Their missing narrative
index and historical timing are not retroactively filled with invented
execution facts; the pilot's new scoped checks cover the actual checkpoint.

There is no active next action in this historical log. Follow
[conformance-pilot/RESUME.md](../../conformance-pilot/RESUME.md).
