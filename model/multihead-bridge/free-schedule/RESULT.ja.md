---
Type: EVIDENCE
Updated: 2026-12-05
Status: completed-with-limits
Tags: licium, multi-head, tlc, p4, composition
Description: 到達可能な二つの Head を固定し、その後は具体版 P4 N の全スケジュールを許した有限探索。
---

# Root 指定の一致は、消費側の一つの呼出順に依存しなかった

**203,445 generated / 68,045 distinct / queue 0 / 深さ 28、終了 0。** [事前予測](EXPECTATIONS.ja.md)と一致した。[TLC stdout](run01/stdout) に違反なしの完了表示があり、stderr は空。[計時](run01/status.tsv)は 330 秒（上限 900 秒）。1 worker / Serial GC / heap 384 MiB。TLC の fingerprint 衝突の推定は optimistic 5.0E-10、actual fingerprints に基づく値 3.1E-10。これはモデル検査で、無限系の証明ではない。

固定したのは **生成側**だけ。D と E が二つの Root を逆順に受け取る四手の間、消費側 P4 は Init に留まる。両方の Head 集合が揃った後は [FreeNext](FreeP4.tla) が元の P4 N の Next をそのまま使い、producer は動かない。各要求を都合のよいスケジュールで Open するガードは足していない。`Wiring` は遷移を削る制約ではなく、実際に開かれた要求の Root ID 集合 **と順序**を生成側のエンコードと突き合わせる不変条件である。元の NormalSafety、NormalTerminalOutput、deadlock 検査も有効。元の N に対する増分は generated +4 / distinct +4 / 深さ +4 だった。

これは [固定25ステップの実行](../RESULT.ja.md)を上書きするものではない。そちらは実際の四つの attempt の終了や、同じ Head 結果でも在庫が異なる到達例を示す。今回追加したのは別の問いへの答えで、すべての MultiHead 履歴と P4 履歴が自由に交錯する直積、Published の規則、任意の Head を入力に取る P4、あるいは各 peer の行在庫・claim・pin 全体の同一性は検査していない。

初回の起動待ちでは成果ディレクトリ作成前に外側の処理が終了 1（child receipt なし）。その時刻には高い memory PSI を観測したが、旧起動器は拒否した検査を特定する行を出さないため、その終了原因の断定はしない。負荷条件回復後の `run01` が唯一の TLC 起動。ソルバーを再起動せずに読むには、repo root で `sha256sum --check model/prepublic-multihead-to-p4/free-schedule/run01/inputs.sha256` を実行し、上記 stdout と status.tsv を照合する。stdout の SHA-256 は `240dc4331f641348d89040d759440e4d88c0162b541bac433bf967b07fc10d1a`。
