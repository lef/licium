# Multi-head rules: TLAPS proofs

Two small TLA+ models of what a peer does when a lineage has more than one
Head, and the TLAPS proofs about them. This is follow-up work to the package
in [`../tla/`](../tla/) and is separate from it.

| File | What it is |
|---|---|
| `Versions.tla`, `VersionsProof.tla` | The rule that works on received versions. 86 proof obligations. |
| `Published.tla`, `PublishedProof.tla` | The rule that also requires publication evidence. 94 proof obligations. |
| `x86_64-rerun/*.stderr` | Output of the run described below. |

## What is proved

For any finite set of peers and any finite set of branches:

- the result a peer computes depends only on the set it has received
  (`EvalOnlyCut`), so two peers that have received the same set compute the
  same result (`SameCuts`);
- receiving something again does not change the result (`Duplicate`,
  `ReplayPreservesSemanticState`);
- a peer never reports a Head it has not received (`NoPhantomThroughout`),
  and the Heads it reports are exactly the frontier of what it received
  (`ExactThroughout`).

The modules contain no `AXIOM`, no `OMITTED` step and no module-level
`ASSUME`.

## What is not proved

- The shape is fixed: one Base, N branches from it, one Merge of all
  branches, and one Foreign root. This is not an arbitrary DAG.
- Order independence is close to structural here: the inbox is a set and the
  result is recomputed from it each time. The parts with content are the
  no-phantom and exact-frontier properties.
- These models are not connected to the agreement proofs in `../tla/` by a
  refinement. A separate, conditional bridge exists; its records are in
  [`../multihead-bridge/`](../multihead-bridge/).
- Nothing here is about liveness, about a network, or about an
  implementation.

## Run

With a `tlapm` binary on the path, from this directory:

```text
tlapm --stretch 4 --nofp --threads 1 VersionsProof.tla
tlapm --stretch 4 --nofp --threads 1 PublishedProof.tla
```

`../reproduce-tlaps.sh` downloads a `tlapm` build into its work directory;
that binary can be used here too.

On 2026-12-09, on Linux x86_64 with the rolling `1.6.0-pre` build (tlapm
`f2d6489`), both ended with exit 0 and `All 86 obligations proved` and
`All 94 obligations proved`, in a few seconds each. That build is replaced
upstream from time to time, so a later build may behave differently. The
original runs were on Linux ARM64 with an earlier build and gave the same
counts.

These models and proofs were written mostly by LLMs (mainly Codex) and
re-run as above.
