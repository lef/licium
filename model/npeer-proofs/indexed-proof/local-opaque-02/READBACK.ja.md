---
Type: EVIDENCE
Updated: 2026-12-05
Status: checked-incomplete
Tags: licium, tlaps, npeer, custody
Description: WSL の中断前に終了した第二試行の生ログ・入力帰属と未証明の境界。
---

厳密モードの元ログ：[生成258義務](raw-stdout)、[判定対象256件のうち4件が未閉鎖](raw-stderr)、[終了10](exit)、[71秒](elapsed-seconds)。終了記録は再起動前に存在していた。全体の定理は未証明であり、別試行で閉じた個別義務を足して成功とはしない。

四件は `GoodStep` の active slot の枝にあり、(1) 更新した slot が `Good`、(2) その slot への書込みの存在、(3) 他 slot は不変、(4) 以上から更新後も全 slot が `Good`、という内訳。生ログが示すのはこの箇所で証明に失敗したことで、到達可能な違反状態を生成したわけではない。

実行の module は [settings](settings) にある `P4LocalSuccessN`。[入力記録](inputs.sha256)の二つの新規証明ソースと実行器は commit `da24fc73` の bytes から照合できた。コピーされた `P4RecordedOutputsN` は `9951f378…` であり、後から作業ツリーに残った `58604615…` 版をこの実行の入力や証明結果とはしない。

[配布可能な形式の補助 diff](overlay-portable.diff)は作業用原本と最初の二行のファイル名表示だけが異なる。3行目以降を byte 比較し、元の `P4InputsN.tla` に適用した出力が inputs 表の `44cd481b…` と一致した。作業用の `overlay.diff` はローカルに残し、ホスト固有の scratch 名があるため追跡対象には入れない。solver の stdout/stderr はこの変換の対象外。

## 未実行の次候補

commit `e0050940` では、失敗した枝の仮定（`NormalPremises`、`LocalInventory`、`AttemptDomain`、`AllGood`、対象 slot の action）を、必要とする補助命題の左辺へ明示した。例えば「別 slot が不変」は、書込みがあって二つの slot が異なる場合にだけ主張する。以前の失敗ログの葉にこれらの条件がすべて表示されていないことが手掛かりで、これが失敗の唯一の原因だとはまだいえない。最終定理の文とそこから末尾までの証明は変更前と byte 一致。この候補について検査結果はまだない。
