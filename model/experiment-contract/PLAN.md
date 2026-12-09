---
Type: PLAN
Updated: 2026-09-13T00:47:00+09:00
Status: draft
Tags: licium, experiment-contract, tdd, evidence, llm, continuity
Description: S8の手戻りを小さな実験契約と決定論的検査へ移し、会話の記憶なしで段階的に再開する計画。
---

# 実験の作り方を、実験できるものにする

## Current disposition — 2026-09-13: semantic extraction first

The P0–P5 plan below is retained as a historical draft, **not the current
execution queue**. The owner challenged investing in a shell-specific
framework before extracting language-neutral test semantics. ShellSpec remains
a useful implementation test engine; its specifications and TSV files do not
become Licium's semantic authority. No P1–P5 implementation was executed.

The approved first step is the bounded [conformance pilot](../conformance-pilot/PLAN.md):
separate a model fragment, independent expectations, implementation mapping,
and existing unit-test infrastructure. Start with retained S5 evidence for the
S4 input-continuity boundary, not a new general auditor or an S8 rerun.
M01–M12 remain a useful backlog of evidence hazards; they are neither deleted
nor all required for the first pilot. Scope changes and reasons are recorded
in [the work log](ops/WORK-LOG.md).

## 目的と現在地

S8では、実験対象だけでなく実験の作り方にも修正が必要だった。
その修正を毎回強いreviewerの注意力で繰り返さず、LLMが小さな入力と
明示された境界に沿って実装し、機械が証拠の不足・取り違えを検出できるようにする。
Licium Coreの意味論ではなく、**実験を受理するための契約**を扱う。

まず保存済みS8 evidenceを読む小さなauditorから始める。runner全体の
汎用化、全実験の移行、新しい言語や開発基盤の開発からは始めない。
この計画の作成時点では新auditor、meta-test、S8再実行は未実施。
新しいgoalも設定していない。S8完了済みgoalの継続とは扱わない。

進捗の入口は [RESUME.md](RESUME.md)、追加のみの判断・作業記録は
[WORK-LOG.md](ops/WORK-LOG.md)。本計画は段階の範囲を定める。
各段階の具体的な期待値と実行commandは、その段階の実装前checkpointで確定する。
これはCoreのVersion付与・凍結ではない。

## なぜこの順序か

S8のsource reviewは、欠けた観測を空ファイルで補う、faultが想定どおり
発現したか確かめずnonzeroを成功扱いする、before/afterを保存するだけで
比較しない、といった誤りを実行前に止めた。これらはS7の不具合発見ではなく、
未実行の実験インフラ初稿の欠陥である。旧sourceと訂正は保持されている。

S8の最終結果を維持することと、これらの欠陥を再び見落とさないことは別の要求。
前者だけなら弱いobserverでもGREENになる可能性がある。後者をmeta-testにし、
**不十分な証拠から成功を作れないこと**を独立に試す。

ただし、契約・独立expected・adapterが正しいかという意味論上の判断は残る。
決定論的であることは正しさの証明ではない。本作業は形式証明でも、
reviewerを不要にする計画でもない。判断すべき箇所を狭める計画である。

## 機械へ移す境界

### Reuse-first clarification — 2026-09-13

Userから「そういうtest frameworkは既にないか」と指摘があった。
以下のauditor/runnerという語は、新しいtest frameworkを一式作る意味にはしない。
**既存ShellSpec + pinned dev-sh + 小さな契約assertion/helper** を第一候補にする。
test discovery、parameterized execution、assertion機構、reporterを再実装しない。
既存機能との対応を確認する前にP1の実装形式を決めない。

| 必要なもの | 既存部品 / 確認した根拠 | この作業で残ること |
| --- | --- | --- |
| data-driven cases、custom assertion、hooks | pinned ShellSpecのParameters、Assert/satisfy、spec_helper | caseと完全evidenceの対応、欠損と空の区別をassertionとして定義 |
| POSIX shellでのtest実行とreport | pinned ShellSpecと既存dev-sh binding | 事前case集合と実際のrecordの照合、raw captureの保存境界 |
| source/expected binding、資源guard、不変性比較 | 既存S8のmanifest、run-gated.sh、state/cmp処理 | コピー増殖を避けて再利用できる最小helper境界を選ぶ |
| retained-outputの検査 | S8のretained-output_spec.sh | 現在の三つの集約検査に留めず、必要なcase/証拠契約を検査する |
| 操作列生成、失敗例の縮小 | Hypothesis stateful testingなどの既存系統 | 今回の固定反例検査には不要。Python導入はこのscope外 |
| code mutationによるtestの弱点探索 | cargo-mutantsなどの既存系統 | Rust段階の候補。S8固有の違法観測と原因確認を自動で代行するとは扱わない |

ShellSpecの機能は採用済みrevision
`f2d13f991885ef44e6b54e571e0842222251b111` の
[README](https://github.com/shellspec/shellspec/blob/f2d13f991885ef44e6b54e571e0842222251b111/README.md)
と [reference](https://github.com/shellspec/shellspec/blob/f2d13f991885ef44e6b54e571e0842222251b111/docs/references.md)
で確認した。最新版へ更新する話ではない。raw bytesの比較は既存 `cmp` を使い、
frameworkの文字列表示やreportだけを証拠の代わりにしない。

[Hypothesisのstateful testing](https://hypothesis.readthedocs.io/en/latest/stateful.html)
と [cargo-mutants](https://mutants.rs/) は既存手法の所在を確認しただけで、
本計画への導入・実行・完全な比較評価をしたものではない。

今回まだ必要なのは「どの証拠が揃えばこの実験の成立と言えるか」のassertion群であり、
assertionを走らせるengineではない。汎用frameworkがLiciumのhealthy/fault期待値を
自動で正しく決める、とは推論できない。一方、その機能が既存toolに無いと
調査なしに決めつけてもいけない。P1入口で上の対応をlocalのpinned sourceにも照合する。
以後P2のauditorはhelper/specの形でよく、P3は既存runnerとの接続を優先する。
新しい共通runnerが本当に必要な場合に限り、既存機構で不足する具体例を先に示す。

契約の実装形式はまずPOSIX sh、awk、固定列TSV、既存のbyte比較で足りる。
case表にshell式、任意predicate、プログラム断片を埋め込まない。
実行commandの組立てはreview対象のadapterに置く。

| 担当 | 持つもの | 持たないもの |
| --- | --- | --- |
| case / expected | 問い、入力、完全な期待観測、必要な対照、source参照 | 実測から作った期待値、実行ロジック |
| experiment adapter | 固定実装の呼び方、観測とcaseの対応、合法な実行終了条件 | expectedを読んで対象の出力を作る処理 |
| 共通auditor / 小さなrunner | 証拠の存在・形・対応、byte比較、state比較、集計 | refs/literalsやIdentityの意味の再実装 |
| 人間と意味論review担当 | 仮説、expectedの根拠、faultの意味、scope、拡張判断 | 毎回の手作業によるファイル対応・集計の代行 |

最初の契約は次の三つを混同しない。

- `MATCH`: 有効な観測が、対応する独立expectedと一致した。
- `MISMATCH`: 有効な観測が、指定された比較項目で不一致だった。
- `INVALID`: 証拠が欠ける、対応が不正、実行が未完了などで判定できない。

これは実験基盤の判定であり、Coreの二値意味論への三値論理導入ではない。
SUTが返す `blocked` は正当な観測になり得る。S8ではchild exit 0が必要だが、
将来のadapterに一律で「nonzeroは意味論的不一致」とは規定しない。
adapterが事前に定めた終了条件と、実際に保存した終了statusを照合する。

fault controlの成功には、完全な違法観測がfault専用expectedに一致し、
かつhealthy oracleが指定項目の `MISMATCH` を返すことの両方が必要。
`INVALID`、crash、入力誤り、別mode実行は代用にならない。

caseごとの判定とrun全体の完了は別。成功一覧を連結しただけではrunは完了しない。
事前case集合との完全対応、source/expectedのbinding、必要な対照、
raw capture、保護対象の不変性、実行がある場合のguard終了まで必要とする。
P1で、この条件を有限のdecision tableと期待レコードにする。

## S8から抽出する反例台帳

以下は未実行のmeta-test要件である。旧sourceの文章レビューだけで
「機械検出済み」とは数えない。最小reproducerを新領域に作り、対応根拠を残す。
旧却下sourceそのものを無条件に実行しない。

| ID | S8で見つかった問題 / 今回固定する境界 | 最小の対照と要求 |
| --- | --- | --- |
| M01 | observationとcaptureの取り違え、filename不整合 | 別場所に同名データがあっても不足を補わない。必須file欠損はINVALID、明示的な空relationとは区別 |
| M02 | scalarをPairとしてdecode、空expectedの捏造 | Pair/scalar/captureの対応表と必須fieldを検査。unknown/duplicate field、壊れたframingを拒否。actualを補修しない |
| M03 | 空白とTAB、LF、filename/typeの曖昧さ | 同じ表示・同じ行数でも異なるbytes/entry treeを区別。actualのsort/normalizeで一致させない |
| M04 | 新claimと旧claimを取り違える | 完全に異なる両者を用い、旧claimは指定したhealthy caseに結び付ける。余分なentry、partial、変更を検出 |
| M05 | before/afterを保存して比較しない | 同じ行数の一箇所変更を検出。比較証拠がないのにunchangedと報告できない |
| M06 | faultのnonzeroをkill扱い | 正しい違法観測、crash、不完全観測を並置。最初の完全一致とhealthy oracleの指定不一致の二段階を必須にする |
| M07 | observerが指定外も変更 | 指定relationのみ変更した対照と、別fileも変えた対照。後者は指定control成立と扱わない |
| M08 | 固定の成功件数、caseの抜け・重複 | 件数が同じでもcase集合が異なる対照、shell間の取り違えを検出。数値は受理された一意な実行recordから計算 |
| M09 | source依存の欠落、mirrorの余計な変更 | 元source + 許可patchからの再構築との一致、指定dependency欠損/追加変更を検出。1 hunkだから意味論が1変更、とは推論しない |
| M10 | fresh outputの先作り、BusyBox applet違い | boundedな偽childで呼出し境界を検証。setup failureと意味論的不一致を分離。S7の変更で帳尻を合わせない |
| M11 | ShellSpec raw出力をrun内に保存し忘れる | adapterが要求するcommand/stdout/stderr/status欠損を検出。screenや「成功した」という文章を代用しない |
| M12 | 中断・古い完了記録で再開を誤る | manifestに対応しない完了、未完了出力、dirty sourceを成功扱いしない。勝手に同じ出力先を再利用・再実行しない |

M01–M09/M11は主に保存データで、M10/M12は小さな偽childと中断fixtureで検査する。
P1でpositive対照、exact expected status/reason、保護するfile集合、source根拠を
各familyに割り当てる。family数と実行数は分けて報告する。
形式検査できない意味論上の主張は台帳で `review obligation` と明記する。

## 段階と停止条件

**Historical / not authorized as the current queue:** P0–P5 below describe
the paused draft. Use [the pilot resume](../conformance-pilot/RESUME.md), not
the next-action sentences in these retained stage descriptions.

### P0 — 根拠と作業境界を保存する（本計画）

S8の実行結果、却下稿、source fidelityの訂正を参照し、上の反例familyと
再開手順を記録する。runtimeの編集・実行をせず、CS-MD/リンク/whitespaceのみ検査。
完了はscoped commitとprivate pushまで。結果は作業記録で閉じる。

### P1 — 小さな契約とexpectedを先に作る

M01–M12のdecision table、正当な空relationを含むpositive対照、
case/observation/capture/state/sourceの固定対応、adapter終了条件を明文化する。
最初の宣言形式は固定列/固定fieldのdataに限定する。
S8の13 recordsを読み戻す対応も、この時点で表にする。

localのpinned ShellSpec root、使用する `.shellspec` / helper / spec探索path、
profile対象scope、実際のcommandをbindingとして保存する。
予定したexample ID集合と実行された集合を照合し、skip/pending/focus/filterで
抜けたexampleを成功扱いしない。frameworkのexit 0だけではcoverage成立としない。

契約と完全expectedを先にcommitする。actualからexpectedを生成しない。
意味論reviewは「何を機械へ移したか」と「何が依然仮定か」を照合する。
循環したoracle、新しいCore判断、汎用DSLが必要になったら実装せず設計を戻す。

### P2 — 保存済みevidenceを読むauditorをTDDで作る

最初の縦切りはM01: 欠損fileと本当に空のrelation。
正しい正例が通り、欠損が指定のINVALIDになる最小単位から、残りを追加する。
各単位でexpected → 意図したRED → 最小GREEN → 必要なrefactorの順に残す。
未実装command、syntax error、fixture不備によるfailureを意味論的REDと呼ばない。

保存S8 `green-001` をread-onlyで監査し、13 distinct records × 3 shells、
完全な関係/capture/claims、不変性、四つのhealthy-oracle rejectionを照合する。
既存assertorを同じ入力へ呼んだだけの結果を、独立oracleとは称さない。
新auditorの正常一致とmeta-testの検出は別に記録する。

P2のGREEN判定前に、各checkを「新helperがraw evidenceを直接照合」
「既存assertionへの委譲」「reviewで残る義務」に分類して保存する。
共用codeやdecoderの依存も示す。再利用した判定を独立な二重検査に数えない。
最低限M01の欠損/空の区別は旧assertorのexitを包むだけではなく直接検査する。

過去のrunを「新しい実行契約の下で実行済み」に書き換えない。
後から回収されたShellSpec transcriptは、その出自を明示した補足証拠としてのみ使う。
当時記録されなかった条件は `not established` と記録し、帳尻合わせをしない。
既存S8の結果・expected・sourceをこの段階で変更しない。

### P3 — S8用の薄いadapterへ実行を接続する

P2の監査が成立してから、capture保存、fresh directory、state比較、
source/expected binding、guard、集計を小さく共有する。
fake childによるM10/M12のRED/GREENを先に行う。新runnerを作る必要がない部分は
既存scriptを再利用し、Core評価ロジックやS7 collectorをコピーし直さない。

その後、新しいcommitted sourceとfresh run IDでS8相当の13 recordsを
三つのshellで一回、順次実行する。旧 `green-001` は上書きしない。
旧source二つのfault、二つのobserver controlを保持し、各完全観測を照合する。

この新runは `experiment-contract` adapter evidenceであり、S8の新しい意味論的
発見や当時の二回目実行とは呼ばない。保存先は本task内に限定する。
`core-modeling-s8/REPORT.md` と旧runの結果は追記・置換を含め、このpacketで変更しない。

新旧の絶対path/run IDが違うこととsemantic bytesが違うことを区別するため、
比較するfield/相対entry名を実行前に列挙する。actual自体は改変しない。

要求される差分が見つかった場合は失敗記録を閉じ、原因と次のattemptの範囲を
判断してから進む。成功するまで自動retryするloopは作らない。

### P4 — 再利用と記憶に依存しない再開を実証する

既存caseの単なるID変更ではない小さな正例/反例一組を、既に定義した
観測shapeと義務の範囲で追加する。追加時に共通auditor/runnerを変更しない。
できなければ変更量と不足を報告し、一組のために任意演算子を追加しない。
新しいCore意味論をここで増やす必要はない。

次に、会話履歴を渡さないLunaにrepo入口とtask IDだけを与え、read-onlyで
「現在地・証拠・次の許可された一手・実行中の有無と不確実性」を復元させる。
本当にコンパクションするのを待つ必要はない。中断fixtureについても確認する。
復元内容を保存して契約と照合し、task引継ぎの欠落を修正する。
これは文書再開の検査であり、Codexの全ての中断動作を保証する試験ではない。

再開試験の前に、必須fieldとしてtask ID、stage/packet、checkpoint、owner/許可path、
run状態とその証拠、不確実性、次の許可action、禁止actionを固定する。
正常checkpointと中断fixtureそれぞれのexpected decision tableを先にcommitし、
読みやすい文章だから合格としない。missing fieldと誤った再実行許可を不合格にする。

### P5 — 効いたことと残った判断を閉じる

新auditorの結果、検出できたmeta-test、S8の維持、追加caseの共通code変更数、
review往復数、実行時間・資源、未検証事項を結果文書にする。
共通機構で防げなかった手戻りも残す。効率向上を件数だけから断言しない。
人向けの結果要約は日英で追加し、docsの入口を更新してprivate commit/push。
一般化した知見は将来のcontextus-dev-sh候補として区別し、本作業でsiblingを変更しない。

## LLM作業packet

主担当は契約、独立expected、機械化できない判断、差分の意味を担当する。
Lunaは小さな一packet単位で、実装、negative fixture、機械的検査、実行記録、
repo操作を担う。最初からrunner一式を自由設計する大きな委譲はしない。

packetには次を明記してcommitしてから渡す。

- ID、親checkpoint、読むsource、変更してよいpath、触ってはいけないpath。
- 一つの目的、固定interface/expected、成功条件と指定failure reason。
- 実行可能なcommand、予算、残すraw output、停止条件、返却先。
- adapter実装をする担当にexpectedの改変権限を渡さない。

同じworking copyでの並行作業は可能だが、書込み先を分け、共有interface変更は
直列化する。重いtestを並列化しない。通知は完了確認のきっかけであって合格証拠ではない。
利用可能ならpersistent Luna CLIとherdr完了通知を再利用する。
短いpaneのscreen取得を唯一のログにしない。履歴なし再開試験のみfresh agentを使う。

## 資源・保存・権限

新しい実行段階ではS8と同じ既存guardを用いる: 120秒、load上限2.00、
MemAvailable 50%以上、owned tasks 16の既存sustained rule、専用TMPDIR 16 MiB、
swap/PSIと残存owned processゼロを確認。runを細分化して上限を迂回しない。
最初のmeta fixture群は合計1 MiB以内を目安として、P1で実測前にinventoryを確定する。
上限拒否/abortなら記録して止め、閾値引上げ・自動retryをしない。
S8相当実行はP3まで行わず、whole-repo/heavy suite、並列test worker、
新しい常駐server、Rust、TLC、backend実装、public操作は行わない。

shell実装を受理する前に、既存のpinned dev-sh/ShellSpecと適用scopeを確認する。
未登録の新実験rootを「profile適合済み」と呼ばない。必要な最小のscope追加は
P1で内容を示し、既存lockの無関係なentryやVersionを変更しない。
source/syntax/ShellCheck、retained-output ShellSpec、互換shellのgateを計画する。

失敗、却下稿、partial evidence、訂正を消さない。新attemptは別directory。
全ての有用な作業と証拠をGit/jjへ段階的にcheckpointする。temporaryな実行scratchは
作業前に指定し、必要なbytesをrun recordへ保存するまでは証拠とみなさない。
`.codex/config.toml` は内容を読まず、変更・stage・restoreしない。
公開siblingは触らない。private mainへの非force pushとreadbackを完了条件にする。

## References / 根拠

以下はcs-query recall後にresolveした参照。blob refは歴史的根拠であり、
再開時のworking copy状態の代わりにはしない。

| Resolved ref | 文書 | 用途 |
| --- | --- | --- |
| `licium-private:f6be0dd` | [S8 PLAN](../core-modeling-s8/PLAN.md) | 13 recordsと実験境界 |
| `licium-private:63d6928` | [S8 contract](../core-modeling-s8/specs/contract.md) | 既存対象の意味論 |
| `licium-private:da7985d` | [Astra review](../core-modeling-s8/ops/ASTRA-REVIEW.md) | 手戻りと意味論判断 |
| `licium-private:17fdd53` | [Rejected runner](../core-modeling-s8/ops/rejected-runner-attempt-001/REVIEW.md) | M05–M11の根拠 |
| `licium-private:9d385d5` | [Rejected observer](../core-modeling-s8/ops/rejected-observer-attempt-001/README.md) | M01–M04の根拠 |
| `licium-private:0cff002` | [Completion audit](../core-modeling-s8/ops/GOAL-COMPLETION-AUDIT.md) | 訂正とsource fidelity |
| `licium-private:2be5740` | [Dev-sh profile](../../.contextus/project/DEV-SH-PROFILE.md) | 既存tool境界 |
| `<private-cs-repo>:5fb8c9a` | `knowledge/contextus-value-forgetting-is-assumed.md` in private CS-Repo | 忘却を前提にGit-backed文書から復元する根拠 |

本タスクのRESUME/WORK-LOGはtask-local運用である。
[Domain Binding](../../.contextus/project/DOMAIN-BINDING.md) は依然 `cs-md-only`。
新しいContextus continuity profileやfull conformanceを採用するものではない。
