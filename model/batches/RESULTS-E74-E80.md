---
Type: RESULT
Updated: 2026-08-08T00:00+09:00
Status: confirmed
Tags: licium, model, distributed, conflict, convergence, sqlite, flat-file
Description: E74–E80 six-peer実験の39 relations、16 negative controls、収束候補比較と非結論。
---

# E74–E80 Six-Peer Conflict Convergence Results

## Verdict

```text
physical peer states: 6
backends:             SQLite 3 / flat-file 3
accepted relations:   39
negative identities: 16
fresh complete runs:  2 identical
```

有限fixture、fair delivery、quiescence、同じaccepted Object closure／HeadSet／Definition
pinsという条件下で、六つの異種peerはObject inventoryとderived outputsの両方へ収束した。

## Observations

partition中は各pairが二つのHeadsを保持した。duplicate、逆順、ring、遅延、再送後は、
全peerが18 source Objectsと六source Headsを持った。exact replayはidempotentであり、
same ID／different bytesを含むbundleは部分適用されなかった。

Conflictはconcurrency自体ではなく、明示的にpinされたDefinitionに依存した。strict、
unique、compatibleの三Definitionsは同じ六Headsに異なる判定を返し、ambient Definitionは
結果を変更しなかった。

二semantic Conflictsにはそれぞれ六Observation IDsが残った。したがって、少なくとも
このfixtureでは次のidentity rolesをcollapseできない。

```text
semantic Conflict identity
    != Evaluation occurrence / Observation identity
    != persisted Result Object identity
```

六peerが独立にjoin resolutionを作ると、opaque Objectでは六Heads、deterministic-content
identityとsemantic equivalenceではchoice別の二groupsとなった。coordinationだけは一Headを
返したが、coordination requirementを隠せない。全六joinsを観測したfinal resolutionを
配送した後は、一resolution Headと`resolved-left`へ収束した。

final stateでもsource Conflicts二件とintermediate resolution Conflictをhistorical pinsから
再生でき、再起動後のinventoryとderived outputsは同一だった。

## Engineering Finding

incomplete Rootのnegative controlが、`awk | sort`の末尾statusにより一度だけ偽GREENと
なった。validator outputをmaterializeしてstatusを先に検査する訂正後にcontrolは失敗を
正しく検出した。この汎用知見はpinned `contextus-dev-sh`へ還元した。

## Supported Boundary

- 一つの小さなimmutable Object contractをSQLiteとflat-fileで共有できる。
- delivery replayと物理backend差を、有限traceのlogical resultから排除できる。
- Conflictを保存Objectの種類ではなくDefinition-relative derived resultとして評価できる。
- Conflict、Observation、persisted Resultのidentity rolesを分離できる。
- resolutionの競合を失わず、明示的な後続resolutionでcurrent viewを収束できる。
- current convergenceとhistorical replayを同時に保持できる。

## Not Supported

- real network、wire protocol、consensus、leader election、Byzantine tolerance;
- writeが止まらない系またはunbounded topologyのliveness;
- canonical bytes、hash、signature、cryptographic Object identity;
- production durability、security、performance、failure recovery;
- Spanner conformance、Rust API、最終Core schema;
- どのresolution identity／coordination strategyを採用すべきかという決定。

## References

- [Plan](PLAN-E74-E80.md)
- [Acceptance](ACCEPTANCE-E74-E80.md)
- [TDD Ledger](TDD-E74-E80.md)
- [Exit Audit](EXIT-AUDIT-E74-E80.md)
- [Executable aggregate](six-peer-conflict/verify-all.sh)
