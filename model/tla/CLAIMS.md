---
Type: EVIDENCE
Updated: 2026-12-02T14:02:00+09:00
Status: pre-rust-candidate
Tags: licium, evidence, scope
Description: What the reproducible candidate establishes and what remains open.
---

# What was checked / 何をどこまで検査したか

| Kind / 種別 | Claim / 主張 | Where to check / 確かめ方 |
|---|---|---|
| Experiment on saved evidence / 保存記録の実験 | Healthy and faulty calls have identical modeled status, stderr and 89 stdout bytes; their local and borrowed inputs differ. Edits to the borrowing declaration can be detected without changing the displayed answer. | [README §1](README.md), [checker](readback/check.awk), [literal bytes](readback/oracle.tsv). Checks specific fields of three excerpts. No JVM, new search or actual identity transaction. |
| Bounded model exploration / 有界なモデル探索 | In the normal two-peer fixture N, both configured invariants hold over 68,041 distinct states (203,441 generated; queue 0; depth 24). Eight healthy reachability cases and five seeded faults each stop at their named target. Only N exhausts its search. | [README §2](README.md), [normal judge](tlc/P4Judge.tla), [transitions](tlc/P4Candidate.tla), [independent expected values](tlc/P4Expected.tla), [exact case matrix](tlc/cases.tsv). A witness stop (TLC status 12 here) is not a proof of absence. |
| Proof checking / 定理の検査 | Four model targets: local successful evaluation, agreement under the stated equal-input hypotheses, independent histories and the effective cut. The proof input substitutes three operator parameters for concrete recursive definitions. Read each proposition **with its premises**. | [README §3](README.md), [individual proofs](successor/tlaps/proofs/), [exact substitution](successor/tlaps/lineage/three-spans.diff), [procedure](successor/tlaps/README.md). A theorem over this model does not verify Rust or the correctness of a physical storage backend. |
| Open / 未証明 | No general consensus, eventual convergence, arbitrary cache-origin guarantee, or proof that adding an irrelevant row always preserves the complete payload while changing its input record. | None of those claims follows from the identical bytes, a finite witness, or the four supplied proof targets. No such theorem or production implementation is offered here. |

**日本語での読み方。** 手順1は記録の読み戻し、手順2は有限の入力・状態遷移に対する新規探索、手順3は記述した命題の検査です。正常系の探索では各状態の出力を全部ダンプしたわけではありません。また、二つの拠点が同じ入力から同じ評価を返せることと、両者がいつか同じ入力に収束することは別です。借用が欠陥なのはこの例で**ローカルな入力だけ**を使う約束だからで、同期や他拠点からの受信一般が禁止という意味ではありません。

**Reading the boundary.** The saved-data experiment compares modeled outputs and attempts; it does not observe physical reads or authenticate where a byte came from. The fresh search checks the pinned model. The checksums bind the files to this distribution for comparison; they neither sign the distribution nor certify a trust framework.

## References

- [Bilingual reproduction guide](README.md)
- [Source manifest for TLC](tlc/source.sha256)
- [Source manifest for TLAPS](successor/tlaps/source.sha256)
