---
Type: PLAN
Updated: 2026-09-10T08:40:00+09:00
Status: active
Tags: licium, modeling, s4, feedback, contract, language-neutral
Description: S3の支持範囲と反例を既存の契約候補、再利用可能な操作列、未完の実装対応義務へ戻す段階。
---

# S4: return model-checking evidence to implementation obligations

## Scope / 範囲

The user approved S4 after discussing verification investment and the need to
feed TLC results back into Core. Produce bilingual design feedback and four
language-neutral regression recipes, not a new evaluator or test framework.
Preserve previous documents, model code, configs, expected values and raw runs.
No Rust, further TLC exploration, proof-tool installation, heavy suite, public
operation, Version assignment/freezing or push. Stop after presenting S4.

今回の成果は「既存契約の支持・精密化・未決事項」を分けた日英文書と操作列である。
操作列を書いたことを新しい実装テストのPASSと数えない。モデルの補助変数をCoreへ昇格させない。

## Expected deliverables / 作成前の終了条件

1. B1 input continuity, B2 validation/use conditions, and B3 complete
   observations map to existing candidate clauses and fixed evidence refs.
   Classify support, clarification and open implementation choices separately.
2. T01 old-Head success, T02 latest substitution, T03 capability failure and
   T04 checked-Boolean misuse preserve the actual S3 action orders. T02's
   Head advance precedes Open/Check; do not replace it with T01's order.
3. Each recipe specifies preconditions, operations, exact View/provenance and
   input bindings, failure/absence observations, permitted state changes,
   original raw evidence, and the disposition for a future implementation.
4. Separate portable Result content from test-only observations of consumed
   inputs, executor capability and local state. Preserve source-independent
   Definition Receipt reuse; do not require every Receipt to pin a Source Root.
5. Preserve held-resource implementations as an untested alternative to
   use-time rechecking. A changed latest configuration is not necessarily loss
   of held capability. Core gains no lease primitive or revocation policy.
6. List remaining implementation correspondence obligations: split reads and
   computation, dynamic dependency extraction, real capability evidence,
   physical representation and future adapter/oracle mapping. Do not silently
   make Use atomic in an implementation or claim universal equivalence.
7. Add navigation from DESIGN, staged plan, S3 result, lifecycle contract and
   schema/Rust boundary. Historical conclusions and prior tests remain intact.
8. Check document structure/references with CS-MD 0 MUST, bilingual identifiers
   and recipe correspondence, source/run bindings, trace observations and an
   explicitly scoped whitespace check. Use only low-cost read-only checks of
   existing traces; do not rerun TLC or call conformance suites.
9. Preserve verification outcomes and corrections in REPORT.md. Commit this
   plan before the feedback artifacts; commit only this task's paths with jj,
   excluding the pre-existing change in .codex/config.toml. No independent
   review or full Contextus/dev-sh conformance is claimed.

## Evidence / 根拠

- [S1 staged plan at S3 closure](licium-private:c859a9d)
- [S2 role and implementation boundaries](licium-private:b36ef59)
- [S3 results at task start](licium-private:735501b)
- [Candidate lifecycle clauses CC01–CC12](licium-private:8860159)
- [Schema/Rust validation boundary](licium-private:eabfef2)
- [E148 Receipt placement and execution capability](licium-private:f0a1d46)
- [E156 Acceptance and corrections](licium-private:d7cccec)
- [E194–E197 observation/oracle corrections](licium-private:cfb8c7a)

This is the next stage of the existing modeling plan, not a release or an
additional E-number batch. Tool selection remains deferred; the output should
be useful without depending on Aeneas, Creusot, Lean, Rust or TLA+ syntax.
