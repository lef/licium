---
Type: REVIEW
Updated: 2026-07-29T10:25+09:00
Status: accepted
Tags: sqlite, backend-conformance, bc12, placement, requirements
Description: BC12 placement requirementsの独立read-only review、Correction、再レビューを保存する。
---

# SQLite Conformance v0 BC12 Requirements Review

## Scope

fresh independent reviewerへ、BC12 SQLite placement requirements packageの
read-only reviewを依頼した。reviewerはruntime実装や公開を許可されず、次を検査した。

1. eleven global assertionsとeleven casesの対応;
2. ordinary witness、unresolved Conflict、pending Publicationの独立性;
3. active protection、accepted forget、verified archive、retain decisionのconjunction;
4. `release-eligible`とcanonical deletionの分離;
5. raw／normalized／coverageの情報保存;
6. mutant、runtime artifact、requirements closureのfalse-green risk;
7. TDD ancestryとclaim ceiling。

## Initial disposition

初回判定は`REVIEW_CHANGES_REQUESTED`だった。

```text
high:   0
medium: 2
low:    1
```

二つのmedium findingは次だった。

- protection bypassの「3 subcases」はcase registry上の数値だけで、witness、Conflict、
  Publicationを独立に識別し、個別runtime mutantへ結ぶrequirements objectがなかった。
- 70-row templatesはactive protectionとretain decisionを見ていたが、accepted forget
  またはverified archiveがactive protectionを上書きしないというE73R conjunctionを
  固定していなかった。

low findingは、TDD R125がrequirements verifierによるexecution map直接検査を主張したが、
実際には`scenarios.tsv`を直接検査し、`execution-map.tsv`はrequirements closureによって
digest固定していたというdocumentation mismatchだった。

## Accepted Correction

三findingをすべて採用した。

- `bc12-protection-subcases.tsv`へ三subcasesのRoot、reason、source kind／ref、forget ref、
  archive ref、runtime mutant、expected markerを固定した。
- protection bypass observationを7 rowsから13 rowsへ拡張し、各subcaseでactive protection、
  accepted forget、verified archive、対応blockerによるretainを同時に要求した。
- raw／normalized／coverageを各70 rowsから各76 rowsへ更新した。
- requirements verifierとmutation self-testを強化し、requirements closureへ新registryを
  追加した。
- TDD R127でexecution mapの直接／間接検査境界を訂正した。

## Re-review

再レビューは二mediumが解消したと判定した。

```text
high:          0
medium:        0
low:           1
informational: 3
REVIEW_ACCEPTED
```

残ったlowは、closureが現行registry bytesを守る一方、static verifier単体は
`forget-audit`を`forget-forged`へ変更しても受理するため、「exact registry」という
TDD記述が強すぎるというものだった。release blockerではないが、将来closure manifestも
同時更新される変更への防御として有効な反例だった。

reviewerは情報事項として次を確認した。

- 三subcasesは個別root、source、forget、archive、runtime mutantへ分離された。
- 各subcaseの四要素conjunctionが13 rowsで固定され、observerも同じ13 rowsを生成した。
- requirements verifier、19 mutations、19-file closure、4 closure mutationsがGREENだった。

## Final follow-up

low findingの隔離反例を`protection-subcase-forget-forgery` controlとして追加した。
static verifierは三registry rowsの全field expected valuesを検査し、同じforgeryを
`BC12_PROTECTION_SUBCASE_REGISTRY_INVALID`として拒否する。

```text
BC12_REQUIREMENTS_VALID
20 BC12 requirements mutations detected
BC12_REQUIREMENTS_CLOSURE_VALID
4 BC12 requirements closure mutations detected
```

19-file requirements closure manifest SHA-256:

```text
2cbe803647f8ea331d8d7f98adba8d23c88175f0a8ebff52b20ef53d13fc1a35
```

初回changes-requested、再レビュー時のlow、採用したfollow-upをいずれも削除しない。

## Claim ceiling

このreviewはBC12 static requirements packageだけを受理する。partial runtime files、
BC12 runtime GREEN、combined 83／83、pinned final sessions、Public Reviewer v3、
SQLite一般、Spanner、production readinessを受理しない。

## References

- [BC12 SQLite Slice](../BC12-SQLITE-SLICE.md)
- [Runtime TDD Ledger](../TDD-SQLITE-CONFORMANCE-V0-RUNTIME.md)
- [BC12 Protection Subcases](../backend-conformance-v0/bc12-protection-subcases.tsv)
