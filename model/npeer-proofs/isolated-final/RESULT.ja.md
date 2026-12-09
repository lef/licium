---
Type: EVIDENCE
Updated: 2026-12-05
Status: admission-checked
Tags: licium, tlaps, npeer, reproduction
Description: E1 の一回限りの孤立診断と、N2 を起動する前に読み戻した四つの証明結果。
---

# 元設定の LocalSuccess が一回の実行で閉じた

[取得条件](README.md)に従い、C・F・Go build の子が終了し、同時に別の TLC/TLAPS を走らせていない状態で起動した。[復旧した指定版](TOOL-RECOVERY.ja.md)を使い、定理もモデルも変更しなかった。[元の標準出力](capture/P4LocalSuccess/raw-stdout)は218義務生成、[元の標準エラー](capture/P4LocalSuccess/raw-stderr)は217義務すべての証明を報告した。終了0、49秒、strict・1 worker・fingerprint 再利用なし・stretch なし。一回だけであり、過去の未閉鎖を取り消さず、その原因も断定しない。

|対象|閉鎖／終了|ソース・ツール・設定の帰属|
|---|---|---|
|LocalSuccess|217、終了0（生成218）|[新規 capture](capture/P4LocalSuccess/)に fresh-copy 六ソース、ツール14成分、実行器・pin のハッシュ、実引数設定、raw streams を記録。|
|Agreement|111、終了0|[既存の元設定](../evidence/proof-other-original/P4Agreement/)。|
|IndependentHistories|46、終了0|[既存の元設定](../evidence/proof-other-original/P4IndependentHistories/)。|
|EffectiveCut|43、終了0|[既存の差分設定](../evidence/proof-stretch-effective/P4EffectiveCut/)、この行のみ `--stretch 2`。元設定の未閉鎖は別途残る。|

N2 に進む前に `sh model/prepublic-p4-npeer/isolated-final/read-admission.sh` が終了0で上記四行を報告した。既存三件は[固定ソース・tool pin と実行器の照合](PRIOR-RECEIPTS.ja.md)に基づき、当時のコピー直後の manifest を持たない。**四対象がすべて既定設定で一括再現されたとはいわない。** ここで受理したのは二者・四 slot の N2 照合への入場であって、任意 peer 版の証明や N2 の成功ではない。
