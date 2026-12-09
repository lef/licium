---
Type: REPORT
Updated: 2026-09-08T13:00:00+09:00
Status: active
Tags: licium, results, tdd, e194, e197
Description: 小さな反例で実装とテストの判定力を修正したE194–E197の結果と限界。
---

# E194–E197：小さな反例でテスト自身を鍛えた

## 結論

今回直したのは新機能ではなく、既存の意味論と、それを検査する物差しである。
正常fixtureのGREENだけでは、重なり・件数を保つ変更・検証器の共通の思い込みを
取り逃せることが分かった。KVモデル、native List、Rust APIを変更する判断はしていない。

## 何ができたか

| 範囲 | 修正・観測 | 最終focused oracle |
| --- | --- | --- |
| E194 mapper | 不正Binding、provenance、View不在、mapping不足・重複で部分publishしない。同一Evidence IDの異なるbytesは入力順に依存せず拒否し、exact replayは許す。 | 39/39 |
| E195 集合 | 二Rootsの同じpair、同じfactの再投入、入力行順、diamond経路を検査。完全なResult tupleを集合として扱い、元のfactは変えない。 | 30/30 |
| E196 sequence | 再openしたgraphからbranch・occurrence・position・value・provenanceの対応を観測。件数が同じでも順序や出自の付け替えを区別する。 | 20/20 |
| E197 入力失敗 | relation、operation、sequenceの入力欠落で両backendが失敗し、結果directoryもstagingも公開しない。 | 18/18 |

合計107 assertions。protocol 3個、order/provenance 2個、set membership 1個の
actual decision-site mutantは、通常のoracleで失敗し、狙った不正artifactも観測した。
単なる非0終了やレポート書換えをkillとして数えていない。

## TDDとレビューの経緯

最初のexpected-first commitはfa116c00。実装前REDはprotocol 20 failures、
algebra 9 failures、sequence relation不在12 failuresだった。既存sequence countsは
変更後も通るため、その数だけでは順序保持を証明しないことも記録している。

独立reviewerは修正を読むだけでなく小さな反例を実行し、さらに二つのMediumを発見した。
source Evidenceの上書きとPOSIX評価器の入力エラー隠蔽である。643a7c20でテストを先に
commitし、REDを確認してから修正した。36ecf6f1に対する独立再レビューはACCEPTED、
High 0 / Medium 0 / Low 0。reviewer自身がsource collision両順とexact replay、
missing-inputを再確認した。初回REVISEも削除していない。

## 証拠の範囲

既存14レポートは両backendで旧expectedと一致し、17 rename corporaと4 inherited
fixturesも回帰した。実OIDC Authorization Code + PKCEとsigned M2Mの接続も再実行し、
二occurrences・二provenance・一Viewと、実mapper経由の二near-miss拒否を確認した。
これはsynthetic Evidenceだけのテストと区別している。

過去の46-mutant全corpus、62-field long corpus、checkpoint resume、cold-start matrixは
今回再実行していない。旧long bindingや旧ACCEPTEDを新しいtreeの保証へ流用しない。
旧expectedの変更、Rust実装、Version割当・凍結、public操作、pushは行っていない。
一度に一executor、低優先度の有限テストで進めた。

3-shell、manifest、CS-MDとmixed-peer確認の最終receiptはTDDの後続closureを参照する。
意味論上の新しい一般定理やproduction readinessは主張しない。

## 再実行

依存は固定dev-sh / ShellSpec profile、POSIX tools、SQLite。private repo rootで
sh model/semantic-review-corrections-e194-e197/verify-all.sh FRESH_WORK_DIRECTORY
を実行する。これはfocused testsであり、long/cold corpusを起動しない。
既存normal、lifecycle、mixed-peer、actual protocol回帰はlegacy binの個別runnerで
明示的に再実行する。実行証拠と再現用fixture生成手順はgit/jjに残る。

## References

- [English](RESULTS-E194-E197.en.md)
- [Plan](PLAN-E194-E197.md)
- [TDD and exact receipts](TDD-E194-E197.md)
- [Independent review](reviews/e194-e197-implementation-review.md)
- [Original re-review](reviews/e186-e193-adversarial-rereview.md)

## 最終Closure

後続gateも完了。yash・dash・BusyBox shそれぞれ4 examples / 0 failures。
actual mapper/evaluator自体を各shellで実行した。107通常assertionsと6mutantsの
最終focused suite、54-path authority、81-file manifest、CS-MD 0 MUST、
Contextus cs-md-only bindingが通過した。6 mixed peers / 30 payloads / duplicate
replay unchangedと実lifecycle回帰も通過した。履歴expectedのdiffは0。
詳細・source hashes・実行範囲は[TDD最終closure](TDD-E194-E197.md#final-bounded-closure)
に保存する。新しいlong-run合格を主張するものではない。
