---
Type: EVIDENCE
Updated: 2026-12-02T21:43:00+09:00
Status: active
Tags: licium, p4, tlaps, pre-rust, reproducibility
Description: 初期レコードの構造を直接示す証明に替えた第2候補。旧候補の失敗は上書きしない。
---

# 第2候補：7つの欄があることは、レコードの形から示す

Fableとオーナーの審査対象は[この圧縮ファイル](artifact/licium-pre-rust-89-candidate.tar.gz)（54,851バイト、SHA-256 `dfb1bc803382e29d89d16981b787388207933301dc4e40b3107e58c9f40f768b`）。[権利・データ一覧](clearance/rights.tsv)はこのSHAに対応する全60項目で、承認はまだない。public siblingへの配置や公開pushはしない。

## 何を直したか

「未使用の試行にも出力用の7フィールドが存在する」という同じ命題を、汎用SMT探索にまとめて任せる代わりに、同梱のIsabelleにレコードの定義域と有限集合の書き換え規則を指定して示させる。フィールドの値や、実際に認証が成功するかは関係しない。この1ステップには20秒、モジュール全体には120秒という制限を維持。命題・仮定・モデル・判定基準は変更しない。旧版の失敗原因がタイムアウトだったと断定するものではない。

作者側の初案（一般の簡約のみ）は失敗。規則を指定した案は単体で111義務すべてを証明した（16.66秒）。[失敗と成功の生記録](proof/RESULT.md)と[全ソース差分](proof/attempt-02/OutInitial.diff)を保存した。Isabelleは元から固定配布物に同梱される。新しいダウンロードを加えず、この証明で使う部分について6件の照合を追加した。

## 何をやり直さなかったか

配布物の60項目の名前・モードはすべて同じ。[差分](artifact/delta.tsv)は証明1ファイル、証明案内、ツールの照合表、3つのチェックサム表の計6ファイル。TLC側はモデル・全設定・実行器を含めて同一バイトのため、前回の有界探索をそのまま証拠として対応付け、14構成は再実行しなかった。89バイトの読み戻しと意図的に壊した記録の拒否は新しい配布物で再検査した。ビルドは2回、圧縮後のバイト列が一致。以前の候補は取り消しも上書きもしない。

## 第2候補を初めて開く担当による再証明

初見担当がUbuntu 24.04 ARM64のユーザー空間で配布物を展開し、READMEの手順で[89バイトの読み戻し](first-reader/readback/results.tsv)を行った。後継ツールは同じ固定配布元から新規取得し、その後ネットワークを分離した。**この候補の実際の証明呼び出しは初回の1回だけ。4対象とも終了0、全体105秒、Agreementは18秒**（モジュール全体の時刻差で、修正した1義務の時間ではない）。[結果表](first-reader/proof/results.tsv)の生成／証明は順に218/217、111/111、46/46、43/43。[該当モジュールのログ](first-reader/proof/P4Agreement/stderr)と[手順全体の生記録](first-reader/commands/)を保持した。

「初回」とは証明器の初回であり、外側のすべてのコマンドが最初から通ったという意味ではない。読み始めに誤った展開元を指定し終了1、取得前に読者が足した `time` がなく終了127、さらに指定外のセッションを渡して外部ラッパーが終了64となった。最後の64は読者報告によるもので、ラッパーの記録開始前。いずれも証明器の実行前である。実際の証明は同じ指定セッションのオフライン呼び出し `call.k60qohtI`、12:39:51–12:41:36 UTC。独立レビューでは仮定・ガード・結論が全て同じで、証明検査の迂回もないと確認した。

**For Fable:** In revision 02 the reader's first actual successor proof invocation checked all four targets in 105 seconds, offline after setup. The new proof of the initial record's seven keys changes no theorem or timeout. The original reader failure and the failed first repair remain visible; no claim of guaranteed performance follows. The 89-byte readback was repeated, while the TLC model and its 14 configurations were unchanged and were not rerun.

## 単独成功にとどまらない旧・新の比較

最後に[同じ証明義務だけの対照試験](proof/sensitivity/RESULT.md)を各1回行った。許可されたCPU 1個に証明器と競合プロセス1個を載せ、旧版・新版を順に実行、TLCは起動しない。どちらも20秒設定のまま。旧SMTは `internal timeout` を明記して終了10（報告された使用時間は5.0秒）、新しいIsabelle手順は終了0（5.8秒）。従ってこれは**処理速度が上がった**という測定ではなく、同条件で片方は証明を閉じられず、もう片方は閉じたという観察である。過去の初見試験のCPU状態を再現したわけでも、その実行の根本原因を事後に特定したわけでもない。

## References

- [旧候補の初回失敗と単独再実行](../FIRST-READER.ja.md)
- [第2候補の配布manifest](artifact/manifest.tsv)・[審査の境界](clearance/README.md)
- [作者側の証明結果](proof/RESULT.md)
- [独立した差分レビュー](REVIEW.md)
