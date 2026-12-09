---
Type: PLAN
Updated: 2026-12-05
Status: bounded-incomplete
Tags: licium, p4, npeer, tlc, nonvacuity
Description: E5 の 3 peer/3 slot 正常系探索と三者の成功到達例を、別々の検査として記録する。
---

# E5: 3 peer、各 1 slot の検査草案

**結果：** [600秒で未完走](run-N3-01/RESULT.ja.md)。最後の進捗は343,920 distinct、queue 32,259。正常完走を条件としたN3Witnessは起動していない。

**実行時点の更新（2026-12-05）:** 基準四対象の設定別照合、N2の68,041 distinct一致、有限添字版の四つの一致定理を[別々の証拠で確認した](../RESULT.ja.md)。N3正常系を1起動。実際の8入力をdigestと作業ツリー双方で照合し、TLCの初期状態と幅優先探索開始を確認した。起動は完走でも三者の成功到達でもない。下の「未実行」は準備時の記録。

今回の入口は `sh model/prepublic-p4-npeer/three-peer-draft/run-scoped.sh N3`。静的検査では最初、内側のshellで展開する引用符にShellCheck SC2016が出た。意図を該当箇所に明記し、外側・内側の両方を `sh -n` と ShellCheck で確認してから実行した（`97c35424`）。二回の余裕確認、cgroupの制御値の実測、1 worker、heap 512 MiB、scope 768 MiB、swap禁止。TLCには従来の600秒上限を使い、停止時に上限を拡げたり自動再実行したりしない。終了後に照合するのはツールの終了値・実際の最終出力・queue・深さであって、途中の進捗や予測値ではない。

## 入力と観測を分ける

| receiver | slot | 初期在庫 | 配送元 |
|---|---|---|---|
| A | A1 | D 側の固定在庫 | B |
| B | B1 | E 側の固定在庫 | A |
| C | C1 | D 側の固定在庫 | B |

`DeliveryPeer` は receiver から source への写像。配送辺 `B→A`、`A→B`、`B→C` はどれも在庫側が交互になり、
受信すべき remote row を配送元が最初から持つ。C は別の在庫・slot・seal を持つ観測者で、第三の Root writer ではない。
固定の二 Root・十行・pin・一 claim のまま。各 slot の順序は 1、各 owner は一度だけ登場する。

`PeerD`/`PeerE` と `SlotD1` 等は継承 module に残るが、ここでの固有名は A/B/C と A1/B1/C1 だけ。
`Case = Mode = "N"` では故障／対象／duplicate 特例の識別子は `NoRecord`。
`ReceiveNew` の `p = PeerD` 特殊窓と `QuiesceEnabled` の D 特例を選ばず、`UsedAttempt` の `ArrivalCase` も偽。
`NormalTerminalOutput` は実際の `Slots` 全体を量化する。D/E 固定の H/M witness や特殊窓をこの構成で指定しない。
H/M の再現、特殊な alias を持つ設定全般の安全性は対象外。この区別は source の読取りであって、実行済みの判定ではない。

- [N3.cfg](N3.cfg) / [P4N3](P4N3.tla): `Spec`、`NormalSafety`、独立 oracle を使う `NormalTerminalOutput` と deadlock 検査。
- [N3Witness.cfg](N3Witness.cfg) / [P4N3Witness](P4N3Witness.tla): 同じ `Spec` と同じ通常判定に、意図的に偽にした
  `NoThreeMatchingCompletions` だけを加える。`Init`・`Next`・遷移順・状態集合は絞らない。
- 観測では **相異なる 3 owner が全員**、独立 literal と一致する done/sealed の記録を持つ。C も実際に参加する。
  `P4Expected` の complete relation、stdout、空 stderr、終了値、Roots、member IDs と literal row から得る選択行を用いる。
  `ProjectConflictRows` や candidate の出力から期待値を作らない。全員分の保存済み記録を同じ到達状態で読み取るため、
  実際の評価は異なる時点でよい。非自明な一実行の存在であって、全スケジュールの成功や liveness ではない。

これは **単一履歴内**の到達例である。[独立履歴の草案](../independent-draft/README.ja.md) が比較する二つの別 instance、
異なる実行順の存在、あるいは異なる全在庫でも effective cut だけが同じ成功の存在までは検査しない。

## 実行の入場条件・停止

1. E1 の四対象の閉鎖と attribution を確認する。既定設定と別設定の receipt を混ぜて既定 4/4 再現とは呼ばない。
   次に N2 の `203441 generated / 68041 distinct / queue 0 / depth 24 / exit 0` と完了表示を精査する。
   一つでも不足、異なる数字、source/tool の出自不明なら開始しない。E5 を E1/N2 や一般定理の代替にしない。
2. 負荷を分離し、有効な host resource gate の下で安全性から一件ずつ実行する。異常終了・制限時間・安全性違反・
   deadlock では停止し、witness に進まない。安全性を尽くしたと言うのは TLC 完了表示、queue 0、終了 0 の三つが揃った時だけ。
3. witness で想定するのは `NoThreeMatchingCompletions` **だけ**の違反（終了 12）と、その trace 上の A/B/C 各 owner の output。
   想定どおりなら到達例であり、尽くした探索とは呼ばない。違反がない、別の違反、異常終了、時間切れなら区別して残す。
   結果に合わせて witness やモデルを弱めない。全実行で generated/distinct/queue/depth、終了値と未表示項目を保存する。

## 再現用 runner（未実行）

repo root から。継承する `P4InputsN`、`P4CandidateN`、`P4Expected`、`P4JudgeN` の source revision は
`4aaaeb704f3ecc225b82250f54a6cb795af7d385`、oracle はその revision の literal（元配布物の `P4Expected` と同一）。
TLC/JRE は [N2 と同じ pin](../../prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256)。
[`run-e5.sh`](run-e5.sh) は予定呼出しを固定した POSIX sh runner である。実行は未許可・未実施。
入場条件を満たし、別途実行承認がある場合に限り、repo root から `sh model/prepublic-p4-npeer/three-peer-draft/run-e5.sh N3`
を一度実行する。正常完了の終了値 0、TLC 完了表示、queue 0、depth 行が記録された場合だけ、続けて
`sh model/prepublic-p4-npeer/three-peer-draft/run-e5.sh N3Witness` を実行できる。

各 run は固定名の `run-N3-01` / `run-N3Witness-01` に作成し、既存先は拒否する。再試行には別途レビューした runner の変更が必要。
Runner は共通 TLA 入力を source revision `4aaaeb704f3ecc225b82250f54a6cb795af7d385`、N3/Witness source と config を
draft revision `dc2b7d63f992193b35415c326ec69e09a4aaf59b` から取り出し、tool checksum list も pin する。
tool は `TLC_TOOL_DIR`（未指定なら `$HOME/.cache/licium-tlc-s3`）を使う。
入力と tool の checksum、stdout、stderr、終了値、elapsed time、outcome を保存する。sandbox は合成 `/model`・`/tool`・`/work` path、
単一 worker、seed 1、heap 512 MiB、600 秒 timeout を使用し、memory と 2 GiB の空き disk を事前確認する。

Outcome は機械的な暫定分類にすぎない。N3 の invariant  violation (`12`)、deadlock (`11`)、その他の異常・timeout・不完全出力を
それぞれ区別し、witness は N3 の正常完了記録がない限り開始しない。witness で対象 invariant と終了値 12 を検出した場合も
`provisional-witness-trace-needs-independent-readback` として非ゼロ終了し、
成立した到達例とは呼ばない。trace の終端にある三者全員の記録を独立に読み戻してから評価する。witness 未検出も非ゼロ終了で `witness-not-found` と記録し、
正常系と混同しない。trace の意味精査・出力内識別情報の除去・ホスト適格性の総合判定は自動化しない。`work/` は使い捨て queue で証跡ではなく、commit しない。
出力内の実 machine/user identifiers を確認・除去する。sandbox 内の合成 path が含まれるため raw byte 同一とは呼ばない。
