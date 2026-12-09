---
Type: HANDOFF
Updated: 2026-09-13T00:51:54+09:00
Status: draft
Tags: licium, experiment-contract, continuity, resume
Description: 会話履歴を前提にしない実験契約作業の再開入口。記載済み状態もrepoと実行証拠で再確認する。
---

# Resume: experiment-contract

## Current override — 2026-09-13

This draft was paused after the owner questioned shell-specific investment.
P1–P5 below are **not authorized next actions**. Continue at
[conformance-pilot/RESUME.md](../conformance-pilot/RESUME.md).
The old next-action statements remain as history, not a competing task queue.
No auditor, S8 rerun or framework implementation followed this draft.

このファイルは小さな現在地の索引。会話要約も、このファイルの `complete` も、
それだけでは実験成功や現在の実行状態の証拠ではない。
このファイルは更新してよいが、旧版はGit/jjに残し、理由は作業記録へ追記する。

## 最初に読む

1. root `AGENTS.md`、README、docs/DESIGN、active Domain Bindingの作業境界。
2. [PLAN.md](PLAN.md): 目的、M01–M12、段階、資源、保存境界。
3. [WORK-LOG.md](ops/WORK-LOG.md): 最新のcheckpoint、訂正、未完了packet。
4. 作業対象packetのcontract/expected/sourceと、そこから指されたraw evidence。

過去の議論の追加recallは `.contextus/runtime/bin/cs-query` から始める。
指定blobをresolveしてから使う。自動要約に覚えていた数字だけで進めない。

## 現在地（書込み時点）

- task: `experiment-contract`。S9/Core意味論の採用作業ではない。
- 最後の既存S8完了commit: `69a9c3c4ae0ac1e81171ed69c1971594f6d66745`。
- P0 preparation/review done; final validation/private checkpoint pending. Verify via
  `git log` and remote readback; this status itself is not proof.
- P1–P5: 未着手。新auditor、meta-test、S8相当の新実行はまだ存在しない。
- 実行中test: この計画作成時点では本タスクから起動していない。
- pre-existing user変更: `.codex/config.toml`。pathだけ確認し、内容を読まない。
- 次の一手: P1で既存ShellSpec/dev-sh上のreuse-first契約とM01の独立expectedを固定する。
- 次にしてはいけないこと: P1 checkpointより先にrunner全体を書く／S8を再実行する。

## 毎回の再開確認

Lunaにread-onlyの確認を委譲してよい。以下が食い違えば事実を作業記録へ追記し、
まず食い違いを解消する。ファイルの新しさだけで正本を選ばない。

1. cwd、Git/jj HEAD/status、対象fileのdiffを確認する。無関係な変更は保持する。
2. `git log -- model/experiment-contract docs/DESIGN.md` とWORK-LOGを照合する。
   checkpointに記載したsource/expectedのcommit/blobと現在のbytesを照合する。
3. 未完了packetのownerと許可pathを確認。CLI/pane/process IDは再利用され得るため、
   IDだけで再接続・終了しない。task/run ID、command、cwd、開始時刻なども確認する。
4. 既存Luna/agentへの作業が継続中なら重複委譲・同じpathへの書込みをしない。
   herdrなら現在の環境とagent状態を確認し、完了通知を使う。
5. source/expected checkpoint、run manifest、完了status、raw capture、
   auditor/guard結果の対応を確認する。terminalに `PASS` があっても代用不可。
6. pushが未完了/不確かなら、remoteがprivate `lef/licium-private` であることと
   local/remote mainをreadbackして確認。publicやforce-pushへ切り替えない。

## 中断されたrun

実行開始前にtask内のrun recordを用意し、run ID、source/expected checkpoint、
command、owner、資源上限、fresh出力先、完了判定方法を保存する。
生成される出力directoryそのものは、adapterが要求するfresh条件を壊さない。
runの事前記録と、その実行結果の出力先は分ける。

- 実行継続を確認できる: 新規実行せず、そのrunの通知/完了を追う。
- 実行終了と完全evidenceを確認できる: auditorで確認して結果を追記する。
- 未完了/中断/所在不明: partial bytesを保持し `incomplete` / `unknown` と記録。
  killと再実行を推測で行わない。必要ならowner確認で止める。

fresh runを始めるのは、旧runの状態と保護対象の不変性を確認し、
再実行理由・新run ID・範囲を記録した後。同じdirectoryへ継ぎ足して
成功runに見せない。コンパクション自体はretry許可ではない。

## 各packetの終了時

raw証拠、変更source、却下稿、判断理由を保存し、Lunaから短いhandoffを受ける。
reviewを経てscoped commit。WORK-LOGへ結果と次の一手を追記し、この索引を更新する。
契約/expected変更なら次packetを開始する前にcheckpointする。
private push/readbackまで実施する。最後のcommit自身のhashを自身へ埋めようとして
追加commitを繰り返さない。commit履歴とremote readbackがその確認経路になる。

compactionのタイミングを検知できることを前提にしない。
「忘れそうになったらまとめる」ではなく、実装前・実行前・packet終了時に必ず残す。
