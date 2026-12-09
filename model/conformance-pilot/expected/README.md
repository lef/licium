---
Type: SPEC
Updated: 2026-09-13T01:48:00+09:00
Status: draft
Tags: licium, conformance, expected, independence
Description: Independently authored complete L/E/F observations for the finite pilot projection.
---

# Independent observation expectations

The reusable model/correspondence partitions are
`model/{L,E,F}.tsv`. They instantiate [MODEL](../MODEL.md) using the local
relation vocabulary in [MAPPING](../MAPPING.md). The S5-only envelope and
execution-profile partitions are `s5-profile/{L,E,F}.tsv`; they include
channel-presence markers, hook evidence, the implementation stdout summary
and raw process captures. A future language adapter reuses the model partition
unchanged and replaces the profile partition and concrete mapping.

Astra authored the exact model facts and S5-profile requirements before mapper
implementation or any new test run. No retained actual output was read by the
authoring command. The known fixture atoms and S5 binding literals are shared
inputs, not independently discovered truths. `result.summary` is an S5 stdout
profile fact, not a portable Result relation.

For a case key, the disjoint union of its model and S5-profile files is the
complete expected observation for this adapter. L/E represent healthy
observations. F represents the full **illegal** source-fault observation:
matching F activates the control, not model admissibility. Checking F against
E must report every changed group; checking continuity must fail. Empty raw
stderr has an explicit S5-profile marker and is distinguishable from missing
capture.

Expected updates require semantic review for the model partition, profile
review for the S5 partition, and a new checkpoint; a test runner never copies
actual output here. The presentation order is local deterministic
serialization, not a Core canonical encoding.

The first combined drafts are retained unchanged in
`superseded-combined-draft/`. They are historical only and must not be used by
the mapper, checker or a runtime join.

## References

- [Model](../MODEL.md)
- [Mapping](../MAPPING.md)
- [Plan](../PLAN.md)
