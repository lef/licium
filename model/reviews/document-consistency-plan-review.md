---
Type: REVIEW
Updated: 2026-07-18T14:00:00+09:00
Status: completed
Tags: licium, architecture, review, document-consistency, plan, claude-opus
Description: PLAN-DOCUMENT-CONSISTENCY.mdの独立critical review。五question sufficiency、topic-level index KISS boundary、evidence range、Correction discriminability、workflow soundnessを検査。
---

# Document Consistency Plan — Independent Critical Review

## Provenance

- **Reviewer**: Claude Opus 4.6 (fresh process, no prior participation in PLAN authoring)
- **Date**: 2026-07-18
- **Authority**: Read-only review. Existing files are not modified. [Review Authority Boundary](README.md) に従い、verdictはcurrent designの直接変更を意味しない。
- **Subject**: [PLAN-DOCUMENT-CONSISTENCY.md](../PLAN-DOCUMENT-CONSISTENCY.md)

## Scope

以下の七検査目的を評価する。

1. D1–D5とcold-reader five questionsが、historical evidenceからcurrent designへ一意に到達するGoalに対して必要十分か。
2. topic-level Current Contract Indexが、document-level Statusの粗さを補いつつ、stable Claim ID registryや新schemaへ膨張しないKISS境界にあるか。
3. Evaluate/Record/Apply candidateが既存E66/E69 evidenceから支持される範囲を越えていないか。新experiment不要という前reviewの判断と整合するか。
4. Change-ID scope、Spanner evidence level、canonical Source/derived Identity、E31–E35→Epoch→E73 supersession chainのRequired CorrectionとAcceptance Questionが、誤読を実際に判別できるか。
5. append-only Correction、日英parity、authority path、cold-reader workflowに循環・曖昧さ・実行不能性がないか。
6. Deliverablesがreview前に過剰固定されていない一方、Acceptance作成時に実装対象を確定できるか。
7. 不要なclaim registry、structured lint、RDF、新experiment、Core設計判断が密輸されていないか。

## Evidence Base

以下を直接精読した。

- [PLAN-DOCUMENT-CONSISTENCY.md](../PLAN-DOCUMENT-CONSISTENCY.md)（全259行）
- [repository-wide-design-consistency-review.md](repository-wide-design-consistency-review.md)（Gemini五findings）
- [repository-wide-design-consistency-adjudication.md](repository-wide-design-consistency-adjudication.md)（GPT-5.6裁定）
- [repository-wide-design-consistency-adjudication-review.md](repository-wide-design-consistency-adjudication-review.md)（Opus独立検証）
- [README.md](README.md)（authority boundary）
- [docs/DESIGN.md](../../docs/DESIGN.md)（現Document Graph、260行）
- [RESULTS-E61-E66.md](../RESULTS-E61-E66.md)（E64 identity roles、Not Supported）
- [RESULTS-PAIR-TUPLE.md](../RESULTS-PAIR-TUPLE.md)（PT3 Change-ID analogy、L222–228）
- E66 [expected-evaluation-side-effects.tsv](../experiments/e66-observed-effect/expected-evaluation-side-effects.tsv)（6行fixture）
- E69 [expected-read-write-diff.tsv](../tdd/e69-pure-read-view/expected-read-write-diff.tsv)（2行fixture）
- [RESULTS-E31-E35.md](../RESULTS-E31-E35.md)（E35 retention/GC、121行）
- [RESULTS-EPOCH-ROTATION.md](../RESULTS-EPOCH-ROTATION.md)（GC-free定義、L87–95）
- [PLAN-E73.md](../PLAN-E73.md)（retention witness plan）
- [gc-free-policy-transition-for-review.en.md](../../docs/gc-free-policy-transition-for-review.en.md)（方針転換記録）
- [RESULTS-E67-E72.md](../RESULTS-E67-E72.md)（end-to-end lifecycle）

---

## Findings（severity順）

### F-0: No Critical or High Severity Finding

PLANに破壊的欠陥、evidence偽造、循環依存、密輸された設計判断は検出されなかった。以下は全てMediumまたはLow severityである。

---

### F-1: D2 Evaluate/Record/Apply — "candidate vocabulary"の曖昧な拘束力（Medium）

**Evidence**: PLAN §6 L112–118は三行の`Candidate Vocabulary`を示し、L118で「PLAN時点のcandidateであり、review前にcurrent contractへ昇格しない」と留保する。一方、Required Correction（L122–125）はこの三phaseの存在を前提として書かれており、「state transitionがないことと、あらゆるpersistent writeがないことを同一視しない」（L123）はRecord phaseが存在しなければ意味をなさない。

**Impact**: Correctionの文言がcandidate vocabularyに依存しているため、review中にcandidate語彙が修正されるとCorrectionの意味が不安定になる。candidateとRequired Correctionの依存関係が一方向ではない。

**Minimal Correction**: Required Correctionの四項目を、candidate vocabulary（Evaluate/Record/Apply）に依存しない観測事実の言い方へ書き換えるか、あるいは「Correctionはcandidate vocabularyの具体的phase名ではなく、E66 fixture evidenceの`result_write_count`区別に基づく」と明記する。

---

### F-2: Cold-reader Question 2の回答可能性が既存DESIGN.mdの構造に依存（Medium）

**Evidence**: PLAN §11 Cold-reader Question 2は「pure Evaluation、Result recording、Effect Applyのどこでpersistent writeが起き得るか」と問う。しかしこの三語はPLAN §6のcandidate vocabulary（まだcurrent contractではない）であり、DESIGN.mdのCurrent Contract Indexが実装されて初めてstart nodeから回答可能になる。

一方、cold-reader reviewのprecondition（§11 L229「docs/DESIGN.mdだけをstart nodeとして次へ回答する」）は明確だが、Question 2の成功条件は実質的にD2 Correctionの完了を前提にしている。

**Impact**: Cold-reader質問とRequired Correctionの順序依存が暗黙的。cold-reader reviewが「D2 CorrectionとCurrent Contract Index反映後に」実施されることは§10 workflowのstep 4–6から推論できるが、Question 2だけを見ると循環に見える。

**Minimal Correction**: Cold-reader Questions冒頭に「以下の質問はD1–D5のCorrection反映およびCurrent Contract Index追加後に回答する」と明記する。§10 step 6がstep 5完了後であることから自明ではあるが、cold-reader section単独での可読性のため。

---

### F-3: D1の "全entryへのstable ID" という否定が過剰に広い（Low）

**Evidence**: PLAN §5 L92は「全entryへのstable ID、Evaluation equivalence専用ID、logical object lineage IDを分ける」とRequired Correctionに書く。PT3のChange-ID Analogyセクション（`RESULTS-PAIR-TUPLE.md` L226）は「このanalogyは全entryへIDを要求しない」と書いている。PLANの表現はPT3の原文と整合する。

しかし「分ける」という動詞が、三概念をE61–E66のResults文書上で分離表記するのか、それともdesign-wide用語として定義するのかが不明である。前者はD1のscopeに適切だが、後者はD4（用語整理）との重複を生む。

**Impact**: D1のCorrection scopeがD4へ侵入しうる。

**Minimal Correction**: D1 Required Correctionの「分ける」を「E61–E66 Results/design summaryの文脈で三概念の対象domain差を注記する」のように限定する。design-wide用語定義はD4へ集約する。

---

### F-4: D3 Acceptance QuestionのYes/No精度（Low）

**Evidence**: PLAN §7 L145「Has the Repository Kernel contract been proven on Spanner?」への期待回答は`No`。しかし`proven`の基準が未定義である。E29がSQLite上で特定のcontract propertyを観測したことは事実であり、Spanner capability mappingがdocumented vendor featureを読んだこと自体は「design-time mapping」として完了している。

`proven`が「fixture実行で観測した」を意味するなら`No`は明確。「論理的に矛盾がない」を意味するなら回答が変わりうる。

**Impact**: 回答者によってproven/unprovenの閾値が異なる場合、cold-reader reviewで一貫性が崩れる可能性がある。

**Minimal Correction**: 質問を「Has the Repository Kernel contract been verified by executing test fixtures against a real Spanner instance?」のように実行検証に限定するか、Acceptance Question解説に「provenはfixture-level observation evidenceの存在を意味する」と定義を添える。

---

### F-5: D5 Required Chainの "adjacent layers" 批判の具体性（Low）

**Evidence**: PLAN §9 L198は「adjacent layersだけで方針転換を過小表現しない」と指示する。この批判は`gc-free-policy-transition-for-review.en.md` L51の原文を指す。しかしPLAN自身が提示するRequired Chain（L183–194）の三段は、実質的にadjacent layersの意味を時系列とscope boundaryで明示化しており、批判対象と修正の差分が小さい。

**Impact**: 実装者が「adjacent layers」表現を削除すべきか保持してcontext付記すべきか判断しにくい。

**Minimal Correction**: 「adjacent layersだけで方針転換を過小表現しない」を「方針転換の実在と意図的scope narrowingを明示した上で、adjacent layersの関係を記述する」のように正の指示へ書き換える。

---

## Inspection Objective Audit

### 1. D1–D5とCold-reader Five Questionsの必要十分性

**検査結果: 十分**

五findingは全てGemini原review → GPT-5.6 adjudication → Opus独立検証で合意された実在のreading riskに対応する。追加のsixth topicが必要な未対処riskは検出されなかった。

Cold-reader five questionsはD1–D5と1:1に対応し、各questionがD側のAcceptance Questionの簡潔版として機能している。D側のAcceptance Questionがcurrent conclusion、authority link、scope boundaryを要求するのに対し、cold-reader版はDESIGN.mdからの到達性だけを検査する。この二層構造は適切である。

**ただし**: cold-reader questionsとD1–D5 Acceptance Questionsの関係（同一の検査対象に対する異なる精度レベル）が本文で明示されていない。これはF-2で指摘済み。

### 2. Topic-level Current Contract IndexのKISS境界

**検査結果: KISS境界内**

§4（L58–82）のindex row shapeは6 fields: Topic, Current, Authority, Evidence, Supersedes/Scope, Open。これは十分に最小であり、以下を明示的に排除している（L73）：

- machine-readable claim registry
- row ID
- global status enum
- schema version

新rowは「supersessionまたはrepository-wide reading riskが観測されたtopicへ限定」（L73）と制約されている。

初期五topicsはD1–D5に1:1対応し、review-drivenな最小集合である。

**判定**: document-level Statusの粗さ（README.md L41「文書単位のStatusだけではclaim単位のcurrent/supersededを表せない」）をtopic粒度で補い、Claim ID registry（Non-goals §3 L50）や新frontmatter schema（L51）へ膨張していない。KISSな中間解として適切。

### 3. Evaluate/Record/Apply Candidate の Evidence Range

**検査結果: Evidence範囲内、ただしF-1の曖昧さあり**

Candidate vocabularyが根拠とするevidenceを検証した：

- E66 `expected-evaluation-side-effects.tsv`: ordinary readの`result_write_count=0` vs effect-targetingの`result_write_count=1`。この区別はRecord相当の概念を支持する。
- E69 `expected-read-write-diff.tsv`: ordinary readの完全write-free（DB sorted dump差分0）。これはpure Evaluate（Record不要）の存在を支持する。
- E66 `state_change_count`列：全行で`0`（effect-targeting含む）。Result persistenceとstate transitionが別であることを支持。

三phase分離の根拠はこの三点のfixture observationであり、新experimentを必要としない。前review（adjudication-review.md L208–230）の「E66 + E69の既存evidenceで十分、新experimentは不要」という判断と整合する。

**ただし**: F-1で指摘した通り、Required Correctionの文言がcandidate phase名に暗黙依存している。evidenceが支持する範囲はphase名ではなく`result_write_count`の観測差であり、この区別を保つべき。

### 4. Required Correction と Acceptance Question の誤読判別能力

**D1（Change-ID scope）**: Acceptance Question「Does E64 reject every Change-ID-like stable ID in Licium?」→`No`+根拠domain。E64のNot Supported項目（RESULTS-E61-E66.md L64「Change-ID相当」）の広い表現を、Evaluation identity domainへ限定する力がある。PT3の別domain（Grant/Selector lineage）をfalse negativeにしない。**判別可能**。

**D2（Evaluate/Record/Apply）**: Acceptance Question「Can pure Evaluate write result rows?」→計算/recording/effectの区別。E66 fixtureの`result_write_count`列が直接の判定根拠となる。**判別可能**（F-1の文言依存を除く）。

**D3（Spanner evidence level）**: Acceptance Question「Has the Repository Kernel contract been proven on Spanner?」→`No`。`spanner-backend-capability-mapping.ja.md`の冒頭self-declaration（unverified, design-time）が根拠。**判別可能**（F-4のproven定義曖昧さを除く）。

**D4（canonical Source/derived Identity）**: Acceptance Question「If Core has no Identity ontology and protocols do not own canonical data, where is authoritative input held?」→Repository Source + derived Identity。`licium-minimal-data-model.md` L238のCanonical ID:Value Storeが根拠。**判別可能**。

**D5（GC supersession chain）**: Acceptance Question「Does current Licium Core require reachability GC in normal operation?」→current policy、historical evidence、未決境界を分けて回答。RESULTS-EPOCH-ROTATION.md L89–95のGC-free定義が直接根拠。**判別可能**（F-5のadjacent layers表現を除く）。

### 5. Append-only Correction、日英Parity、Authority Path、Cold-reader Workflowの健全性

**Append-only**: §10 step 3は「findingの採否、理由、影響を本PLANへappend-only Correctionとして記録する」と定める。既存文書への変更もappend-only（L91「append-only scope qualification」、L122「append-only Correctionで限定する」）。**循環なし**。

**日英parity**: §11 Structural Checks L223「日本語／英語の両方を変更する場合、current conclusionとclaim boundaryが一致する」。これは実装時の検査項目として適切。ただしCurrent Contract Index自体の言語（DESIGN.mdは英語基調）と、append-only Correctionの言語について明示がない。**曖昧だが実行不能ではない**。

**Authority path**: §10 L215「reviewはcurrent designを直接変更しない。Review Authority Boundaryに従う」→ README.md L26–31の四段階パイプライン（finding → adjudication → accepted Correction → current design index）と整合。**循環なし**。

**Cold-reader workflow**: §10 step 6は「author以外のfresh readerがdocs/DESIGN.mdから開始し、repo-wide searchなしで五問へ回答するcold-reader review」と定義。Start nodeが明確（DESIGN.md）、終了条件が明確（五問への回答にcurrent conclusion, authority link, scope boundary, unresolved itemを含む）。**実行可能**（F-2の順序依存暗黙性を除く）。

### 6. Deliverablesの固定度

**検査結果: 適切なバランス**

§12（L248–258）は成果物を「候補」と明記し、「critical review前に最終file setを固定しない」（L250）と留保する。五candidate deliverables（Current Contract Index, E61–E66 Correction, 用語境界, supersession chain, cold-reader review）は具体的だがopen-endedではない。

一方、§10 step 4で「implementation前に、五Acceptance Questionsと期待するcurrent answer/authority pathを固定する」（L210）と定めており、Acceptance作成時には実装対象が確定する。

**過剰固定の兆候**: なし。「新しいexperiment fixture、SQLite schema、Rust code、backend implementationは成果物に含めない」（L258）と明示的に除外。

**確定不足の兆候**: なし。五topicsとAcceptance Questionsが実装対象のanchorとして機能する。

### 7. 密輸された複雑性の検査

以下の禁止項目（Non-goals §3）を個別に検証した。

| Non-goal | PLAN内に密輸されているか |
|---|---|
| stable Claim ID registry | **なし**。§4 L73で明示的にrow ID, schema versionを排除 |
| 新frontmatter schema強制 | **なし**。§4 L73で明示排除。§11 L220は「CS-MD frontmatterを維持する」のみ（既存維持） |
| semantic contradiction自動判定 | **なし**。§3 L52で排除 |
| structured lint / knowledge graph / RDF | **なし**。§3 L53で排除 |
| historical PLAN/Results削除 | **なし**。§3 L54で排除。全D sectionでappend-only |
| 新Core schema / Rust API / Spanner adapter / GC protocol | **なし**。§3 L55で排除。§12 L258で成果物から除外 |
| review verdictの自動昇格 | **なし**。§3 L56で排除。§10 L215でauthority boundary遵守 |

**追加検査**: D2のEvaluate/Record/Apply三phase vocabularyがCore設計判断を密輸していないか。§6 L118は「PLAN時点のcandidateであり、review前にcurrent contractへ昇格しない」と明記。candidate vocabulary自体はadjudication.md L49–53で既出であり、PLANが新概念を導入したものではない。**密輸なし**。

---

## Five-Question Audit

各cold-reader questionについて、PLANが提供する回答到達経路を検証する。

| # | Question | DESIGN.md → Authority Path | Evidence | 到達可能性 |
|---|---|---|---|---|
| 1 | E64はLicium全域のstable lineage IDを棄却したか | DESIGN.md §36 → RESULTS-E61-E66.md L64 Not Supported → D1 Correction注記 | PT3 L222–228のdomain差 | D1 Correction実装後に到達可能 |
| 2 | pure Evaluation、Result recording、Effect Applyのどこでpersistent writeが起き得るか | DESIGN.md Current Index → D2 Authority → E66 fixture | `expected-evaluation-side-effects.tsv` | D2 Correction実装後に到達可能 |
| 3 | Spanner adapter conformanceは実証済みか | DESIGN.md §11 → spanner-backend-capability-mapping → unverified | E25–E30 Correction | D3 link追加後に到達可能 |
| 4 | authoritative Source dataはどこにあり、IdentityとDirectoryはどう導出されるか | DESIGN.md §1 → licium-minimal-data-model.md L238 Canonical ID:Value Store | D4 用語限定 | D4 Correction実装後に到達可能 |
| 5 | current normal operationはcanonical GCを要求するか | DESIGN.md Current Index → D5 supersession chain → ER GC-free定義 | L89–95, E73 plan | D5 chain記録後に到達可能 |

全五問についてauthority pathが存在し、既存evidence内で回答可能である。**到達可能性は全てD1–D5 Correctionの実装を前提**としており、この前提はPLAN §10のworkflow step 4–6で保証される。

---

## KISS Audit

| 項目 | 膨張リスク | PLAN内の制約 | 判定 |
|---|---|---|---|
| Current Contract Index | Claim registryへの拡大 | §4 L73: row ID, global status enum, schema version不要。観測されたriskへ限定 | **KISS** |
| Index row shape | Schema化 | §4 L62–71: 6 plain fields、machine-readable禁止 | **KISS** |
| Candidate vocabulary | Core API化 | §6 L118: candidateでありcurrent contractではない | **KISS** |
| Supersession chain | General version control | §9 L183–194: 三段の特定chain、汎用indexではない | **KISS** |
| Verification | Structured lint | §11 L219–225: manual structural checks、自動判定なし | **KISS** |
| Deliverables | Open-ended scope | §12 L250: review前に固定しない、但し五topicsがanchor | **KISS** |

---

## Verdict

PLANは以下を正しく達成している：

1. Gemini → GPT-5.6 → Opus の三段review chainで合意された五つのreading riskに対し、1:1のD section、Required Correction、Acceptance Questionを配置した。
2. topic-level Current Contract Indexを、document-level StatusとClaim ID registryの中間に、膨張制約付きで定義した。
3. Evaluate/Record/Apply candidateをE66/E69 fixture evidenceの範囲内に留め、新experimentを要求しなかった。
4. append-only Correction、authority path、cold-reader workflowに循環や実行不能性がない。
5. Deliverablesをcritical review前に過剰固定せず、Acceptance Questionsで実装対象を確定する構造を持つ。
6. Non-goalsに列挙された全項目（claim registry、structured lint、RDF、新experiment、Core設計判断）が本文に密輸されていない。

F-1からF-5は全てLow–Medium severityの精度改善であり、PLANの構造・目標・evidence基盤を損なうものではない。

---

## 既存ファイルの変更

本reviewはread-only reviewとして実施した。PLAN、ACCEPTANCE、RESULTS、DESIGN、既存review、fixture、その他の既存ファイルを一切変更していない。commitも行わない。

FINAL_REVIEW_ACCEPTED_DOCUMENT_CONSISTENCY_PLAN
