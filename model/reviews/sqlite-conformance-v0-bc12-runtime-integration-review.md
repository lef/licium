---
Type: REVIEW
Updated: 2026-07-29T11:28+09:00
Status: active
Tags: sqlite, backend-conformance, bc12, runtime, closure, session
Description: BC12 combined 83/83 runtime integration、current-source closure、session bindingの独立read-only reviewを保存する。
---

# SQLite Conformance v0 BC12 Runtime Integration Review

## Scope

BC12 standalone runtimeをcombined SQLite partial sessionへ統合したworking copyについて、
separate read-only reviewer subagentへ次の検査を依頼した。

1. raw seal、normalization、coverage、oracleのruntime再計算;
2. witness、Conflict、Publication三protection subcontrolsの実行;
3. 87 scenariosと83 assertionsの算術;
4. fake all-PASS reportのfail-closed gate;
5. sealed artifactとcurrent source closureのbinding;
6. session outer receipts、canonical comparison、aggregate dispositionsのbinding;
7. profile `supported`とdemonstrated conformanceのclaim boundary。

reviewerはファイルを変更せず、public promotionも許可されなかった。

## Reviewer Provenance

```text
reviewer role:  bc12_requirements_review
execution:      separate Codex subagent over the shared working tree
write scope:    none
public scope:   none
```

これは外部third-party reviewまたは最終sealed sessionのindependent exact-report review
ではない。initial dispositionとCorrection後のre-review outputを本recordとTDD R131へ
転記する。CS-MD frontmatterの`Status: active`はdocument lifecycleであり、
review dispositionの`ACCEPTED`は本文で保持する。

## Initial Disposition

初回判定は次だった。

```text
high:   1
medium: 1
low:    0
REVIEW_CHANGES_REQUESTED
```

high findingは、runnerがadapter／profile／runner／SUT closureとcontract digestsを
`run-metadata.tsv`へ保存する一方、run verifierがcurrent sourceからexpected metadataを
再構築していないことだった。artifact-local payload manifest、report、outer receiptが
自己整合すれば、source Aのsealed sessionをclosure-tracked source Bで再利用できた。
full gateはcurrent profileとartifact sessionを別々に検査するため、この差を閉じなかった。

同じ監査で、sqlite-partial sessionがrun A／B outer receipt、canonical comparison、
aggregate dispositionsの四digestをmetadataへ生成する一方、session verifierがそれらを
再計算していないことも確認した。

medium findingは、profileがBC01–BC12を`supported`と宣言した時点で、TDD evidenceはまだ
BC12 standalone runtimeに限定されていたことだった。profile self-testの83-PASS
dispositionsはstatic materializer由来であり、sealed full sessionではなかった。

## Confirmed Positives

初回reviewは次を確認した。

- BC12 runtime verifierはdownstream processingより先にraw sealを再検査する。
- normalized observation、coverage、oracleをruntime sourceから再生成する。
- protection bypassのwitness、Conflict、Publication三subcontrolsをstandaloneとcombined
  controlsの双方で実行する。
- combined requirementsは87 scenarios、83 assertionsをexactに固定する。
- fake 83-PASS reportだけでは`FULL_GATE_SESSION_INVALID`となる。

これらのpositive findingはhigh／medium findingを相殺しない。

## Accepted Correction

high findingに対し、run verifierがcurrent adapter `describe`、artifact kind、run identity、
side、runnerと同じcontract inventoryからexpected metadataを独立に再構築し、
artifact `run-metadata.tsv`へbyte-exactに比較するよう変更した。

source-A baseline artifactを保持したまま、copyしたsource Bのclosure-tracked contractへ
意味不変な空行を追加するnegative identityをself-testへ加えた。期待markerは次である。

```text
SQLITE_PARTIAL_RUN_METADATA_CLOSURE_INVALID
```

session coreはrun A／B outer receipt、canonical comparison、aggregate dispositionsの
四digestを再計算し、session metadata全体へbyte-exactに比較する。session metadata改竄の
期待markerは次である。

```text
SQLITE_PARTIAL_SESSION_REPORT_BINDING_INVALID
```

medium findingに対し、profile `supported`を実装可用性として明示し、conformance達成とは
分離した。full conformanceには83／83、current-closure two-run sealed session、
independent exact-report reviewのすべてを要求する。

## Re-review

Correction後に同じscopeを再検査した結果は次だった。

```text
high:   0
medium: 0
low:    0
ACCEPTED
```

reviewerは、current metadataのbyte comparisonがsource Aからsource Bへのfalse-greenを
閉じること、session四bindingsがexactに再計算されること、run negativeが実際の
source-B reuseを、session negativeがbinding metadata改竄をinstantiateすることを
確認した。touched shell filesのsyntax checksもGREENだった。

## Claim Ceiling

このreviewはBC12 runtime integrationとclosure／session-binding correctionを受理する。
修正後のfull sealed session、二つのindependent pinned 83／83 sessions、
Public Reviewer v3、public promotion、SQLite一般、Spanner、production readinessを
単独では受理しない。

## References

- [SQLite Partial Session](../SQLITE-PARTIAL-SESSION.md)
- [Runtime TDD Ledger](../TDD-SQLITE-CONFORMANCE-V0-RUNTIME.md)
- [SQLite Conformance Acceptance](../ACCEPTANCE-SQLITE-CONFORMANCE-V0.md)
