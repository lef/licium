---
Type: PLAN
Updated: 2026-12-05
Status: prepared-fail-closed
Tags: licium, p4, tlaps, receipt, npeer
Description: 既存 E1 の証跡だけを読み、将来の手動 N2 の前に帰属を照合する非起動手順。
---

# E1 receipt の読取り専用ゲート

repo root から、引数なしで `sh model/prepublic-p4-npeer/isolated-final/read-admission.sh`。
POSIX shell と repo 既定の Git、SHA-256、tar、diff 等で読み取る。solver、tool installer、service、`run-once.sh`、`run-n2.sh` を
呼ばず、capture や一時ファイルを書かない。これは [元の入場条件](README.md)への追加の照合であり、条件や実行回数を変更しない。

- 受理する新規 LocalSuccess はこの package の `capture/P4LocalSuccess/` だけ。欠落・途中・失敗・symlink を拒否し、別の成功ログで代用しない。
  正常終了、raw の生成 218・全閉鎖 217、記録設定と verdict、raw から namespace path だけを相対化した全 stream の一致を確認する。
- 新規 capture の fresh-copy `inputs.sha256` は六 proof source の archive bytes と現在のコピーから作る厳密な一覧に照合する。
  固定 archive、concrete/overlay、実行器・N2 gate・tool pin 表の SHA-256 と source/tool 照合記録を読取りで確かめる。
  ツールを現在の host で実行して再検査するわけではなく、`--drained` は担当者の記録であって実際の孤立の独立計測ではない。
- [既存三対象](PRIOR-RECEIPTS.ja.md)は固定された二つの receipt tree の追跡 bytes に照合する。
  Agreement と IndependentHistories は元設定、EffectiveCut は `--stretch 2` の閉鎖だけを採る。
  元設定の EffectiveCut の未閉鎖記録は消さず、閉鎖に数えない。古い三件はコピー直後の scratch manifest がないため、
  既知の実行器と固定 source/tool 照合による帰属まで。過去の manifest の復元を意味しない。

検査したのは `sh -n`、ShellCheck、実際に cold capture がない状態での拒否だけ。拒否は終了 1 で、capture は作られなかった。
成功経路は未実行で、全条件が揃った場合だけ各対象の帰属と残る caveat を標準出力に表示する。
既定設定四対象一括の再現ではない。N2 を自動起動せず、手動実行には既存の入場条件と担当者の判断が残る。
整合する保存記録の読戻しであり、別の環境での再証明、保存者の真正性、実装や本番保証ではない。
