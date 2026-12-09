---
Type: DESIGN
Updated: 2026-12-05T12:38+09:00
Status: draft
Tags: licium, verification, multi-head, tla
Description: multi-Head の既存実験から抽出した二つの有限モデルの規則と対応限界。
---

# TLC モデルに写す multi-Head の規則

出典は `e51ade1a` 時点。`cs-query` の `multi-head`、`headset`、`sync`、
`convergence`、`definition-graph`、`merge`、`collision` タグから候補を絞り、
該当する結果の blob（下表）を解決してから、実行コードと fixture を比較した。
これは候補規則の採用や Core contract の変更ではない。

| 実験結果（blob） | 調べた実行箇所 | 実際の規則 / 限界 |
| --- | --- | --- |
| [E74–E80](../RESULTS-E74-E80.md) (`22d86fa`) | [evaluate.sh](../six-peer-conflict/bin/evaluate.sh)、[backend.sh](../six-peer-conflict/bin/backend.sh)、[scenario.sh](../six-peer-conflict/bin/scenario.sh) | `heads … root` はローカルの `root` 型 Object を列挙し、同じ型の別 Object が**直接** parent に挙げた ID を隠す。Publication は見ない。`root` 型と `resolution` 型も別々に計算する。非祖先の枝は同時に残る。`conflicts` は明示された Root とその members がすべてローカルにあることを確認する。strict は selected facts に含まれる同一 lineage の grant とそれを指す retraction を根拠にし、compatible は同じ入力で Conflict にしない。unique-login は別の条件。完全一致の Object 再配達は inventory を増やさないが、異なる bytes の同一 ID は別の拒否経路。 |
| [E41–E47](../RESULTS-E41-E47.md) (`55fa38f`) | E44 [schema.sql](../experiments/e44-offline-multi-head/schema.sql)、[export-peer-a.sql](../experiments/e44-offline-multi-head/export-peer-a.sql)、[run-e44-offline-multi-head.sh](../publication-view/run-e44-offline-multi-head.sh)、[evaluate-published-diagnostics.sql](../experiments/e44-offline-multi-head/evaluate-published-diagnostics.sql)、[evaluate-view-at-root.sql](../experiments/e44-offline-multi-head/evaluate-view-at-root.sql) | Authority／Trust revision が一致する attestation と Publication を join し、受理された別 Root の**推移的** ancestor を除く。完結した branch bundle の交換前後を観測し、二枝の per-Root rows と `profile-require-single-head-v1` の `concurrent-heads` 診断を別々に返す。`INSERT OR IGNORE` は fixture の exact 重複に対応するが、異なる行の same ID を安全に収束させる証拠ではない。 |
| 同 E45・E42 (`55fa38f`) | E45 [source.sql](../experiments/e45-accepted-merge-reduction/source.sql)、[evaluate-headset.sql](../experiments/e45-accepted-merge-reduction/evaluate-headset.sql)、E42 [evaluate-published-view.sql](../experiments/e42-unaccepted-root-non-leakage/evaluate-published-view.sql) | E45 では選択した observation に利用可能な Root・Publication・Attestation が揃い、対応する Trust rule があって初めて受理される。merge Root を格納しただけでも、unattested Publication だけでも枝は減らない。受理後は先端が merge Root へ移り、枝は消去されない。他 Authority の受理済み子孫は現在 Authority の Head を消さない。E42 の unaccepted／unpublished state は明示 Root read できても Published View の入力にならない。 |
| [E48–E54](../RESULTS-E48-E54.md) (`14b5005`)、[E51R](../RESULTS-E51R.md) (`df3fa63`) | [evaluate-per-root-results.sql](../experiments/e51-multi-head-identity/evaluate-per-root-results.sql)、[evaluate-typed-conflicts.sql](../experiments/e51-multi-head-identity/evaluate-typed-conflicts.sql)、[evaluate-explicit-projection-results.sql](../experiments/e51-multi-head-identity/evaluate-explicit-projection-results.sql)、[evaluate-constraint-relative-results.sql](../experiments/e51r-definition-graph/evaluate-constraint-relative-results.sql) | E51 は既に与えられた accepted Heads に対する三候補を比較し、typed conflict の二行は fixture に固定。E51R は `private-role concurrent-heads` を Conflict contract として採用せず、明示された Source と Definition に対して effect／lineage を照合する。並立のみは semantic Conflict ではない。winner、unconditional Result union、default API を採用しない。 |
| [E88–E101](../RESULTS-E88-E101.md) (`4966337`)、[E140–E147](../RESULTS-E140-E147.md) (`ecb0fcc`)、[E165–E169](../RESULTS-E165-E169.md) (`e013998`) | E93 [e93.sh](../hostile-scheduler-federation/bin/e93.sh)、後二者は結果記録 | E93 は二枝の Publications／二値と明示 merge 後の一先端をコードで確認するが、`typed-conflict` 行はその条件上のラベルで、E76/E51R のような汎用判定を呼ばない。E140–E147 は Receipt 配置が Head acceptance を兼ねないこと、E165–E169 は各 Head が自身の pins を消費し unsupported な sibling が他を消さないことを別条件で検査する。本モデルの Receipt／Semantics 検査にはならない。 |
| [E170–E177](../RESULTS-E170-E177.md) (`f698696`)、[E178–E185](../RESULTS-E178-E185.md) (`181c530`) | [evaluate-posix.sh](../semantic-composition-audit/bin/evaluate-posix.sh)、[evaluate-posix.sh](../collision-result-transport/bin/evaluate-posix.sh)、[evaluate-convergence-posix.sh](../collision-result-transport/bin/evaluate-convergence-posix.sh) | compatible で well-formed な eligible Object state の union と、Result の再評価は別。E170 の具体的な stage evaluator は格納と受理を順番に与える fixture で、すべての到着順を検査してはいない。E178–E185 では Functional Object の先着採用が実際に到着順依存。raw multivalue 候補を保ち、固定 cut から typed identity collision を導く方式とは別。本モデルは exact ID／同一 bytes の再配達だけを扱い、この比較を再検証しない。 |

## 同じ名前で異なる規則

- **Versions / Roots**（E74）：共通の base Root から相互に祖先でない *異なる* Root が分岐する。複数の Head が同一 Root ID を指すという意味ではない。保存された Root Object のうち、保存されている別 Root の直接 parent に挙がらないものが先端。merge 元の枝を一覧から隠す条件は Root の保存。gap のある DAG 全般に対する transitive frontier とは同じでない。
- **Published Known Heads**（E45、E44 の bundle 完了時も対応）：同じ Authority／Trust revision でローカルに受理される Publication の Root が候補。候補集合の内部で推移的 ancestor を隠す。Root 保存だけでは先端が変わらない。E44 の SQL は `accepted_publication` に `root` の availability join がなく、交換中の行単位の観測も実施していない。E45 の staged SQL にはその join がある。したがって、E44 に E45 の途中観測規則を遡及させない。`Known` は観測者の cut を指すここでの注記であり、新しい Core 用語ではない。
- **評価規則も別**：Versions では E76 の固定二 Definition（compatible、strict grant/retract の小断片）。Published では E44 の per-Root rows と require-single-head の診断。診断は semantic Conflict の証拠ではない。E51/E51R や後続の別 Definition、Conflict の表現や default policy は統一しない。

## 検査へ持ち込む有限条件

共通 base と immutable Object ID の有限 fixture。二 peer の入力は互いにコピーせず、独立した配送選択から作る。Versions では Root と一部の member Object が別配送。Published の主 ladder では枝ごとの完結した Root／受理 evidence bundle と、別々に配送する merge Root／Publication／Attestation を区別する。別構成では枝の evidence も分割する。親関係は E45 の固定 `root_parent` カタログに対応する。Authority と Trust revision は pin し、他 Authority の候補を区別する。モデルで選んだ配送粒度内の順序を全て許し、E44 の SQL 一行単位の実行を再構成するわけではない。

順序非依存は同じ固定の受信集合・pins を持つ二 peer の View を比べる条件付き safety。違う集合では違う View を許す。重複は同じ Object／bundle の再配達であり、同じ値の別 occurrence を潰す規則ではない。途中の View の根拠は、その peer が既に受け取った Root と必要な Objects、Published では受理 evidence に限る。配送の公平性、全 peer がいつか同じ入力を持つこと、global latest、合意や liveness は仮定も結論も置かない。

## References

- [依頼 2 と共通の記録条件](../../publication/pre-publication-verification-requests/REQUEST.ja.md)
- [評価根拠と分散収束の区別](../../docs/evaluation-input-fixation-and-convergence.ja.md) (`2b744d0`)
- [TLA+ モデル](MultiHead.tla)
