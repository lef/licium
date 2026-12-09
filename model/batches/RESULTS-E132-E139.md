---
Type: RESULT
Updated: 2026-08-09T00:00:00+09:00
Status: confirmed
Tags: licium, result, evaluation-algebra, validator, receipt, exhaustive, metamorphic, e132, e139
Description: E132–E139で観測したvalidator有限網羅、graph metamorphic test、resource境界、Validation Receipt lifecycleの詳細結果。
---

# E132–E139 Results

## Verdict

E125–E131の有限Evaluation fragmentは、今回定義した有限領域では強い反例探索を通過した。288-state
validator corpus、三node graph全64件と511 metamorphic variants、negation 176 evaluation cases、resource
24 cases、Validation Receipt 11 scenariosを、独立に書いたSQLite／POSIX executorsとtest-only oracleで
評価した。portable resultに不一致はなかった。

これは「基本構想が間違っていなかった」という証拠をかなり増やす。一方、形式的soundness、無制限graph、
production resource policy、stable operator algebra、暗号学的Receiptは証明しない。

## E132／E133 — Validator totality and precedence

`decode_state × structural × semantics × capability × negative_cycle × size × refs_complete`の288 casesを
全生成した。fixed precedenceは次のexact distributionになった。

| Reason | Cases |
|---|---:|
| `DECODE_FAILED` | 96 |
| `UNKNOWN_SCHEMA` | 96 |
| `MISSING_REQUIRED_REF` | 72 |
| `UNSUPPORTED_SEMANTICS` | 12 |
| `NEGATIVE_CYCLE` | 6 |
| `RESOURCE_LIMIT` | 2 |
| `UNSUPPORTED_CAPABILITY` | 2 |
| `ACCEPTED` | 2 |

全caseでSQLite、POSIX、independent precedence oracleのstage／verdict／reason／`result_present`が一致した。
case order反転、unrelated invalid case追加、unknown-schema case追加は既存結果を変えなかった。acceptedだけが
`result_present=1`で、それ以外は0だった。E128の`FalseExplicit／FalseByAbsence／Unavailable`も変化しなかった。

したがって、dynamic Definitionを保存してから有限safe fragmentへ昇格させる段階境界は、少なくともこの状態
空間ではtotalかつexecutor-neutralに記述できる。

## E134 — Positive closure

node `a／b／c`間のself-edgeを除く六potential edgesについて、全64 graphを評価した。base closureは336
relations、empty graphは0 relations／complete、9 ordered pairsへ全到達するgraphは18件だった。

さらに次を評価した。

- six alpha-renamings: 384 inputs;
- reversed edge streams: 64 inputs;
- one canonical duplicate edge: 63 inputs;
- original base graphs: 64 inputs。

合計575 inputs／1,791 source edge rowsは3,024 semantic closure relationsと575 complete statusesへ写った。
SQLite recursive CTE、POSIX fixed point、Warshall oracleはbyte-identicalだった。rename、input order、duplicate
occurrenceはrelation setを変えず、active domain外nodeも生成されなかった。後者は全alpha variantsを逆写像し、
全reverse／duplicate variantsをbase relation setと直接比較する独立metamorphic gateでも検査した。

これはclosureをRepository保存表現やListへ押し込まず、有限graph relationのderived evaluationとして扱える
という設計を支持する。

## E135 — Negation

二ruleの四potential dependencyを`absent／positive／negative`とした全81 graphはaccepted 24／rejected 57
だった。三node cycle 8 polarityは全positiveの1件だけaccepted、negative edgeを含む7件はrejectedだった。
negative edgeを含むacyclic 6件は全acceptedだった。二node名をswapした81 variantsも元のverdictを保った。

これにより、negative edgeの存在自体を拒否せず、negative cycleだけをvalidation時に拒否する有限規則が、
labelやexecutorから独立して実装可能だと観測した。general user-defined recursionの安全性は結論しない。

## E136 — Resource boundary

path、cycle、diamond-tail、two disconnected pathsを各7／8／9 unique edgesで生成し、limit 8で評価した。
7／8 edgesはcomplete、9 edgesは`resource-limit`だけを返した。reverse streamを含む24 casesでSQLite／POSIXは
一致し、complete casesから520 relationsを返した。overflow 8 casesはpartial relationを一件も返さず、
同batchの別caseを抑止しなかった。今回のclosure output vocabularyにPrepared／Resultは存在しないため、
それらがresource failureで抑止されることまでは検査していない。

limit 8は実験controlでありproduction値ではない。しかし「limit判定をsemantic result publicationより前に
行い、失敗をcase-localにする」という境界は実装可能だった。

## E137 — Validation Receipt lifecycle

Receiptをauthorityではなく、Definition、Semantics、validator revision、required capabilities、output shape、
findingへbindingしたderived validation observationとして評価した。

- known Definitionのaccepted receiptはmatching binding／executorでeligible;
- unsupported／unknown receiptはineligible;
- unknown Definitionのold v1 receiptを残したまま、同じpinned Definitionをv2でnew accepted receiptにできた;
- Definition／Semantics／validator revision／shape／capabilityの各mismatchは別reasonでineligible;
- acceptedを自称しても`validator_output`にないforged receiptはineligible;
- receipt単独、またはaccepted bindingなしではexecution authorityを得なかった。

SQLite／POSIX evaluatorsは5 receipt inventory rowsと11 eligibility rowsで一致した。old receiptは上書きも
current semanticsでの再解釈もされなかった。これにより、dynamic schemaを受け入れながら、型付きartifactへ
昇格した時点のvalidator意味論を固定する候補が具体化した。

## E138／E139 — Replay and adversarial identities

二fresh output rootsの全portable reportsはbyte-identicalだった。既存output rootはwrite前にstatus 73／
`E132_E139_OUTPUT_NOT_FRESH`で拒否され、sentinelは不変だった。

validation precedence、decode、unknown retention、reference、negation、resource、closure order／rename／domain／
duplicate、truth status、capability、Receipt authority／Definition／revision／shapeを壊すEV1–EV20を、各指定
decision pointへ一件ずつ注入した。20件すべてが指定exposing caseの専用detectorでkillされ、凍結marker registry
とbyte一致した。generic final-report mismatchはkill evidenceに使っていない。

## Corrections observed during implementation

情報を削除せず、次の二訂正を履歴とTDD ledgerに残した。

1. Warshall oracle初版は、false値を参照しただけのawk array keysまで出力し、336であるべきbase relationsを
   576とした。executor実装前に発見し、truthy entriesだけを出力するよう訂正した。
2. metamorphic generator初版はglobal sortによりreverse inputを元順序へ戻していた。実行前static auditで発見し、
   source stream orderとsemantic output canonical sortを分離した。

## Executed evidence

- validator: 288 exhaustive cases;
- closure: 575 inputs、1,791 source edges、3,024 relations、575 statuses;
- negation: 95 base／extra＋81 swap cases;
- resource: 12 base＋12 reverse cases;
- Receipt: 5 inventory＋11 eligibility rows;
- mutants: EV1–EV20 all killed by dedicated detectors;
- ShellSpec: yash／dash／busybox shで各4 examples／0 failures;
- ShellCheck／three-shell syntax／dev-sh profile: GREEN;
- CS-MD: final nine-document setで0 MUST errors、18 SHOULD warnings（movable relative internal linksへの
  blob-hash preferenceだけ）;
- Contextus binding: `cs-md-only`／`docs/` GREEN;
- owned session exit audit: final recorded SID `918399`、wait後remaining process 0。

## Claim boundary

Supported:

- fixed finite fragmentのvalidator precedenceはtotalかつSQLite／POSIXでportableにできる;
- finite positive closureとnegative-cycle rejectionはlabel、input order、duplicate occurrenceから独立にできる;
- resource failureはpartial semantic resultを公開せずcase-localにできる;
- unknown Definitionを保持し、後日new validator Receiptへ昇格しつつold observationを残せる;
- Receiptをauthorityにせずexecution eligibilityへ明示bindingできる。

Unsupported:

- formal soundness／completeness、unbounded termination、distributed agreement;
- production resource limit、DoS resistance、cryptographic authenticity／Trust;
- stable algebra、List representation、surface language、canonical encoding;
- Rust type design、Spanner executor、Repository persistence、public API。

## References

- [Plan](PLAN-E132-E139.md)
- [Acceptance](ACCEPTANCE-E132-E139.md)
- [TDD Ledger](TDD-E132-E139.md)
- [Plan Review](reviews/e132-e139-plan-acceptance-review.md)
- [Exit Audit](EXIT-AUDIT-E132-E139.md)
