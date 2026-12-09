---
Type: GUIDE
Updated: 2026-12-02T14:02:00+09:00
Status: pre-rust-candidate
Tags: licium, reproducibility, identity
Description: Reproduce two identical outputs and distinguish the inputs that produced them.
---

# Licium: the bug that returned the right 89 bytes

**同じ答えを返したら、同じように正しいのか？** Licium は、ある目的で選ばれた値と関係から Identity を組み立てるための、小さなモデルです。ここでは、二つの拠点 D と E が、それぞれ手元にあるデータだけを使って評価する例を扱います。健全な D は、必要な行をすべて持ち、「この二つの ID のログイン名は衝突する」という行を含む89バイトを返します。意図的に欠陥を入れた D は、足りない行を E からこっそり借り、**同じ89バイト**を返します。誤りは Conflict を返したことではなく、指定された入力だけではその答えを出せなかったことです。

Licium explores how to compose an identity from values and relations selected for a purpose. Here two peers evaluate the same request against their own local data. A healthy D has all the required rows. A deliberately faulty D lacks one row, borrows it from E, and returns **exactly the same answer**, including the login conflict. The defect is not in the spelling of the answer. It is in the claim that the local input justified it. This is a model and a reproducible experiment, not a deployed identity provider.

## 1. See it without installing a solver / 保存記録で見分ける

Start **inside the extracted archive**, in the directory containing this README. Use a shell with awk, sed and standard Linux utilities. The quick check is offline and normally takes seconds. Commands below assume the same shell; stop on the first failure and keep its output. / 展開したディレクトリから同じシェルで順に実行してください。Javaやネットワークは不要です。

```sh
set -eu
sha256sum -c SHA256SUMS >/dev/null
out=$(mktemp -d)
sh readback/run.sh "$out/readback"
cat "$out/readback/results.tsv"
cmp "$out/readback/healthy-d.stdout" "$out/readback/borrowed-u-e.stdout"
printf 'readback: borrowed-u-e: borrowed identity mismatch:%s\n' ' ' |
  cmp - "$out/readback/malformed.stderr"
```

| Saved attempt / 試行 | Rows at local Resolve / 手元の行数 | Borrowed / 借用 | Modeled stdout |
|---|---:|---|---:|
| Healthy D | 10 | none | 89 bytes |
| Healthy E | 10 | none | 89 bytes |
| Faulty D | 9 | `u-e` from E | 89 bytes |

The first `cmp` succeeds: an output-only test misses the defect. The readback distinguishes the local inventory from the two Roots and seven member rows actually consumed. Then the runner changes *only the borrowing declaration* in a copy of the faulty record. The checker must reject that copy, even though the modeled output is untouched. The last command checks the exact rejection reason. The original faulty trace is evidence **of** the bug; the edited copy is bad evidence **about** the bug. These are different tests.

最初の `cmp` が成功するのがポイントです。二つの出力は末尾改行まで同じです。それでも保存された試行を見ると、D の手元になかった `u-e` が使われています。さらに、借用の申告だけを消したコピーは検査器が拒否します。「欠陥が起きた記録」と「起きたことについて嘘をつく記録」を混同しません。

## 2. Generate the traces yourself / モデルから再生成する

On Linux ARM64 with GNU utilities, curl, CA certificates and util-linux (`prlimit`), allow several minutes plus the tool download. This is optional if you only want to read saved evidence. Run from the **same archive root**, with the same `out`:

```sh
sh tlc/provision.sh "$out/tools"
JAVA_HOME="$out/tools/jre" TLC_JAR="$out/tools/tlc.jar" sh tlc/run.sh "$out/tlc"
cat "$out/tlc/results.tsv"
sed -n '17642,18833p' "$out/tlc/H-complete-pair/stdout" | cmp - readback/healthy-d.attempt
sed -n '21521,22711p' "$out/tlc/H-complete-pair/stdout" | cmp - readback/healthy-e.attempt
sed -n '3174,4429p' "$out/tlc/M-global-D/stdout" | cmp - readback/borrowed-u-e.attempt
```

The three comparisons link fresh model output to the exact field excerpts used in step 1. Their line offsets belong to this pinned tool, display and run profile, not to the meaning of a Licium Identity. The E excerpt ends at modeled status and does not include the trailing field. For offline provisioning from two exact upstream files see [TLC replay](tlc/README.md).

14件すべてが「反例なし」ではありません。正常系 N のみが探索を完了し、残り13件は指定した状態に実際に到達すると停止する検査です。この最後の3回の照合で、いま生成したトレースと手順1の入力が同じバイトであることを確かめます。

## 3. Check the proofs / 証明を再検査する

TLC searches a finite configuration; TLAPS checks stated theorems. These are different jobs. Optionally replay the four existing proof targets on Linux ARM64; allow a few more minutes plus a separate download. This distribution uses the successor profile only. / 次は別の検査です。TLCの実行回数を増やすのではなく、仮定の下で成り立つ性質を証明検査します。

```sh
(
  cd successor
  sha256sum -c SHA256SUMS >/dev/null
  sh setup.sh tlaps-successor "$out/proof-tools"
  TLAPM="$out/proof-tools/tlaps/bin/tlapm" sh tlaps/run.sh "$out/proof" successor
)
cat "$out/proof/results.tsv"
```

## References

- [Claims, evidence and limits / 主張と限界](CLAIMS.md)
- [Literal two-row output / 期待する2行](readback/oracle.tsv)
- [Model search cases / 探索条件](tlc/cases.tsv)
- [Proofs and prerequisites / 定理と前提](successor/README.md)
