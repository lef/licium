---
Type: EVIDENCE
Updated: 2026-12-05
Status: draft
Tags: licium, p4, tlaps, tlc, npeer
Description: 任意 peer の P4 一致へ進む前の、変更していない四対象の再証明ゲート。
---

# E: P4 の任意 peer 一致を検査する前のゲート

**現在：正常系の有限添字モデルについて、任意の異なる二者の条件付き一致を証明した。** 同一履歴・独立履歴のそれぞれに全入力版と実効入力版がある。[後段の結果表](#後段の状態再起動後の-n2-を反映)と[独立履歴の証拠](indexed-proof/independent-opaque-02/READBACK.ja.md)を参照。当初の3 peer探索は600秒で未完走。追試では[一つの履歴で三者とも成功する実例](three-peer-draft/witness-direct/RESULT.md)を確認した。これは無制約探索の完走ではない。以下の基準実行では、孤立診断で元設定の LocalSuccess が217/217で閉じ、EffectiveCut にだけ差分設定を使ってN2の照合に進んだ。[基準四対象の設定別の記録](isolated-final/RESULT.ja.md)。

以下は孤立診断**以前**の基準再証明の結果である。既定設定の基準再証明では四対象が揃わず、この段階では N2 照合にも任意 peer 版の証明にも進んでいなかった。
再証明に使った既存の証明、候補の action、invariant は変更していない。
[有限添字版の写像と新規 source](LINEAGE.ja.md) は書いたが、TLC の検査結果ではない。
`P4Agreement`・`P4IndependentHistories` は既定設定でそれぞれ閉じ、`P4EffectiveCut` は timeout 差分設定でのみ閉じた。
`P4LocalSuccess` はいずれの実行でも全閉鎖を再現しなかった。

## 無改変・既定設定の再実行

**E.5 最終更新（2026-12-05 22:36:54 JST）：** 3 peer・各1 slotの無制約 N3 も[復旧後に完走](three-peer-draft/recovery-full/RECEIPT.md)。TLC 終了0、382,509 distinct、queue 0、深さ23。三者が成功する具体例とは別の実行である。以下に残す初回の時間切れはこの結果に置き換えない。

[第一弾の照合器](../../publication/pre-rust-89-candidate/nonvacuity/verify-base.sh) が、固定 tarball の
SHA-256、基準入力の bytes、concrete/proof Candidate の同一性、Inputs の 3 演算子の overlay を照合した。
[実行器](../../publication/pre-rust-89-candidate/nonvacuity/prove.sh) が、14 個の [tool pin の照合ログ](evidence/proof-baseline/tool-check)
を保存した後、新しい作業ディレクトリに無改変の各 module を写す。TLAPM `922c3a2`、`--strict --threads 1 --nofp`、
各モジュールに一つの新規 cache、120 秒で TERM・さらに 5 秒で KILL。network を分離し、環境を初期化した。
証跡には実環境の絶対 path を保存しない。

| 対象 | 固定結果：生成/証明済/終了 | E ゲート初回 | E ゲート再試行 | 残り 3 対象の独立実行 |
|---|---|---|---|---|
| P4LocalSuccess | 218/217/0 | 218/212/10 | 218/216/10 | — |
| P4Agreement | 111/111/0 | — | — | [111/111/0](evidence/proof-other-original/P4Agreement) |
| P4IndependentHistories | 46/46/0 | — | — | [46/46/0](evidence/proof-other-original/P4IndependentHistories) |
| P4EffectiveCut | 43/43/0 | — | — | [43/40/10](evidence/proof-other-original/P4EffectiveCut) |

212、216、40 は報告された対象数から失敗数を引いた値で、全閉鎖の表示ではない。ゲート用の実行器は先頭の失敗で終了した。

初回の [stdout](evidence/proof-baseline/P4LocalSuccess/stdout)・[stderr](evidence/proof-baseline/P4LocalSuccess/stderr)・
[TLAPM exit](evidence/proof-baseline/P4LocalSuccess/exit)。実行器全体は終了 1。強い資源競合が同時に観測され、
後続を起動しないよう外側の dispatcher を一時停止した。実行中の TLAPM や solver は停止していない。
初回の終了 10 が出た後 dispatcher を再開し、失敗したゲートで終了したことを確認した。

初回の失敗目標は `P4LocalSuccess.tla` 61、64、180 (SMT)、251 (SMTT 20)、262 (SMTT 12) 行。
並走の検査が空き、開始時の memory pressure/full の `avg10`/`avg60` がともに 0.00、available memory が
2,500 MiB 以上だった時点で同じ条件の新しい一回を実行した。再試行の
[stdout](evidence/proof-baseline-replay/P4LocalSuccess/stdout)・[stderr](evidence/proof-baseline-replay/P4LocalSuccess/stderr)・
[TLAPM exit](evidence/proof-baseline-replay/P4LocalSuccess/exit)。実行器全体は終了 1。
[tool pin 照合ログ](evidence/proof-baseline-replay/tool-check) は初回と同じ。再試行では `PhysicalRootTest`
の 64 行だけが残り、その目標本文は初回の同じ行と byte 同一。stderr は `Could not prove or check` で、
特定の solver の timeout、OOM、反例は出ていない。
TLAPM 表示時間は初回 110.504723 秒（interaction 108.888796 秒）、再試行は 84.893511 秒（84.357833 秒）、
[固定結果](../../publication/pre-rust-89-candidate/nonvacuity/baseline/P4LocalSuccess/stdout) は
64.416694 秒（interaction 63.951828 秒）。外側 wall guard の期限切れとは区別する。
資源競合が初回に影響した可能性はあるが、再試行でも同じ一件が残った。原因は特定できず、既存の閉鎖を反証しない。
既定設定で同じ対象を再々試行しない。

[別の実行器](run-proof-followups.sh) は残りの P4Agreement、P4IndependentHistories、P4EffectiveCut を
元の tool、引数、環境、120 秒上限で個別に実行した。Agreement と IndependentHistories は各モジュールの
obligation を閉じたが、import 先を含めた四対象一括の再現とは数えない。EffectiveCut の 3 未閉鎖は 23、30、35 行、
TLAPM 表示 56.577455 秒。起動時の memory pressure/full は `avg10=0.00 avg60=0.03`、
終了時は `avg10=42.59 avg60=27.84`。これは交絡要因の観測で、特定の proof obligation が失敗した原因は未確定。
外側の収集結果は終了 1。各実行の stdout/stderr は全行を保持し、namespace 内の work/tool/temp prefix の相対化だけを行った。
そのため元の stream と byte 同一の raw とは呼ばない。

## 既定設定との差分としての timeout 検査

固定版の `tlapm --help` に `--stretch <f>` がある。固定版の
[params.ml](https://raw.githubusercontent.com/tlaplus/tlapm/922c3a2/src/params.ml) では scale は既定 1.0、
外部 prover に送る前の backend 処理上限（既定 5 秒）にも掛けるとある。この差分を使う場合は、
固定 source、solver、1 worker のまま `--stretch 2` を追加し、外側 cap だけを比例した 240 秒にする。
既定設定の再現とは区別し、結果だけから失敗の原因を特定しない。

| 対象 | 生成 | 未閉鎖 | 終了 | 差分の観測 |
|---|---:|---:|---:|---|
| [P4LocalSuccess](evidence/proof-stretch-local/P4LocalSuccess) | 218 | 1/217 | 10 | 139.032349 秒。未閉鎖は `PreserveHeader` の 184 行（SMT）で、既定設定の再試行に残った 64 行とは異なる。 |
| [P4EffectiveCut](evidence/proof-stretch-effective/P4EffectiveCut) | 43 | 0/43 | 0 | 35.793407 秒。43 obligations 全閉鎖。起動時 memory pressure/full の `avg10=0.00 avg60=0.13`、終了時 `avg10=1.76 avg60=0.76`。 |

LocalSuccess の差分実行でも全閉鎖ではない。184 行への変化は timeout の原因特定にならない。resource の両端と
実行引数は個別 receipt に掲載した。どちらも 240 秒の外側 cap に達していない。
EffectiveCut の閉鎖は差分設定での対象一件の結果。元の 3 未閉鎖の原因を同定せず、既定設定での再現にも数えない。
ここで各差分を一回で停止。LocalSuccess が未閉鎖のため N2 と後段は起動しなかった。

## 後段の状態（再起動後の N2 を反映）

| 検査 | 状態 |
|---|---|
| 2 peer/4 slot の N との TLC distinct 照合（68,041 既知） | **一致**。関数で持つ indexed 版の [TLC 出力](evidence/n2-after-isolated-01/stdout)は 203,441 generated / 68,041 distinct / queue 0 / depth 24、完了表示・終了0。138秒。オリジナルの [JDK 17 N の行](../prepublic-p4-wider-2/host/runs/batch-02/summary.tsv)と四つの数値すべてが一致した。|
| 任意 slot のローカル消費（後段定理の前提） | **三演算子の proof overlay で証明**。[第三試行](indexed-proof/local-opaque-03/READBACK.ja.md)は260生成・259全閉鎖・終了0。元定理の文は変更していない。再帰定義を直接読ませた際の正規化停止と[第二試行の4未閉鎖](indexed-proof/local-opaque-02/READBACK.ja.md)は別に保存した。|
| RecordedOutputsThroughout の有限添字版 | **同じ proof overlay で証明**。[122/122、終了0](indexed-proof/recorded-opaque-02/READBACK.ja.md)。同一入力の LocalSuccessN により、正常系で観測した成功についてローカル消費と出力記録も結び付いた。|
| 同一履歴：全 cut および effective cut | **両方とも同じ proof overlay で証明**。[43/43、終了0](indexed-proof/same-opaque-02/READBACK.ja.md)。正常な同一履歴に現れた、別 peer の二つの成功の条件付き一致。|
| 独立履歴：全 cut および effective cut | **両方とも同じproof overlayで証明**。[70/70、終了0](indexed-proof/independent-opaque-02/READBACK.ja.md)。七つの状態変数は共有せず、両履歴での成功観測と入力一致を要求する。|
| 小さい3 peerのTLC：安全性と到達例 | 初回は[600秒で未完走、終了124](three-peer-draft/run-N3-01/RESULT.ja.md)。最終進捗343,920 distinct、queue 32,259。初回の完走を前提とした無制約witnessは未起動。別途、[構成した経路](three-peer-draft/witness-direct/RESULT.md)では状態9でC1、16でB1、23でA1が成功し、それぞれのsealと89バイトのstdoutを照合した。|

記録出力と同一履歴の二種の一致には [命題草案](P4StatementsN.tla) がある。
[LINEAGE](LINEAGE.ja.md) に証明が必要な遷移・保存 obligation を並べたが、実行・合格の記録ではない。
固定 source の四対象の[設定を区別した照合](isolated-final/RESULT.ja.md)を終えて N2 gate を回した。[N2 の6入力の digest](evidence/n2-after-isolated-01/inputs.sha256)を残し、実行後も再照合した。既定設定と timeout 差分の receipt は区別し、
ログと失敗目標を上書きしない。
状態数が一致しても精密化の証明にはならない。任意 peer に広げる場合にも、異なる Roots/Definitions や
pin の統合、network の配送、公平性・収束、backend・Rust 実装の正当性は主張しない。
N2 用の [実行器](run-n2.sh) は shell の構文を検査した。上記の失敗 baseline を渡す負対照は終了 1、
timeout 差分の失敗 receipt を使う同じ負対照も終了 1。どちらも出力の作成前に拒絶し、JVM/TLC は起動していない。

**この依頼を続ける人へ。** 小規模3 peerの検査枠は消費済み。以下は孤立診断前の手順の記録で、完了したゲートを再実行する指示ではない。
[一度限りの隔離再証明](isolated-final/README.md)の開始条件が揃った後、まず `P4LocalSuccess` だけを実行する。
成功した場合も、[証拠の読み戻し](isolated-final/ADMISSION.ja.md)を別に行う。読み戻しが非ゼロなら N2 は起動しない。
`run-n2.sh` 単体は4対象の件数と終了値を読むが、過去の証拠の出所・実行条件・失敗診断をこの読み戻しと同じ範囲では検査しない。
通過時に第1引数にするのは `isolated-final/capture`。EffectiveCut のみ `--stretch 2` の記録を使うため、既定設定で4対象すべてを再現したとは扱わない。

当初の再実行例（履歴。現行キューへの指示ではない。repo root から、検証対象と出力先は relative、出力先は毎回新規）：

```sh
d=publication/pre-rust-89-candidate/nonvacuity
e=model/prepublic-p4-npeer
sh "$d/verify-base.sh"
sh "$d/prove.sh" baseline tool/tlaps "$e/evidence/proof-baseline-new"
sh "$e/run-proof-followups.sh" original-three tool/tlaps "$e/evidence/proof-other-new"
sh "$e/run-proof-followups.sh" stretch-local tool/tlaps "$e/evidence/proof-stretch-local-new"
sh "$e/run-proof-followups.sh" stretch-effective tool/tlaps "$e/evidence/proof-stretch-effective-new"
# 四対象がすべて全閉鎖と終了 0 を報告した場合のみ：
sh "$e/run-n2.sh" "$e/evidence/proof-stretch-local-new" "$e/evidence/proof-other-new" \
  "$e/evidence/proof-stretch-effective-new" tool/tlc "$e/evidence/n2"
```
