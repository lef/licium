---
Type: EVIDENCE
Updated: 2026-12-05T14:23:08+09:00
Status: prepared
Tags: licium, tlc, jvm, control
Description: Row3 の JDK 17 と 21 を比較する独立ランチャーの準備と、基準 N の完了・解除記録。
---

# Row3 の JDK 対照

**準備完了、JDK 21 の JVM 起動回数は 0。** 提供された aarch64 版 Temurin JRE の archive SHA-256 を再計算し、キャッシュに展開済みの木を検証済み archive の新規展開と比較した。release の値は `21.0.13.1+2-LTS`。同じ TLC JAR と Row3 の 5 入力も照合した。JDK 21 が指定フラグを受理するか、探索が完走するか、以前の SIGSEGV が再現するかは未測定。[静的照合結果](static.receipt)

| 固定する項目 | 条件 |
|---|---|
| JDK 17 の比較対象 | batch-02 の `parallel768`（1,800 秒）。長時間の `row3-long` とは別の行 |
| モデル | 同じ Row3、同一 cfg、P4Judge、NormalSafety と NormalTerminalOutput、deadlock 検査あり |
| TLC | 1.7.4、幅優先、worker 1、fp 0、seed 1、fpmem 0.1、対称性・追加制約なし |
| JVM | ParallelGC、初期 heap 32 MiB、最大 768 MiB、stack 4 MiB、ActiveProcessorCount 1。他の引数・順序は記録済み N のベクトルから GC・heap の 2 トークンを置換して準備。実行前に JDK 17 の `parallel768/jvm-arguments` と全行を byte 比較する |
| 変える項目 | 同じ `/jre` にマウントする配布物（Temurin 17.0.20.1+1 → 21.0.13.1+2）。版ごとの VM 実装・既定値・実効メモリ容量は異なり得る |

## 許可後の実行

JDK 21 の起動登録は行っていない。別途許可された場合だけ、リポジトリ直下で未使用の ID を指定する。

```sh
sh model/prepublic-p4-wider-2/jdk-compare/dispatch.sh jdk21-01
```

JVM を起動する両段階（フラグ確認と TLC）は同じユーザーサービスの中で、既存の C キューと同じ plan ファイルの排他ロックを保持する。既存のキューはバッチ全体をロックする。同時起動を試みた場合は `held-c-queue` を保存して終了し、自動再試行しない。比較対象の JDK 17 の終了記録・引数を照合し、モデル違反や checker error があれば停止する。

各起動前の条件は full PSI avg10 < 1、avg60 < 2、MemAvailable ≥ 2,500 MiB、作業ディスク空き ≥ 3 GiB。動作中は元と同じ RAM 下限 1 GiB とディスク空き下限 3 GiB を約 5 秒ごと、作業領域使用量上限 3 GiB を約 30 秒ごとに検査する。systemd の上限は CPU 1 個分、RAM 1,536 MiB、swap 128 MiB、TasksMax 96、core 0。JVM はネットワークを分離した同じ bubblewrap 構成で動く。15 秒の事前プローブで同じ VM 引数と `PrintFlagsFinal` を使い、11 個の実効設定を確認してから、TLC 用の記録どおりの引数で 1,800 秒枠を開始する。プローブ失敗時には設定を緩めない。

比較用出力には両段階の開始・終了時刻、終了値、wall 秒、ガード判定、正規化したフラグ、TLC の数値・衝突確率・完了/違反表示の有無、ストリームのバイト数とハッシュを保存する。1,800 秒は 1 時間未満。TLC の進捗は各表示行から計数だけを記録する。JVM の生の stdout/stderr と hs_err はモード 0700 の一時領域内でのみ扱う。既知の SIGSEGV・フレームに該当するかを真偽値として抽出し、生の診断は通常終了時に破棄する。サービスを強制 kill した場合に備え、この一時領域は Git の対象外にしている。旧キューのログや hs_err もこの準備コミットには含めていない。[集計規則](evidence.awk)・[実効フラグ照合](flags.awk)・[履歴ログと合成値による無起動テスト](readback.receipt)

## batch-02 の読み戻し

N は 2026-12-05T05:17:10Z に終了 0。203,441 generated、68,041 distinct、queue 0、depth 24、wall 277 秒、TLC の正常完了表示を確認した。解除直前の full PSI は avg10 0.00、avg60 0.09、MemAvailable は 4,364 MiB。元の FIFO で待っていた書込み内容が `running serial512` と一致し、元の `status` がその文字列を持つ通常ファイルになったことを読んだ。継続したキューは同日 05:18:52Z に最初の Row3 Serial/512 を起動し、TLC が 1 worker と表示した。N は一度だけ。読み取り専用の通知スクリプトは、元キューの完了行・ガード停止・サービス終了を受けて指定の root ペインに数値と判定だけを通知する。[元の計画](../host/PLAN.ja.md)・[通知処理](notify-host.sh)

## References

- [入力の SHA-256](row3.sha256)・[比較用 JVM/TLC 引数](jvm-arguments)
- [配布物の静的照合](verify.sh)・[起動](dispatch.sh)・[資源監視と測定](compare.sh)
