---
Type: REVIEW
Updated: 2026-08-13T00:00:00+09:00
Status: active
Tags: licium, review, semantic-composition, merge, e170, e177
Description: E170–E177の独立実装reviewと追記型correction ledger。
---

# E170–E177 Final Implementation Review

## Initial independent review — `REVISE`

初回reviewは、有限全数count自体はcredibleだが、実装全体は`REVISE`と判定した。High／Mediumはすべてblockerとした。

| ID | Severity | Finding |
| --- | --- | --- |
| H1 | high | quick semanticsの一部がcase ID、missing-role label、定数から答えを作り、actual Evaluation／replay／history transitionを通っていなかった。 |
| H2 | high | SC01–SC08がreal decision siteをmutateせず、検出対象の不正artifactを直接印刷していた。 |
| H3 | high | long testがoperation別countだけを比較し、POSIX／SQLiteで異なるcounterexample集合が同数になる可能性を除けなかった。 |
| H4 | high | audit matrixにauthority／evidence path、detector、terminal disposition、closureがなく、claim IDから結論を引いていた。 |
| H5 | high | Repository lawはbitwise ORの恒等式で、Object receiver、collision、no-partial-applyを実行していなかった。 |
| H6 | high | Root／Head reportがparentsとaccepted PublicationからHeadSetを導出していなかった。 |
| H7 | high | archive／history／provenanceにactual closure traversalとCurrent decoyがなかった。 |
| H8 | high | checkpointがexpectedをbindせず、executed／skippedを分離せず、guarded launcher contractを実装していなかった。 |
| M1 | medium | selectionとprojectionのinput／output shapeとequationが仕様化されていなかった。 |
| M2 | medium | expected-first artifact末尾の空recordを実装中に暗黙normalizeしていた。 |

加えてrequirements reviewは、protected artifact gateとexisting 15-suite closure／heavy-runs=0の実行可能な証拠を要求した。
この`REVISE`は削除せず、correctionとexact-commit re-reviewを後続sectionへ追記する。

## Correction status

PENDING。correction後のexact commit、current lightweight／long evidence、CS-MD／Contextus、独立re-reviewをここへ追記する。

Version assignment／freezeとpublic preparation／push／tagはreview権限外である。

## Second independent review — `REVISE`

最初のcorrectionはper-case parity、checkpoint、guard、Root／Head、provenanceを閉じたが、次の五件を残した。

- mutationがnormal evaluatorとは別のartifact-producing kernelだった
- audit detector六件がnonempty evidence checkだった
- SQLite archiveがbytesを再生せずrole数だけを数えた
- Context reselectionがContext ruleを読まなかった
- Repository四法則がObject-state mergeでなくgraph-mask ORだった

correction commit `8623761b4c9f`はこれらを実decision pathとsensitivity controlsへ置換した。

## Third targeted review — `REVISE`

SC08だけはCurrent substitutionのcountを変えたものの、要求された不正historical Viewを生成していなかった。
commit `fea724c1e98a`はCurrent decoy bytesをresolverへ入れ、actual `historical-view.tsv`をpublishするfaultへ変更した。

## Final exact-commit review

`fea724c1e98a2155d3c377dfc2d603778eb53a87`に対する独立reviewは、semantic implementationを`ACCEPTED`
と判定した。H1–H8／M1–M2はすべて解消された。

reviewer自身の別guard sessionはLOAD停止し、その後のunguarded resumeは証拠に採用しない。一方、primary guarded
sessionはlong-bound inputsがbyte不変の`8623761b`→`fea724c1`間で、segment 0–5を最初のguardで確定後、fresh guard
sessionから58件をresumeし、`sid=3269454 remaining=0`で完了した。さらに同じstateを`executed=0 skipped=64`で
再開した。したがってruntime closureはprimary exact receiptへbindする。

Acceptance 1–20は有限・明示tool boundary内でGREENである。stable algebra、一般証明、production readiness、Version
enactmentを意味しない。Version assignment／freezeは人間の権限に残り、public preparation／copy／push／tagは別の
明示authorizationなしには許可されない。
