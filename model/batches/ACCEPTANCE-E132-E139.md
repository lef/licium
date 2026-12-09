---
Type: ACCEPTANCE
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, acceptance, evaluation-algebra, validator, receipt, exhaustive, e132, e139
Description: E132–E139のfixture前Acceptance、negative identities、claim boundary。
---

# E132–E139 Acceptance

## Required Evidence

1. E132 generatorは288 unique case IDsを二fresh runsでbyte-identicalに生成し、tracked fixtureと一致する。
2. SQLite／POSIX validatorsは288 cases全件でindependent precedence oracleとstage、verdict、reason、
   `result_present`が一致し、reason countsはPLANの96／96／72／12／6／2／2／2である。
3. earlier-stage failureはlater fieldsの全variationに対して同じportable resultを返す。
4. case order、unrelated invalid case、unknown-schema caseの追加は既存case resultを変えない。
5. 三node六potential edgesの全64 graphをSQLite、POSIX fixed point、Warshall oracleが同じclosureへ写す。
   empty graphはcomplete／0 relations、base全体は336 relations、全到達graphは18件である。
6. 六alpha-renamings 384件、reverse-order 64件、duplicate-edge 63件はbase closureと同型または同一である。
7. closureはactive-domain外node、duplicate relation、unbounded walkを生成しない。
8. 二node dependency全81件を有限cycle oracleと二executorが同じverdictへ写し、accepted 24／rejected 57である。
9. 三node cycleは全positiveだけを受理し、negative edgeを一つ以上含む7件を拒否する。
10. negative edgeを含むacyclic graph 6件を受理し、node swapでverdictを変えない。
11. limit 8で7／8 unique edgesはcomplete、9 edgesはresource-limitだけを返す。
12. resource-limit caseはpartial relation rowを返さず、別caseを抑止しない。今回のclosure executorsは
    Prepared／Result artifactを出力語彙に持たないため、それらの失敗時抑止はこの実験の観測対象としない。
13. unknown schema Definitionはv1でStored／retained、同じpinned Definitionはv2で新receiptとしてaccept可能。
14. old receiptは残り、new receiptへ上書きまたはcurrent Semanticsで再解釈されない。
15. receiptはdefinition、Semantics、validator revision、required capabilities、output shapeへbindingする。
16. receipt存在だけではexecution eligibilityを与えず、accepted validator bindingまたは再validationを要求する。
17. SQLite／POSIX receipt evaluatorsはPLANのexact 11 scenariosでindependently authored expected
    receipt／eligibility relationsと一致する。
18. E132–E137 reportsは二fresh rootsでbyte-identicalである。
19. exact EV1–EV20 mutantsはexecutor／oracle mutation site、exposing case、専用detectorを通り、対応する
    exact rejection markerでkillされる。final reportだけの改変、generic whole-report mismatch、先行する
    unrelated failureはkill evidenceとして認めない。
20. yash／dash／busybox ShellSpec、ShellCheck、dev-sh profile、CS-MD MUST、Contextus binding、既存targeted
    regressionsがGREENで、Exit時にexperiment child processが残らない。
21. poisoned existing output rootはwrite前にstatus 73／`E132_E139_OUTPUT_NOT_FRESH`で拒否され、sentinelは
    byte-identicalに残る。
22. dedicated `setsid` aggregateを`wait`した後、そのrecorded SIDを持つprocessは0件である。

## Negative Identities

| ID | Mutation site | Exposing case | Dedicated detection |
|---|---|---|---|
| EV1 | POSIX validator precedence | `v-ok-invalid-sem-v2-*` | `EV1_STAGE_DOMINANCE` |
| EV2 | SQLite decode stage | all `v-malformed-*` | `EV2_MALFORMED_ADVANCED` |
| EV3 | POSIX unknown verdict | all `v-unknown-*` | `EV3_UNKNOWN_EXECUTABLE` |
| EV4 | SQLite refs predicate | `v-ok-ok-sem-v1-select-no-1-no` | `EV4_REFERENCE_ACCEPTED` |
| EV5 | POSIX dependency walk | `n-2000` | `EV5_NEGATIVE_SELF_ACCEPTED` |
| EV6 | SQLite dependency walk | `n-0220` | `EV6_NEGATIVE_MUTUAL_ACCEPTED` |
| EV7 | POSIX dependency-walk verdict decision | acyclic case 1 | `EV7_ACYCLIC_NEGATIVE_REJECTED` |
| EV8 | SQLite polarity load | three-cycle NPP | `EV8_POLARITY_IGNORED` |
| EV9 | POSIX resource predicate | every 8-edge case | `EV9_LIMIT_INCLUSIVE_WRONG` |
| EV10 | SQLite resource output | every 9-edge case | `EV10_PARTIAL_RESOURCE_RESULT` |
| EV11 | POSIX closure input handling | `g-03-rev` | `EV11_ORDER_DEPENDENT` |
| EV12 | SQLite closure decision keyed incorrectly on concrete node label | `g-13-pbca` | `EV12_ALPHA_DEPENDENT` |
| EV13 | POSIX closure step emits outside-domain node | `g-01` | `EV13_ACTIVE_DOMAIN_LEAK` |
| EV14 | POSIX duplicate handling | `g-03-dup-0` | `EV14_DUPLICATE_CHANGED_SET` |
| EV15 | POSIX E128 truth-status evaluator | unchanged `absent-incomplete` corpus | `EV15_UNAVAILABLE_COLLAPSED` |
| EV16 | SQLite capability predicate | all `*-unsupported-*` winning capability cases | `EV16_CAPABILITY_ACCEPTED` |
| EV17 | POSIX eligibility binding | receipt scenario 10 | `EV17_RECEIPT_GRANTED_AUTHORITY` |
| EV18 | SQLite eligibility Definition match | receipt scenario 5 | `EV18_DEFINITION_REUSE` |
| EV19 | POSIX eligibility Semantics／revision match | receipt scenarios 6／7 | `EV19_REVISION_REUSE` |
| EV20 | SQLite eligibility shape／capability match | receipt scenarios 8／9 | `EV20_SHAPE_CAPABILITY_IGNORED` |

各mutantは指定implementationのdecision pointへ注入し、oracle／expected artifactは不変とする。self-testは
指定caseが指定detectorへ到達したことと、他のdetectorが先に発火していないことを検査する。

## Claim Boundary

GREENは有限なvalidation state space、small-graph closure／negation、experiment-local resource boundary、
Validation Receipt relation／binding候補を支持する。Repository persistence／identity／retention、形式証明、production validator、stable public error API、
cryptographic receipt、List representation、Rust／Spanner executorは支持しない。
