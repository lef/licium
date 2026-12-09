---
Type: REVIEW
Updated: 2026-07-29T23:09:55+09:00
Status: active
Tags: licium, public, reviewer, self-test, posix, binding
Description: Public Reviewer v3 evidence-source substitution hook修正の独立read-only reviewを保存する。
---

# Public Reviewer v3 Self-test Hook Review

## Scope

read-only reviewerは次のexact diffだけを検査した。

```text
parent:
00ad4e9074008dfdb13c66147854b3883c03b210

reviewed commit:
9fdad5825040e913dd9b7a0f44be520cc22a149b

reviewed self-test blob:
939a972fba262e95370c929fc7fbf5d093ee8cb2
```

検査項目は次の三点に限定した。

1. generated hookの二digest抽出を`awk`から`cut`へ変更したことのPOSIX-sh安全性;
2. `self-test.sh`変更に必要なcontrol lock、profile、verifier bindingの完全性;
3. TDD L026のRED記録がretained evidenceと一致し、未取得GREENを主張しないこと。

reviewerはfileを変更せず、long testを開始またはcontrolしなかった。

## Findings

```text
high:   0
medium: 0
low:    0
ACCEPTED
```

`sha256sum`の先頭space-delimited fieldを`cut -d " " -f 1`で取得する方法は、宣言済み
promotion environmentで妥当と判定された。`cut`と`sha256sum`は既に
`promotion_dependencies`へ含まれる。

bindingは次の全箇所で一致した。

```text
self-test SHA-256:
af7722002fcd1162811bb4ece658323c0f72fca02776e422daf31a3ad9adca55

control-lock SHA-256:
c66af3c10b5d2db34d06ed4ef9023834f92326fc00af72d19f2ef1198f44a9de

control-lock self-test row:
updated

profile control_lock_sha256:
updated

verify.sh expect_profile binding:
updated

verify.sh direct control-lock digest binding:
updated
```

TDD L026は実際のmissing expected marker、awk parse error、
`PUBLIC_REVIEWER_V3_SELFTEST_HOOK_INVALID`を保持し、原因と最小修正をexact diffへ
対応させていた。focused GREEN、fresh 1+31、ほかのtechnical gateを完了扱いしていない。

## Boundary

このreviewは修正diffのstatic acceptanceだけを与える。selected
`EVIDENCE_SOURCE_SUBSTITUTION`、fresh 1+31、backend runtime、session self-test、
formal implementation／cold-reader reviews、owner countersign、local preparation、
public pushを受理しない。

## Correction Review — Inner Consistency and Revision Fail-closed

最初のstatic acceptance後、focused executionは二つの追加REDを検出した。

1. local evidence verifierのhardcoded outer-receipt digestが未更新で、origin
   provenance比較より前にrejectされた;
2. 誤った40-character source revisionのcheckout failureが、`run_control`を含む
   `||` listのshell contextで処理継続した。

read-only reviewerは次の二commitを各parentに対して検査した。

```text
inner-consistency Correction:
28fe44fdba4dbb8e23c18e562627375803a9b6fe

source-revision fail-closed Correction:
9bfddef36e59ff103c700450074a98f373c6e5a7
```

verdictは一致した。

```text
high:   0
medium: 0
low:    0
ACCEPTED
```

inner-consistency hookはouter receipt bytes／digest、47-row manifestの対応row／digest、
inner verifierのmanifest digestとouter-receipt digestだけを更新し、
`evidence-origin-inventory.tsv`を変更しない。したがってinner evidenceを局所的に
validにしながら、外側origin inventoryとの差を残す構造である。

source revisionはcontrol preparation前に`HEAD`または40 lowercase hexへ限定され、
available commitへfull resolveされる。`prepare_case`のprivate clone、checkout、
revision equality、public clone、baseline checkout、live commit、tracking ref updateは
すべてexplicit failure pathを持つ。caller-side `||`へ`set -e` semanticsを委ねない。

latest control lock、profile `control_lock_sha256`、verifierのprofile expectationと
direct digest checkは同じnew bindingへ更新されていた。TDD L027／L028はRED factsと
cheap subtestだけを記録し、selected focused controlのGREENを主張していない。

本Correction reviewもruntime acceptanceを与えない。exact immutable sourceで開始した
focused rerunとfresh 1+31が別途必要である。

## Post-safety Phase Review

old matrixが検出したsafety-bound semantic control ordering REDに対するcommit
`3512d08b14b31902140199e5706a988a81e325b0`を、parentに対して独立read-onlyで
検査した。

```text
high:   0
medium: 0
low:    0
ACCEPTED
```

`post-safety`へ割り当てられるのはEN／JA navigation、claim strength、static-slice
claim、三forbidden claimsのexact七controlsだけであり、他controlは既存phaseに残る。
verifier callはsafety exception blob／pattern／coverage、binary、private path、
credential、customer-data checksの後、forbidden／claim／language target gatesの前に
置かれていた。

hook未設定時のproduction pathは従来どおりno-opである。target gateに検出されない
hook mutationは終端の`PUBLIC_REVIEWER_V3_UNDETECTED_MUTANT`でrejectされる。

control lockのself-test row、profileのcontrol-lock digest、verifierのprofile bindingと
direct digest bindingは同じnew bytesへ更新されていた。TDD L029は実行で観測したEN
failureと、source／orderから導いた残るaffected controlsを区別し、focused GREENを
主張していない。

このstatic reviewは七control focused runまたはfresh 1+31を受理しない。
