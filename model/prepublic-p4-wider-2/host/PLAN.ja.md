---
Type: EXPERIMENT-DESIGN
Updated: 2026-12-05T14:10:01+09:00
Status: bounded-experiment
Tags: licium, tlc, widening, jvm
Description: REQUEST-2 C の手順 1–4 に対する直列探索の条件、停止規則、判定境界。
---

# 正常系を広げた探索と JVM 対照

固定入力は第一弾の N、Row3、Dup3、Peer3、Slot3 の各 5 ファイル。複製 25 件を初回の `cases` と byte 比較し、各 SHA-256 を固定した。N.cfg は各ケースとも同じで、NormalSafety、NormalTerminalOutput、deadlock 検査を有効にする。成果物はこの `host/` 内だけに置く。[入力一覧](cases.sha256)・[第一弾の結果](../../prepublic-p4-wider/RESULT.ja.md)

## 順序と対照

1. N を先に実行する。203,441 generated、68,041 distinct、queue 0、depth 24、TLC の完了表示、終了 0 のどれかが違えば打ち切る。
2. Row3 を同一の 1,800 秒枠で 3 回、毎回初期状態から走らせる。Serial/512 MiB → Parallel/512 MiB は GC 選択だけ、Parallel/512 → Parallel/768 は最大 heap 指定だけを変える。TLC に渡す `-fpmem 0.1` は同一。GC や heap の変化に従い JVM の実効 heap や FP 用メモリが変わり得る。過去の Serial/512 は 956 秒で fatal SIGSEGV、終了 134。比較するのは各独立実行での再現の有無。過去の実行と今回ではホスト負荷・並走条件も異なる。
3. 使える Linux ランタイムをローカルインストールとキャッシュで確認した。見つかった 3 配置はすべて Temurin 17.0.20.1+1。異なる版は未実行として別記する。TLC は第一弾と同じ 1.7.4 JAR（表示 2.19）。JAR とランタイムのファイルは元の full14 ツールマニフェストに対して再照合する。
4. Dup3、Row3、Peer3、Slot3 は Parallel/768 MiB、各 10,800 秒まで。完走の可能性がある短めの Dup3 を先に置く。全比較で worker 1、ActiveProcessorCount 1、幅優先、FP 0、seed 1、初期 heap 32 MiB。新規の状態制約、VIEW、対称性、深さ制限は使わない。第一弾の計数は新規測定に加算しない。[実行順](plan.tsv)

## 対称性を指定しない根拠

- D と E は初期行、受信可能行、順序付き Root と要求レコードの識別子で区別される。Row3 は片方向の追加行、Dup3 は D だけのカウンタを持つ。D/E の単純交換はこれらを保存しない。
- Peer3 の E と F は初期インベントリを共有するが、`OtherPeer(p)` は D に対し E を返す。要求に peer/slot 名が入り、履歴や観測にも D/E 固有の名前がある。E/F・関連 slot を同時交換したときに全遷移と両不変条件が可換になる証明はない。
- 同一 peer の slot は前回の終了・seal を待つ。slot の順序を交換すると Open の可否が変わる。行も固定 ID、参照、オラクルの具体値に束縛される。また peer/slot 名の多くは文字列リテラルであり、TLC の交換可能な model value 集合への置換自体が追加のモデル変更になる。N の対称版にも根拠がないため、対称版・縮約版の測定値は出さない。[Peer3 入力](cases/Peer3/P4Inputs.tla)・[Slot3 遷移](cases/Slot3/P4Candidate.tla)

## 保存と停止

ユーザーの systemd インスタンスに 1 サービスを登録し、ケースは直列で起動する。ロックは同じ計画からの並列バッチを防ぐ。主機の再起動を越える復旧や中断状態からの再開は行わない。サービスは CPU 1 個分、MemoryMax 1,536 MiB、swap 128 MiB、タスク数 96、core 出力 0。各起動前と動作中約 5 秒ごとに MemAvailable 1 GiB・作業ディスクの空き 3 GiB を確認し、約 30 秒ごとに一時領域が 3 GiB 以上になった場合も停止する。OS がサービスを強制終了した場合、終了記録を欠くケースは中断扱い。ガード、モデルエラー、予期しない終了で後続を止める。baseline 通過後の既知形式の JVM SIGSEGV と時間切れはそのまま残して次の独立条件へ進む。

各 JVM の環境、hostname、pid、作業領域を分離する。stdout/stderr は生のまま保存。詳細 JVM 障害ログは専用の一時作業領域から当該出力に回収する。各ケース開始・1時間経過ごと・終了時に TLC の最新表示を samples.tsv に記録する。途中の件数は最後の定期報告で、強制終了時そのものの値は分からない。確率推定は元の stdout に表示された範囲に限る。TLC の完了表示・最終 queue 0・終了 0 が揃った行だけを「尽くした」とする。報告・チェックは有限の構成に限る。

リポジトリ直下で、未使用のバッチ名を指定する。既存の出力への再実行は拒否する。バッチの進行状態は `runs/<batch>/status`、終了済みの各行はその下の `summary.tsv`。サービスの通常終了時には `RESULT.ja.md` も生成する。公開・自動 commit は行わない。

```sh
sh model/prepublic-p4-wider-2/host/dispatch.sh batch-01
```

## References

- [REQUEST-2 C](../../../publication/pre-publication-verification-requests/REQUEST-2.ja.md)
- [第一弾の検査設計](../../prepublic-p4-wider/MODEL.ja.md)
- [実行・監視](scheduler.py)・[集計](report.py)

### バッチ 02 の作業領域

初回 batch-01 は、既定の一時領域が RAM 上にあり、空きが 3 GiB 未満だったため、JVM 起動前に停止した。N の探索件数とプロセス終了値は存在しない。この試行の集計・停止理由を保持する。batch-02 はケースの出力先と同じディスク上の専用一時ディレクトリを使う。空き容量・使用量・RAM の閾値とモデルは同じ。名前が既に使われた場合は別名で投入する。
