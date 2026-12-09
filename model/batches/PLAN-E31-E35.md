---
Type: PLAN
Updated: 2026-07-17T03:45:00+09:00
Status: active
Tags: licium, model, repository-kernel, sqlite, posix, tdd, e31, e32, e33, e34, e35
Description: Rust前の捨てられるRepository Kernel prototypeで実file、atomicity、二process、layout、retention/backup/GCをt-wada式TDDする計画。
---

# E31–E35 Repository Kernel Prototype Plan

## Goal

Repository Kernelをbackend抽象の空箱にせず、Git／jjのobject graphとref updateに相当するLicium固有の実行可能な骨格として検証する。ただしproduction implementationやRust crate設計には進まず、確実に捨てるSQLite＋POSIX sh prototypeとする。

対象は次の五項目である。

1. SQLite実fileを別processで再openして同じRootをresolveする。
2. transaction failure時にincomplete Rootや壊れたCurrentを公開しない。
3. 二processが同じexpected Rootから競合publishし、一方だけCurrentを進める。
4. normalized／packed physical layoutsを同じlogical contractでresolveする。
5. pin、backup、forget、GCを分離し、source GC後もbackupで旧Rootをresolveする。

## Tool boundary

Allowed:

- POSIX `sh`
- SQLite CLI／SQL
- `sed`、`awk`、`sort`、`diff`などPOSIX tools
- CS-MD documents

Forbidden in this batch:

- Rust／Cargo
- Python、Perl、Ruby、Node
- network service、gRPC、REST、GraphQL
- ORM、generic backend framework
- threads

二writerはthreadsでなく独立OS processesで実行する。

## Repository Kernel skeleton under test

```text
Immutable objects
    Bare / Occurrence / Retraction payloads
        ↓ membership
Complete Roots ── optional provenance/dependency edges
        ↓ conditional publication
Current(scope, root)

Retention roots
    Current + explicit Pins
        ↓ mark
Reachable Roots and Objects
        ↓ explicit GC only
Physical deletion + append-only GC audit
```

SQLite schemaはreference realizationであってsemantic specificationではない。しかし次の骨格はprototypeの中心であり、別backendも保持すべきcandidate contractである。

- immutable object identityとexact representation
- complete Root inventory
- opaque Root handle
- conditional Current publication
- typed resolution result
- explicit retention roots
- forgetとphysical GCの分離
- backupによるGC前情報の独立保全

## TDD discipline

t-wada式TDDとして各test itemを一件ずつ進める。

1. test listから一件選ぶ。
2. testとexpectedを追加する。
3. 意図した理由で失敗するREDを実行し、actual、status、failure reasonをTDD ledgerと当該worklogへappendする。
4. RED stateをcommitする。
5. 最小実装でGREENにし、actualとstatusをappendしてcommitする。
6. duplication／naming／boundaryを必要最小限refactorし、全回帰greenを記録して別commitする。refactor不要なら「なし」と記録する。
7. commit IDは次のappend-only ledger commitで記録する。

REDを後から履歴へ捏造しない。test、failure、implementation、correctionをsquashしない。

## Evidence preservation

- すべてのmaterial observation、failure、correction、judgmentをCS-MDへappendする。
- expectedをactualへ黙って合わせない。
- temporary DB自体はtest artifactだが、生成手順、入力、expected、actual summary、exit statusはrepoへ残す。
- test outputをterminal scrollbackだけに置かない。
- destructive GCはfixture DBに限定し、削除対象のRoot／Object IDsをpersistent audit relationへ先に記録する。
- public repoへは明示的許可なしに出さない。private originへのpushだけをexit対象とする。

## Test list

### E31 — Real file and restart

- RED: repository commandが未実装なので実file初期化／put／Root作成／publish／resolve sequenceが失敗する。
- GREEN: process AがDBを作成しRootをpublishして終了する。process Bが同じfileをopenし、Currentとresolved factsをexpected TSVどおり返す。
- Evidence: DB pathに依存しないlogical output、process boundary、reopen後のCurrent。

### E32 — Transaction failure atomicity

- RED 1: Root insert後・membership完了前のfailpointでincomplete Rootが残る実装を検出する。
- GREEN 1: Root construction transaction全体をrollbackし、Root／membershipとも0 rows。
- RED 2: publication failpointでCurrentだけ、または関連stateだけが進む実装を検出する。
- GREEN 2: complete proposal Rootは保持してよいが、failed publicationでCurrentは旧Rootのまま。
- Boundary: object/root preservationとCurrent atomicityを同一transactionへ強制しない。

### E33 — Two-process competing publish

- RED: unconditional updateなら両processがPublishedを返す、またはlast writerがstale evidenceを失う。
- GREEN: gateから同時に開始した二processのうちexactly oneが`published`、他方が`stale-expected:<actual>`。
- Both proposal Roots and facts remain resolvable。
- No threads、no scheduling order claim、winner identityはexpectedへ固定しない。

### E34 — Physical layout replacement

- RED: resolverがnormalized table namesへ直結し、packed DBをresolveできない。
- GREEN: normalizedとpackedの別SQLite filesが同じRoot handleとlogical factsを返す。
- packed layoutはindirectionとordinalを持つが、canonical byte encoding／compressionを決めない。
- Same conformance scriptを両layoutへ適用する。

### E35 — Retention, forget, backup, and GC

- RED 1: forgetがobjectsを即時削除する実装を検出する。
- GREEN 1: forgetはPinというretention rootだけを外し、GC前は旧Rootをresolveできる。
- RED 2: GCがCurrentまたはPinned Rootを回収する実装を検出する。
- GREEN 2: mark roots=`Current ∪ Pins`、dry-runがunreachable候補を列挙し、applyが同じ集合だけを削除する。
- GREEN 3: GC前backup fileはsource GC後も旧Rootをresolveできる。
- GREEN 4: sourceにはforget event、backup event、GC deletion auditが残る。
- Boundary: retention duration、remote backup lifecycle、infinite history、distributed GCは決めない。

## Expected implementation shape

```text
model/kernel-prototype/
    kernel.sh
    schema-normalized.sql
    schema-packed.sql          # E34で追加

model/tdd/e31-restart/
model/tdd/e32-atomicity/
model/tdd/e33-competing-publish/
model/tdd/e34-layout/
model/tdd/e35-retention/
```

`kernel.sh`はprototype CLIでありpublic APIではない。operation/result semanticsを実行可能にするためだけに存在する。

## Exit gates

- E31–E35全tests green。
- 各RED commitがjj historyから到達可能。
- 各GREEN commitが対応REDのdescendantとして到達可能。
- 全failure／correction／commit IDsがledgerとworklogsにある。
- E1–E30 main、legacy、state、distributed、repository-kernel suitesが回帰green。
- shell syntax clean、semantic `rowid`なし、CS-MD 0 MUST、Git whitespace clean。
- fresh independent reviewとExit Auditがある。
- private origin hashとlocal `main` hashが一致する。

## Initial environment observation — 2026-07-17T03:35:00+09:00

```text
working copy: clean at c54b8de1
Cargo.toml / Rust sources: absent
rustc: 1.96.1 (observed only; forbidden for this batch)
cargo: 1.96.1 (observed only; forbidden for this batch)
sqlite3: 3.46.1
```

Rust availabilityを確認したが、user correctionにより本batchでは使用しない。観測を削除せずtool boundaryで明示的にsupersedeした。

## References

- [Repository Kernel design](../docs/repository-kernel-and-backend-contract.ja.md)
- [E25–E30 Results](RESULTS-E25-E30.md)
- [E25–E30 Exit Audit](EXIT-AUDIT-E25-E30.md)
- [TDD Ledger](TDD-E31-E35.md)
