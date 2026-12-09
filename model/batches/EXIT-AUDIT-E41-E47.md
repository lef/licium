---
Type: WORKLOG
Updated: 2026-07-17T13:57:46+09:00
Status: confirmed
Tags: licium, model, exit-audit, e41, e42, e43, e44, e45, e46, e47
Description: E41–E47のAcceptance先行、TDD履歴、35 outputs、10 negatives、Peer files、static／regression gatesを監査したexit record。
---

# E41–E47 Exit Audit

## Verdict

E41–E47 execution Goalのrequired artifactsとgatesは満たされた。全35 expected relationsはfixture前commitの内容から変更されず、十negative identitiesは意図したoutput mismatchを検出した。public repository、Rust、外部LLM、real network／thread／cryptographyは使用していない。

## Acceptance Ordering

```text
9fd40af407cb Fix E41-E47 acceptance before fixtures
a222e355bb17 RED E41 root receipt view requires implementation
...
f21db24eedf6 RED E47 publication observation requires implementation
```

`9fd40af4`は35 expected TSV、Acceptance、self-reviewを含み、source、evaluator、runner、manifest、self-testを含まない。各REDはそのdescendantで、固有`implementation missing` markerとstatus 1を確認した。

## TDD Chain Audit

| E | RED | GREEN | Negative | REFACTOR / strengthening |
|---|---|---|---|---|
| E41 | `a222e355` | `b1de783c` | `e672b0af` | `9d2b4a1e` |
| E42 | `f2b90f7a` | `4329cbc8` | `7d24bef4` | `815ec93c` |
| E43 | `dd280a15` | `0f28289f` | `3415e7fc` | `8e2fdb77` |
| E44 | `8c496eaa` | `186d1ea8` | `7787a322` | `eb5d2fef` |
| E45 | `c5666a19` | `a2d31fb7` | `d25abeca` | `e823d099` |
| E46 | `762b184d` | `2253c8d5` | `df22984a` | `e704c71d`, `54b2c205`, `584b584e` |
| E47 | `f21db24e` | `46dd279d` | `68eee06f` | `7813ed32`, `d3fa2524` |

TDD commitsはsquashされていない。各worklogと`TDD-E41-E47.md`がcommand、observations、correctionsを保持する。

## Expected Output Audit

```text
E41: 5
E42: 6
E43: 6
E44: 6
E45: 4
E46: 4
E47: 4
total: 35
```

- 34 non-empty TSVと一zero-byte E42 sentinel output。
- 全filesが`LC_ALL=C sort -c`を通過。
- 全non-empty filesがAcceptanceで宣言したfield countを通過。
- evaluator outputは`sqlite3 -noheader -tabs`で比較。
- semantic `rowid`、implicit insertion order、wall-clock currentを使用していない。

## Negative Identity Audit

| Identity | Broken boundary |
|---|---|
| `e41-negative-stale-only-view` | receiptをPublished selectorへ潰す |
| `e41-negative-partial-root-view` | incomplete Rootからpartial Identityを返す |
| `e42-negative-unaccepted-root-union-leak` | stored RootsをPublishedViewへunionする |
| `e43-negative-store-equals-trust` | storageとtrust acceptanceを同一視する |
| `e43-negative-drop-attestation-first` | arrival orderでpending Attestationを失う |
| `e44-negative-arbitrary-lww` | multi-Headからlexical winnerを選ぶ |
| `e45-negative-ancestor-accumulation` | accepted ancestorsをHeadsへ残す |
| `e45-negative-global-cross-authority-reduction` | Authorityを跨いでHeadを消す |
| `e46-negative-fused-store-and-accept` | Local executorだけtrust stageを省く |
| `e47-negative-parents-equal-observation` | Root parentsをPublisher observationへ代用する |

全mutant evaluatorはSQL／runnerとして完走した。outer testsは固有`not ok <identity> (output mismatch)`とinner status 1を要求した。E42はさらにactual diff内の二sentinel bytesを直接確認した。

## Peer and Executor Audit

### E44

runnerは一runごとに別pathsの`peer-a.sqlite`、`peer-b.sqlite`を新規作成する。offline HeadSetをexchange前に評価し、branch ObjectsをSQL export/importした後、各databaseを別々にqueryした。同じdatabaseへPeer labelsだけを付ける実装ではない。

### E46

runnerは`local.sqlite`、`peer-a.sqlite`、`peer-b.sqlite`を別々に作成する。LocalとPeer Aのfinal databasesをSQLite `ATTACH`し、semantic relationsの双方向`EXCEPT`を計算する。Peer Bへのmerge importもPublication存在checkで確認した。

初版final comparisonはRootParent、RootMember、Attestationを漏らしていたため`54b2c205`で追加した。初版E47 variantsはmember count比較だったため`d3fa2524`でexact set comparisonへ変更した。初版E46 Published resultはHeadだけだったため`584b584e`で`root,id,value`比較へ変更した。旧claimはledgerから削除していない。

## Tool Boundary

新規execution artifactsは次だけを使用する。

- POSIX `sh`と標準utilities。
- `sqlite3`。
- `sed`／`awk`は許可範囲だが、本batchのsemantic evaluatorは主にSQL。

Python、Perl、Ruby、Node、Rust、Cargoは呼び出していない。real network、thread、real cryptographic operationもない。

## Static Gates

```text
sh -n new shell files:       passed
git diff --check:            clean
semantic rowid scan:         absent
forbidden interpreter scan:  absent
expected sort audit:         passed
CS-MD MUST diagnostics:      pending final document lint
```

CS-MD final lint結果はfinal review sectionへ追記する。既存relative linksに対するSHOULDはMUST failureではない。

## Regression Gates

```text
publication/view suite:      7 targeted + 10 negative identities passed
main semantic runner:        178 evaluations passed
state contract runner:       4 checks passed
distributed repository:      6 targeted + 8 negative identities passed
repository kernel:           6 targeted + 11 negative identities passed
kernel prototype:            13 checks passed
pair/tuple:                  all PT1–PT5 checks passed
epoch rotation:              4 positive + 21 negative identities passed
```

## Claim Boundary

GREENが支持するのはfinite SQLite modelsにおけるseparationとconformanceである。distributed consensus、network availability、cryptographic trust、production schema、performance、unbounded convergenceを支持しない。

E47はinformation-capacity demonstrationであり、optional `PublicationObservation`は結果から得たprovisional design consequenceである。field layoutまたはmandatory adoptionではない。

## References

- [Plan](PLAN-E41-E47.md)
- [Acceptance](ACCEPTANCE-E41-E47.md)
- [TDD Ledger](TDD-E41-E47.md)
- [Results](RESULTS-E41-E47.md)
- [Final Self-review](reviews/e41-e47-final-self-review.md)

## Remaining Final Gate

- final RESULTS、日英result docs、self-reviewをCS-MD lintする。
- 全suiteをfinal document commit後に再実行する。
- private remoteとlocal mainの一致、public repo cleanを確認する。

## Final Gate Result

2026-07-17T13:57:46+09:00に次を確認した。

- changed six CS-MD documentsのfrontmatter lintはMUST 0、SHOULD 0だった。
- references lintはMUST 0だった。61 SHOULDは既存方針を含むrelative internal linksに対する`repo:blob-hash`推奨であり、contract failureではない。
- 35 expected TSVはfixture前commitから変更されず、すべて`LC_ALL=C sort -c`を通過した。
- E41–E47 shell artifactsは`sh -n`を通過した。
- E41–E47 execution artifactsにsemantic `rowid`、Python、Perl、Ruby、Node、Cargo、`rustc`依存はなかった。
- publication／view suite、178 main evaluations、4 state contract checks、distributed repository、repository kernel、13 kernel prototype checks、PT1–PT5、epoch rotationがすべてstatus 0だった。
- public repository `<home>/repos/licium`はcleanだった。

最初の一括回帰commandではrunner名を`run-repository-kernel-prototype-tests.sh`と誤記し、その存在しないcommandで一括処理が終了した。成功扱いにはせず、正しい`run-kernel-prototype-tests.sh`、後続のpair／tupleとepoch rotation、未実行だった`run-experiments.sh`をそれぞれ終了statusまで再実行した。上記結果は訂正後の完走結果である。

private remoteとlocal `main`の一致は、この文書をcommit／pushした後に確認する。
