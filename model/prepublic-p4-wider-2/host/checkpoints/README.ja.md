---
Type: EVIDENCE
Updated: 2026-12-05
Status: partial
Tags: licium, tlc, reproducibility
Description: 稼働中の batch に触れず、Git に保存した六件だけを照合する。
---

# 実行ホストなしで六件を読み戻す

[スナップショット](batch-02-six-final.tsv)は `b68f43d8` 時点の六件。repo root から次を実行する。**コピー先は必ず新しい一時ディレクトリ**とし、稼働中の `summary.tsv` に書き戻さない。JVM と TLC は不要。

```sh
d=model/prepublic-p4-wider-2
t=$(mktemp -d) || exit 1
git archive b68f43d8 -- "$d/host" "$d/read-batch.sh" | tar -xf - -C "$t" || exit 1
(
  cd "$t" || exit 1
  cp "$d/host/checkpoints/batch-02-six-final.tsv" "$d/host/runs/batch-02/summary.tsv" || exit 1
  sh "$d/read-batch.sh"
)
```

2026-12-05 に同じ Git 内容を、ネットワークなし・元の worktree をマウントしない一時領域に展開して確認した。最初の隔離環境では OS の `awk` 用 alternatives リンクが欠け、`awk: not found`・終了 2。これは証跡の不一致ではない。同じアーカイブに対し、元の OS と同じ `awk` を利用可能にした環境で終了 0、末尾は `batch_check=partial summary_rows=6 reconciled=6`。各行は実行時の stdout と子の終了記録との照合で、モデルの再実行ではない。

この固定スナップショットでは Peer3/Slot3 が `not-run` と表示される。**この六件分のアーカイブに該当する実行記録がない**という意味で、実行ホスト上の現在状態ではない。
