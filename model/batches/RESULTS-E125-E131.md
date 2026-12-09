---
Type: RESULT
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, result, evaluation-algebra, validator, schema, list, e125, e131
Description: E125–E131で観測したoperation registry、finite closure、stratified negation、cross-executor validator、List pressureの詳細結果。
---

# E125–E131 Results

## Verdict

有限なE48–E124 corpusから8個のsemantic operation candidatesを抽出し、SQL／Shell／protocol
mechanismsを除外できた。finite positive closure、negative-cycle rejection、段階的dynamic Definition
validationは、同じcanonical TSV inputに対する独立SQLite／POSIX implementationsで同じsemantic
outputになった。

これはstable／minimal algebra、validator soundness、List representationを決定しない。

## Observations

### E125／E126 — Operation corpus

候補は`filter_selection`、`project_relation`、`compose_relation`、`union_set`、
`stratified_difference`、`typed_compare`、`positive_closure`、`emit_diagnostic`だった。
各entryはexperiment ID、exact relative path、specific observed operationを持つ。

`sql_join`、`sql_union`、`posix_sort`、`oidc_pkce`はmechanism／protocolとして除外した。8 deletion
controlsはfrozen witness coverageを失った。7 candidatesは二witness、`positive_closure`だけはE63の
一witnessであり、必要性signalが弱い。

### E127 — Finite positive closure

cycle、diamond、同じedge setの逆順sourcesを20 relationsへ閉包した。cycleはself reachabilityを含む
9 relationsで停止した。各SQLite rowはfinite edge trailをwitnessとして持ち、全domain valuesはinput
nodesに含まれた。edge countがfixture limitを越えたcaseは`resource-limit`だけを返し、partial closureを
返さなかった。

limit値とfinite-trail witness encodingはexperiment-localである。一般的resource policyではない。

### E128／E129 — Negation and validation

- explicit `false` -> `FalseExplicit／EXPLICIT_FALSE`;
- complete setのabsence -> `FalseByAbsence／COMPLETE_ABSENCE`;
- incomplete inputのabsence -> `Unavailable／INCOMPLETE_INPUT`。

positive recursionとstratified negative dependencyを受理した。negative edgeを含むmutual／mixed cycleは
`NEGATIVE_CYCLE`でEvaluation前に拒否した。

9 validation casesは`Stored`、`Decoded`、`WellFormed`、`Validated`へ分かれた。unknown schemaは
`Stored／retained／UNKNOWN_SCHEMA`で保存可能だがResult 0だった。valid caseだけがResult 1で、全reject
casesはpartial Result 0だった。reason tokensはbatch-local opaque tokensでありpublic error APIではない。

### E130 — Cross-executor result

SQLite recursive CTE／CASEとPOSIX awk fixed-point／branch validatorはcode pathを共有しない。両者は
positive closureのsemantic columns、accepted／rejected set、validation stage、reason tokenについて
byte-identicalだった。Prepared representationとwitness encodingは比較していない。

### E131 — List pressure

実sequence pairsを三表現へprojectして次を観測した。

| Pressure | No Core List／unordered values | Typed sequence | Sequence graph |
|---|---|---|---|
| order | collision | distinct | distinct |
| duplicate occurrence | collision | distinct | distinct |
| element provenance | collision | collision | distinct |
| concurrent edit | merge obligation hidden | divergent sequences; merge unresolved | fork observed; merge unresolved |

したがってunordered multi-valueをsemantic Listと呼べない。typed sequenceだけでもelement provenanceと
concurrent mergeは自動的に解決しない。sequence graphはfixture情報を保持したが、occurrence identityと
merge obligationのcostを持つ。採用、拒否、順位付けは行っていない。

## Executed Evidence

- frozen reports: 7;
- closure relations／statuses: 20／5;
- validation cases: 9;
- List pressure rows: 12;
- negative identities killed: EA1–EA15;
- ShellSpec: yash、dash、busybox shで各2 examples／0 failures;
- targeted root-level `model/test-e*.sh` experiment scripts: 47;
- targeted later regressions: E74–E80、E102–E110、E111–E117、E118–E124;
- Contextus dev-sh exact tools／project／tests gates: GREEN。

## Supported and Unsupported Claims

Supported:

- finite relation closureとstratified negative validationはKV／Pair physical policyを変更せず上位で実装可能;
- portable validation verdictとexecutor-local Prepared formを分離可能;
- SQLite／POSIXで同じ小さなsemantic contractを独立実装可能;
- List候補の情報損失をrepresentation collisionとして比較可能。

Unsupported:

- 8 operationsの数学的minimalityまたは完全性;
- general recursion、unbounded inputs、production resource safety;
- formal validator soundness;
- canonical encoding、Rust types、Spanner equivalence;
- List採否またはdistributed sequence merge rule。

## References

- [Plan](PLAN-E125-E131.md)
- [Acceptance](ACCEPTANCE-E125-E131.md)
- [TDD Ledger](TDD-E125-E131.md)
- [Independent Review](reviews/e125-e131-plan-acceptance-review.md)
- [Final Implementation Review](reviews/e125-e131-final-implementation-review.md)
- [Exit Audit](EXIT-AUDIT-E125-E131.md)
