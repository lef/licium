# Rechecking the four P4 proofs / P4の四つの証明を確かめる

Start with the [package README](../README.md). Run its commands from the
**package root**, not from this `tlaps/` directory. Select the
`tlaps-successor` setup and pass the explicit `successor` argument to the
proof runner. Use fresh output directories. Network access is needed to
fetch the tool, not to check the proofs.

[配布物のREADME](../README.md)が入口です。取得時だけネットワークを使い、
実行時には前提の定理を飛ばさず、四対象を順に検査します。

## What to expect / 何を照合するか

| Target | Generated (stdout) | Proved (stderr) | Expected exit |
| --- | ---: | ---: | ---: |
| P4LocalSuccess | 218 | 217 | 0 |
| P4Agreement | 111 | 111 | 0 |
| P4IndependentHistories | 46 | 46 | 0 |
| P4EffectiveCut | 43 | 43 | 0 |

The runner checks each target separately: fresh work directory, strict
proof checking, no fingerprint reuse, one worker, 120-second wall guard per
target. The generation and final proof summaries are separate observations;
the first row does **not** claim 218 proofs. Inspect each target's stdout,
stderr and exit as well as the result table. A failure stops the sequence.

以前の候補（この改訂前）の初見試行（Ubuntu 24.04 ARM64）では、
取得・展開は約2秒、四対象の再証明は1分47秒でした。一回の実測であって
所要時間の保証でも、この改訂版の実測値でもありません。

## Tool identity / どの版か

Linux ARM64, TLAPM build `922c3a2`. The [upstream asset](https://api.github.com/repos/tlaplus/tlapm/releases/assets/819873653)
is ID `819873653`, 59,697,832 bytes, SHA-256
`fe0cb2f4350efb0606ac058b1891be9da8fbe97ee81140293652c91ec0fbe53d`.
[successor.tsv](../successor.tsv) pins the download; [tool-successor.sha256](tool-successor.sha256)
pins the eight original components and six Isabelle files for the revised
Agreement proof step. Isabelle comes in the same pinned download; there
is no separate install. A rolling release can lose an asset. If the
URL disappears or the bytes differ, report an acquisition failure; do not
substitute another build under this result.

## What is proved / 言える範囲

The model compares completed normal-mode evaluations with aligned requests,
claims and interpretations. The agreement results concern equal frozen local
inventories or the relevant equal requested inputs; they do not imply that all
peers will receive the inputs, complete an evaluation, or eventually agree.
The proof abstracts three operations: `CommaTokens`, `AsciiLess`, and
`SerializeConflictRows`. Their concrete definitions and the exact differences
are preserved in [lineage/](lineage/). Equal modeled output is not a proof
about the concrete serializer or a future Rust implementation.
