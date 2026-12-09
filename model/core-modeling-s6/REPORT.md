---
Type: REPORT
Updated: 2026-09-12T18:48:06+09:00
Status: draft
Tags: licium, modeling, s6, evidence, dependencies, inventory, language-neutral
Description: S6の既存検査棚卸し、紙モデルの判断理由、文書確認と未実行の境界を保存する。
---

# S6 record: paper model, not another test result

## Current outcome / 現在の結果

Inventory and bilingual paper model are complete for this stage. The principal
result is a separation of dependency discovery, traversal coverage, claim
applicability and present use. S6 does not close S4 J2 or add an executed PASS.
The closing author checks below supersede the earlier pending entry.

## Authority and checkpoints / 判断と作業順

Owner approved inventory, plan and bilingual paper model only. Starting parent
is `d6bf228f`. Expected-first PLAN is committed as `ba2fdd1e`, before model writing.
The existing user change `.codex/config.toml` is excluded from task commits:
SHA256 `014c8e21e81f6c2c38be2ebe825ec49d30c4db1fc7fb8a020c3a832b1c502887`.

cs-query recall preceded scoped code inspection. Selected resolved design refs:
S2 `b36ef59`, S4 `935c239`, schema-as-data `de5a77d`; also inspected current S5
feedback, PLAN, REPORT and the model-feedback template. Resolved experiment
contracts `735f36a` and `3268a4b` establish the existing evidence boundary.
Historical schema-as-data discussion is background, not adoption of its older
Pair/Tuple questions as current policy.

## Source inventory / 棚卸し

All rows below are read-only inspection of the named source, not reruns or an
exhaustive search for every possible validator. Git blob hashes bind exact bytes,
not Licium encoding or cryptographic trust. Links point to the working paths;
the full hashes identify the inspected revisions independently of later edits.

| ID | Source | Git blob |
| --- | --- | --- |
| I01 | [E125 POSIX validator](../evaluation-algebra-validator/bin/posix-validator.sh) | `0c837c4b16a5d96ef446696e23cf2d85bd97a06b` |
| I02 | [E132 POSIX validator](../evaluation-algebra-validator/adversarial/bin/posix-validator.sh) | `45f7c71b13a6d5f45a68d4d7f28df6bb97aa7200` |
| I03 | [E132 POSIX closure](../evaluation-algebra-validator/adversarial/bin/posix-closure.sh) | `2aab3542d7e941a7fd019b3b8ef2788544094e13` |
| I04 | [E132 POSIX Receipt](../evaluation-algebra-validator/adversarial/bin/posix-receipt.sh) | `2946e9b44b0c0d888d5cccf1773ccb0fec218dce` |
| I05 | [E140 POSIX validator](../receipt-six-peer-convergence/bin/validate-posix.sh) | `6a944d4995153f57a9910ec2a5c6de47e9cd0a1c` |
| I06 | [E140 SQLite validator](../receipt-six-peer-convergence/bin/validate-sqlite.sh) | `b3e74b8aa5e5f8e4aee0dc3fdc43bd578fb9d467` |
| I07 | [E140 POSIX eligibility](../receipt-six-peer-convergence/bin/eligibility-posix.sh) | `083ef0aa5316de416c1de249532cb2a1ecc454ac` |
| I08 | [E156 / E161 POSIX evaluator](../public-candidate-semantics/bin/evaluate-posix.sh) | `6877a5d1f3a9e63c57a7ec3e26b10c3f47f896f7` |
| I09 | [E156 binding fixture](../public-candidate-semantics/fixtures/e156-version-cases.tsv) | `5f089193d63f5f852a6ff136ec2dfc8080059dc9` |
| I10 | [E161 Definition fixture](../public-candidate-semantics/fixtures/e161-definitions.tsv) | `4ac0f244d160bb0879b1329e11ecf6c8dcdb2a33` |
| I11 | [Integration kernel](../core-v1-integration/bin/kernel.sh) | `f4e1cec96e9422dfc5a04a4ae3b05be321f773ea` |
| I12 | [S5 input helper](../core-v1-integration/lib/evaluation-input.sh) | `3d4a6acbcbc37b0ec3e58defbc15f65131b0035b` |

I01–I02 compute validation stages from fixture properties. Required-ref availability
is an input column, not derived there from arbitrary nested Definition data.
I03 really computes a transitive relation; do not reduce it to a hardcoded result.
Its edge discovery, however, is supplied separately. Reachability correctness and
the completeness of semantic reference discovery are distinct obligations.

I04 joins scalar claims, producer evidence, bindings and capabilities. I05–I06
classify validation events using explicit Definition schema/class columns;
I07 additionally checks Root/Definition presence, Receipt closure shape and
capability equality. These do not implement arbitrary transitive schema discovery.
No conclusion about every sibling SQLite eligibility implementation is implied.

I08's E156 block reads request and claim fields through column 19; I09's column
20 is `receipt_closure_ref`, not inspected by that decision. E161 joins declared
understanding by Definition/Semantics/validator/shape to explicit Receipts and
preserves an earlier Receipt's presence. Neither block is a dynamic dependency
collector. This refines the evidence scope, not the existing PASS interpretation
for tests of explicit binding comparisons. Other I08 experiment blocks were not audited.

I11's `validate_definition` checks a Root, the Definition role and the supported
target, then creates Receipt rows from a fixed template. Its command accepts a
Root; that does not establish general Source-independent validation. S6 specifies
that independent role as a restricted model and leaves its implementation mapping
open. I12 captures a requested Root/member slice and checks declared capabilities
at use; it is not a schema validator or a complete dependency extractor.

## Design decisions and rationale / 紙モデルで分けたもの

- Keep immutable D0→SCH0→META0 pinned when new revisions arrive. Reinterpreting
  D0 through ambient current would defeat historical deterministic evaluation.
- A new D1 or different explicit validation conditions are a different subject,
  even if a resulting Identity View happens to match. Equal output is insufficient.
- Compare complete resolved Pair content, not counts, IDs alone, or a closure
  label. Distinguish raw multivalue storage from ambiguity in a checked role.
- Separate dependency coverage from traversal of already supplied edges, and
  from current Receipt acceptance / execution capability. Do not bind every
  Definition claim to every Source Root or claim universal minimal dependencies.
- Restrict the first model to explicit finite references under pinned interpretation.
  Record the negative-query counterexample rather than pretending an object read
  list is sufficient for arbitrary validation. General schema discovery and
  validator truth remain assumptions, not an obligation proved by definition.

## Scenario correspondence / 期待シナリオの対応

The JA and EN documents share S6-01–S6-12. These are twelve scenario families,
not twelve executed tests: S6-08 and S6-11 include independent variants, and
S6-12 is an out-of-fragment counterexample, not a normal implementation contract.

| Families | Principal existing connection | What a later stage must add |
| --- | --- | --- |
| 01–03 | S4 B2, E161 explicit revisions | Same-subject reuse and new-subject refusal with actual dependency slices |
| 04–06 | E125 required-ref, E132 closure | Derive edges from input; independent full edge/slice oracle; missing-target repair |
| 07–08 | S2 resolved roles, E156 exact binding | Same-ID different content; changed interpretation/conditions without claim rewrite |
| 09–11 | S2 V1–V4, E140 eligibility, S5 | Separate claim match, Source completeness and current use; explicit adapter mapping |
| 12 | S4 J2's residual dependency question | Choose scope/absence dependencies before extending beyond explicit references |

No executable fixture or new script is supplied. Paper Source R0/R1 and
Alice/Alicia illustrate separation from Result reuse; full downstream expected
Identity/provenance is not specified or executed here. A later TDD plan must
map those to existing independent fixtures rather than fabricate observation coverage.

## Author corrections / 作成時の訂正

The first handwritten prose counted the complete closure as 11 Pairs and its
missing-META0 slice as 9. The enumerated sets are actually `3+3+2+2=10` and
`3+3+2=8`. Both language documents are corrected; their Pair sets, four expected
edges and outcomes are unchanged. This was a paper arithmetic correction before
any test execution, not a RED/GREEN finding or changed historical expectation.

## Checks and stopping boundary / 確認と停止点

Pending at this entry: CS-MD/links, mechanical bilingual table/label comparison,
source-hash recheck and scoped diff check. Later entries record the actual results.
No independent reviewer is claimed. No implementation, TLC, Rust, heavy process,
new primitive, Version operation, push or public sibling change is authorized here.
S4 J2 remains open. Further implementation is a separate owner decision.

### Closing author checks — 2026-09-12

- Five Markdown files checked with `.contextus/runtime/bin/cs-lint --format=jsonl`:
  this PLAN/REPORT, both S6 design documents, and `docs/DESIGN.md`. Exit 0,
  **0 MUST errors; 205 SHOULD warnings**, all CSMD106 recommending blob links.
  Human navigation links remain paths; the inventory separately fixes source blobs.
- Mechanical comparison of both design documents: all twelve ordered scenario
  labels match, as do all eight complete input/reference table rows (translated
  "none" labels accounted for). Arithmetic from the enumerated values confirms
  D0=10 Pairs, D1=10 Pairs, missing-META0=8 Pairs. This is document checking, not
  execution of Collect, Validate or Reuse. Author reading also checked matching
  assumptions, state changes, exclusions and the out-of-fragment counterexample;
  it is not independent semantic review or translation certification.
- All twelve inventory hashes match `git hash-object` of the inspected paths.
  A draft placeholder for I04 was replaced with its full measured blob before
  this check. No implementation source or historical fixture was edited.
- Whitespace checked on all five files via `git diff --no-index --check /dev/null
  <file>`: no diagnostics. The first shell wrapper incorrectly treated the
  no-index difference status 1 as failure and stopped without diagnostics.
  The corrected check distinguishes that status from whitespace diagnostics
  and errors; all five files were then checked. This is a check-wrapper correction,
  not a semantic RED or an ignored failing test.
- User configuration SHA256 remains the starting value. The only existing
  document edited is the DESIGN index: metadata plus an additive S6 progress
  paragraph. Earlier results and unresolved statuses remain with their chronology.

No executable, test server, TLC process or agent was started; no heavyweight
suite, Rust work, public preparation, push, or Version operation was performed.
The next useful decision is whether to connect a small reference-discovery and
claim-matching adapter to the existing closure computation using TDD. That work
has not begun; this stage stops with its paper boundary and source inventory.

## References

- [Expected-first S6 plan](PLAN.md)
- [S6 Japanese paper model](../../docs/core-modeling-dependency-reuse-s6.ja.md)
- [S6 English paper model](../../docs/core-modeling-dependency-reuse-s6.en.md)
- [Fixed S4 J2](licium-private:935c239)
- [S5 feedback](../../docs/model-to-implementation-feedback.en.md)
- [S5 recorded results](../core-modeling-s5/REPORT.md)
