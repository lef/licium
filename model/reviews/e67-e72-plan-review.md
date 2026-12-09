---
Type: REVIEW
Updated: 2026-07-17T20:45:00+09:00
Status: completed
Tags: licium, model, review, e67, e72, end-to-end
Description: E67–E72 End-to-End Reference Execution Slice PLANに対する独立critical review。
---

# E67–E72 End-to-End Reference Execution Slice Plan Review

## Findings

```
E69 / high / Write-free判定のrow-count fingerprintが弱すぎる
consequence:
E69のprediction L168で「ordinary read前後で全persistent tableのrow-count
fingerprintが同じである」と予測している。しかし、row-count（行数）だけでは
INSERTとDELETEの不在しか証明できない。read操作が内部的に`last_accessed_at`の
ようなtimestampをUPDATEしたり、cacheを同じ行内に書き戻したりした場合、
row-countは同じままでデータが変異する（write-freeではない）状態を見逃す
false-greenの危険がある。
minimal correction:
L168の「row-count fingerprint」を「content checksum（内容のハッシュや
全行のdump一致）」に変更し、UPDATEによる暗黙のmutationも許容しない
完全なwrite-freeを証明する。
```

```
E67 / medium / incomplete Root attemptの失敗がsilent crashと区別不能な懸念
consequence:
E67のprediction L121で「incomplete Root attemptはRoot／membershipを
残さない」としている。もしprocessが単にpanicやcrashで死んだ場合も、
何も残らないためテストをpassしてしまう。トランザクションのrollbackによる
意図的な棄却なのか、単なる実行異常なのかを区別する手段がfixtureに
明示されていない。
minimal correction:
predictionに「processは正常終了（または捕捉可能なerrorを返す）し、
transaction外のattempt logging等に失敗の事実が観測できること」を追加する。
または、同時に行われた別の正常なtransactionがcommitされていることを
確認して、DB全体が壊れたわけではないことを証明する。
```

```
E70 / medium / Decision Observationと外部side effectのatomicityに関する誤解リスク
consequence:
E70はResultとDecision Observationの「Atomic Observed Effect」を検証する。
L201で「external side effect」の証明をスコープ外としているのは適切だが、
Decision Observationを記録する同じtransaction内で外部APIを叩くような
実装を許容しているように読まれるリスクがある（Two-Generals Problem）。
SQLiteのtransactionは外部世界をrollbackできないため、ここで接続できるのは
あくまで「Repository内の論理的な状態遷移と記録」のみである。
minimal correction:
E70のQuestionまたはClaim Boundaryに「Decision Observationの記録は
外部世界への物理的副作用（API呼び出し等）の完了を意味するものではなく、
Repository内での承認・発行の論理的完結のみをトランザクションの対象とする」
旨を明記する。
```

```
E72 / low / Semantic integrity checkの具体性が不足
consequence:
L249で「SQLiteのPRAGMA integrity_checkだけをsemantic integrityの
証明にしない」としているのは非常に良いガードレールである。しかし、
E72のfixture L236「reopen後のintegrity check」が具体的にどのような
semantic check（例えば、Resultから参照されるDefinitionが必ず存在するか等）
を行うのかが不明瞭である。
minimal correction:
fixture L236に「Liciumの論理モデルに基づいたdangling reference検出
（例: Observationが参照するResultが存在しない等）をSQLクエリとして実装し、
SQLite自体の整合性チェックとは独立して検証する」と追記する。
```

---

## Review Questions回答

### 1. E67–E72のintegration deltaは既存E31／E41–E66の焼き直しを避けているか

避けている。Section 2で6つの新しいintegration delta（直接pin、永続relationによる手作業転記の排除、プロセス終了をまたぐreplay等）が明確に定義されており、単なる機能の再テストではなく「ライフサイクルの連結」という新しい側面に焦点が絞られている。

### 2. one-file要件がlogical monolithまたは最終schema採用へ過剰一般化されていないか

過剰一般化されていない。Section 3および4で、SQLiteのテーブル名等は「reference realizationでありCore schemaではない」「最終Core Tupleではない」と明言されており、物理的な一ファイルへの格納が論理モデルのmonolith化を意味しないことが適切に防御されている。

### 3. E69のwrite-free判定はSQLite内部writeではなくLicium persistent relationsを正しく観測しているか

観測対象はpersistent tablesであるが、判定手法（row-count fingerprint）が弱くUPDATEによる変異を見逃すリスクがある（High Finding参照）。content checksum等へ強化する必要がある。

### 4. E70のatomicityは外部side effectを暗黙にtransactionalと見なしていないか

Claim Boundary (L201) で外部side effectは除外されているが、読者や実装者が「Observation = 外部への副作用」と混同するリスクは残る（Medium Finding参照）。明示的な区別を追加すべき。

### 5. E71 replayはrestartとambient substitutionの両方を非自明に判定できるか

判定できる。L213「replay前にsuccessor Root／Definitionをcurrentへする」という操作により、ambient latestを読み込んでしまうバグ（ambient substitution）があれば必ずreplayが失敗（または差分発生）するように設計されている。

### 6. E72 explanation closureはsecret非漏洩とdangling referenceを同時に判定できるか

判定できる。L242「secret valueを説明出力へ漏らさない」と、L238「dangling Result...を意図的に作るnegative DB mutations」により両方のテストケースがカバーされている。

### 7. failure injectionがSQL errorの有無だけでなく、reopen後のsemantic stateを検査するか

検査する。E72のL243「each failpoint後のreopenは直前のcomplete stateへ戻り、partial lifecycle rowsを持たない」により、エラーの有無だけでなく永続化されたセマンティックステートの整合性を検証するよう定義されている。

### 8. Rust移行に必要な型境界を観測でき、SQLite table shapeへ拘束していないか

できている。Section 4でroleごとにテーブルを分けるアプローチをとっているが、これはRustの型（struct / enum）の境界を探索するためのものであり、SQLite固有の最適化（例えばJSONB列の多用など）に拘束されるような設計は見受けられない。

---

## Scope適切性およびTDD反証力

この実験群はEnd-to-EndのReference Execution Sliceとして、これまで個別に検証してきたパーツを一個の永続ファイル上でつなぎ合わせるという明確なスコープを持っている。
TDDの観点からも、E68の「closure外secret sentinel」、E71の「ambient置換ネガティブケース」、E72の「意図的なdangling mutations」など、各段階で強い反証力を持つネガティブコントロールが設定されており、妥当である。

---

## 総合判定: 修正後妥当

E69の`row-count fingerprint`によるWrite-free判定の弱さ（High）を`content checksum`等に修正し、E67のsilent crashとの区別、E70の外部side effectに関する明確な定義追加を行うことで妥当となる。設計の根本を変える必要はなく、制約と判定方法の明確化で対応可能である。

---

## 既存ファイルの変更

本reviewはread-only reviewとして実施した。PLAN-E67-E72.mdおよびその他の既存ファイルを一切変更していない。
