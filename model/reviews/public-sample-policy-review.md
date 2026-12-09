---
Type: REVIEW
Updated: 2026-07-26T20:50:00+09:00
Status: active
Tags: licium, public, sample, policy, review, i18n
Description: bilingual Public Sample Policy candidateのpublishability completeness、parity、public safety review。
---

# Public Sample Policy Review

## Initial Review

exact commit `899f002f`に対するread-only bilingual reviewは
`PUBLIC_SAMPLE_POLICY_CHANGES_REQUIRED`を返した。

良好だった点:

- English／Japanese parity;
- technical passとpublic authorizationの分離;
- historical approvalの再利用禁止;
- draft／candidate claim ceiling;
- public link closure;
- private provenance leakとproduction overclaimの不在。

採用したfinding:

- material claim inventoryのexact coverage／classification／matrix bijection不足;
- license compatibility、notice、source単位redistribution right、synthetic
  provenance不足;
- baseline-union、retained-unlisted、byte-identical collision、non-regular
  rejection不足;
- profile／manifest digest、target ref、authorization scope、reviewed rangeを含む
  artifact binding不足;
- destructive operationをCommon Contract内で禁止せず、明示時に許すように
  読める表現;
- cold-reader matrixとcontent-bound safety exceptionのformal fields不足。

両言語へ同じ強度でCorrectionを適用した。

## Packaging Finding

policy source二文書はhistorical 80-file manifestに含まれず、root READMEから
discoverableではない。これはprose defectと分けて保持する。

public candidateへ昇格する場合は、新しいprofile／manifest／counts／baseline
binding／reviewを作る。historical v1 artifactまたは過去のauthorizationを
書き換え／再利用しない。

## Pending

Correction後のexact commitに対するfresh parity／publishability reviewを行う。

## Final Re-review

exact commit `d07ba53c`へのfresh read-only re-reviewは全findingが両言語で同じ
強度にclosedしたことを確認し、次を返した。

```text
PUBLIC_SAMPLE_POLICY_ACCEPTED
```

blocker、significant、minor findingは0。manifest未収録とrootから未discoverableな
状態は、fresh profile／manifest／counts／baseline／reviewを必要とする別のpending
packaging boundaryとして維持する。
