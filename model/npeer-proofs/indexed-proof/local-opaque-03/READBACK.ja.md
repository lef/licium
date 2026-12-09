---
Type: EVIDENCE
Updated: 2026-12-05
Status: proved-on-parametric-overlay
Tags: licium, tlaps, npeer, local-consumption
Description: 添字版 P4 の正常系で、成功時のローカル消費を任意 slot について証明した一回の実行。
---

## 結果

commit `e0050940` の証明を1 worker、strict、fingerprint 再利用なしで実行した。[標準出力](raw-stdout)は260義務生成、[標準エラー](raw-stderr)は判定対象259義務すべての証明を報告し、[終了0](exit)、55秒。再起動前の[4件未閉鎖](../local-opaque-02/READBACK.ja.md)と合算した数ではない。定理 `LocalSuccessThroughout` の文とその証明末尾は修正前後で byte 一致。全 slot をまとめて扱う `GoodStep` の補助命題で、元の仮定を明示した。

## 何を証明したか

有限の peer/slot、所有・順序・配送の `FixtureShape`、通常モード、sentinel 分離を前提に、`Spec` のすべての状態で、**成功した slot の消費は、その試行が解決時に固定したローカル在庫の必要な Root と行に対応する**。`Spec => [](SuccessLocalCompleteness /\ AllGood)` が主張であり、「すべての slot がいつか成功する」でも「任意の二者の出力が一致する」でもない。

固定 fixture と解釈の範囲で、三つの再帰演算子を同じ arity の不透明な演算子に置いた proof overlay に対する結果。[入力 digest](inputs.sha256)の5モジュール（うち1つは元ソースに保存 diff を適用した結果）と実行器等の digest を再照合した。これは再帰 parser や serializer の正しさ、Go 実装やシステム全体の証明ではない。後続の `RecordedOutputsThroughout` と二者一致はこの実行の対象外。

## 稼働条件

他の検査とは重ねず、専用 cgroup の内部で memory.high=640 MiB、memory.max=768 MiB、swap.max=0、CPU 1コア相当、pids.max=64 を照合してから起動した。観測時点の cgroup peak は318,599,168バイト（最終ピークとは限らない）で、同時点の swap・OOM kill は0。開始・終了の memory PSI はともに0。以前の WSL 再起動の原因や、次の実行が安全だと証明する値ではない。
