---
Type: REPORT
Updated: 2026-09-10T08:45:00+09:00
Status: draft
Tags: licium, modeling, s4, feedback, evidence, history
Description: S4の文書化、既存traceとの照合、未実行境界と確認履歴を加算保存する。
---

# S4 feedback work record / S4還元の作業記録

## Initial state and authority

Parent at task start: `556acec9`. The working copy already contained a user
change in `.codex/config.toml`; it is outside this task and excluded from commits.
The user approved the proposed S4 feedback, not Rust or another model run.

`56be107e` committed PLAN.md before the feedback artifacts. Its CS-MD check
reported 1 file / 0 MUST / 0 SHOULD. A committed-file whitespace check passed.
S3's raw-evidence formatting exception remains historical and unchanged.

The main agent read project instructions and resolved the plan's evidence refs
through cs-query. E148's later closure/corrections, E156 Acceptance addenda,
and E194–E197 corrections were read with their earlier text retained. S3 source
and actual traces were read; the earliest latest mutant advances Head before
Open, unlike the healthy Head-advance witness.

## Authored artifacts and intended meaning

- Bilingual design feedback maps B1–B3 to existing clauses, gives exact shared
  fixture meanings and four language-neutral recipes, and leaves J1–J5 open.
- `traceability.tsv` is a document navigation/evidence map, not a Core wire
  encoding or a new test runner. Its four future adapter statuses are all
  `UNEXECUTED`. Columns and tokens are literal tab-separated ASCII with one
  header and no embedded tabs/newlines; action-order `>` is explanatory.
- The S3 model remains blob `8c40845182e6cb12828e8700793893b9f5c72198`.
- No new executable, evaluator, fixture behavior, Rust, TLC, proof assistant,
  backend-conformance run or previous heavy suite is introduced.

S4では三境界、四操作列、五つの未完の接合義務を成果として残す。新しい実装PASSを
数えず、S3の証拠を参照する。モデル補助変数、lease、error enum、public methodsを
Coreへ昇格させない。Definition検証とSource完全性も別のままにする。

## Pending verification at initial draft

Source/trace bindings, exact recipe observations, bilingual correspondence,
navigation, CS-MD, whitespace and additive-only history checks are pending at
this entry. Subsequent entries record actual results and supersede this status.
No independent reviewer or acceptance verdict exists for S4.

## Feedback artifact checkpoint

`29e15a89` committed the bilingual feedback, trace map, initial record and
navigation addenda. The original lifecycle clauses and other historical bodies
remain present; nine existing documents change only Updated metadata and add
new paragraphs. No existing model/test source, fixture, expected or raw run is
modified. `.codex/config.toml` remains outside that commit.

Author review explicitly distinguished:

- B1/B3 support for existing conditions from the still-open B2 choice of use
  point/resource lifetime; no new stable Core contract is enacted.
- Whole View/provenance and Pins expectations from local capability/consumption
  observations used by a test adapter; no new portable executor metadata.
- Source-independent Definition validation from Source completeness. S3's
  singleton Definition does not establish general dynamic Receipt reuse.
- T01's Check-before-Receive from T02's Receive-before-Open; they are not a
  same-schedule differential pair. A future normal control for T02 is required,
  not claimed as a newly executed implementation result here.
- T03's resolved/attempted-use input from a successful computation; capability
  loss does not erase the Receipt or invent a successful empty Identity.
- Genuine resource loss from changes to latest configuration while held
  resources remain usable. Interleaving exclusion needs correspondence evidence,
  not an unexecuted-case PASS or a deliberately weakened implementation.

One clarification was added during author review: S3 does not vary read mode.
The recipes map it to an exact stored read, without claiming published-mode
selection/acceptance coverage. This was a scope clarification, not a failed
model run or changed expectation. No independent review is implied.

## Low-cost verification observations

The initial 13-document CS-MD check reported **0 MUST / 257 SHOULD**; all SHOULD
diagnostics were CSMD106 relative-link preferences. Tool identity:
`cs-md-tools release-20260723T234709Z`, source
`ae33143b69d35862301828895c7013f6087b4780`, tested CS-MD spec 0.0.1.
That tool identity does not assign a Licium Version.

| Check | Observed outcome | Not established |
| --- | --- | --- |
| Five S3 source manifests | All seven entries per run match current files: 35 hash comparisons | No new model exploration or real backend check |
| Existing observe.awk over four retained logs | Four CONCRETE_TRACE_MATCH outcomes, five states each | Not a new evaluator, universal theorem, or full automatic comparison of every field |
| Trace map | Four original raw Git blobs match; four exact action sequences match; four future statuses remain UNEXECUTED | No cross-language adapter execution |
| Bilingual identifiers | B1–B3, T01–T04 and J1–J5 match in order | No proof of translation equivalence |
| Bilingual expected relation rows and fixed refs | R0/R1 View/provenance table rows and fixed reference sequence match exactly | No implementation-generated output compared |
| Author comparison | Shared facts, Pins, full final View/provenance, input sets, capability/Head and permitted inventory deltas agree with S3 source/raw states | Not independent review or an automated complete trace oracle |
| Existing-body preservation | No removed body lines; nine Updated metadata replacements only | Not a repository-wide document consistency review |
| Whitespace | Task-scoped authored docs and S4 table pass | S3's retained raw-output whitespace exception is not reclassified as passed |

Trace-map checks returned the following actual source sequences:

```text
T01  Init>Open>Check>Receive>Use       healthy-reachability       UNEXECUTED
T02  Init>Receive>Open>Check>Use       defective-counterexample   UNEXECUTED
T03  Init>Open>Check>Configure>Use     healthy-reachability       UNEXECUTED
T04  Init>Open>Check>Configure>Use     defective-counterexample   UNEXECUTED
```

UNEXECUTED refers to future implementation adapters, not the original S3 runs.
The raw Git blobs for these sequences are in the committed traceability.tsv.

### Repeating the read-only evidence checks

Run from the private repository root. The following does not start Java/TLC,
create a new run directory, or modify the retained logs:

```sh
set -eu
for name in normal-002 mutant-latest-001 mutant-checked-001 witness-old-head-001 witness-capability-failure-001; do
    sha256sum -c "model/core-modeling-s3/runs/$name/source.sha256"
done
for name in witness-old-head mutant-latest witness-capability-failure mutant-checked; do
    awk -v case_name="$name" -v state_file=/dev/null \
        -f model/core-modeling-s3/observe.awk \
        "model/core-modeling-s3/runs/$name-001/guard/command.log"
done
sed '1d' model/core-modeling-s4/traceability.tsv |
while IFS="$(printf '\t')" read -r recipe boundaries run raw blob sequence kind future; do
    test "$(git hash-object "$raw")" = "$blob"
    actual=$(awk '/^State [0-9]+:/ { op=$3; sub(/^</,"",op); if (op=="Initial") op="Init"; printf "%s%s",sep,op; sep=">" } END { print "" }' "$raw")
    test "$actual" = "$sequence"
    test "$future" = UNEXECUTED
    printf '%s\t%s\t%s\n' "$recipe" "$actual" "$future"
done
```

The source manifests retain their original absolute paths, so these checksum
commands assume the existing workspace location. This limitation does not make
the recipe's semantic requirements dependent on that physical path.

## Current disposition / 現在の判断

S4 closes the feedback task, not the implementation correspondence obligations.
Keep the direction, retain B1–B3 and T01–T04 as design/test assets, and leave
J1–J5 explicitly open. No further model enlargement or proof-tool selection is
needed to complete this stage. A future implementation must choose how to meet
the obligations; S4 does not choose its API or silently implement it.

三境界・四レシピを既存契約へ戻したことで、次に何を実装し、何を観測すべきかが具体的になった。
五つの接合義務は未証明のまま明示する。新しい実装テスト、TLC、Rust、proof tool、heavy suite、
public操作、pushは行っていない。既存テストの退役やexpectedの変更もない。
独立reviewのACCEPTED、full Contextus/dev-sh conformance、Version割当・凍結は主張しない。

## Final document closure

After adding the verification record and read-mode clarification, the same
13-document check again reported 0 MUST / 257 SHOULD, all CSMD106. The scoped
whitespace check passed, S3's entire artifact directory had no diff from
`556acec9`, and the pre-existing config bytes matched the task-start checksum.
The task commits exclude that config change. These are documentation/evidence
checks, not new Core test results. S4 stops here with J1–J5 open and no push.

## References

- [Expected-first plan](PLAN.md)
- [Japanese feedback](../../docs/core-modeling-feedback-s4.ja.md)
- [English feedback](../../docs/core-modeling-feedback-s4.en.md)
- [Trace map](traceability.tsv)
- [Fixed S3 report](licium-private:735501b)
