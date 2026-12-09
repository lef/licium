---
Type: SPEC
Updated: 2026-07-26T19:20:00+09:00
Status: active
Tags: licium, model, e73r, acceptance, retention, placement, tdd
Description: E73R witness-derived placement releaseのsource、expected relations、negative identitiesを実装前に固定する。
---

# E73R Retention Witness and Placement Release Acceptance

## Ordering Contract

本書と以下のexpected bytesをsource fixture、evaluator、mutantより先にcommit
する。以後の訂正は旧内容と理由をTDD ledgerへ追記し、implementation変更と
分離する。

## Source Contract

sourceは少なくとも次を別relationsとして保持する。

- Root ancestryとcanonical object inventory;
- ordinary witnessとactive／released state;
- Conflictとunresolved／resolved state;
- Publicationとpending／accepted state;
- forget event;
- archive copyとverified／unverified state;
- symbolic policy phase `before`／`boundary`／`after`。

`conflict`または`inflight`というordinary witness rowを入力してはならない。
それらのprotectionはConflict／Publication factsから導出する。

## Accepted Relations

### A1 Derived Protections

`expected-derived-protections.tsv`

```text
root_id protection_reason source_kind source_ref
```

Expected bytes:

```text
r-audit audit_hold witness w-audit
r-backup backup_hold witness w-backup
r-conflict unresolved-conflict conflict conflict-1
r-current current witness w-current
r-inflight pending-publication publication publication-1
r-pin pinned witness w-pin
r-read read_grace witness w-read
```

### A2 Placement Decisions

`expected-placement-decisions.tsv`

```text
phase root_id decision blocker
```

Expected bytes:

```text
after r-audit retain audit_hold
after r-conflict retain unresolved-conflict
after r-forgotten release-eligible -
after r-inflight retain pending-publication
after r-unverified retain archive-unverified
before r-forgotten retain policy-window
boundary r-forgotten retain policy-window
```

### A3 Forget Consequences

`expected-forget-consequences.tsv`

```text
event_id root_id canonical_present protection_count after_decision
```

Expected bytes:

```text
forget-audit r-audit 1 1 retain
forget-root r-forgotten 1 0 release-eligible
```

### A4 Archive Reconstruction

`expected-archive-reconstruction.tsv`

```text
root_id archive_state reconstruction_available after_decision
```

Expected bytes:

```text
r-audit verified yes retain
r-backup verified yes retain
r-forgotten verified yes release-eligible
r-unverified unverified no retain
```

### A5 Canonical Inventory

`expected-canonical-inventory.tsv`

```text
root_id object_count
```

Expected bytes:

```text
r-audit 1
r-backup 1
r-conflict 1
r-current 2
r-forgotten 1
r-inflight 1
r-pin 1
r-read 1
r-resolved 1
r-unverified 1
```

## Required Negative Identities

| ID | Mutation | Required marker |
| --- | --- | --- |
| E73R-N1 | ordinary active witnessを無視する | `E73R_WITNESS_BYPASS` |
| E73R-N2 | unresolved Conflictを保護へ導出しない | `E73R_CONFLICT_NOT_PROTECTED` |
| E73R-N3 | pending Publicationを保護へ導出しない | `E73R_INFLIGHT_NOT_PROTECTED` |
| E73R-N4 | forget eventでcanonical inventoryを消す | `E73R_FORGET_IS_DELETE` |
| E73R-N5 | before／boundary windowを無視する | `E73R_POLICY_WINDOW_IGNORED` |
| E73R-N6 | unverified archiveでreleaseを許す | `E73R_UNVERIFIED_ARCHIVE_RELEASE` |

各negativeはinner relation mismatch status non-zero、required marker出現、
outer suite status zeroを別々に確認する。

## Static Assertions

- ordinary witness typeに`conflict`と`inflight`がない。
- unresolved Conflictとresolved Conflictが各一件以上ある。
- pending Publicationとaccepted Publicationが各一件以上ある。
- forget対象Rootはcanonical inventoryに残る。
- verifiedとunverified archiveが各一件以上ある。
- evaluator、source、runnerに`DELETE`、`PRUNE`、semantic `rowid`、
  wall-clock functionがない。

## Completion Boundary

GREENはfinite fixtureからplacement release eligibilityを再現できることだけを
支持する。canonical delete、archive GC、legal erase、distributed reader
safety、automated release executionは支持しない。

## References

- [E73R Plan](PLAN-E73R.md)
- [E73 Audit](reviews/e73-spark-implementation-audit.md)

## Correction 1 — POSIX Plumbing Boundary

初稿の「SQLite、POSIX sh、sed、awk、sort、diffだけ」はsemantic evaluatorの
dependencyを小さくする意図だったが、共通runnerは`cat`、`dirname`、`rm`、
negative assertionは`grep`も使用する。この実態を禁止してrunnerを複製する
ことに意味はない。

訂正後は、SQL evaluatorにapplication languageまたはbackend固有extensionを
追加しない。shell harnessは既存共通runnerが使うcommon POSIX utilitiesを
使用してよい。Python、Perl、Rust、Node、Rubyを追加しない境界は維持する。

## Correction 2 — Archive State Claim

初稿A4のrelation名と`reconstruction_available`列は、実際のarchive bytes、
digest、member closure、restore、byte comparisonを検査するように読める。
fixtureが観測するのはdeclared `archive_state`だけである。

したがって`yes`は「このfixtureのpolicy inputとしてverified扱い」であり、実際の
reconstruction成功またはarchive integrityの証拠ではない。Resultsとpublic向け
文書はarchive-state gatingと表現し、reconstructionを実証したと主張しない。

## Correction 3 — Forget Event Consumption

初回review後のmutation auditは、`r-forgotten`がplacement caseへhard-codeされ、
`forget-root`をrejectedにしてもdecision bytesが変わらないfalse-greenを検出した。

次をrequired negativeへ追加する。

| ID | Mutation | Required marker |
| --- | --- | --- |
| E73R-N7 | accepted forget eventをrelease evaluation inputから無視する | `E73R_FORGET_EVENT_IGNORED` |

placement evaluatorはrelease候補Rootをaccepted forget eventから導出しなければ
ならない。canonical inventory保持を検査するN4とは別のidentityである。
