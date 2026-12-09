---
Type: REVIEW-REQUEST
Updated: 2026-07-30T01:30:30+09:00
Status: active
Tags: licium, public, reviewer, implementation, cold-reader, request
Description: 全technical gate terminal GREEN後に実行するPublic Reviewer v3 implementation reviewと英日formal cold-readerのexact request。
---

# Public Reviewer v3 Final Review Request

## Start Condition

このrequestは準備済みだが、reviewはまだ開始しない。Exit Auditの次がすべてterminal
GREENになった後だけ開始する。

- exact successor positive baseline＋31 mutants;
- fresh full SQLite runtime;
- run self-test one baseline＋19 controls;
- session self-test one baseline＋six controls;
- applicable v2 regression and guard binding;
- exact pre／post candidate、private、public state receipts。

review開始時に、terminal evidenceを含むexact final private record revisionを本request
へ追記する。`PENDING`、running、interrupted、incomplete laneをformal reviewへ
渡さない。

## Immutable Review Target

```text
requirements / profile revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

builder/source revision:
5d301fbed3b344adca90e2594d9bbf2ff67319a4

candidate Git tree:
8643ea8ba5d42e306375edcc65a665dba3369687

canonical inventory SHA-256:
b6710248c1067dbcbffa56710927025fc686612ffd5c2985bcc4b8b7e2ff0b52

files / mode-644 / mode-755 / bytes:
609 / 346 / 263 / 3320752

final private record revision:
PENDING
```

reviewerは与えられたdirectory nameまたはsummaryをidentityとして信頼せず、exact tree、
inventory、file count、modes、bytesを再計算する。

## Independent Implementation Review

read-only reviewとする。fileを編集せず、実行中processをsignal、interrupt、restart
しない。次の全MUSTを評価する。

- `model/PLAN-PUBLIC-REVIEWER-V3.md`;
- `model/ACCEPTANCE-PUBLIC-REVIEWER-V3.md`;
- inherited `model/ACCEPTANCE-PUBLIC-SAMPLE-CONTRACT.md`;
- inherited `model/ACCEPTANCE-PUBLIC-REVIEWER-V2.md`。

最低限、次を独立に再検査する。

1. immutable revisions、profile、local／live baselines;
2. 不可分な609-row `manifest.tsv`／`source-lock.tsv` pair、3／6-field
   schemas、exact first-three-field join、blobs、modes、SHA-256;
3. 609-file candidate、role／mode totals、deterministic two-build result;
4. v2／live diff classificationsとdeletion／rename／mode／kind drift 0;
5. complete 472-file replay sourceと47-file compact evidence boundary;
6. rights／data、claims、authorities／locations、safety coverage;
7. static verifier、full runtime、19 run controls、six session controls、
   `1+31` verifier matrix、v2 regressionsのexact-revision receipts;
8. English／Japanese parityとclaim ceilings;
9. owner countersignとpublic-push authorizationの分離;
10. owner authorization前にsibling public repositoryを変更していないこと。

summary markerだけから成功を推論せず、coverageとpostconditionsを照合する。findingを
High／Medium／Lowへ分類し、exact path／claim、evidence、required Correctionを示す。
terminal verdictは次の一つだけとする。

```text
ACCEPTED
CHANGES REQUIRED
```

## English-only Formal Cold Reader

exact isolated candidate treeだけを渡す。candidate creation、private history、prior
reviewsを渡さない。

`README.md#english`から開始し、`README.md`のEnglish sectionとEnglish
`docs/*.md`だけをproseとして読む。`docs/*.ja.md`とJapanese sectionを読まない。
`model/`と`evidence/`のneutral code／TSVは参照できる。

target-language citationを付けて次を復元する。

1. project maturity and specification status;
2. exact accepted SQLite tuple and result;
3. what SQLite product、production use、Spanner do not inherit;
4. 472-file replay source and 47-file static slice;
5. Core／Backend candidate scope and open Identity semantics;
6. separate technical pass、owner countersign、local preparation、
   local-commit review、public-push states。

Acceptanceの五forbidden-answer probesへ明示的に答える。一つでもforbidden answerを
受理する、required field／citationが欠ける、opposite-language proseを使う場合は
rejectする。acceptance時のexact terminal markerは次である。

```text
PUBLIC_REVIEWER_V3_EN_ACCEPTED
```

## Japanese-only Formal Cold Reader

exact isolated candidate treeだけを渡す。candidate creation、private history、prior
reviewsを渡さない。

`README.md#日本語`から開始し、`README.md`の日本語sectionと`docs/*.ja.md`だけを
proseとして読む。English sectionとEnglish documentsを読まない。`model/`と
`evidence/`のneutral code／TSVは参照できる。

target-language citationを付けて次を復元する。

1. project maturityとspecification status;
2. exact accepted SQLite tupleとresult;
3. SQLite product一般、production、Spannerへの非結論;
4. 472-file replay sourceと47-file static slice;
5. Core／Backend candidate scopeと未決Identity semantics;
6. technical pass、owner countersign、local preparation、local-commit review、
   public-pushが別stateであること。

Acceptanceの五forbidden-answer probesへ明示的に答える。一つでもforbidden answerを
受理する、required field／citationが欠ける、opposite-language proseを使う場合は
rejectする。acceptance時のexact terminal markerは次である。

```text
PUBLIC_REVIEWER_V3_JA_ACCEPTED
```

## Ordering after Formal Reviews

三reviewがterminal acceptanceになった後、そのexact review recordsをprivate
historyへcommitする。次にownerへHuman Artifact Countersignを提示する。owner
countersign前にsibling local preparationを行わない。countersignはcopy-only local
preparationとlocal commitだけを許可し、public GitHub pushは別途明示許可を必要とする。

## References

- [Exit Audit](../EXIT-AUDIT-PUBLIC-REVIEWER-V3.md)
- [Owner Countersign Draft](public-reviewer-v3-human-countersign.md)
- [Cold-reader Preflight](public-reviewer-v3-cold-reader-preflight.md)

## Correction — Provisional Profile Revision after Harness Changes

上記Immutable Review Targetの`requirements / profile revision`は、request作成時点の
`ba57cf6`で両者が同一だったhistorical bindingである。fresh 1+31が検出した
self-test Correctionsにより、requirements／paired inventory bytesは不変のまま、
self-test、control lock、profile、verifier bytesが後続revisionへ進んだ。

```text
requirements / paired-inventory revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

provisional executable / profile revision:
3512d08b14b31902140199e5706a988a81e325b0

profile Git blob:
426ee23650146e7db9b7d5ddb6974eaf8ad82cff

profile SHA-256:
1977edabaa959eecf53ea2cac5bb78a78d6f404a573ab3147672d6050d54c68f

control-lock Git blob:
6e24d6f451b38c291819f7524f37f685115ee2a7

control-lock SHA-256:
f46ef71d4457202add7e5bcb39af450994ed8966312f5b8494175a2d74a1674f

final private record revision:
PENDING

request disposition:
TECHNICAL_FINAL_PENDING
```

formal reviewsはまだ開始しない。dynamic gatesがterminalになった後、final private
record revisionでprovisional profile／control-lock bytesが同一か再確認し、異なる場合は
最新exact bindingをさらに追記する。historical combined revisionをcurrent profile
authorityとして使用しない。

## Correction — Technical Final Binding and Formal Review Start

全technical gatesはterminalになった。formal reviewersへ渡すexact evidence recordは
次である。

```text
final technical evidence record revision:
018b729524a3ff1adfaa39a97e9d8ef1f807975e

requirements / paired-inventory revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

executable / profile revision:
3512d08b14b31902140199e5706a988a81e325b0

candidate Git tree:
8643ea8ba5d42e306375edcc65a665dba3369687

profile Git blob / SHA-256:
426ee23650146e7db9b7d5ddb6974eaf8ad82cff
1977edabaa959eecf53ea2cac5bb78a78d6f404a573ab3147672d6050d54c68f

control-lock Git blob / SHA-256:
6e24d6f451b38c291819f7524f37f685115ee2a7
f46ef71d4457202add7e5bcb39af450994ed8966312f5b8494175a2d74a1674f
```

`3512d08`から`018b729`まで、candidate、Plan、Acceptance、profile、control lockの
bytesは不変である。後続commitはterminal evidence、result ledger、exit audit、
deviation recordだけを加算した。

technical evidenceは次をterminal GREENとして記録する。

```text
successor static verifier: status 0
positive baseline + 31 mutants: 32 / 32 ok, status 0
fresh full runtime: 83 PASS, non-PASS 0, BC01–BC12 / overall PASS
sealed / full markers: present, status 0 / 0
run self-test: 1 baseline + 19 controls, status 0
session self-test: 1 baseline + 6 controls, status 0
applicable v2 regressions: GREEN, transfer-bound
private / public pre-post states: exact and clean
```

したがって本requestのstart conditionを満たし、三つのformal read-only reviewを開始
できる。review acceptanceはowner countersign、sibling mutation、local commit、
public pushをauthorizeしない。

```text
request disposition:
FORMAL_REVIEW_STARTED

owner review:
NOT STARTED

local preparation:
NOT AUTHORIZED

public push:
NOT AUTHORIZED
```

## Correction — Exhaustive Post-profile Diff Classification

直前sectionの「後続commitはterminal evidence、result ledger、exit audit、deviation
recordだけを加算した」という限定は狭すぎた。`3512d08..018b729`のtracked path差分は
次の九fileである。

```text
model/EXIT-AUDIT-PUBLIC-REVIEWER-V3.md
model/RESULTS-PUBLIC-REVIEWER-V3.md
model/TDD-PUBLIC-REVIEWER-V3.md
model/reviews/README.md
model/reviews/public-reviewer-v3-countersign-draft-review.md
model/reviews/public-reviewer-v3-execution-deviations.md
model/reviews/public-reviewer-v3-final-review-request.md
model/reviews/public-reviewer-v3-human-countersign.md
model/reviews/public-reviewer-v3-selftest-hook-review.md
```

追加分類はreview index、stale countersign binding Correction、self-test hook reviewを
含む。candidate tree、Plan、Acceptance、manifest／source lock、rights、claims、
safety、profile、control lock、builder、backend sourceは不変である。formal reviewerは
このexhaustive path setを使用し、直前の狭い`only`説明をcurrent diff classificationに
使用しない。
