---
Type: REVIEW
Updated: 2026-07-29T09:50+09:00
Status: accepted
Tags: sqlite, backend-conformance, bc11, runtime, replay, integrity
Description: BC11 SQLite runtimeとBC01–BC11 combined partial-sessionに対する独立read-only reviewと誤読訂正の記録。
---

# SQLite Conformance v0 BC11 Runtime Review

## Scope

agy Claude Opus 4.6 (Thinking)へ、current uncommitted BC11 SQLite runtimeと
BC01–BC11 combined partial-session changesのread-only independent reviewを依頼した。
reviewerは次の九観点を検査した。

1. false-green risk;
2. SQLiteからのraw observation導出;
3. 五つのactual missing-role omissions;
4. silent repairに対するinventory preservation;
5. replay pinningとlatest substitution;
6. mutation identity alignment;
7. combined 72／83 custody;
8. requirements closure;
9. BC01–BC10 regression risk.

repositoryの編集、commit、pushは許可しなかった。reviewerはread-only research
subagentsを使用したが、最終判定は親review sessionがcurrent filesを再読して発行した。

## Initial disposition and stale reads

初回dispositionは`REVIEW_ACCEPTED`、high 0、medium 0、low 3、informational 1だった。
ただしlowのうち二件はcurrent working copyの取りこぼしを含んだ。

- TDD ledgerがR120 REDのままというL3は、reviewerがfile末尾のR122を読まず、
  一時的に空だった`jj diff`出力へ依存したstale readだった。
- spec本文の`root`／`source-root`混在というL2は意味論上は既存Correctionで解消済み
  だったが、surface-levelの誤読可能性は残っていた。

L3はcurrent on-disk
`TDD-SQLITE-CONFORMANCE-V0-RUNTIME.md`のR122を再読させてwithdrawした。
L2はAcceptance TraceへE71概念語`root`とruntime role `source-root`の対応を併記し、
Scenario MatrixとPinned Fixture Rolesを`source-root`へ訂正した。
BC11 requirements closureを再固定した後、reviewerへ変更箇所とclosureを再読させた。

```text
BC11-SQLITE-SLICE.md SHA-256
6f482c293cb28845e01ce79bb8b2247abf2dbe6a503d31179d3b86cecd83f0a3

requirements-closure-bc11.tsv SHA-256
bbb1c3b552047f048404f8f579df987e680981d4480c5158c12aa38577a068a6
```

## Accepted findings

### No high or medium issue

reviewerは、oracleがpre-frozen normalized templateとbyte-exact比較し、runtime verifierが
raw seal、coverage bijection、command custody、PRAGMA、independent normalization、
coverage再導出、oracle再実行を順に検証することを確認した。generic crashはexact typed
markerと一致しないためnegative controlの成功にならない。

五missing-role requestsはそれぞれ四input rowsを実在させ、欠落roleだけを物理的に
持たない。cross-root Findingはroot不一致、dangling FindingsはResult／View targetの
不在からSQLで導出される。silent mutantsはFindingを返した後のsource deletionを
before／after SHA-256 inventory差として検出する。

ordinary replayはhistorical `result_output`の`root-1`／`public-a`を読み、
latest-substitution mutantだけが`ambient_current`の`root-2`／`public-b`を読む。
八semantic mutationsと三harness mutationsはSUT、runner、oracle間でexactly一致する。

combined custodyは76 runtime scenarios、72 `PASS`、11 `UNTESTED`、83 assertions、
13 session mutants、166 aggregate rowsとして整合する。BC01–BC10 ordinalsと既存
mutationsは保持されている。

### Remaining low observation

`ambient_current`はlatest-substitution counterfactualのために導入したBC11固有fixture
tableで、prior BC01–BC10 schemasにはない。これはcontractやCore schemaではなく、
runtime-local fixtureとして妥当である。将来shared schemaへ昇格させる場合だけ配置を
再検討する。

### Informational legacy observation

`SQLITE-PARTIAL-SESSION.md`の過去のBC09 Correctionには、BC02の十scenariosと六
assertionsを同じproseで扱う箇所がある。72／83 arithmeticやcurrent BC11 integrationの
誤りではなく、今回変更によるregressionでもない。

## Executable evidence after correction

```text
8 BC11 runtime baselines valid
11 BC11 runtime controls detected
BC11_REQUIREMENTS_CLOSURE_VALID
4 BC11 requirements closure mutations detected
PROFILE_STRUCTURALLY_VALID
```

combined single-runはR122のclaim boundaryどおり`SQLITE_PARTIAL_RUN_VALID`であり、
full gateはBC12の十一`UNTESTED`を理由に`FULL_GATE_NONPASS`を維持する。

## Final disposition

```text
high:          0
medium:        0
low:           1
informational: 1
REVIEW_ACCEPTED
```

この判定はBC11 runtimeとBC01–BC11 combined 72／83 integrationだけを受理する。
pinned independent combined session、BC12、83／83、二つの最終sessions、
Public Reviewer v3、SQLite製品一般、Spanner、production readinessを受理しない。

## References

- [BC11 SQLite Slice](../BC11-SQLITE-SLICE.md)
- [Runtime TDD Ledger](../TDD-SQLITE-CONFORMANCE-V0-RUNTIME.md)
- [Combined Session Contract](../SQLITE-PARTIAL-SESSION.md)
- [BC11 Runtime Verifier](../backend-conformance-v0/runner/verify-bc11-runtime.sh)
- [BC11 Requirements Closure](../backend-conformance-v0/requirements-closure-bc11.tsv)
