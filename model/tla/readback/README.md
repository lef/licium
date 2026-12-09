# Saved attempt readback / 保存済み試行の読み戻し

From the [artifact root](../README.md), run `sh readback/run.sh "$out/readback"`.
Use an existing output parent and a new output directory. The runner needs
shell, awk, sed, cksum, cmp, wc, tr and mkdir, but no network or Java.

These are saved attempt-field excerpts, not full attempt slots, TLC states
or logs. In particular, the healthy E excerpt ends before the next field,
`receiptBeforeUse`. D and E each have a complete ten-row local cut in the
healthy records. In the third
excerpt, D's nine-row local cut lacks `u-e` and D borrows that whole row
from E. All three have the same two-row output (including Conflict); the
89-byte oracle includes its final newline. The modeled status is separate
from any process's exit status. The checker distinguishes local inventory,
borrowing, consumed roots and members, and modeled output.

The deliberate edit changes only the borrowed-ID declaration in a copy.
The checker must reject that copy before creating its extracted stdout. Its
diagnostic is compared byte-for-byte in the top-level walkthrough. Neither
the readback nor the file checksums authenticate provenance or establish
implementation correctness.

[配布物のルート](../README.md)から `sh readback/run.sh "$out/readback"`
を実行します。出力先の親は作成済みで、出力先自体は新規にしてください。
ネットワークも Java も不要です。

入力は保存済み TLC の試行フィールドの抜粋で、試行スロット全体や状態・
ログ全体ではありません。健全な E の抜粋は次の `receiptBeforeUse`
フィールドの直前で終わります。健全な D と E はローカルに10行を持ちます。3つ目では D の
ローカルな9行に `u-e` がなく、E からその行を借用します。しかし、
Conflict を含む2行の結果は3つとも同じで、末尾改行を含めて89バイトです。
借用 ID の宣言だけを書き換えたコピーは、抽出結果を書き出す前に拒否
されます。診断の厳密な照合方法はルートの README にあります。
この読み戻しやチェックサムは、来歴の認証や実装の正しさを保証しません。
