---
Type: EXPERIMENT-PLAN
Updated: 2026-12-05
Status: prepared-not-run
Tags: licium, tlc, liveness, resource-bound
Description: 元の F ladder で起動しなかった Published fair4 を同じ上限で一度だけ呼ぶための手順。
---

# 最初の Published fair4 一枠だけを補う

[初回の表](../runs/fair-01/results.tsv)では、Published fair3 が 180 秒枠で終了 124 だったため、事前の停止規則に従い
Published fair4 を起動しなかった。その後の [extended fair3](../extended/published-fair3-01/stdout) では
`1,484,268 generated / 86,527 distinct / queue 0 / depth 16`、全状態の時相検査と完了表示、
[終了 0・1,387 秒](../extended/published-fair3-01/receipt.tsv)を得た。これを根拠に、**最初からあった 180 秒の未起動枠を一度だけ**補う。
元の短時間枠・extended の結果・予定表は変更しない。fair4 は最初の Published 最大到達サイズと同義ではない。

## 入場条件

- 担当者が `licium-fable-f-extended-01.service` の**正常終了**と dispatch の最終結果を確認する。Published fair3 一件の receipt だけでは不可。
  `--collect` 後に unit 情報が消えて正常終了を確定できなければ保留する。実行器は非稼働と、
  Published fair3 と Versions fair4 の両 receipt・実際の stdout/stderr・input pin・dispatch の二行を再照合する。
  Versions fair4 が予定どおり `bounded-timeout` で、dispatch 自体が正常終了した場合は、その有限の結果を明示してから次に進む。
- 担当者が E の cold proof を含む他の compute slot に稼働中／開始予定の作業がないことを確認する。
  実行器の `java`/`tlapm` プロセス確認は追加の保守的な拒否条件で、競合排除機構ではない。
  memory PSI `full avg10 < 1` / `avg60 < 2`、available memory 2,560,000 kB 以上、disposable scratch filesystem 3 GiB 以上の gate を通る。
  競合・情報不足・主担当の保留が一つでもあれば起動しない。
- 順序は、先行 F の終了確認 → C/JDK を含め `java` が残る場合はその終了 → 全 guard を満たした 180 秒 F4 → 最終 E cold proof。
  F4 の短い一件を E より先にする。E は自分の既存の条件どおり、F（この一件を含む）と B の job が終了するまで開始しない。
  どの guard や時間枠もこの順序のためには変えない。
- 元の入力ハッシュを確認し、`MultiHead.tla`、`Delivery.tla`、[published-fair4.cfg](../source/cfg/published-fair4.cfg) の同一 bytes を新規出力に写す。
  4 branch / 2 peer、Published の bundle evidence、全送信、遮断なし、元の per-peer/event 弱公平性と `Stable`、対称性なし。
  既存の cfg・モデル・過去の runner を編集しない。

repo root から、上記を確認した担当者だけが次を実行する。

```sh
sh model/prepublic-multihead-liveness/ladder-last/run.sh --drained
```

CPU 100%・memory 1 GiB・swap 128 MiB・tasks 96 の一件の service。元 sweep と同じ pinned JRE/TLC、heap 384 MiB、SerialGC、
1 worker、seed 1、fp 0、nice 8。network を分離し、合成ホスト名と namespace だけで実行する。180 秒で TERM、追加猶予 3 秒。
後続の case、retry、時間延長はない。固定出力 `published-fair4-01/` があれば refusal。開始後に入力や起動器を編集しない。

## 記録と判定

`stdout` / `stderr` は sandbox からの全行をそのまま保存し、公開前に識別情報がないか別に読み戻す。
`receipt.tsv` は **TLC 呼出し結果**・wall 秒・cap・区分、`counts.tsv` は TLC が印字した generated/distinct/queue/depth と出力種別。
`progress` は最後の途中行、`final` は終端集計。印字がなければ `NA` とする。source/admission/output の各 SHA-256 と開始・終了時の資源指標も残す。
全状態の時相検査・正常完了表示・queue 0・終了 0 が揃った時だけ exhausted。終了 124 は bounded timeout で、反例でも全探索でもない。
明示の TLC 違反は反例として別扱い、判定不能や checker 障害も合格に数えない。外側 service の成功は TLC の全探索成功と同義でない。

作成時点では先行 extended unit が Versions fair4 を実行中で、今回の service/TLC は未起動。
