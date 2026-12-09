---
Type: EVIDENCE
Updated: 2026-12-05T14:13:48+09:00
Status: held
Tags: licium, tlc, dispatch
Description: メモリ圧力による次ケース起動保留の記録。
---

# 新規 JVM の起動保留

2026-12-05 14:13:28 JST、batch-02 の基準 N がすでに起動している間に、次ケースのディスパッチを外部で保留した。JVM と実行中のスクリプトには手を加えていない。1 worker の N は既存の時間・資源ガードに従い継続する。14:13:42 JST の TLC 進捗は 37,667 generated、13,843 distinct、queue 4,778、depth 13。これは進捗値である。

スケジューラは現在のケースの終了値、最終サンプル、summary.tsv の行を保存した後、次の状態を記録してから次ケースの出力先と JVM を作る。この状態記録が開く `runs/batch-02/status.new` に、一時ファイルがまだ存在しない時点で読み手のない FIFO を設置した。次の状態更新で書込み側が待つため、後続の起動は自動では進まない。保留中は FIFO を開かず、元のケースの終了状態は `runs/batch-02/baseline/disposition` と `summary.tsv` から読む。バッチ単位の `status` は更新前の表示が残る。保留に自動解除時刻はない。全 3 件の GC・heap 対照と 4 件の長時間探索は保留対象。

初回 batch-01 は既定 tmpfs の空き容量ガードで JVM 起動前に停止。batch-02 は同じ 3 GiB のガードを維持し、checkout と同じディスクを一時領域に指定した。基準 N の起動時には service の MemoryMax 1,536 MiB、MemorySwapMax 128 MiB、CPU 1 個分、TasksMax 96 を確認した。別版 JDK は見つからず未実行。

## References

- [実験条件](PLAN.ja.md)・[事前計画](plan.tsv)
- [初回のガード停止](runs/batch-01/summary.tsv)
