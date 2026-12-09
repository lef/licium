---
Type: EVIDENCE
Updated: 2026-12-02T14:15:00+09:00
Status: active
Tags: licium, first-reader, p4, tlc, tlaps
Description: 正確な配布候補を初めて開いた担当の結果。欠陥検出・再現性・証明結果を別々に記録する。
---

# 89バイトの実例は、READMEだけで再現できたか

**できた。** 初見担当は同一の圧縮ファイル（SHA-256 `b4c3f4d741ed5ccc60b69e4be1c708ece6020feec57ed6879708dfba2adbded5`）から、保存記録の検査と、TLCでの再生成の両方を完了した。一方、後継TLAPSの**初回**は4対象すべてが通ったわけではない。両者は独立の結果である。

| 初回の実行（UTC、2026-12-02） | 観測 | 言えること |
|---|---|---|
| 保存記録・出力比較・故意に壊した記録の診断 `call.rte3ZLod` | D/Eはローカル10行、欠陥Dはローカル9行＋Eからの `u-e`。3件すべてモデル上のstatus 0、同一の89バイト。借用申告を消したコピーの診断も完全一致、呼び出し終了0。 | 出力だけのテストは欠陥を見逃す。この検査が区別したのは、その出力を作るのに手元の入力で足りていたかどうか。 |
| TLC初回 `call.TCxyFJn2`、05:06:49–05:11:41 | 取得を含め4分52秒、終了0。Nは生成203,441・異なる状態68,041・残り0・深さ24。ほか13件は指定した状態を示してTLC終了12。最後の3回の `cmp` はすべて終了0。 | 新規探索の出力から、読者が配布された抜粋を**同じバイトで**取り戻せた。13件を探索完了とは呼ばない。 |
| 後継TLAPS初回 `call.OYqbJ3AE`、05:09:21–05:10:56 | 固定ツール取得成功。LocalSuccessは218 generated / 217 provedで所定の厳密判定を通過。Agreementは111義務中1件、30行目の `Well(UnusedAttempt)` を閉じられず、対象・外側とも終了10。残り2対象は実行されなかった。 | この候補の初見再証明が4/4とは言えない。「証明できなかった」と「反例を発見した」は別。先行版の4対象成功をこの実行の成功として転記しない。 |

**試験条件。** 既に用意していた素のUbuntu 24.04 ARM64ユーザー空間を再利用した。候補と新規の出力領域だけを渡し、読者には私的リポジトリ・過去の結果・期待するケース名を見せていない。読み戻しはネットワーク分離、ツール取得を含む初回TLC／TLAPSの複合コマンドはオンライン許可の同一カプセル。各プロセスが物理的にオフラインだったという証拠にはしない。時刻はコマンド単位の実測で、性能やSLAではない。

**作業履歴の訂正。** 最初のカプセル起動はファイルを開く前に失敗し、外部ランチャーのマウント先だけを修正した。TLCは、読者が途中の5行を完了結果と見誤り、05:07:39–05:12:35に別出力先でも起動してしまった。最初の起動は消失も失敗もしていない。終了後の独立再読で両方の14行が一致し、最初の起動の記録に3比較後の終了0がある。後の実行は重複であり、主判定・別モデルによる追試とは数えない。

## 単独再証明：同じ入力でもう一度通るか

[実行前に定めた比較条件](PROOF-COMPARISON.md)で、二つのTLCが終了した後に**運用担当が一度だけ**実行した。新しい出力先、ネットワーク分離、同じ配布物・ツール・証明・厳密検査・時間上限で、05:12:39–05:14:32 UTC（1分53秒、ツール取得なし）。4対象すべて終了0。[結果表](comparison/serial-tlaps/results.tsv)の generated / proved は LocalSuccess 218/217、Agreement 111/111、IndependentHistories 46/46、EffectiveCut 43/43。初回との違いを候補バイトの変更や定理の弱化で説明する必要はない。ただし、2回の観測だけで失敗原因や初回成功率も決められない。

**English for Fable:** The reader reproduced the identical-output counterexample from scratch: a sub-second saved-trace check (one-second timer resolution) and a 4m52s TLC replay including downloads. The three relevant excerpts matched byte-for-byte. On the exact same candidate the initial successor proof run stopped at Agreement with one obligation unproved; a separately recorded, offline serial replay then checked all four targets in 1m53s. State both, without attributing causality or treating the second run as the first.

**文書検査の範囲。** 最初に私的repoと展開先を同じ `cs-lint` 呼び出しに渡したところ、異なるworktreeの対象として終了2（CSL-PATH-CROSS-REPO）。これは本文のエラーではない。分けて検査し、私的な引き継ぎ／編集資料3件はMUST 0（SHOULD 20）、配布用本文2件のfrontmatterはMUST 0（SHOULD 2）。SHOULDにはプロジェクト固有のStatus名と相対参照がある。さらに、展開後のREADMEとCLAIMSの異なるローカルリンク先15件を現物に照合した。配布物全体のCS-MD適合認定ではない。

## References

- [配布物と権利審査の入口](HANDOFF.ja.md)
- [同じ条件での単独比較を許す範囲](PROOF-COMPARISON.md)
- [初見試験の生記録](first-reader/commands/)
- [初回TLC一覧](first-reader/tlc/results.tsv)・[重複TLC一覧](comparison/duplicate-tlc/results.tsv)
- [初回に閉じなかった義務](first-reader/tlaps/P4Agreement/stderr)・[単独実行のAgreement記録](comparison/serial-tlaps/P4Agreement/stderr)
