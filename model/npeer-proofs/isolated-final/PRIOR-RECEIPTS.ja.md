---
Type: EVIDENCE
Updated: 2026-12-05
Status: partial
Tags: licium, p4, tlaps, receipt
Description: N2 に先立つ三モジュールの出自の読み戻し。最終の LocalSuccess は含まない。
---

# E1：既に閉じた三モジュールをどの実行に帰属させられるか

ソルバーを再起動せず、既存の proof receipt と当時の収集器を照合した。表は各モジュールで生成数、全閉鎖の表示、child exit をそれぞれの stdout、stderr、exit で確認した結果。別々の実行の義務を足し合わせていない。

|対象|既存 receipt|生成 / 閉鎖 / exit|証明時間設定・外側上限|
|---|---|---|---|
|P4Agreement|[元設定](../evidence/proof-other-original/P4Agreement/)|111 / 111 / 0|既定・120 秒|
|P4IndependentHistories|[元設定](../evidence/proof-other-original/P4IndependentHistories/)|46 / 46 / 0|既定・120 秒|
|P4EffectiveCut|[差分設定](../evidence/proof-stretch-effective/P4EffectiveCut/)|43 / 43 / 0|`--stretch 2`・240 秒|

### 何を突き合わせたか

1. 元設定の取得 commit は `7ea45361`、差分設定は `88af6fcc`。当時の receipt ディレクトリの Git tree はそれぞれ `43e45013623b30c0602ca0ef4b64b573e527ad4b` と `7a3fa4daff9874c35182d49411dedfb72f21d190`。現在の追跡内容に差分なし。両 commit の [実行器](../run-proof-followups.sh) は同一（SHA-256 `f2b90a976d8cc32d4cfc165decef450bc334911a74bd0d7f10e7529603fa064a`）。実行器は元データの照合後に、モジュールごとに fresh scratch へ全 proof source をコピーして起動する。モード・実引数の記録と、各モジュールの `settings` の違いを確認した。
2. revision-02 tar の SHA-256 は `dfb1bc803382e29d89d16981b787388207933301dc4e40b3107e58c9f40f768b`。六つの proof source、三演算子の overlay 差分、tool pin 表を tar から個別に取り出して、コピー元と byte 比較した。両実行の `source-check` も同一で、当時の [照合器](../../../publication/pre-rust-89-candidate/nonvacuity/verify-base.sh) は tar と元データ・overlay の具体差分まで照合する。
3. 両実行の `tool-check` が pin 表から導いた「対象名: OK」の列と完全に一致することを確認した。pin 表 SHA-256 は `f0cd9688fc51b1107ca463d67f2305c38db8d6a5f3f020472aca3d5a93b13503`。これは**当時の実行器が記録した照合**の裏付けであり、今ソルバーを起動したものではない。

### 残る境界

元の二つの収集では、コピー**後**の scratch の全ファイルをその場で hash した manifest は残っていない。上記は保存した実行器・固定アーカイブ・当時の source/tool 照合からの帰属であり、失われた manifest の復元ではない。後日の manifest を当時のものとして補記しない。同様に、現在の三件の成功は元設定での EffectiveCut の未閉鎖や LocalSuccess の結果を取り消さない。

[最終の孤立診断](README.md)はこの読み戻しの対象外で、これだけでは N2 の入場条件を満たさない。起動できた際は、新しい `capture/P4LocalSuccess/` の source、tool、実行器、raw と exit を別に照合する。

### 追記：起動ガードの終了値と実測値（2026-12-05）

旧収集器 `run-proof-followups.sh` の `guard` は、空きメモリと PSI を二つのコマンドで順に検査し、呼出側は `if ! guard` で分岐する。この形では先の検査だけが失敗しても、後の検査が成功すると関数が成功を返す。実際に同じ形の `g() { false; true; }; if ! g; then exit 99; fi` は `/bin/sh` の `set -eu` 下で終了 0。**旧ガードの成功だけでは、両条件を満たした証拠にならない。**

そこで旧収集器の全五回の `start-resources` を直接読んだ。元設定の [Agreement](../evidence/proof-other-original/P4Agreement/start-resources)、[IndependentHistories](../evidence/proof-other-original/P4IndependentHistories/start-resources)、[EffectiveCut](../evidence/proof-other-original/P4EffectiveCut/start-resources)、差分の [LocalSuccess](../evidence/proof-stretch-local/P4LocalSuccess/start-resources)、[EffectiveCut](../evidence/proof-stretch-effective/P4EffectiveCut/start-resources) のいずれも、保存された開始時点では MemAvailable ≥ 2,560,000 kB、memory full avg10 < 1、avg60 < 2 の三条件を満たした。五回の最小 MemAvailable は 3,444,168 kB、最大 avg10/avg60 は 0.95/1.56。途中の負荷や未閉鎖の原因まで示す値ではない。既存の実行・証明結果は変更せず、再実行もしない。

これから使う [孤立実行器](run-once.sh) は三検査を `&&` で結び、どれか一つが失敗すれば起動を認めない。旧収集器を再利用して孤立実行の代わりにしない。
