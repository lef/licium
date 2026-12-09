---
Type: SPEC
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, protocol-neutrality, evidence, experiment
Description: E118–E124の固定protocol-neutral consumer contract。
---

# Protocol-Neutral Evidence Contract

consumerはtab-separated eleven-role recordsを受け取る。列はEvidence ref、Entity ref、predicate、
value type、value、occurrence ref、Binding ref、input Root ref、Definition ref、executor capability ref、
provenance refの順である。この形式と語彙はexperiment-localである。

`view`はEntity ref、predicate、type、valueの集合をC localeで整列する。`evidence`は残る根拠rolesを
Evidence refごとに保持する。`all`は両方へrole prefixを付ける。literal equalityだけでEntity refsを
統合しない。空入力、不完全record、同じEvidence refに異なるbytesを与えるcollisionを拒否する。

consumerはprotocol、crypto、Trust、AALを解釈しない。adapterが主張するmappingの正しさも証明しない。
