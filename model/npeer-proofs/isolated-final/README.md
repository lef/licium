---
Type: PLAN
Updated: 2026-12-05
Status: prepared-not-run
Tags: licium, p4, tlaps, npeer, diagnostic
Description: E1 の未閉鎖を切り分けるための、孤立した一回限りの無改変再実行計画。
---

# E1 の一回限りの孤立診断（未実行）

これは `P4LocalSuccess` の元設定での追加診断を一回だけ許す手順であり、現在の失敗証跡を上書きしない。既存の四対象ゲート、証明 source、`run-n2.sh` は変更しない。2026-12-05 時点ではこの実行器は起動していない。

## 実行の前提と固定 capture

- C の JDK21/JVM、F の TLC、E の他の proof、B の build/trace が**すべて**終了し、再起動予定もないことを人が確認する。同時実行の自動判定をこの script が保証するわけではない。
- host の CPU/memory pressure が安定して低いことを確かめる。script は 30 秒間隔の二標本について CPU `some avg10 < 10`, `avg60 < 10`、memory `full avg10 < 1`, `avg60 < 2`、`MemAvailable >= 2,560,000 kB` を確認する。閾値は診断の入場条件で、proof の意味論ではない。
- repo root から、上記を確認した担当者だけが `sh model/prepublic-p4-npeer/isolated-final/run-once.sh --drained tool/tlaps` を実行する。`--drained` は人による確認の明示であり、競合排除機構ではない。
- 出力は固定の `model/prepublic-p4-npeer/isolated-final/capture/`。既存なら理由を問わず拒否し、削除・上書き・再利用しない。一回目の child が失敗しても再試行しない。preflight で停止した場合だけ、何が満たされなかったかを記録し、条件が整うまで**実行前**の待機とする。

`verify-base.sh` と固定 SHA-256 pin を実行前に照合する。元の `.tla` 全部を fresh scratch に写し、その SHA-256 を記録する。`P4LocalSuccess.tla` は変更しない。TLAPM と backend は既存 pin、`--strict --threads 1 --nofp --timing --cache-dir .tlacache`、fresh cache、外側 `timeout -k 5 120s`、一つの sandbox に固定する。`--stretch` は付けない。標準出力・標準エラーは raw と、既存 gate と同じ namespace path 相対化版の両方を残す。child exit、経過秒数、開始・終了時の CPU/memory PSI と available memory、生成 obligation 数、全閉鎖表示の有無、失敗 goal を capture に残す。normalization は `/work/`, `/tool/`, `/tmp/` の path 表記だけに限る。raw stream を byte 同一と呼ぶのは raw file のみ。

## 判定と停止

- この一件の `exit=0`、stdout の `218 total obligations`、stderr の `All 217 obligations proved.` が揃った時だけ `P4LocalSuccess` の**この元設定の診断実行**を閉鎖とする。単独の成功を「四対象が一つの既定設定実行で 4/4 再現」とは呼ばない。
- 成功時にも、`run-n2.sh` の結果 text/count/exit だけでは attribution に足りない。供給する `P4LocalSuccess`、元設定の `P4Agreement` と `P4IndependentHistories`、差分設定の `P4EffectiveCut` の各 receipt について、独立に source archive SHA-256 と overlay、proof source の input manifest、tool/backend pin、実行器と gate の code hash・設定を照合し、その比較表を別の新規記録に保存してから N2 を呼ぶ。既存の `proof-other-original` と `proof-stretch-effective` は `source-check`/`tool-check` を持つが、各回の input manifest を保存していない。この欠落を当時の実行器による fresh copy と照合結果から根拠付きで再構成できない場合は N2 を保留し、receipt を後付けで書き換えない。各結果は**別ラベル**で引用し、「四対象が一つの既定設定実行で 4/4 再現」と呼ばない。N2 の `68,041 distinct` 不一致は後段を止める。N2 同数だけでは refinement 証明にならない。
- 閉鎖しなければ E1 は未証明と分類し、この package で再試行しない。E3/E4 の実施・成功を E1 の代替や依頼 E の達成に数えない。proof 分割を検討する場合も、元定理と前提を維持した**別の補足実験**として扱い、ここでの original-setting 再現と混ぜない。

既存の red receipt は `../evidence/proof-baseline/`、`../evidence/proof-baseline-replay/`、`../evidence/proof-stretch-local/`。EffectiveCut の元設定 red と差分 green は `../evidence/proof-other-original/` と `../evidence/proof-stretch-effective/`。この package はそれらを移動・訂正しない。

### 2026-12-05：未実行の収集器と既存 N2 入力の接続

当初の収集器は `capture/exit` へ書く設計だったが、N2 側が読むのは `<第1引数>/P4LocalSuccess/exit`（stdout/stderr も同様）。診断の初回起動前に収集側だけを修正した。一度限りの取得権は従来どおり `mkdir capture` で確保し、その下の `P4LocalSuccess/` に原本を一度だけ書く。独立照合後に N2 へ渡す第1引数は `model/prepublic-p4-npeer/isolated-final/capture`。コピー、symlink、既存 receipt の移動は不要。四対象の条件、設定、試行予算に変更はない。
