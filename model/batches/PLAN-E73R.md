---
Type: PLAN
Updated: 2026-07-26T19:20:00+09:00
Status: active
Tags: licium, model, e73r, retention, placement, archive, tdd
Description: E73 exploratory prototypeを保存し、GC-free方針に沿うwitness-derived active-placement releaseをAcceptance-firstで再検証する。
---

# E73R Retention Witness and Placement Release Plan

## Goal

E73のpositive prototypeとchanges-requested監査を削除せず、次の狭い問いを
正規のTDD履歴で再検証する。

> Canonical historyを削除せず、ordinary witness、unresolved Conflict、
> in-flight Publication、policy window、verified archiveから、active
> placementをreleaseしてよいかを導出できるか。

対象はcanonical objectのGCではない。`release-eligible`は、別のverified
archiveに再構成可能なbytesがあり、対象active placementを外してよい候補で
あることだけを意味する。

## Why E73R

E73 commit `589ef59`は五positive relationsを再現したが、以下を満たさない。

- PLAN、Acceptance、expected、implementationが同一commitで、REDがない。
- 五negative identitiesがない。
- Conflict／inflight protectionをsource eventから導出せず、同名witnessを
  入力して読み返す。
- forget、policy window transition、archive verificationを観測しない。
- canonical deletionとplacement releaseを区別しない。

E73Rは過去のREDを捏造せず、E73をexploratory evidenceとして保持する。

## Method Boundary

- SQLite、POSIX sh、sed、awk、sort、diffだけを使う。
- expected relationsをsource、evaluator、mutantより前にcommitする。
- Acceptance freeze、RED、GREEN、negative、REFACTORを別commitにする。
- Conflictとin-flight protectionはasserted witnessではなく、それぞれ
  Conflict stateとPublication stateから導出する。
- wall clock、`rowid`、backend order、physical DELETEをsemantic inputにしない。
- public repositoryは変更しない。

## Evaluation Questions

### Q1 — Protection derivation

ordinary active witness、unresolved Conflict、pending Publicationを異なるsource
factsから同じprotection relationへ導出できるか。

### Q2 — Forget is not deletion

accepted forget eventがあってもcanonical presenceは変わらず、別のprotection
またはpolicy／archive条件がplacement releaseを独立に決めるか。

### Q3 — Window boundary

同じpinned sourceについて`before`、`boundary`、`after`を比較し、windowを
wall clockなしで明示的に判定できるか。

### Q4 — Archive prerequisite

active placement releaseにはverified archiveからのreconstruction availability
が必要であり、unverified archiveは十分でないか。

### Q5 — GC-free boundary

全評価後もcanonical object inventoryが不変であり、実験がdelete／prune APIを
導入しないことをstaticかつruntimeに確認できるか。

## Candidate Relations

1. derived protections;
2. placement decisions by explicit policy phase;
3. forget-event consequences;
4. archive reconstruction availability;
5. canonical inventory.

## Non-claims

- canonical archive delete、reachability GC、legal eraseを設計しない。
- verified archiveの暗号的完全性、耐久性、WORM性を証明しない。
- reader coordination、distributed consensus、replica protocolを設計しない。
- policy phaseをwall clockへ割り当てない。
- fixture table、reason token、SQLをCore schemaまたはRust APIにしない。
- release candidateを自動実行すべきだとは主張しない。

## Exit Gate

- Acceptanceの五relationsと六negative identitiesがGREEN。
- protection inputの非循環性をstatic assertionする。
- targeted runnerの前後でcanonical inventoryが同一。
- E73および全main experiment regressionがGREEN。
- Results、Exit Audit、final reviewがsupported／unsupportedを分離する。
- CS-MD MUST 0、shell syntax、whitespace、private remote parityを確認する。

## References

- [E73 Plan](PLAN-E73.md)
- [E73 Acceptance](ACCEPTANCE-E73.md)
- [E73 Spark Implementation Audit](reviews/e73-spark-implementation-audit.md)
- [GC-free Epoch Conclusion](../docs/pair-tuple-gc-free-epoch-conclusion.en.md)
