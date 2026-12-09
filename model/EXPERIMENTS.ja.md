# 動かせる実験（E1〜E87）

初期の実験 batch の、試験 script と fixture の説明と、動かし方です。
batch ごとの計画、受け入れ基準、結果は [`batches/`](batches/) にあります。

## 必要なもの

- POSIX `sh`
- `sqlite3`
- ふつうの POSIX の道具（`sed`、`awk`、`sort`、`diff`、`cmp`）と `sha256sum`

Perl、Python、Rust は使いません。

## 動かし方

repository の一番上で実行します。

```sh
sh model/run-experiments.sh              # E1〜E73R（SQL の評価）
sh model/run-pair-tuple-tests.sh         # pair と tuple の比較（PT1〜PT5）
sh model/six-peer-conflict/verify.sh     # E74〜E80、6 peer
sh model/filesystem-sync-contract/verify.sh   # E81〜E87、filesystem の同期
```

`model/` の直下にある `run-*.sh`、`test-*.sh`、`self-test-*.sh` は、どれも入口です。
`self-test-*.sh` は、わざと何かを壊して、対応する test がそれに気づくかを確かめます。

## 僕が確かめたこと

2026-12-09 に、Linux x86_64（`sh` は dash、`sqlite3` は 3.45.1）で、repository を空の
directory に写して、入口 125 本を全部走らせました。125 本とも exit 0 でした。合計で 3 分ほどで、
実行のあと tree に file は残りませんでした。

| command | 出力の最後の行 |
|---|---|
| `sh model/verify.sh` | `3 cases passed` |
| `sh model/run-experiments.sh` | `188 evaluations passed` |
| `sh model/run-state-contract-tests.sh` | `4 state contract checks passed` |
| `sh model/run-distributed-repository-tests.sh` | `6 targeted tests and 8 negative identities passed` |
| `sh model/run-repository-kernel-tests.sh` | `6 targeted tests and 11 negative identities passed` |
| `sh model/run-kernel-prototype-tests.sh` | `13 kernel prototype checks passed` |
| `sh model/run-publication-view-tests.sh` | `7 publication/view targeted tests and 10 negative identities passed` |
| `sh model/run-identity-evaluation-tests.sh` | `8 identity-evaluation targeted tests and 32 negative identities passed` |
| `sh model/run-trust-temporal-tests.sh` | `6 trust-temporal targeted tests and 28 negative identities passed` |
| `sh model/run-evaluation-kernel-tests.sh` | `6 evaluation-kernel targeted tests and 28 negative identities passed` |
| `sh model/run-reference-slice-tests.sh` | `6 reference-slice targeted tests and 25 negative identities passed` |
| `sh model/run-epoch-rotation-tests.sh` | `1 ER4 positive and 4 negative identities passed` |
| `sh model/run-pair-tuple-tests.sh` | `1 pt5-decision-record artifact check passed` |
| `sh model/six-peer-conflict/verify.sh` | `E74_E80_VERIFY_VALID`（19 秒） |
| `sh model/six-peer-conflict/self-test.sh` | `E74_E80_SELF_TEST_VALID`（10 秒） |
| `sh model/filesystem-sync-contract/verify.sh` | `E81_E87_VERIFY_VALID`（80 秒） |
| `sh model/filesystem-sync-contract/self-test.sh` | `E81_E87_SELF_TEST_VALID`（41 秒） |

残りの 108 本は、個別の `test-*.sh`、`self-test-*.sh` と `assert-e73r-source.sh` です。

これは一台の機械での、一日の結果です。script がここで動き、記録してある期待出力と一致した、
ということを示します。設計が正しいことを示すものではありません。

## 配置

- `schema.sql`、`cases/`、`verify.sh`: 最初の三つの case です。
- `experiments/`: 実験ごとの directory です。それぞれに `manifest.tsv`、元になる SQL、
  評価の SQL、期待出力があります。
- `tdd/`: `run-*.sh` が呼ぶ test です。
- `kernel-prototype/`、`publication-view/`、`identity-evaluation/`、`trust-temporal/`、
  `evaluation-kernel/`: その test が使う補助です。
- `*-self-test/`、`harness-self-test/`: わざと壊した入力です。
- `six-peer-conflict/`: E74〜E80 です。SQLite の peer が三つ、flat-file の peer が三つです。
- `filesystem-sync-contract/`: E81〜E87 です。
- `DECISION-PAIR-TUPLE.md` と `../docs/pair-tuple-spanner-candidate-mapping.*.md`:
  pair と tuple の test が読む二つの文書です。Spanner への対応づけは机上のもので、未検証です。

## E88〜E197: 記録としての script と fixture

E88 から E197 までの script と fixture も、ここに置いています。作業用の repository で Codex が
走らせた物の記録です。E1〜E87 と違って、この repository だけで動き出すようには整えていません。
`shellcheck`、`shellspec`、`yash`、`busybox` と、この repository には無い shell 用の道具の
repository の、固定した checkout と profile を前提にしています。`batches/` の batch ごとの記録と
合わせて読んでください。

- `hostile-scheduler-federation/`（E88〜E101）
- `protocol-neutral-evidence/`、`oidc-evidence-topologies/`、
  `authentication-evidence-resolution/`、`collision-result-transport/`
- `receipt-six-peer-convergence/`（E140〜E147）
- `evaluation-algebra-validator/`、`public-candidate-semantics/`、
  `cross-product-semantic-coherence/`、`semantic-composition-audit/`
- `core-v1-integration/`、`conformance-pilot/`、`core-modeling-s3/`、
  `core-modeling-s4/`、`core-modeling-s6/`、`experiment-contract/`
- `semantic-saturation-e186-e193/`、`semantic-review-corrections-e194-e197/`

## 作業の記録

行き止まりも含めて、作業がどう進んだかの大事な記録なので残します。

- `reviews/` は、途中で書いた review の文書 130 本です。
- `worklogs/` は、作業の log 68 本です。
- `prepublic-p4-wider/`、`prepublic-p4-wider-2/`、`prepublic-p4-full14/` は、公開前の TLC の
  実行の出力です。`tlc-runs/` は、そこから七つの場面をまとめた物です。
- `prepublic-agreement/`、`prepublic-literal-bridge/`、`prepublic-multihead/` は、合意の証明と
  multi-head の model の元になった作業の記録です。

## 写した物と、変えた所

file は作業用の repository からそのまま写しました。例外は次のとおりです。

- home directory の絶対 path を `$HOME` に、private な repository 一つの名前を
  `<private-cs-repo>` に置き換えました。およそ 350 file で、ほとんどが実行の出力です。
- `semantic-saturation-e186-e193/` では、script 一つと fixture 一つが、home の path を「出力に
  出てはいけない pattern」として使っています。そこは `/home/example` に変え、
  `EXPECTED-MANIFEST.tsv` の対応する二行を新しい checksum に直しました。
- `six-peer-conflict/verify-all.sh` の二行に、home directory の絶対 path が入っていました。
  その先頭を `"$HOME"` に置き換えました。

一つ目の変更のため、記録の中にある他の checksum の一覧（`*.sha256` や manifest）は、隣の file と
合わないことがあります。一覧は記録された時のままにしています。

記録には、作業用の repository の名前 `licium-private` と、ここに無い file への参照が出てきます。
その link は切れています。

## ここに無い物

- **`six-peer-conflict/` と `filesystem-sync-contract/` の `verify-all.sh` は、僕は走らせて
  いません。** E88〜E197 と同じ道具が要ります。走らせたのは `verify.sh` と `self-test.sh` だけです。
- **公開前の Codex への依頼と、Codex が回ごとに返した結果のやり取りは入れていません。** 結果は
  `tlc-runs/`、`multihead-tlaps/`、`npeer-proofs/`、`multihead-bridge/`、`multihead-liveness/`、
  `first-reader/` にあります。
- **大きな実行出力の作業用 directory 五つは入れていません。** 合計でおよそ 8 万 file、
  400 MB 超があります。大半は実行の出力で、数千の file に手元の path が入っています。
