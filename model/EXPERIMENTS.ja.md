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

## 写した物と、一か所の変更

file は作業用の repository からそのまま写しました。例外は一つです。
`six-peer-conflict/verify-all.sh` の二行に、home directory の絶対 path が入っていました。
その先頭を `"$HOME"` に置き換えました。

この repository に無い文書への link を含む file があります。その link は切れています。

## ここに無い物

- **上の二つの directory の `verify-all.sh` は、僕は走らせていません。** `shellcheck`、
  `shellspec`、`yash`、`busybox` と、別の repository にある固定した profile が要ります。
  走らせたのは `verify.sh` と `self-test.sh` だけです。
- **E88〜E197 の script と fixture は、まだ入れていません。** E88〜E101 は、前半はここで動き、
  後半は public の写しと中身が違う file のところで止まりました。E140〜E147 は、ここに無い道具が
  要ります。残りはまだ試していません。batch ごとの記録は `batches/` にあります。
- **大きな実行出力は入れていません。** 五つの作業用 directory に、合計でおよそ 8 万 file、
  400 MB 超があります。大半は実行の出力で、数千の file に手元の path が入っています。
