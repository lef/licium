---
Type: EXPERIMENT-PLAN
Updated: 2026-12-05
Status: conditional
Tags: licium, tlc, liveness, resource-bound
Description: 短時間枠の失敗を保存し、第一弾 safety と同じ最大構成を、同じ性質のまま長い別枠で調べる。
---

# F：第一弾で safety を尽くせたサイズまで接近する

最初の 180 秒枠で時間切れになったことは「この大きさでは尽くせない」の証拠ではない。比較に意味がある目標は、第一弾で safety を尽くした **Published 3 branch と Versions 4 branch**（ともに 2 peer）。複数 Head の有無、公平性、不変条件、入力、heap、worker と seed は変えない。2 branch と成功済み 3 branch の再実行は不要。

最初の [実行表](../runs/fair-01/results.tsv)が該当ケースを終了 124 と記録したときだけ、新しいディレクトリでそのケースを一回、最大 7,200 秒の枠で呼ぶ。小さい distinct で終わった Published を先にする。Versions は初回が完了していれば起動しない。作業領域は disk を使い、同時には一件まで。guard 拒否・予期しない TLC エラーは次の希望的な再試行にしない。

二つの元 safety の状態変数は時相検査で増えていない。distinct は Published 86,527、Versions 139,391 を予測する。一致は補助照合にすぎない。時相検査完了表示・queue 0・終了 0 が必要。途中の出力、timeout、checker 障害、guard 停止はすべて別記する。いずれも peer を無制限にした証明ではない。
