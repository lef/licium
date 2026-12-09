---
Type: RESULT
Updated: 2026-07-26T19:45:00+09:00
Status: confirmed
Tags: licium, model, e73r, retention, placement, archive
Description: E73Rがcanonical historyを削除せずにactive-placement release eligibilityを導出した結果と非結論。
---

# E73R Retention Witness and Placement Release Results

## Verdict

```text
accepted relations:   5
accepted rows:        30
negative identities: 7
full regression:      188
```

E73Rはfinite fixtureにおいて、ordinary witness、unresolved Conflict、
pending Publication、explicit policy phase、archive verificationを分離し、
active placementのrelease eligibilityを再現した。

これはcanonical object deletionまたはGCの実装ではない。

## TDD Ordering

```text
5e19ab6c Freeze E73R placement release acceptance
e2713fb2 Add E73R expected relations and RED harness
01bea503 Record E73R missing implementation RED
4b42a850 Implement E73R positive placement relations
52d6b7e0 Add E73R negative identity harness
7eee4fe6 Record E73R missing mutant RED
15cfa9fc Implement E73R negative identities
f06ea4b2 Assert E73R source and evaluator boundaries
```

旧E73のcombined exploratory commitをTDD証拠へ読み替えていない。

## Observations

### Protection is derived

ordinary witness、Conflict、Publicationは別source relationsである。Conflictは
`unresolved`、Publicationは`pending`の場合だけprotectionへ入る。ordinary
witnessには`conflict`／`inflight` tokenがない。

### Forget is not canonical deletion

二forget eventsの対象Rootはcanonical inventoryへ残った。`r-audit`は
`audit_hold`でretain、`r-forgotten`はverified archiveとopen windowにより
active placementだけが`release-eligible`となった。

### Policy boundary is explicit

同一sourceに対する`before`、`boundary`、`after`をsymbolic phaseで比較した。
`r-forgotten`はbefore／boundaryでretain、afterだけrelease-eligibleとなった。
wall clock orderは意味論へ使っていない。

### Declared archive state is a policy input

unverified archiveだけを持つ`r-unverified`はretainとなった。verified archiveを
持っていても、audit／backup witnessがactiveならretainとなった。

`verified`はfixture inputのstate flagである。archive bytes、digest、member
closure、restore、byte comparisonを検査しておらず、実際のreconstruction
availabilityまたはintegrityを支持しない。

### Canonical inventory is unchanged in one database

positive evaluatorsはwriteを行わない。独立assertionは一つのSQLite fileへsourceを
loadし、全五positive evaluatorsを順に実行して、その前後のcanonical inventory
bytesが同一であることを確認した。release eligibilityはdelete commandではない。

## Negative Evidence

七negative controlsはfixed positive oracleとのrelation mismatchとして検出された。
六件はordinary witness、Conflict、Publication、forget event、policy window、
archive verificationを変えるcounterfactual source-state testsである。N4だけは
canonical inventory rowを隠すoutput-filter mutantである。

```text
E73R_WITNESS_BYPASS
E73R_CONFLICT_NOT_PROTECTED
E73R_INFLIGHT_NOT_PROTECTED
E73R_FORGET_IS_DELETE
E73R_POLICY_WINDOW_IGNORED
E73R_UNVERIFIED_ARCHIVE_RELEASE
E73R_FORGET_EVENT_IGNORED
```

## Supported Boundary

- protection factsを異なるsource kindsから一つのderived relationへ統合できる;
- forget eventとcanonical presenceを分離できる;
- accepted forget eventをplacement eligibility評価のinputにできる;
- explicit phaseとdeclared verified archive stateをplacement release候補の
  policy inputsにできる;
- canonical inventoryを変更しないpure evaluationとして実行できる。

## Not Supported

- canonical archiveのdelete、prune、reachability GC;
- legal eraseまたはcryptographic erase;
- archive durability、integrity、WORM、remote replication;
- archive reconstructionまたはbyte completeness;
- distributed readersとplacement releaseの同期;
- automatic release execution;
- wall-clock retention duration;
- fixture vocabulary、SQL schema、reason tokensを最終Core APIにすること。

## E73 Disposition

旧E73は五static positive relationsを持つexploratory prototypeとして保持する。
Acceptance-completeまたはTDD-completeとは扱わない。E73Rは旧履歴を訂正せず、
current GC-free policyへ問いを狭めた後続evidenceである。

## References

- [Plan](PLAN-E73R.md)
- [Acceptance](ACCEPTANCE-E73R.md)
- [TDD Ledger](TDD-E73R.md)
- [Old E73 Audit](reviews/e73-spark-implementation-audit.md)
