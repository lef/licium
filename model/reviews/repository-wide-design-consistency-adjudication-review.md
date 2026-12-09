---
Type: REVIEW
Updated: 2026-07-18T13:35:00+09:00
Status: completed
Tags: licium, architecture, review, adjudication, consistency, claude-opus
Description: Gemini repository-wide consistency findingsに対するGPT-5.6 adjudicationを独立検証するClaude Opus 4.6のread-only review。
---

# Repository-wide Design Consistency Adjudication Review

## Provenance

- **Reviewer**: Claude Opus 4.6
- **Date**: 2026-07-18
- **Authority**: 本reviewはread-only observationであり、仕様やcurrent design indexを変更しない。`model/reviews/README.md`が定めるauthority boundary（finding → adjudication → accepted Correction → current design index）に従い、verdictは既存文書への直接修正を意味しない。
- **原finding**: [Gemini review](repository-wide-design-consistency-review.md)（五件）
- **原adjudication**: [GPT-5.6 adjudication](repository-wide-design-consistency-adjudication.md)（五件）

## Scope

1. GPT-5.6の五dispositionが、Git chronology・identity domain scope・experiment claim boundary・append-only Correctionを正しく裁定しているかの独立検証。
2. `model/reviews/README.md`のauthority boundaryとreview分離構造の妥当性評価。
3. 次の文書一貫性PLANに必要な最小要件。

## Evidence Base

以下を直接精読した。

- `model/reviews/repository-wide-design-consistency-review.md`
- `model/reviews/repository-wide-design-consistency-adjudication.md`
- `model/reviews/README.md`
- `docs/DESIGN.md`
- `model/RESULTS-E61-E66.md`, `model/PLAN-E61-E66.md`, `model/ACCEPTANCE-E61-E66.md`
- `model/RESULTS-PAIR-TUPLE.md`（PT1–PT5全sections）
- `model/reviews/e61-e66-acceptance-rereview.md`
- `docs/evaluation-kernel-experiments-e61-e66.ja.md`
- `docs/end-to-end-reference-execution-slice-e67-e72.ja.md`
- `model/RESULTS-E67-E72.md`
- `docs/repository-kernel-and-backend-contract.ja.md`（Correction 2含む）
- `docs/licium-minimal-data-model.md`（Section 3, 8, 20）
- `docs/semantic-experiments-e1-e15.ja.md`
- `docs/spanner-backend-capability-mapping.ja.md`
- `model/RESULTS-E25-E30.md`, `model/reviews/e25-e30-plan-review.md`
- `model/RESULTS-E31-E35.md`
- `model/RESULTS-EPOCH-ROTATION.md`
- `docs/gc-free-policy-transition-for-review.en.md`
- `model/PLAN-E73.md`
- Git log（chronology検証）
- E66 `expected-evaluation-side-effects.tsv`、E69 `expected-read-write-diff.tsv`

---

## Finding 1: Change-ID型継続IDの採用方針

### GPT-5.6 Disposition: `scope-qualification-defect`

### 独立検証

**Chronology**: GPT-5.6の指摘は正確である。Git logにより確認：

```text
cc28f2e 2026-07-17T10:59:27+09:00 Record PT3 context delegation results and audit
e732cdd 2026-07-17T20:29:06+09:00 Document and audit E61-E66 evaluation kernel
```

PT3が先、E61-E66が後である。Geminiの「E61-E66で棄却した原則をPT3で後に覆した」という時系列主張は事実に反する。

**Domain Scope**: E64が棄却したのは「同じpinsから得られるlogical evaluation equivalenceへの専用永続ID」（`RESULTS-E61-E66.md` L41, L64）であり、PT3が導入したのは「rewrite/supersede/retract/auditを同じ論理対象へ作用させるstable logical lineage ID」（`RESULTS-PAIR-TUPLE.md` L224-L228）である。対象のidentity domainが明確に異なる。Evaluation equivalenceとGrant/Selector revisionは別の概念領域である。

**Reading risk**: ただしGPT-5.6が指摘するreading riskは実在する。`RESULTS-E61-E66.md` L64の「canonical bytes、global Evaluation ID、Result content hash、Change-ID相当」というNot Supported項目は、Change-IDの棄却がEvaluation identity domainに限定されることを明示していない。「Change-ID相当」という広い表現を使っている。

### Verdict: GPT-5.6 disposition **妥当**

chronology訂正は証拠に基づいて正確であり、scope分離の判断も正しい。追加措置としてE61-E66のNot Supported項目の限定を明記する提案も適切である。

---

## Finding 2: pure EvaluationとResult persistence

### GPT-5.6 Disposition: `boundary-defect`

### 独立検証

**Fixture evidence**: `expected-evaluation-side-effects.tsv`の実データを確認した：

```text
evaluation-head-effect        0  1  0
evaluation-incomplete-effect  0  1  0
evaluation-ordinary-read      0  0  0
evaluation-stale-effect       0  1  0
evaluation-retry              0  0  0
```

`result_write_count=1`は、stale/incompleteを含む四つのeffect-targeting evaluationで発生している。これはordinary readの`result_write_count=0`と明確に対比される。

**E67-E72での強化**: E69の`expected-read-write-diff.tsv`では`evaluation-read-1 0`, `evaluation-read-2 0`であり、ordinary readがDB全体のsorted dumpレベルで完全にwrite-freeであることが、E61-E66より強い手段（`.dump | sort`の全量比較）で確認されている。

**設計文書の表現**: `evaluation-kernel-experiments-e61-e66.ja.md` L13は「Kernelはさらにpure Evaluationとoptional Effectへ分かれる」、L20は「ordinary readはwriteを必要としない」と書く。一方でE66 Acceptance Section 11.5は「stale/incomplete effectのresult_write_count=1は、evaluation段階でResultをpersistするが、effect適用は別」と説明している。

**分析**: GPT-5.6の裁定は実質的に正しい。現在の文書は三つの概念を明確に分離していない：

1. `Evaluate`: pinned inputsからResultGraphを生成する**純粋計算**
2. `Record`: ResultGraphをResult Storeへ永続化する**optional write**
3. `Apply`: ResultGraph + EffectRequest + ExpectedStateからstate transitionを行う**effectful operation**

`result_write_count=1`が`state_change_count=0`と共存していることは、Result persistenceがRepository state transitionではないことを示す。しかし「pure Evaluation」というphase名はRecord段階のwriteを含意してしまうため、用語と実態が不一致である。

**ただし**: GPT-5.6が提案した三phase分離（Evaluate/Record/Apply）はcontract候補であってこのreviewから採用するものではないという留保も適切である。

### Verdict: GPT-5.6 disposition **妥当**

boundary-defectの判定は正確。E67-E72のordinary-read write-free証拠はさらにこの分離の妥当性を裏付ける。

---

## Finding 3: Spanner対応のオーバークレーム

### GPT-5.6 Disposition: `false-positive-with-reading-risk`

### 独立検証

**Spanner mappingの自己宣言**: `spanner-backend-capability-mapping.ja.md`は冒頭で「これはvendor documentationを読むdesign-time capability mappingである。experimentでもadapter conformanceでもない」（L15）と明示し、全mapping項目に`unverified`を付記している。Section "Claims explicitly not made"（L28-L33）で五項目の非主張を列挙している。

**E25-E30 plan review**: Opus reviewは確かにE29がconcurrency/contention/atomicityを実証したという主張を棄却している（L678-L679）。しかしこれは**E29実験のclaim scopeに対する**棄却であり、設計文書全体がSpannerを「実証済み」として扱っているという主張とは異なる。

**本文とCorrection**: `repository-kernel-and-backend-contract.ja.md` L101の「Spannerではread-write transactionとcommit orderingを利用できる」は、L122の「Spanner adapterは強いtransaction、external consistency、stale readsを利用してよい」とともに、**設計上の候補**として述べている。Correction 1.3（L187）は「Spannerとの対応はexperimentではなく、別のunverified design-time capability mappingに置く」と限定している。

**分析**: Geminiの「未検証の前提が事実であるかのように扱われている」という主張は過度である。文書群は一貫して「unverified」「candidate」「利用してよい（permission, not proof）」と限定している。ただしGPT-5.6が指摘する「append-only Correctionの優先順位が文書横断で見えにくい」というreading riskは実在する。本文を単独で読むとCorrectionの限定が見落とされやすい。

### Verdict: GPT-5.6 disposition **妥当**

Geminiの主張はfalse positiveであることを確認した。設計文書はSpanner対応を未検証の候補として一貫して扱っている。reading risk（本文だけ読んで後段Correctionを見落とすリスク）への対処は次のPLANに委ねるのが適切。

---

## Finding 4: Canonical Identity Dataの所在

### GPT-5.6 Disposition: `terminology-defect`

### 独立検証

**「Canonical ID:Value Store」の実在**: `licium-minimal-data-model.md` L238に`Canonical ID:Value Store`という概念が明示的に存在する。これはDirectory、LDAP、GraphQLのViewがそこから構築されるauthoritative sourceであり、正本の所在はアーキテクチャ上存在する。

**Section 3.1のIdentity除外**: L64-L80でCore primitiveから除外されるのは`Identity`、`Subject`、`Predicate`等の**特権フィールド（ontology）**である。これは「Coreが正本データを保持しない」こととは別であり、「CoreはID:Valueという汎用二項構造でデータを保持するが、そのうちどれがIdentityであるかを特権的に知る必要はない」という意味である。

**Section 20のProtocol制約**: L613の「Protocol components SHALL NOT own canonical identity data」は、正本がProtocol側に流出してはならないという制約であり、「正本が存在しない」という主張ではない。正本はCanonical ID:Value Store（= Repository）に置かれる。

**分析**: GPT-5.6の判断は正確である。Geminiの「正本が存在し得る場所がシステムから完全に消失」という結論は、Canonical ID:Value Store（Repository）の存在を見落とした誤読に基づくfalse positiveである。ただし「canonical identity data」という用語が、raw Source dataとderived Identityを混同させるriskは実在する。

### Verdict: GPT-5.6 disposition **妥当**

terminology-defectの判定は正確。正本の所在は消失しておらず、用語の不明確さだけが実在するリスクである。

---

## Finding 5: GCライフサイクル方針の衝突

### GPT-5.6 Disposition: `supersession-gap`

### 独立検証

**E31-E35の実態**: `RESULTS-E31-E35.md` L44-L48を確認した。E35は「`Current ∪ Pins`から到達不能なobjectのexplicit GC」を実装している。しかしGeminiの「loser Rootの物理削除をRepository Kernelの要件として組み込んだ」という要約は強すぎる。E35のGCはunreachable objectsのsweepであり、publication loserの積極削除ではない。L99のSection 5 「二writerが同じbase Rootから別Rootを提案した場合...loser Rootとfactsを削除する必要はない」（`repository-kernel-and-backend-contract.ja.md`）は、初期設計時点ですでにloser Root保持を意図している。

**GC-free Epochへの移行**: `RESULTS-EPOCH-ROTATION.md` L87-L99は「GC-free」を精密に定義している：「No canonical delete API in normal operation. No reachability sweep across the permanent archive. Active replicas may be released one complete Epoch at a time.」これはE31-E35の「explicit GCが実装可能である」という証拠と矛盾しない。両者の関係は：
- E31-E35: GCの**メカニズム**（reachability mark + sweep）が実行可能であることの証明
- ER1-ER4: canonical coreの**ポリシー**としてGCを通常operationから除外し、archive rotationで置き換える方針

**E73との接続**: `PLAN-E73.md`はE67-E72とER1-ER4を前提とし、`reclaim`と`retention`を分離して検証する。GCのメカニズム自体は否定せず、witness-first safety（何を保持すべきか）を先に確立する設計であり、方針転換の次段階として整合する。

**gc-free-policy-transition-for-review.en.md**: この文書はGPT-5.6 review向けに作成され、方針転換の意図と範囲を明示的に記録している。「these are adjacent layers, not a strict policy rollback」（L51）という記述は概ね正確だが、「adjacent layers」という表現は方針転換の実在を薄めすぎている面がある。

**分析**: GPT-5.6の`supersession-gap`判定は正確である。方針転換は実在するが（prototype-level mechanism → core-policy GC-free）、これは矛盾ではなく意図的なscope narrowingである。ただし旧prototype evidenceとcurrent normative policyを文書グラフ上で追跡するsupersession mechanismが不足している点も正確に指摘されている。

### Verdict: GPT-5.6 disposition **妥当**

方針転換をsupersession-gapと判定したのは正確。GC-free policy transition notesの存在はこの追跡問題の部分的解決であるが、文書グラフ全体のsupersession索引としてはまだ不十分。

---

## Authority Boundaryの妥当性評価

`model/reviews/README.md`が定める構造を評価する：

1. **「Review findingは仕様ではない」**: 妥当。Gemini findingの五件のうち少なくとも二件（#3, #4）はfalse positiveまたはterminology問題であり、findingが即座にcurrent specificationを変更するとリポジトリの整合性が破壊される。
2. **原review／adjudication分離**: 妥当。Gemini reviewを削除せず原文保存し、GPT-5.6 adjudicationを別文書として追記する構造は、歴史の保持と誤読防止を両立する最小整理である。
3. **finding → adjudication → accepted Correction → current design indexの四段階パイプライン**: 妥当。ただし現状ではcurrent design indexが存在しないため、adjudicationの結果が実際のCorrectionへ接続するメカニズムが未整備。

---

## 総合Verdict

| Finding | Gemini Disposition | GPT-5.6 Disposition | Claude Opus Verdict |
|---|---|---|---|
| 1. Change-ID | 方針逆転 | scope-qualification-defect | **GPT-5.6に同意**。chronology逆、domain scope異なる。reading riskのみ実在 |
| 2. pure Evaluation | 境界破綻 | boundary-defect | **GPT-5.6に同意**。phase名と実態の不一致は実質的。ただし矛盾ではなく用語精度の問題 |
| 3. Spanner | オーバークレーム | false-positive-with-reading-risk | **GPT-5.6に同意**。設計文書はunverifiedを一貫して維持。reading riskのみ実在 |
| 4. Canonical Identity | 概念消失 | terminology-defect | **GPT-5.6に同意**。Canonical ID:Value Storeは明示的に存在。false positive |
| 5. GC lifecycle | 方針衝突 | supersession-gap | **GPT-5.6に同意**。意図的scope narrowingであり矛盾ではない。索引不足は実在 |

GPT-5.6の五件全てのdispositionは、Git chronology、各実験のclaim boundary、append-only Correction、文書の原文を正しく参照した上での適切な裁定であると独立検証した。

---

## Severity-ordered Actions

### Severity: Medium（用語精度）

1. **Evaluate/Record/Apply三phase分離の明確化**（Finding 2）: current contractとして直ちに採用するのではなく、次のPLANで`result_write_count`がordinary read（=0）とeffect-targeting evaluation（=1）で分かれるfixture evidenceに基づき、phase名の用語定義を最小限で修正する。E69のwrite-free証拠が追加裏付けとなる。

2. **E61-E66 Not Supportedの限定注記**（Finding 1）: 「Change-ID相当」がEvaluation identity domainに限定されることを、RESULTS-E61-E66.mdまたは後続文書で明記する。

### Severity: Low（reading risk軽減）

3. **Append-only Correctionの優先関係の可読性**（Finding 3, 5）: 本文を単独で読んだ際にCorrection/unverified noteの存在に気づける最小措置（例：本文冒頭に「Correction n参照」の一行追記）を検討する。

4. **canonical Source / Repository state / derived Identityの用語分離**（Finding 4）: `canonical identity data`という語をauthoritative Source data, Repository state, derived Identityに分けて使い分ける用語ガイドを一文書で定める。

5. **Supersession索引**（Finding 5）: E31-E35のprototype GC evidenceとER/Epoch GC-free policyとE73 retention witnessの三段階の関係を一箇所で追跡できる索引を作成する。`gc-free-policy-transition-for-review.en.md`はこの部分的解決であるが、current design indexの一部として位置づけを明確化する。

### 不要な措置

- Claim registryの新設やstructured lintの導入はこのreviewからは不要。
- 新schema/new Correction/new experimentの先取りは行わない。

---

## 次の文書一貫性PLANに必要な最小要件

1. **Current contract index**: 歴史的experiment evidenceと現行normative claimを区別する一覧表。最小形はDesign.mdの各項目に`current | historical | superseded`のstatusを付与すること。
2. **Evaluate phase用語の精密化**: Finding 2のfixture evidenceに基づく最小Correction。新experimentは不要（E66 + E69の既存evidenceで十分）。
3. **Supersession chain記録**: Finding 5のGC policy遷移のような意図的scope narrowingを、対象文書のCorrection節から辿れるようにする。gc-free-policy-transition-for-review.en.mdをこのcontextに位置づける。
4. **用語ガイド**: Finding 1, 4の限定・分離を一文書にまとめる。

---

## 既存ファイルの変更

本reviewはread-only reviewとして実施した。PLAN、ACCEPTANCE、RESULTS、DESIGN、既存review、テスト成果物およびその他の既存ファイルを一切変更していない。commitも行わない。

FINAL_REVIEW_ACCEPTED_DOCUMENT_CONSISTENCY_ADJUDICATION
