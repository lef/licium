---
Type: REVIEW
Updated: 2026-07-30T01:47:03+09:00
Status: active
Tags: licium, public, reviewer, owner, countersign, review
Description: Public Reviewer v3 owner countersign draftの独立read-only review、finding、Correction、再レビュー結果。
---

# Public Reviewer v3 Countersign Draft Review

## Scope

対象はowner countersign用draftであり、candidate implementation、technical gate、
owner decision、local preparation、public pushをacceptするreviewではない。

reviewは次を確認した。

1. 未完了technical／formal gateを完了扱いしない;
2. exact successor、candidate、paired inventory、rights、claims、safety値が
   artifactと一致する;
3. 3-field manifestと6-field source lockを不可分にbindingし、first-three-field
   exact joinを要求する;
4. owner decision前のlocal preparationとpublic pushをauthorizeしない;
5. owner decision checklistがCommon Contractのartifact bindingを欠落しない。

## Initial Review

```text
High:   0
Medium: 1
Low:    0
verdict: CHANGES_REQUIRED
```

Medium findingは`profile_revision_and_digest`のrevision側だった。draftはprofileの
Git blobとSHA-256を記録していたが、profileを読むexact revisionを明記せず、owner
checklistもrevision確認を要求していなかった。

## Correction

draftは次を加算的に明記した。

```text
requirements / paired-inventory / profile revision:
ba57cf671f9abdcc0053d97d508b76932438c9e0

profile Git blob:
bcb2688bb52ee480012d090dde8f4b8517352ae8

profile SHA-256:
e4bc6a364f5ff37a96459be19112c6bf30bc89c2a13f2c4ef22399accc87373a
```

owner checklistへexact profile revision、blob、digestの確認も追加した。

## Re-review

```text
High:   0
Medium: 0
Low:    0
verdict: ACCEPTED_DRAFT
```

reviewerはCorrection後bytesについて、profile revision／blob／digestが一致し、
次の既存boundaryも維持されることを確認した。

- technical／formal gatesは`PENDING`／`NOT STARTED`のままである;
- manifest 609 rows／3 fields、source lock 609 rows／6 fields、exact joinは一致する;
- supported／candidate claimsとsafety patternの追加bindingはartifactと一致する;
- local preparationとpublic pushは未承認である;
- draftはowner approvalと誤読できない。

`ACCEPTED_DRAFT`はownerへ提示可能なdraftであることだけを意味する。owner
countersign、local preparation、local commit、public pushをauthorizeしない。

## References

- [Owner Countersign Draft](public-reviewer-v3-human-countersign.md)
- [Paired Inventory Review](public-reviewer-v3-paired-inventory-review.md)
- [Execution Deviations](public-reviewer-v3-execution-deviations.md)

## Correction — Accepted Draft Became Stale

`ACCEPTED_DRAFT`は当時のexact `ba57cf6` profile bindingに対する正しいhistorical
verdictである。その後のself-test Correctionsはcandidate、paired inventory、rights、
claims、safety inventoryを変更しなかったが、self-test bytes、control lock、profile、
verifier bindingを変更した。

owner draftは旧bindingを削除せず、provisional executable/profile revision
`3512d08b14b31902140199e5706a988a81e325b0`、profile blob
`426ee23650146e7db9b7d5ddb6974eaf8ad82cff`、profile SHA-256
`1977edabaa959eecf53ea2cac5bb78a78d6f404a573ab3147672d6050d54c68f`を
Correctionとして追加した。

technical-final evidenceが未完了なので、このreviewはnew bindingをfinal
`ACCEPTED_DRAFT`へ昇格しない。

```text
current review disposition:
REVIEW_REQUIRED_AFTER_TECHNICAL_FINAL

owner review:
NOT STARTED

local preparation:
NOT AUTHORIZED

public push:
NOT AUTHORIZED
```

technical gate完了後、final private record revisionでprofile／control-lock bytes、
terminal evidence、decision-time remote stateを再検査する。

## Technical-final Independent Re-review

exact owner draft revision
`fc615ee0e43a3507c955c532bc8ae9cf050c5065`を別のread-only reviewerが再検査した。

byte-level recomputationは次を確認した。

- profile／control-lockは`3512d08`から`fc615ee`までbyte-identical;
- current blobs `426ee236...`／`6e24d6f...`とSHA-256
  `1977ed...`／`f46ef7...`がdraftと一致;
- manifest／source lockは609 rows、NF3／NF6、first-three-field exact join;
- source lockからcandidate tree `8643ea8...`、609 files、346／263 modes、
  3,320,752 bytes、canonical inventory `b6710248...`を再構成;
- rights 609、provenance 324／238／47、claims 159、locations 399、
  classes 16／112／12／11／8、safety exceptions／patterns 49／11;
- technical/static/runtime、implementation、EN／JA formal gatesがterminal accepted;
- live public `6a8c9e8...`、local public `13428b5...`、clean;
- owner decision blank、local preparation／commit未承認、public push未承認。

```text
High:   0
Medium: 0
Low:    0

verdict:
ACCEPTED_DRAFT
```

このverdictは、draftがownerへ提示可能であることだけを意味する。owner approval、
sibling mutation、local commit、public pushをauthorizeしない。承認依頼のscopeは
copy-only sibling local preparationとlocal commitだけであり、public pushは`NO`で
別途許可を必要とする。
