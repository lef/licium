---
Type: REVIEW
Updated: 2026-07-30T01:38:31+09:00
Status: active
Tags: licium, public, reviewer, execution, deviation, evidence
Description: Public Reviewer v3の実行deviation、interrupted attempt、replacement receiptを、semantic failureと混同せず加算的に保持する。
---

# Public Reviewer v3 Execution Deviations

## Recording Rule

本書は各attemptを削除せず保持する。operator interruption、obsolete requirements、
wrapper classification defect、environment precondition rejectionを、candidateまたは
verifierのsemantic failureへ読み替えない。terminal receiptが未取得のlaneは
`PENDING`のままにし、後続結果を末尾へ追記する。

## H 1+31 Suite Superseded after Four Controls

- exact H: `cdbc24b0e45f38956085f5400619801a30c9370f`
- log: `/tmp/v3_full_selftest_output_20260729T092750Z_fresh_2.txt`
- completed: `BASELINE`、`BASELINE_OMISSION`、`BASELINE_ADDITION`、
  `BASELINE_PROTECTED_REWRITE`
- terminal success marker: absent
- classification: requirements-correction-superseded historical
  non-acceptance; not a mutant failure

paired-inventory requirements CorrectionによりHがobsoleteになった後、suiteを意図的に
終了した。最終判定にはsuccessor revisionのfresh `1+31`だけを使用する。

## Full Runtime Run 2 Operator Interruption

- root: `/tmp/licium-v3-run-2-gV9Npp`
- run-a: 83 assertions、report、payload manifest、outer receiptを生成
- interruption: workerがsealed verification後、run-b前に手動停止
- terminal session／full-gate markers: absent
- classification: operator-interrupted historical non-acceptance; not a
  semantic failure or hang

## Full Runtime Run 3 Replacement

- root: `/tmp/licium-v3-run-3-AX4K3I`
- setup precheck: `2026-07-29T10:25:56Z`
- build: `2026-07-29T10:26:01Z`–`10:28:57Z`、status 0
- candidate: 609 files、346 mode-644、263 mode-755
- session-01 start: `2026-07-29T10:29:25Z`
- terminal receipt: `PENDING`

wrapperにはpost-build count報告だけのshell／awk quoting errorがあった。bounded
read-only commandでcountを訂正し、build outputは変更していない。

workerは、進行中のsession-01とは別に未完成session-02を途中検証し、layout
invalidと報告した。この途中観測はterminal session-01の判定を代替せず、最終判定に
使用しない。実processを停止せず、session-01の自然終了とexact artifactsを待つ。

## Run Self-test Initial Operator Interruption

- source: exact corrected-H candidate
- elapsed before interruption: about 27 minutes
- end: `2026-07-29T10:18:52Z`
- status: 130
- required markers: absent
- start／pre receipt: incomplete
- candidate post: 609 files
- candidate digest:
  `8ec9e63954a859b7b69127d48d7ae34b1fc5248da8646e0422df6e664fc866f6`
- private H and public `13428b5...`: clean
- classification: operator-interrupted historical non-acceptance; not a
  semantic failure、timeout、or hang

wrapperの`sed` exact-match-to-empty testにも欠陥があった。このattemptはacceptance
evidenceに使用しない。

## Direct Run Self-test Replacement

- exec session: `77100`
- start: `2026-07-29T10:21:25Z`
- pre candidate: 609 files
- pre candidate digest:
  `8ec9e63954a859b7b69127d48d7ae34b1fc5248da8646e0422df6e664fc866f6`
- pre private／public revisions and statuses: recorded
- terminal receipt: `PENDING`

## Session Self-test Wrapper Classification Defect

actual required linesは次である。

```text
1 SQLite partial session baseline
6 SQLite partial session controls detected
```

wrapperは存在しない次のlineを期待した。

```text
1 SQLite partial session baseline detected
```

wrapperがinitial rejected verdictを出した場合も保持する。underlying single natural
runがstatus 0でactual exact linesとstate invariantsを満たす場合、同じrunからadditive
corrected receiptを導出する。receipt predicateだけを直すためのrerunは行わない。
terminal receiptは`PENDING`である。

## Exact-H Duplicate Guard Probe

first attempt:

```text
meta:  /tmp/v3_guard_probe_exactH_20260729T103000Z.meta
output: /tmp/v3_guard_probe_exactH_20260729T103000Z.out
start: 2026-07-29T10:23:55Z
```

obsolete 1+31の開始を禁止するherdr steering inputがinterruptとして配信され、workerは
accidental `^C`を報告した。metaにterminal status／end／markerはなく、outputは空で
ある。classificationはoperator-interrupted historical non-acceptanceであり、
semantic failureまたはhangではない。

workerは指示に反してreplacementを開始した。そのfilenameは
`20260729T112000Z`だが、実際の観測startは`2026-07-29T10:48:17Z`であり、filenameを
timestamp receiptとして採用しない。

```text
meta:  /tmp/v3_guard_probe_exactH_20260729T112000Z.meta
output: /tmp/v3_guard_probe_exactH_20260729T112000Z.out
cache: /tmp/licium-v3-guard-cache-20260729T112000Z

actual start UTC: 2026-07-29T10:48:17Z
end UTC:          2026-07-29T11:09:12Z
status:           0
marker:           PUBLIC_REVIEWER_V3_UNDETECTED_MUTANT_PROBE_VALID
pre/post private status: 0 / 0
pre/post public status:  0 / 0
```

complete receipt後もworkerは`20260729T121800Z`名でthird duplicateを開始した。acceptance
valueがないためpaneを閉じ、operator-terminated duplicate historical
non-acceptanceとして保持した。exact-Hは最終verifier qualificationにはobsoleteで
あり、この結果はhistorical hardening evidenceに限定する。

## Successor Static Verifier Environment Preconditions

paired-inventory Correctionはisolated private clone
`/tmp/licium-v3-paired-successor`で作成した。

1. first static attemptはexpected public siblingが存在せず、
   `PUBLIC_REVIEWER_V3_LOCAL_BASELINE_MISSING`でrejectした。
2. temporary public clone `/tmp/licium`のtracking refがlocal v2 HEADを指していた
   second attemptは、`PUBLIC_REVIEWER_V3_LIVE_BASELINE_INVALID`でrejectした。
3. temporary public cloneをlocal HEAD
   `13428b5be3a6774bf49e9222f5c5deaf1dee41fa`、tracking ref
   `6a8c9e8afd3770b4f88e00ac230ee9307b5f5bec`、cleanへ訂正した。

first／second rejectionはいずれもenvironment precondition failureでありcandidate
semantic failureではない。exact clean successor
`ba57cf671f9abdcc0053d97d508b76932438c9e0`からのfresh runだけがsuccessor static
observationである。

最初に`ba57cf6`をoriginal private repositoryへ保存しようとしたcommandは、objectを
持たないoriginal H worktreeから誤って実行され、Gitが`bad object`／
`remote unpack failed`でrejectした。refとworktreeは変化しなかった。successor
cloneからのcorrected pushはlocal ref
`refs/heads/codex/v3-paired-inventory-correction`だけを`ba57cf6`へ作成し、
original HEAD、`main`、`origin/main`、statusをH／H／H／cleanのまま保持した。

## Session Self-test H Run Lost and Direct Replacement

Spark-managed H runは約二時間四十分natural executionを続けたが、background terminal
streamがfinal outputを返す前にexit 130で閉じた。

```text
candidate:
/tmp/licium-v3-run-2-gV9Npp/private-candidate/publication/public-reviewer-v3/candidate

stream end UTC:
2026-07-29T12:34:33Z

status:
130

required terminal markers:
not captured

private HEAD / status:
cdbc24b0e45f38956085f5400619801a30c9370f / clean

public HEAD / status:
13428b5be3a6774bf49e9222f5c5deaf1dee41fa / clean
```

final streamがないため、actual markerを後から推測せずhistorical non-acceptanceとした。
これはcandidate semantic failureではなくtool-session interruptionである。

別途自然実行中だったsession self-testはold D candidate
`a961148c5444b063d67ef4fb5e06e96439701cb5`からbuildされており、H candidateの
artifact-bound gateを代替しない。interruptせずhistorical evidenceとして自然終了
させる。

main agent直轄でfresh H replacementを開始した。

```text
exec session:
54046

start UTC:
2026-07-29T12:37:47Z

candidate files:
609

path-independent candidate digest:
8ec9e63954a859b7b69127d48d7ae34b1fc5248da8646e0422df6e664fc866f6

private HEAD / status count:
cdbc24b0e45f38956085f5400619801a30c9370f / 0

public HEAD / status count:
13428b5be3a6774bf49e9222f5c5deaf1dee41fa / 0

log:
$HOME/.cache/licium-v3-h-session-self-test-replacement.log

terminal receipt:
PENDING
```

replacementはactual exact lines `1 SQLite partial session baseline`と
`6 SQLite partial session controls detected`、status 0、candidate digest／count、
private／public HEAD／statusのpre／post equalityを同じreceiptで要求する。

## Direct Run Self-test Replacement Terminal Receipt

operator-interrupted initial run self-testとは別に、exact Hから開始したdirect
replacementがterminal status 0へ到達した。

```text
start UTC:
2026-07-29T10:21:25Z

end UTC:
2026-07-29T13:29:09Z

actual output:
1 SQLite partial run baseline
19 SQLite partial run controls detected

candidate count before / after:
609 / 609

candidate digest before / after:
8ec9e63954a859b7b69127d48d7ae34b1fc5248da8646e0422df6e664fc866f6

private HEAD before / after:
cdbc24b0e45f38956085f5400619801a30c9370f

public HEAD before / after:
13428b5be3a6774bf49e9222f5c5deaf1dee41fa

private / public status before and after:
clean / clean

status:
0
```

initial interruptionは履歴として残し、replacementだけをterminal acceptance
observationとした。paired-inventory successorとのexact executable diffにより、この
run self-test resultだけは`GREEN, transfer-bound`である。ほかのrunning laneへ結果を
外挿しない。

## Invalid-revision Focused Attempt

L027 Correctionの最初のfocused wrapperは、operatorがshort commitから誤った
40-character revisionを手入力して開始した。

```text
requested revision:
28fe44fdb9dc85086b09e3359de9f1d03a875cab

actual Correction commit:
28fe44fdba4dbb8e23c18e562627375803a9b6fe

checkout diagnostic:
fatal: unable to read tree (28fe44fdb9dc85086b09e3359de9f1d03a875cab)
```

old self-testはcheckout failure後もcase current HEADからverificationを続けた。この
fail-openはTDD L028として修正し、invalid revisionをcase preparation前にrejectする
cheap controlを追加した。

このattemptの実行中にsource scriptを含むrecord branchへL028 Correctionをcommitした。
case clone内のcontrolは`ok EVIDENCE_SOURCE_SUBSTITUTION`まで到達した一方、source側で
実行中だったtop-level scriptは後続bytes driftにより次を返した。

```text
PUBLIC_REVIEWER_V3_SELF_TEST_VALID 0 baseline 1 mutants
Syntax error: Unterminated quoted string
wrapper status: 2
```

誤revision、checkout fail-open、running source driftの三理由により、このattemptは
historical non-acceptanceである。controlのGREENを移送しない。後続focused runは
exact revisionとtreeを持つ専用immutable cloneから開始した。

## Obsolete Successor Matrix Terminal Receipt

L026–L029 Corrections前のself-test executableを持つold successor matrixは、
diagnostic情報を欠落させないためinterruptせずterminalまで継続した。

```text
requirements/source HEAD:
ba57cf671f9abdcc0053d97d508b76932438c9e0

end UTC:
2026-07-29T15:29:06Z

status:
1

ok / not ok:
24 / 8

terminal marker:
PUBLIC_REVIEWER_V3_SELF_TEST_RED 8/32 controls

log:
$HOME/.cache/licium-v3-successor-ba57cf6-1plus31.log

log SHA-256:
b551918f3b32f89200be142a499fcdaa191fffadeabeb222c6a7da2f31d5f155
```

failure IDsは`EVIDENCE_SOURCE_SUBSTITUTION`と、L029に列挙した七post-safety
controlsだった。前者はhook quoting、後者はtarget semantic gateより前のsafety
rejectionである。source／public HEAD、public tracking ref、両statusはpre／postで
一致した。

これはexpected failureを持つaccepted negative suiteではなく、修正前harnessの
terminal REDである。L030／L031 focused GREENと合成せず、latest executable revision
からfresh full matrixを要求する。

## Direct Session Self-test Replacement Terminal Receipt

initial interrupted H attemptとold D duplicateを採用せず、exact H candidateからの
direct replacementを自然終了まで継続した。

```text
start / end UTC:
2026-07-29T12:37:47Z / 2026-07-29T15:53:47Z

status:
0

markers:
1 SQLite partial session baseline
6 SQLite partial session controls detected

candidate count:
609 before / 609 after

candidate digest:
8ec9e63954a859b7b69127d48d7ae34b1fc5248da8646e0422df6e664fc866f6

private / public HEAD:
cdbc24b0e45f38956085f5400619801a30c9370f
13428b5be3a6774bf49e9222f5c5deaf1dee41fa

pre/post statuses:
clean

wrapper verdict:
H_SESSION_REPLACEMENT_ACCEPTED
```

このreplacementだけをterminal observationとし、initial interruptionの欠落markerを
後付けしない。successorへのtransferはcandidate／executable／tuple bytes不変の
exact diff範囲だけに限定する。

## Full Runtime Run 3 Terminal Receipt and Parallel Session-02

run-3 session-01はnatural completionし、独立verificationもterminalになった。

```text
root:
/tmp/licium-v3-run-3-AX4K3I

session-01 generator start / end UTC:
2026-07-29T10:29:25Z / 2026-07-29T15:24:44Z

session-01 generator status:
0

independent verification start / end UTC:
2026-07-29T15:25:41Z / 2026-07-29T15:54:02Z

sealed / full status:
0 / 0

markers:
SQLITE_PARTIAL_SESSION_VALID
SQLITE_FULL_CONFORMANCE_VALID
```

session-01は83／166／14／619／2571 rows、BC01–BC12／overall PASS、non-PASS 0を
持つ。private Hとpublic local HEADはpre／postで一致しcleanだった。このsessionだけを
full runtime terminal evidenceに採用する。

run-3 wrapperはsession-01と並行して余分なsession-02も開始していた。

```text
session-02 generator start / end UTC:
2026-07-29T11:16:29Z / 2026-07-29T15:14:42Z

session-02 generator status:
1
```

session-02 rootの八artifactはsession-01とrow count／SHA-256が一致し、reportも
83 PASS、BC01–BC12／overall PASSを記録した。しかしwrapperはstatus 1のterminal
diagnosticを保存していない。したがって、complete-looking artifactsからstatus 0を
推測せずhistorical non-acceptanceとする。このparallel attemptをsession-01の
generator、sealed verifier、full gate receiptへ合成していない。

## Final-record Static `cs-lint` Discovery Rejection

formal review開始後のrecord branchからstatic verifierを再実行した最初のattemptは、
temporary clone内に`.contextus/runtime/bin/cs-lint`がなく、expected sibling
`../contextus/tools/cs-lint.sh`も存在しなかったため、status 1で次を返した。

```text
PUBLIC_REVIEWER_V3_CS_LINT_UNAVAILABLE
```

これはenvironment executable-discovery precondition rejectionであり、candidate、
CS-MD、static semanticsのfailureではない。

original private repoにあるproject-pinned executableを`CS_LINT`へ明示したfresh
replacementはstatus 0で、23 documents／0 MUSTと609-file candidate verificationを
返した。最初のattemptを削除せず、replacementだけを追加static observationに採用する。

## Domain-binding Check without Generated Root Surface

record cloneにはgenerated／ignored root `AGENTS.md`がmaterializeされていなかった。
そのためproject-pinned `contextus-binding-check`はstatus 1で
`root entry surface not found: AGENTS.md`を返した。

これはbinding declarationのsemantic rejectionではなく、generated runtime surfaceの
precondition rejectionである。generated surfaceを持つoriginal exact-H worktreeへの
replacementはstatus 0で`licium-cs-md`、`active`、`cs-md-only`、flow root `docs/`を
確認した。binding input bytesはHからrecord branchまで不変である。

## Owner-inventory Quick-audit Command Correction

owner presentation準備のquick auditで、`source-lock.tsv`先頭三fieldsを比較するため
一時file `/tmp/licium-v3-source-lock-first3-audit.tsv`をshell redirectionで作った。
これはtracked/public sourceを変更しなかったが、local file creationを`apply_patch`へ
限定するCorrectionに反したprocess deviationである。一時fileは`apply_patch`で削除し、
以後のjoinはfileを作らない`cut ... | cmp - manifest.tsv`でstatus 0を確認した。

同じquick auditはrights schemaを誤って14 fieldsと仮定し、609 bad rowsという無効な
diagnosticを一度出した。actual schemaは11 fieldsである。11-field shapeと
PII／customer／production三fieldsを正しく検査したreplacementはbad rows 0だった。
初回diagnosticをrights failureへ使用しない。

## References

- [Public Reviewer v3 TDD](../TDD-PUBLIC-REVIEWER-V3.md)
- [Public Reviewer v3 Results](../RESULTS-PUBLIC-REVIEWER-V3.md)
- [Paired Inventory Review](public-reviewer-v3-paired-inventory-review.md)
- [Human Artifact Countersign](public-reviewer-v3-human-countersign.md)
