---
Type: RESULTS
Updated: 2026-07-16T04:41:00+09:00
Status: draft
Tags: licium, model, experiment, results, ledger, e10, e11, e12, e13, e14, e15
Description: E10–E15 Acceptance契約に対するimplementation verdictとindependent reviewer countersignを時系列で積むappend-only ledger。
---

# E10–E15 Acceptance Results Ledger

## Recording Rule

Entryは時系列で末尾へappendする。過去entryを移動、削除、上書きしない。implementation verdictを先に置き、reviewer countersignは後続の独立timestamp entryとする。

## 2026-07-16T04:41:00+09:00 — Implementation-side provisional verdict

### Mechanical observations

```text
E1–E15 main runner: 132 evaluations passed, status 0
E1–E9 independent recount: 101 evaluations retained
E10: 5  E11: 6  E12: 6  E13: 4  E14: 5  E15: 5
E10–E15 subtotal: 31
Legacy verify: 3 cases passed, status 0
Existing negative controls: 7 outer tests passed
New E10–E15 negative controls: 6 outer tests passed
```

各negative controlはinner `run-experiments.sh` status 1とE固有の`output mismatch` markerの両方を要求し、outer status 0を返した。

Static checks:

```text
all E10–E15 evaluators: explicit ORDER BY
expected-output sentinel scan: no SECRET-XYZ or sentinel:unselected
rowid scan: clean
forbidden interpreter execution scan: clean
shell syntax and git diff --check: clean
PLAN/Acceptance/reviews/worklogs: 0 CS-MD MUST errors
```

### Per-experiment provisional verdict

- E10 `accepted-provisional`: byte deduplicationとassociation非collapseはsupplied fixtureで両立した。content addressingは物理選択肢のまま。
- E11 `accepted-provisional`: pinned closureはcheckpoint stateを再生したが、history/provenanceは失われた。pin/GCはrepository policyのまま。
- E12 `accepted-provisional`: tagged stateはhistory 0 rowsでも独立作用を残しtargeted removeを表現した。全entry ID、operation history、一般CRDTは採用しない。
- E13 `accepted-provisional`: global/scoped domainで共有範囲が変わった。security claimはせず、secret非出力はnarrow static gateだけを満たす。
- E14 `accepted-provisional`: logical referenceとstorage identityの分離はrotation後の現行参照を維持したが、旧exact bytesには別pinが必要だった。logical identity構成法は未決定。
- E15 `accepted-provisional`: pinned roots/checkpoint labelsだけでは一過性`x:d`を含むr3を再生できず、ordered historyは再生した。永久append-onlyや最小保持量は含意しない。

### Layer boundary

Minimal Semantic Coreは`(id,value)` associationとRelation interpretationに留める。source、occurrence tag、tombstone、root、pin、storage mapping、historyは必要に応じたrepository state/policy。Profile、Context、Identity Viewは上位意味論。content addressing、canonical bytes、tenant scope、CRDT、retention algorithmはいずれも未採用である。

### Provisional batch verdict

E10–E15は事前固定Acceptanceとnarrow fixturesに対して`accepted-provisional`。annotation rowsはscope宣言であり観測証拠として数えていない。最終acceptanceはfresh Opus countersignとExit Auditを待つ。

## References

- [Plan](PLAN-E10-E15.md)
- [Acceptance Contract](ACCEPTANCE-E10-E15.md)
- [Independent expected-output review](reviews/e10-e15-expected-output-review.md)
- [E10 Worklog](worklogs/e10-dedup-non-collapse.md)
- [E11 Worklog](worklogs/e11-pinned-snapshot-gc.md)
- [E12 Worklog](worklogs/e12-occurrence-state-merge.md)
- [E13 Worklog](worklogs/e13-dedup-domain.md)
- [E14 Worklog](worklogs/e14-storage-identity-rotation.md)
- [E15 Worklog](worklogs/e15-unpinned-history.md)

## 2026-07-16T04:48:18+09:00 — Independent reviewer countersign (fresh post-execution)

Fresh independent reviewer. Read PLAN-E10-E15、ACCEPTANCE-E10-E15（本文 + Correction 1–2）、
plan-review、acceptance-review（Re-review 1–2 = ACCEPT）、expected-output-review（本文 + Correction 1）、
implementation provisional verdict、E10–E15 fixtures、worklogs。自分のfresh processで全commandを再実行した。
implementation verdictより後に本countersignを置く。

### Independently re-executed commands

```text
sh run-experiments.sh                    -> 132 evaluations passed, exit 0
sh run-experiments.sh | grep -c '^ok '   -> 132
sh verify.sh                             -> 3 cases passed, exit 0
E1–E9 independent recount (two methods)  -> 101, 101
per-E manifest rows  E10=5 E11=6 E12=6 E13=4 E14=5 E15=5  subtotal 31 ; 101+31=132
13 self-tests (7 existing + 6 new)       -> all exit 0
full runner run twice                    -> byte-identical (determinism)
```

### Negative-control identity — verified genuine, not any-failure

各新規self-testは `test "$status" -eq 1`（inner status **1**、2でも0でもない）**かつ**
`grep 'not ok <marker> (output mismatch)'` の論理積でのみouter green。SQL error status 2や任意diffでは
greenにならない。各self-test dirのmanifestは1行でありlabel自体がmarkerなので、runnerの
`not ok <label> (output mismatch)` は要求markerと厳密一致する。6個のbroken evaluatorはいずれも
genuine corruptionで、**correct** expected TSVに対しmismatchを起こす:

```text
E10 GROUP BY value → 1 row vs semantic-associations 2 rows        marker e10-negative-association-collapse
E11 WHERE retained='yes' → x|y2 欠落 vs checkpoint 2 rows          marker e11-negative-prune-pinned-object
E12 DISTINCT(id,value) COUNT → case-a 1 vs multiplicity 2          marker e12-negative-content-key-merge
E13 scoped arm が object-global を両tenantへ vs object-a/object-b  marker e13-negative-cross-tenant-dedup
E14 logical-a を absent storage-v1 へ束縛 → unavailable vs available marker e14-negative-storage-id-as-logical-id
E15 r3 へ current r5 を available で返す vs r3 unavailable          marker e15-negative-current-for-unpinned
```

E13 NCはbroken出力でもsecret bytesを出さない（object labelのみ）。

### Derive-not-declare / layer boundary

discriminating verdictはすべて構造信号から導出。source tableは
`complete/shared/lost/unavailable/count/status` をanswer labelとして持たない。
- E11 `root-completeness`: `required = 各assocのcontent ∪ is_ref=1 assocのbundle` を `declared` と差分。root-b は bundle-a2 欠落 → false/bundle。`is_ref` は構造属性でありanswerではない。
- E12 `merged-multiplicity` = `COUNT(DISTINCT occ_tag) WHERE tag_status='active'`；`targeted-remove` は tombstone status からCASE導出。`active/tombstoned` は契約が明示的に許すlegitimate [RC] state input。
- E13 `shared-object-observation` = `COUNT(DISTINCT object_label)` per domain。
- E14/E15 availability = present列・pin・pinned-root/transition presence から EXISTS/CASE 導出。E15 `history-replayed-state` は seq≤3 の genuine fold で `{x:a,x:b,x:d}`（stored answerではない）。

case/root/object IDはopaque。RESULTSのlayer記述（Core = `(id,value)` + Relation interpretation のみ；
source/occurrence/tombstone/root/pin/storage/history は条件付きrepository state/policy；content addressing・
canonical bytes・tenant scope・CRDT・retentionは未採用）はcontractに忠実。

### Static gates (re-run independently)

```text
ORDER BY: E10–E15 main + 6 NC evaluators すべて明示 ORDER BY（欠落なし）
rowid: E10–E15・self-test 全SQL clean
forbidden interpreters (perl/python/ruby/node/rust/cargo): clean
sentinel scan: SECRET-XYZ / sentinel:unselected は全 expected TSV（main 31 + NC）に不在
              SECRET-XYZ は source のみに存在、どのevaluatorもselectせず、E13全relationのruntime出力もclean
```

### Expected-output vs pre-execution review (anti-circularity)

各Eの**全** expected TSV（1件以上どころか全computed relation + annotation）を
expected-output-review（Correction 1適用後）の逐語pinned rowと1文字単位で照合し、完全一致を確認した。
特に E10 content-objects は Correction 1 のheader除去後の単一行 `shared-bytes`、
E11 reproducibility-boundary は Correction 2 R2 のpin-presence派生4行、
E15 history-replayed-state は Correction 2 の transient `x:d` を含む `{x:a,x:b,x:d}` に一致。
出力からの逆算の痕跡なし。

### Annotations as non-evidence

6 annotation relations（tag-precondition, tombstone-boundary, claim-boundary, constructibility-boundary,
retained-inputs, retention-boundary）は pure constant UNION SELECT で、worklogとRESULTSで
「非証拠annotation / scope宣言」と明示され、observationとして数えられていない。expected-output-reviewの
independent-derivation scopeからも除外済み。annotationがevidenceに混入した箇所は発見されなかった。

### Verdict

**ACCEPT (countersigned).** E10–E15 batchはPLAN・ACCEPTANCE（Correction 1–2, Re-review 2 ACCEPT）・
expected-output-review（Correction 1）に対しfresh processで再現した。manifest 101+31=132、legacy 3、
E1–E9 recount 101、13 self-testはinner status 1 + 固有markerの論理積で全green、derive-not-declare・
明示ORDER BY・rowid非使用・forbidden tool不在・sentinel非漏洩・各E全expected TSVの事前review一致・
annotation非証拠・layer boundary・overclaim不在（overclaim scanのhitは全て「含意しない」型のdisclaimer）を
すべて確認した。unaddressedな問題は検出されなかった。

これはnarrow SQLite/POSIX fixtureの観測の受け入れであり、content addressing・hash・encryption・CRDT・
operation history・Tenant ontology・Core schemaの採用ではない。最終完了はExit Auditと
Userのbatch判断に留保される。他ファイルは変更せず、commit/pushも行っていない。
