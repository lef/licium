---
Type: RESULTS
Updated: 2026-08-13T00:00:00+09:00
Status: draft
Tags: licium, model, semantic-composition, merge, audit, e170, e177
Description: Repository merge、Merge Root、post-merge Evaluationを分離した有限全数検査の結果。
---

# E170–E177 Semantic Composition／Merge Algebra Results

## 一言でいうと

RepositoryのObject集合は小さなset-union algebraでmergeできるが、Identity Resultは一般にはunionできず、
merged Sourceをexact pinsの下でもう一度評価しなければならないことを有限全数検査で示した。

## 何が分かったか

compatibleなRepository Object集合のunionは、identity、commutativity、associativity、idempotencyを満たした。
同じObject IDと異なるbytesはmergeされず、Object identity collisionとして扱う。

一方、`Evaluate(A ∪ B)`と`Evaluate(A) ∪ Evaluate(B)`は一般には同じではなかった。

| Operation | Pair cases | Pair mismatches | Triple cases | Triple mismatches |
| --- | ---: | ---: | ---: | ---: |
| composition | 4,096 | 2,360 | 262,144 | 185,436 |
| finite positive fixed point | 4,096 | 1,128 | 262,144 | 62,364 |
| projection | 4,096 | 0 | 262,144 | 0 |
| selection | 4,096 | 0 | 262,144 | 0 |
| set union | 4,096 | 0 | 262,144 | 0 |

0 mismatchは一般証明ではなく、この三node有限corpusでのbounded compatibilityだけを意味する。

## 小さいmerge algebra

今回支持された境界は次である。

```text
Repository merge       compatible immutable Object集合のset union
Merge Root             exact parentsとhistoryを保持する新しいopaque Root
Post-merge Evaluation  merged SourceをDefinition／Context／Semantics等のexact pinsで評価
```

Merge Rootを保存しただけではHeadSetを減らさない。accepted Publicationだけがancestor Headsを縮約する。
Head reductionはsemantic Conflictの解消ではない。cross-branch composition、reachability、retraction、uniqueness、
Context reselectionはpost-merge Evaluationで初めてResultまたはtyped Conflictになる。

## Compatibility pins

Semantics、Definition bytes、Context、knowledge cut、Receipt closure、authority decisionを一軸ずつ変えると、
それぞれ別のtyped incompatibilityになった。ambient latestや「だいたい同じDefinition」によるmergeは採用しない。

semantic setが同じdirect／nested mergeでも、Root ancestryとprovenance occurrencesは同じではない。
意味同一性を履歴同一性へcollapseしない。

## Archive replay

complete detached closureからparent Results三件とpost-merge Result一件をCurrent substitutionなしで再生できた。
Source parent、Semantics、Definition bytes、Context、Receipt closure、authority decision、provenanceのどれか一つが
欠けると`ARCHIVE_CLOSURE_MISMATCH`になり、historical Viewを生成しない。

## Claim audit

12件のstorage-to-semantics／individual-to-composed／parity-to-causality方向の持ち上げを監査した。
特に「Repository unionならResultもunionできる」は反例によりmodel correction、「Root mergeならConflictも解消済み」
はclaim downgradeになった。High／Medium findingは全件terminal dispositionとclosureを要求する。

## Execution evidence

POSIXとSQLiteは64 segmentsすべてでbyte一致した。guarded runは`sid=2710544 remaining=0`、effective nice 19、
idle I/Oで完了した。checkpoint再開ではsegment hashが不変で、再加算は起きなかった。

## 非結論

これはstable merge algebra、formal proof、unbounded graph／topology、consensus、production、Rust、Spannerを支持しない。
Version assignment／freezeは人間の権限であり、ここでは行っていない。public preparation／copy／push／tagも未認可である。

独立final review、CS-MD、Contextusの最終gateは執筆時点でpendingである。

## 初回review後のcorrection

初回独立reviewは、quick semantics、mutation、long parity、audit、Repository collision、Root／Head、archive／history、
checkpointに実因果経路を通らないGREENがあるとして`REVISE`を返した。correctionでは、case ID／定数による出力を
actual Object transaction、Root graph／Publication、fact／Definition evaluation、archive traversal、ancestry／occurrence
比較へ置換した。mutationはnormalとfaultを同じdecision kernelへ通し、long parityはcountではなく全caseの
identity／output／mismatch digestまで比較する。

current lightweight evidenceはquick、三shell各4 examples／0 failures、12 claim audit、15 inherited suites／heavy 0、
CS-MD 11 files／0 MUST／67 SHOULD、Contextus `cs-md-only` GREENである。correction後long rerunとindependent exact-commit
re-reviewは進行中であり、このsectionはまだfinal acceptanceを主張しない。

## 二度目のreview後のcorrection

二度目の`REVISE`は、mutationが別kernel、audit detector六件がnonempty check、SQLite archiveがrole countだけ、
Context reselectionがContextを読まない、四法則がObject mapでなくbit OR、という五穴を見つけた。これらはすべて
actual decision path、12固有property、archive byte replay、Context rule、64 Object-state mergeへ置換した。

さらにSC08はCurrent decoyのbytesを実際にhistorical Viewへpublishするfaultへ強化した。最終long runはguardの
安全停止をcheckpoint resumeで継続し、`executed=58 skipped=6`、`sid=3269454 remaining=0`で完了した。同じstateの
再開は`executed=0 skipped=64`だった。final exact-commit reviewは執筆時点でpendingである。

独立reviewはexact `fea724c1e98a`のsemantic implementationを最終的に`ACCEPTED`とした。pendingという直前の文は
review前の履歴であり、current authorityはこの段落である。Acceptance 1–20は有限tool boundary内でGREENになった。
Version assignment／freezeとpublic promotionは依然として別の人間判断である。

## Correction — E178–E185によるObject-state domainの限定

本書のRepository set-union algebraは、同じObject IDが高々一つのexact representationへ対応するwell-formedな
eligible Object stateのdomainに限定される。rawなID–Value observation substrateへsame-ID／different-bytesが届くこと
自体を禁止した証拠ではない。後続E178–E185は、observed multivalue candidatesを保持し、exact Rootと
Definition-relativeなeligible Object Viewで機能的一意性またはtyped collisionを導く方式を比較した。

E170のatomic rejectionはeligible state transitionへpartial applyしない境界として維持される。配送された候補bytes、
historical branch Root、そのprovenanceを必ず消去するという結論には使わない。
