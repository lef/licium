---
Type: PLAN
Updated: 2026-07-16T01:20:24+09:00
Status: draft
Tags: licium, model, experiment, sqlite, posix, identity-generation
Description: E1からE5までの安価な意味論demonstrationと反証可能なbehavioral testを、第三者が判定力まで評価できる形で定義する。
---

# Cheap Semantic Experiments E1–E5

## Goal

Rustによる本実装より前に、Liciumの最小候補である多値`ID:Value`二項構造と、そこからDigital Identity Viewを生成するという仮説に含まれるhidden decisionと情報損失を、安価で破棄可能な模型によって再現可能に顕在化する。

この計画の目的は、SQLiteでLiciumを実装することではない。現在の模型が暗黙に採用している次の仮定を分離し、構成的に必ず成立する限界のdemonstrationと、予測が外れ得るbehavioral testを区別して作ることである。

- Bag入力をIdentity Viewで`DISTINCT`してよい。
- Valueと既存IDのbyte一致をrelationとして解釈してよい。
- relationの欠損やcycleを単一の成功結果として扱える。
- Identity Viewの構成要素と同一性を説明できる。
- `ORDER BY`されたTSVを決定性の証拠としてよい。

すべてを「反証実験」とは呼ばない。schemaから論理的に導かれるindistinguishabilityや情報損失は、実行結果によって偽になり得ない。それでも実行可能なdemonstrationとして残す価値はある。一方、Selection Exclusion、spurious edge、cycle termination、fixed-snapshot determinismのように期待出力との不一致で失敗できるものは、falsifiable behavioral testとして扱う。

## Review-driven Revision Rationale

この版は、初版に対するClaude Opus 4.8のread-only reviewを受けて修正した。レビューは、初版の境界設定と依存順を支持した一方、次を主要な不足として指摘した。

1. 「反証可能」というGoalが、構成的entailmentのdemonstrationまで反証実験と呼んでいた。
2. 最も安価にpass/failできる非選択Valueの排除が、E1–E5の明示的なtestになっていなかった。
3. E2のLiteral/Ref collisionがE3 traversalで偽のedgeを作るcross-case counterexampleがなかった。
4. E5のrich outputにrelationごとのsort keyがなく、fixed snapshotを越えた決定性に読めた。
5. E1の一件だけの除外は、二列schema上では実験結果が外れ得ないdemonstrationだった。
6. 複数queryと複数expected outputを要求する計画に対し、現在のrunnerは単一query形状しか扱えなかった。
7. 修正版の再評価では妥当と判定されたが、E4のValues-only比較を鋭くする任意改善として、異なるIDが同一Valueを共有するfixtureが提案された。

本版ではこれらをすべて反映する。7は計画の妥当性を左右しないlow-severityの提案だが、「実装時に覚えておく」という会話上の記憶へ依存しないためE4 fixtureへ明記する。ただし、レビューが「非漏洩」または「秘匿Value」と呼んだ性質は、より狭く`Selection Exclusion`と呼ぶ。今回反証できるのは、fixed source、fixed Selector、fixed evaluatorにおいて非選択Valueが結果へ混入しないことだけである。情報フロー全般、side channel、confidentialityを証明するものではない。この用語の縮小はレビューへの不同意ではなく、観測から許される結論を限定するための修正である。

## Experiment Boundary

使用してよい実行手段は次に限定する。

- `sqlite3`
- POSIX `sh`
- POSIX utilities
- `sed`と`awk`

Perl、Python、Rust、アプリケーションライブラリ、独自Selector DSLは使用しない。SQLは暫定evaluatorであり、SQLite schemaは破棄されるfixtureである。

実験ではSQLiteの`rowid`をsemantic identityとして参照しない。SQLite固有の型変換、行順、transaction挙動をLiciumの意味論として採用しない。出力順を検証する場合は明示的な`ORDER BY`と`LC_ALL=C`を使用する。

この計画と実験結果はprivate repositoryに保持する。public repositoryへの移動は、ユーザーの明示的な公開許可と、別途定める公開手順の実施なしには行わない。

## Common Method

各実験は、可能な限り次の構造を使う。

```text
model/experiments/eN-name/
├── source-*.sql
├── evaluate-*.sql
└── expected-*.tsv
```

一つのSQL queryが成功したことだけでは仮説を支持しない。各実験には、少なくとも一つの対立する解釈または反例を置く。観測結果と設計判断は分離する。

各項目は結果文書で次のいずれかに分類する。

```text
Demonstration:
    schemaまたは解釈規則から構成的に導かれる限界を再現する。

Falsifiable behavioral test:
    事前に固定した期待出力または不変条件に違反すれば失敗する。

Comparison:
    複数候補の情報損失を並べるが、観測だけでは採用候補を決めない。
```

実験結果は後からCS-MDのWORKLOGとして記録し、次を含める。

- 実行したfixtureとcommand
- 実際の出力
- 事前予測との一致または不一致
- 観測から言えること
- 観測だけでは言えないこと
- 次の設計判断または追加反例

## Harness Prerequisite

現在の`verify.sh`は`cases/<name>/source.sql`、単一`selector.sql`、単一`expected.tsv`を実行する。E1からE5は一つのexperimentに複数のsource、query、output relationを要求するため、そのままではExit Gateを満たせない。

fixture実装前に、`model/experiments/eN-name/`以下の複数評価を一つのPOSIX `sh` commandから列挙・実行できるrunnerを用意する。runnerは実験の意味を判断せず、SQL実行結果と対応するexpected TSVを`diff`するだけにする。manifestが必要な場合も、shellで読める固定列textとし、Python、Perl、独自test frameworkを導入しない。

runner自身について少なくとも一つの意図的mismatchを与え、差分を検出してnon-zeroで終了することを確認する。このself-testはsemantic experimentではなく、Exit Gateを支えるharness validationである。

## Dependency Order

```text
E1 Duplicate and removal semantics
 ├─> E4 Identity View shape
 └─> E5 Determinism

E2 Literal and Ref collision
 └─> E3 Traversal failure semantics
      └─> E4 Identity View shape

E4 Identity View shape
 └─> E5 Determinism
```

E1とE2は現在の二列schemaに対する基礎的なdemonstrationである。両方が終わる前に、E4またはE5の出力形式を安定contractとして扱わない。

## E1: Duplicate and Removal Semantics

### Method Class

`Demonstration`。二列schemaが完全に同一なoccurrenceを区別できないことはschemaから構成的に導かれ、実行予測が外れ得る主張ではない。SQL実行の役割は、この限界とSQLiteの物理`rowid`を使った回避を混同せず、再現可能な形にすることである。

### Question

同一の`(ID, Value)`が複数存在するとき、Liciumはそれを一つの意味的要素、multiplicityを持つ要素、または区別可能なoccurrenceとして扱う必要があるか。

### Fixtures

同じpairを二回含むsourceを用意し、少なくとも次を別queryとして観測する。

1. 通常の`SELECT`によるBag出力。
2. `SELECT DISTINCT`によるSet出力。
3. `GROUP BY id, value`によるmultiplicity出力。
4. `DELETE WHERE id = ? AND value = ?`後の残存数。
5. `rowid`を参照せず、一件だけ除外できるqueryが二列schema上に存在するか。

`DELETE`は製品の削除model候補ではなく、二列current-state表現が区別できるものを調べるためだけに使用する。

### Predictions

- 通常のSQLite tableは重複pairを保持する。
- `DISTINCT`は重複を観測結果から消すが、なぜ消してよいかは証明しない。
- pairだけを条件とする`DELETE`は一致する全行を消す。
- 二つの完全に同一なoccurrenceから一方を指定するには、二列以外の区別が必要になる。

### Decision Branches

```text
重複に意味がない
    -> Set semantics候補

重複数だけに意味がある
    -> multiplicity候補

個々の出現に意味がある
    -> occurrence identityまたはoperation identity候補
```

このdemonstrationだけでどの分岐を採用するかは決めない。Human、NHI、provenance、remove/mergeの外部要求のうち、どれがoccurrence差を意味的に必要とするかを別途評価する。SQLiteで一件だけ消す技巧を探すことは目的にしない。

### Completion Evidence

- 5つの観測をexpected outputで再現できる。
- `DISTINCT`が意味的要件ではなく選択であることを結果文書が明記する。
- 選択肢ごとに、追加primitiveが必要になる条件を説明できる。

## E2: Literal and Ref Collision

### Method Class

`Demonstration`と`Comparison`。同じ二列source bytesへ二つの意図を与えた場合、sourceだけから意図を復元できないことは構成的なunderdeterminationである。Profileまたはtyped Valueの比較は、どの追加情報が曖昧性を解くかを観察するが、採用方式を決定しない。

### Question

Valueと既存IDのbyte一致だけでrelationを構成するとき、同じbytesをliteralとして保持したい場合と区別できるか。

### Fixtures

最低限、次のpair集合を使う。

```text
x:y
y:payload
```

同一のsource bytesに対して、次の二つの意図を与える。

1. `x:y`は`x -> y`というrelationである。
2. `x:y`のValueは偶然IDと一致したliteralである。

次の解釈方法を別queryまたは別の上位fixtureとして比較する。

- 既存IDとのbyte一致をすべてRefとする。
- Selector/ProfileがRefとして解釈するpairを指定する。
- Value encodingがLiteralとRefを区別する。

Profile用の補助tableを使う場合、それはCoreの第三列ではなく、上位解釈を模擬する別入力として明示する。

### Predictions

- 二列sourceとbyte一致規則だけでは、二つの意図は観測上同一になる。
- 上位Profileはsourceを変更せずに解釈を分けられるが、そのProfileのidentity、version、適用範囲が新しい問題になる。
- typed Valueは曖昧性を減らすが、Coreへ型を導入する。

### Completion Evidence

- 同一sourceから異なる意図が必要になる反例を再現できる。
- 各解釈方法が追加する情報を列挙できる。
- 「SQLでjoinできる」ことと「relationの意味が確定する」ことを区別して記録する。

## E3: Dangling References and Cycles

### Method Class

cycle terminationとspurious-edge detectionは`Falsifiable behavioral test`。到達結果だけではdanglingと非relationを区別できないことは`Demonstration`。result classの比較は`Comparison`である。

### Question

relation traversalが欠損、self-loop、cycleを含むとき、Identity generationは完全な成功、部分結果、または明示的失敗のどれを返すべきか。

### Fixtures

次を独立または組合せで用意する。

- 存在しないIDを指すValue。
- self-loop。
- 2-node cycle。
- 3-node以上のcycle。
- 有効なpathの途中にあるdangling reference。
- 有効なbranchと欠損branchを同時に持つstart ID。
- 有効pathの途中ノードが、literalとして保持する意図のValueを持ち、そのbytesが偶然別の既存IDと一致するspurious-edge case。

spurious-edge caseの最小形は次とする。

```text
start:middle
middle:target
target:sensitive-value
```

`start:middle`はrelation、`middle:target`はliteralという意図を上位fixtureで与える。byte一致をすべてRefとする規則では`target`が誤って到達可能になり、`sensitive-value`が選択結果候補へ混入する。Profile-aware traversalでは到達してはならない。これはE2の曖昧性がE3 traversalとE4 Selection Exclusionへ実害を生むcross-case counterexampleである。

traversal queryは`UNION`によるvisited-set相当の終了と、明示的なdepth boundの少なくとも二方式を比較する。到達pairだけでなく、dangling candidateと打ち切りの有無も別の診断出力として観測する。

### Predictions

- `UNION`を使った有限ID集合上のclosureはcycleを終了できる。
- 到達結果だけを返すqueryは、dangling referenceを「存在しないrelation」と区別できない。
- depth boundは終了を保証するが、完全なclosureと打ち切られた結果を区別する情報が必要になる。
- byte一致規則だけを使うqueryはspurious-edge caseで`target`へ到達する。
- Profile-aware queryがliteral指定を尊重するなら`target`へ到達しない。

### Result Classes to Compare

```text
complete
partial with diagnostics
invalid
```

これらをCore return typeとして採用する計画ではない。どの情報を捨てるとsilent failureになるかを観測するための比較対象である。

### Completion Evidence

- 全fixtureが有限時間で終了する。
- 到達結果とdiagnosticsを別々にexpected output化できる。
- 「cycleがある」と「評価不能」を同一視しない。
- partial resultを成功扱いする場合に失われる情報を説明できる。
- spurious-edge caseについて、byte一致queryでは余分な到達がexpected failureとして可視化され、Profile-aware queryでは`target`と`sensitive-value`が出力されない。

## E4: Identity View Shape

### Method Class

候補shapeの比較は`Comparison`。Selection Exclusionは`Falsifiable behavioral test`である。

### Question

「Identityは値と関係の集合である」という仮説に対し、生成されたIdentity Viewは何を保持しなければならないか。

### Fixtures

同一のHuman、NHI、Relation sourceとSelector意図から、次の候補出力を生成する。

1. Values only。
2. `(ID, Value)` pairs。
3. selected pairsとsource provenance。
4. selected pairsとtraversalに使用したrelations。
5. selected pairs、relations、E3 diagnostics。

provenanceやdiagnosticsは二列Coreへ追加せず、実験出力の別relationまたは別TSVとして表現する。

### Shared Value Across IDs

Values-only候補がsource associationを失うことを再現可能に比較するため、Human fixtureへ異なる二つのIDが完全に同じValueを持つpairを入れる。

```text
human/alice:shared-value
human/bob:shared-value
```

Values-only出力では二つのsource associationが区別できず、`DISTINCT`も適用すれば一つの行へcollapseする。`(ID, Value)` pairs出力では二つを区別できる。このfixtureはValues-onlyを棄却するためのexpected-failではなく、source IDを落としたときに失われる情報を具体化する`Comparison`である。

### Selection Exclusion

Human、NHI、Relationの各sourceへ、Selectorが採用しないsentinel Valueを少なくとも一つ置く。fixed source、fixed Selector、fixed evaluatorに対し、sentinel bytesがselected outputのどのrelationにも一行も出現しないことをexpected TSVで固定する。余分な一行があれば`diff`は失敗しなければならない。

既存Human caseの`private-note:not-for-any-view`はこの最小例として再利用できる。E3のspurious-edge caseでは`target:sensitive-value`をsentinel相当として使い、誤ったtraversalがSelection Exclusionを破ることを示す。

このtestが支持できるのは選択結果からの明示的な除外だけである。sourceへのアクセス制御、query timing、error text、temporary file、SQLite内部表現などを含むconfidentialityまたはnoninterferenceの証明とは扱わない。

### Evaluation Questions

- Values onlyでは、異なるsource IDに属する同値Valueを区別する必要があるか。
- pair集合はIdentityそのものか、Identityを構成するsource selectionか。
- traversal結果からrelationを落としても再現と説明が可能か。
- provenanceはIdentityの構成要素か、Repository metadataか。
- incompleteな結果は、完全な結果と同じshapeでよいか。
- HumanとNHIで異なるshapeを要求する具体例があるか。

### Completion Evidence

- 5候補を同一sourceから比較できる。
- 各候補について、同一性判定で失われる情報を示せる。
- Shared Value Across IDs fixtureについて、Values-onlyと`(ID, Value)` pairsの出力差をexpected TSVで並置できる。
- Human、NHI、Relationの少なくとも三例に同じ候補shapeを適用する。
- fixture readabilityだけを理由にsource IDやprefixをcontractへ昇格しない。
- 三例すべてで非選択sentinelがselected outputへ混入せず、意図的に混入させたnegative controlではharnessが失敗する。
- Selection Exclusionの射程をfixed source、fixed Selector、fixed evaluatorに限定して結果文書へ記載する。

## E5: Determinism and Equality

### Method Class

`Falsifiable behavioral test`。ただし対象は、同一のlogical source contentを各fresh in-memory databaseへ構築したfixed-snapshot相当の条件に限る。source snapshotの取得、同時更新、鮮度、transaction boundaryを含む決定性はこの実験では扱わない。

### Question

「同じsource View、Selector、parametersから同じIdentity Viewが生成される」の「同じ」は、semantic equality、canonical ordering、またはcanonical bytesのどこまでを意味するか。

### Fixtures

E4で残った候補shapeごとに、少なくとも次を比較する。

- 同じpair集合を逆順でINSERTする二つのsource。
- 同じpair集合を異なるtransaction groupingでINSERTするsource。
- E1のduplicate順だけが異なるsource。
- E3のrelation path発見順が異なるsource。
- Selectorのpredicate順だけが異なるquery。

各variantについて、次の三段階を別々に判定する。

```text
Level 1: semantic setまたはbagとして等しい
Level 2: canonical row orderまで等しい
Level 3: serialized bytesまで等しい
```

Level 3ではTSVを最終encodingとみなさない。今回確認できるのは「暫定encodingを固定すればbyte比較できる」ことまでであり、canonical binary formatやcryptographic hashは対象外とする。

Level 2を評価する前に、E4で残った各output relationについてsort keyを明示する。selected pair、traversed relation、provenance、diagnosticを一つの未定義な全順序へ混在させない。別TSVならそれぞれの列とsort keyを定義し、単一TSVならrecord kindを含む全列順を先に定義する。sort key自体の妥当性は設計判断であり、SQLiteが偶然返した順序から推論しない。

### Predictions

- `ORDER BY`なしのrow orderは決定性の証拠にならない。
- Set equalityを採る場合、duplicateの差はsemantic resultから消える。
- Bag equalityを採る場合、multiplicityは残るが挿入順は通常意味を持たない。
- 同じsemantic resultでも、encoding規則なしにはbyte equalityを要求できない。

### Completion Evidence

- insertion orderに依存しない比較を自動実行できる。
- 各output relationのsort keyがfixture内に明示されている。
- E1で未決定のSet/Bag選択を隠さず、両方の期待差を示す。
- semantic equalityとfixture byte equalityを別々に報告する。
- canonical bytesが未決定なら、未決定のままRust移行条件へ持ち越す。
- 結果をfixed-snapshot相当の決定性に限定し、source snapshot determinismは後続課題として持ち越す。

## Review Protocol for Claude or Another Reviewer

実装前レビューでは、本文の結論に同意するかではなく、実験の判定力を評価する。レビュー結果はE番号を付け、少なくとも次に答える。

1. 各項目のMethod Classが正しく、demonstrationを反証実験と過大評価していないか。
2. queryが自分で導入した表現を確認しているだけの循環的実験になっていないか。
3. 欠けている最小counterexampleがないか。
4. SQLite固有の挙動をLiciumの意味論と誤認していないか。
5. Core、上位Profile、Repository metadata、fixture encodingを混同していないか。
6. E1からE5の依存順に抜けや逆転がないか。
7. 観測結果から許される結論が過剰でないか。
8. 計画が許可されたtool boundary内で実行可能か。

指摘は可能なら次の形式にする。

```text
E<number> / severity / affected claim
counterexample or missing observation
smallest proposed correction
```

レビュー段階ではfixtureを実装せず、計画の問題と実装上の好みを区別する。

## Exit Gate

E1からE5が完了したという状態は、Licium Coreが確定または「反証済み」になったことを意味しない。次を満たしたとき、構成的限界を再現し、外れ得るbehavioral invariantを検査したcheap experiment batchとして完了とする。

- experimentsの複数query・複数output構造に対応するrunnerがあり、全fixtureとexpected outputを`sh`一つで再実行できる。
- runnerの意図的mismatch self-testがnon-zeroで終了する。
- 各EにCS-MD WORKLOGがあり、観測と判断が分離されている。
- E1のSet/Bag/occurrence候補について、残存する選択肢が明示されている。
- E2のLiteral/Ref境界について、必要な追加情報が明示されている。
- E3の欠損とcycleについて、silent successになる条件が分かっている。
- E2×E3のspurious-edgeがSelection Exclusionを破る条件を再現できる。
- E4の候補shapeについて、失われる情報を比較できる。
- E4のSelection Exclusionが三例でpassし、その射程がconfidentiality一般へ拡張されていない。
- E5で各output relationのsort keyとfixed-snapshot限定が明示され、決定性のlevelが明示されているか未決定事項として正確に残っている。
- Rustで何を実装するかではなく、Rustへ持ち込んではならない未確定仮定を説明できる。

## References

- [Cheap Semantic Model](README.md)
- [Licium design documentation](../docs/DESIGN.md)
- [Licium Minimal Data Model](../docs/licium-minimal-data-model.md)
- [Identity Generation Hypothesis](../docs/identity-generation-hypothesis.md)
- [Identity and authorization systems](../docs/references/identity-authorization-systems.md)
