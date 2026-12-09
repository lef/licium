---
Type: EVIDENCE
Updated: 2026-12-05T05:10:47+00:00
Status: bounded-experiment
Tags: licium, tlc, jvm
Description: 固定入力に対する探索結果と JVM 対照。
---

# TLC 実行結果

スケジューラの終了状態は `stopped baseline mismatch`。
全行は単一 worker、対称性なし、JRE 17.0.20.1+1。時間は秒、heap 指定は MiB。

|試行|GC|heap|generated|distinct|queue|depth|件数の時点|wall / 上限|終了|判定|
|---|---|---:|---:|---:|---:|---:|---|---|---:|---|
|baseline|Serial|512|NA|NA|NA|NA|unreported|0 / 600|NA|disk-free-guard|
|serial512|Serial|512|—|—|—|—|—|— / 1800|—|未実行|
|parallel512|Parallel|512|—|—|—|—|—|— / 1800|—|未実行|
|parallel768|Parallel|768|—|—|—|—|—|— / 1800|—|未実行|
|dup3-long|Parallel|768|—|—|—|—|—|— / 10800|—|未実行|
|row3-long|Parallel|768|—|—|—|—|—|— / 10800|—|未実行|
|peer3-long|Parallel|768|—|—|—|—|—|— / 10800|—|未実行|
|slot3-long|Parallel|768|—|—|—|—|—|— / 10800|—|未実行|

### Row3 の JVM 比較

第一弾の Serial/512 は 956 秒で SIGSEGV（終了 134）。今回の同一 1,800 秒枠の各条件は下表の通り。

|条件|観測|
|---|---|
|serial512|完了記録なし|
|parallel512|完了記録なし|
|parallel768|完了記録なし|
|異なる JDK 版|手元に別版がなく未実行|

単回の比較で JVM 障害の因果や解消は特定できない。途中値は最後の TLC 定期報告。
完了表示・終了 0・最終 queue 0 を確認した行だけを尽くしたとする。衝突確率は各 stdout の TLC 表示を参照。

## References

- [集計](summary.tsv)・[実験条件と対称性検討](../../PLAN.ja.md)
