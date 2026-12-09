---
Type: REVIEW
Updated: 2026-07-27T20:00+09:00
Status: confirmed
Tags: licium, sqlite, backend-conformance, partial-session, bc02, bc06, review
Description: BC02とBC06のSQLite partial session requirements closureに対する独立監査を記録する。
---

# SQLite Partial Session Requirements Review

## Verdict

`ACCEPT`

本判定はBC02とBC06を統合するpartial sessionのrequirements freezeだけを対象とする。
combined runtime、六つのBC02 negative execution、sealed session、profile promotion、
full Backend Conformance、public releaseは証明しない。

## Reviewed Closure

```text
requirements manifest:
  61638e1bce9b53f2a1aa264b372fad8347c778d6e4a1d430ffe6d45e1e0971d8
requirements closure verifier:
  b303242c065818440017c5cafa2e8709431311affd97836f3caa79e6202ba76c
requirements verifier:
  8b7c5556fa3414acaae580bc9703bf80d1fb96043706fcf63738fd3e9ab351fd
requirements self-test:
  c2e6cb9ab93aed738d94cbd37cbabe9ff8b6b43f13357908b2cc13b0bd395443
closure self-test:
  2d5dc31e724abdbb85fd449fe5d94436571e42b31f059887ee4ac158638c1bf0
requirements document:
  5d7bf60b685d379364aa6e5206480595151c84d065d4bc00386adc3c5dd42b87
```

requirements closureは22 filesをmodeとSHA-256で束縛する。closure verifier自身は
manifest自己参照を避けるtrusted checker boundaryであり、本reviewとprivate commitが
そのrevisionを記録する。

## Independent Findings

独立reviewerは13 new filesをread-onlyで全読し、次をauthoritative registryから
再構成した。

- 一runはBC02十scenarioとBC06五scenarioのexactly 15 scenarios;
- BC02の六global negative identities、mutants、source scenarios、evidence、
  eight-field receiptsの一対一binding;
- authoritative matrixは83 assertions、partial PASS候補は11、残り72はUNTESTED、
  二run aggregateは166 rows;
- BC02のrun-bound raw evidenceを除外し、BC06の既存六deterministic relationsを
  維持するcanonical allowlist;
- exact run／session layoutsとcopied-run、BC02 drift、BC06 drift、sentinel leakの
  四session mutants;
- synthetic data限定、private identifier禁止、separate release gateという
  public boundary。

異なるrun IDとnamespaceを使うfresh executionでも、allowlist上のBC02三filesと
BC06六filesがbyte-identicalになることを再観測した。public paragraphだけを反転して
base verifierを通すcounterexampleは、authoritative closureが
`SQLITE_PARTIAL_REQUIREMENTS_CLOSURE_FILE_DIGEST_INVALID`で拒否した。

## Evidence

```text
SQLITE_PARTIAL_REQUIREMENTS_VALID
10 SQLite partial requirements mutations detected
SQLITE_PARTIAL_REQUIREMENTS_CLOSURE_VALID
4 SQLite partial requirements closure mutations detected
CS-MD: 0 MUST errors
```

## Adjudication

`SQLITE_PARTIAL_SESSION_REQUIREMENTS_ACCEPTED`

runtimeはこのaccepted requirements closureを変更せず、六negative executionsと
15-scenario combined runnerのmissing REDから開始する。

## References

- [SQLite partial session requirements](../SQLITE-PARTIAL-SESSION.md)
- [SQLite conformance plan](../PLAN-SQLITE-CONFORMANCE-V0.md)
- [SQLite conformance acceptance criteria](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
