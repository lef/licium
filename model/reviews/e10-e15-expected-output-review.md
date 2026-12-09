---
Type: REVIEW
Updated: 2026-07-16T04:20:00+09:00
Status: draft
Tags: licium, model, experiment, review, expected-output, prediction, e10, e11, e12, e13, e14, e15, derive-not-declare
Description: fixture実装前に、PLAN-E10-E15.mdとACCEPTANCE-E10-E15.md（Correction 1–2, Re-review 2 ACCEPT）から独立に導いたE10–E15の完全なfixture-authoring契約。source構造、opaque case ID、全computed relationのcolumn順・ORDER BY・逐語expected TSV、Declared scope annotation、6 negative-control、forbidden sentinel、manifest行数を固定する。
---

# E10–E15 Independent Expected-output Review

## Provenance, Intent, Scope

- Author role: independent prediction author (Staged Workflow step 5), pre-fixture. No fixture, evaluator,
  self-test, TSV, or manifest exists or is authored here.
- **Every expected row below was derived PRE-EXECUTION** from `PLAN-E10-E15.md` and
  `ACCEPTANCE-E10-E15.md` (body + **Correction 1** + **Correction 2**; the acceptance review reached
  **Re-review 2 = ACCEPT**, append-only lock in effect). No value is copied from evaluator output; no SQL
  was run.
- This file is authoritative. It pins the complete authoring contract the implementer must satisfy. Any
  later `expected-*.tsv` diverging from a row here is a circularity signal (reverse-derived from output),
  recorded RED per the recording rule.
- Harness facts used (from existing files): 4-column manifest `label · source · evaluator · expected`;
  **one source + one evaluator per row**; `schema.sql` prepends `CREATE TABLE pairs(id,value)` to every
  evaluation (no new source may `CREATE TABLE pairs`); `diff -u` vs explicit expected; runner exits
  `1` on mismatch, `2` on SQL error, `0` on all-pass; `LC_ALL=C`; E1–E9 = **101**, legacy = 3, 7 existing
  negative-control self-tests.

### Notation

- In every fenced expected block, `|` shown for readability **represents a single TAB** in the real file.
  The **column order** and **ORDER BY key** given are normative; rows are listed already in that order.
- `derive-not-declare` (Acceptance Correction 1 gate): discriminating verdicts are **computed** by the
  evaluator from structural signals; **no source table carries** `complete`/`shared`/`lost`/`unavailable`/
  a multiplicity/an answer status as input. **Case/root/object IDs are opaque** (`case-a`, `root-a`,
  `object-a`…). Legitimate structural inputs — occurrence tags, tombstones, declared closure edges,
  tenant→object mappings, ordered transitions, pin-presence — are allowed.
- **Declared scope annotations** (Acceptance Correction 1, 4th method class) are constant rows,
  **non-evidence**, excluded from this independent-derivation scope; listed separately in §Annotations.

---

## E10 — Deduplicate Bytes, Not Associations

### Source concept (`experiments/e10-dedup-non-collapse/source.sql`) — one source, opaque, no verdict labels

```text
e10_assoc(case_id, id_label, src_label, occ_label, value_bytes, ctx)
  case-a  id-a  src-1  occ-1  shared-bytes  ctx-ref
  case-b  id-b  src-1  occ-1  shared-bytes  ctx-ref
  case-c  id-a  src-1  occ-2  shared-bytes  ctx-ref
  case-d  id-a  src-2  occ-1  shared-bytes  ctx-lit
```

- All four associations carry **byte-identical** `shared-bytes` → one physical content object.
- They differ by exactly one distinction each: id (a/b), occurrence (occ-1/occ-2), source (src-1/src-2),
  and Profile context (ctx-ref/ctx-lit). No `intent` column is stored (A4): intent is **derived** by a
  Profile rule `intent = Ref WHEN ctx='ctx-ref' ELSE Literal`, output tagged `Profile-derived`.
- No answer/verdict column. `case-*` are opaque.

### Relations (all over `source.sql`)

**content-objects** — `evaluate-content-objects.sql` / `expected-content-objects.tsv`
Columns: `content_label`. ORDER BY `content_label`.
Derivation: `SELECT DISTINCT value_bytes` → one distinct byte string.
```text
content_label
shared-bytes
```

**semantic-associations** `[SC]` — `evaluate-semantic-associations.sql` / `expected-semantic-associations.tsv`
Columns: `id_label | value_ref | layer`. ORDER BY `id_label, value_ref`.
Derivation: `SELECT DISTINCT id_label, value_bytes, 'SC'` → (id-a,shared) once, (id-b,shared) once.
```text
id-a|shared-bytes|SC
id-b|shared-bytes|SC
```

**conditional-metadata** `[RC-conditional]` — `evaluate-conditional-metadata.sql` / `expected-conditional-metadata.tsv`
Columns: `id_label | src_label | occ_label | layer`. ORDER BY `id_label, src_label, occ_label`.
Derivation: distinct (id,src,occ) triples.
```text
id-a|src-1|occ-1|RC-conditional
id-a|src-1|occ-2|RC-conditional
id-a|src-2|occ-1|RC-conditional
id-b|src-1|occ-1|RC-conditional
```

**profile-interpretation** `[Profile-derived]` — `evaluate-profile-interpretation.sql` / `expected-profile-interpretation.tsv`
Columns: `case_id | intent | layer`. ORDER BY `case_id`.
Derivation (rule over ctx): ctx-ref→Ref, ctx-lit→Literal.
```text
case-a|Ref|Profile-derived
case-b|Ref|Profile-derived
case-c|Ref|Profile-derived
case-d|Literal|Profile-derived
```

**collapse-loss** (Correction 1 schema) — `evaluate-collapse-loss.sql` / `expected-collapse-loss.tsv`
Columns: `distinction_kind | content_label | input_count | content_only_count`. ORDER BY `distinction_kind`.
Derivation, step-by-step (all rows share `shared-bytes`; content-key-only collapses everything → `content_only_count = 1`):
- `id`: distinct id_label = {id-a, id-b} → 2.
- `intent`: distinct derived intent = {Ref, Literal} → 2.
- `occurrence`: distinct occ_label = {occ-1, occ-2} → 2.
- `source`: distinct src_label = {src-1, src-2} → 2.
LC_ALL=C order: `id` < `intent` < `occurrence` < `source`.
```text
id|shared-bytes|2|1
intent|shared-bytes|2|1
occurrence|shared-bytes|2|1
source|shared-bytes|2|1
```
Non-empty by construction; every row `input_count(2) > content_only_count(1)` = the loss. Derived from
grouping, not stored. **(G2 satisfied.)**

Manifest rows E10: **5**.

---

## E11 — Pinned Snapshot Survives History GC

### Source A (`.../source-roots.sql`) — root-completeness comparison in one source (A3)

```text
e11_reach_assoc(root_label, assoc_label, is_ref)
  root-a  a1  0
  root-a  a2  1
  root-b  a1  0
  root-b  a2  1
e11_object_of(assoc_label, object_kind, object_label)
  a1  content  content-a1
  a2  content  content-a2
  a2  bundle   bundle-a2
e11_declared_object(root_label, object_label)
  root-a  content-a1
  root-a  content-a2
  root-a  bundle-a2
  root-b  content-a1
  root-b  content-a2      -- root-b OMITS bundle-a2 (the Profile bundle for Ref a2)
```

- `root-a`/`root-b` are opaque; completeness is **not** stored. Required objects are **derived**: each
  assoc needs its content object; each `is_ref=1` assoc **also** needs its bundle object (A7 + Correction 1
  E11 source distinctions: an omitted Profile bundle makes a root under-specified).

**root-completeness** — `evaluate-root-completeness.sql` / `expected-root-completeness.tsv`
Columns: `root_label | complete | missing_kind`. ORDER BY `root_label`.
Derivation: `required(root) = {content of each assoc} ∪ {bundle of each Ref assoc}`; `complete = required ⊆ declared`.
- root-a: required {content-a1, content-a2, bundle-a2} ⊆ declared same → complete=true, missing=none.
- root-b: required same; declared lacks bundle-a2 → complete=false, missing_kind=bundle.
```text
root-a|true|none
root-b|false|bundle
```
Under-specified arm is this **Comparison**, distinct from the broken-pruner NC. **(G3 satisfied.)**

### Source B (`.../source-pruned.sql`) — pinned closure retained, operations + unpinned pruned

```text
e11_object(object_label, kind)            -- retained pin closure
  content-a1  content
  content-a2  content
  bundle-a2   bundle
e11_assoc_state(object_label, id, value)  -- state reachable from pinned root
  content-a1  x  y1
  content-a2  x  y2
e11_prov(prov_kind, locus)                -- provenance storage locus
  assoc-source     association
  operation-actor  operation
  operation-time   operation
e11_ops(op_id)                            -- 0 rows (operations pruned)
e11_requested_history(item_kind, item_label)
  transition     transition-order
  unpinned-root  r2
e11_byte_pin(case_label, exact_object_pinned, encoding_pinned)
  byte-pinned    yes  yes
  byte-unpinned  no   yes
```

**retained-objects** — `evaluate-retained-objects.sql` / `expected-retained-objects.tsv`
Columns: `object_label | kind`. ORDER BY `object_label`.
```text
bundle-a2|bundle
content-a1|content
content-a2|content
```

**checkpoint-state** — `evaluate-checkpoint-state.sql` / `expected-checkpoint-state.tsv`
Columns: `id | value`. ORDER BY `id, value`. Derivation: pairs of reachable content objects.
```text
x|y1
x|y2
```

**lost-history** — `evaluate-lost-history.sql` / `expected-lost-history.tsv`
Columns: `item_kind | item_label | status`. ORDER BY `item_kind, item_label`.
Derivation: requested item not present in any retained root/operation ⇒ `unavailable` (operations = 0; r2 pruned).
```text
transition|transition-order|unavailable
unpinned-root|r2|unavailable
```

**provenance-boundary** (Correction 1 schema) — `evaluate-provenance-boundary.sql` / `expected-provenance-boundary.tsv`
Columns: `provenance_kind | status`. ORDER BY `provenance_kind`.
Derivation: locus=association ⇒ retained; locus=operation ⇒ lost (operations pruned).
```text
assoc-source|retained
operation-actor|lost
operation-time|lost
```

**reproducibility-boundary** (Correction 1 schema; byte derived per **Correction 2 R2**) —
`evaluate-reproducibility-boundary.sql` / `expected-reproducibility-boundary.tsv`
Columns: `reproducibility_kind | status | condition`. ORDER BY `reproducibility_kind, status`.
Derivation:
- `semantic`: pinned closure reachable ⇒ available.
- `history`: operations = 0 ⇒ unavailable.
- `byte` (two cases from `e11_byte_pin`): available **iff** exact_object_pinned=yes AND encoding_pinned=yes.
  byte-pinned ⇒ available; byte-unpinned ⇒ unavailable.
LC_ALL=C order: `byte` < `history` < `semantic`; byte rows by status `available` < `unavailable`.
```text
byte|available|exact-object-and-encoding-pinned
byte|unavailable|exact-object-or-encoding-not-pinned
history|unavailable|operations-pruned
semantic|available|pinned-closure-reachable
```

Manifest rows E11: **6** (1 over source-roots, 5 over source-pruned).

---

## E12 — Occurrence-tagged State Merge Without Retained History

### Source (`.../source.sql`) — distinct-tag, same-tag, observed-remove in one source (A3); operations empty

```text
e12_state(case_label, id, value, occ_tag, tag_status)   -- tombstone is legitimate [RC] state
  case-a  x  y  occ-a  active
  case-a  x  y  occ-b  active
  case-b  x  y  occ-s  active     -- both branches minted the SAME tag (intentional reuse)
  case-b  x  y  occ-s  active
  case-c  x  y  occ-a  active
  case-c  x  y  occ-b  tombstoned -- observed-remove
e12_ops(op_id)                     -- 0 rows
```

- Tags/tombstones are state inputs (allowed). The **verdicts** (multiplicity, active/inactive) are derived.

**merged-occurrences** — `evaluate-merged-occurrences.sql` / `expected-merged-occurrences.tsv`
Columns: `case_label | occ_tag`. ORDER BY `case_label, occ_tag`. Derivation: DISTINCT active tags per merged (id,value).
```text
case-a|occ-a
case-a|occ-b
case-b|occ-s
case-c|occ-a
```

**merged-multiplicity** — `evaluate-merged-multiplicity.sql` / `expected-merged-multiplicity.tsv`
Columns: `case_label | multiplicity`. ORDER BY `case_label`. Derivation: `COUNT(DISTINCT active tag)`.
- case-a: {occ-a,occ-b} → 2. case-b: {occ-s} → 1. case-c: active {occ-a} (occ-b tombstoned) → 1.
```text
case-a|2
case-b|1
case-c|1
```

**history-absence** — `evaluate-history-absence.sql` / `expected-history-absence.tsv`
Columns: `metric | value`. ORDER BY `metric`. Derivation: `COUNT(*) FROM e12_ops`.
```text
retained-operations|0
```

**targeted-remove** — `evaluate-targeted-remove.sql` / `expected-targeted-remove.tsv`
Columns: `case_label | occ_tag | state`. ORDER BY `case_label, occ_tag`.
Derivation (case-c): tag_status active→active, tombstoned→inactive.
```text
case-c|occ-a|active
case-c|occ-b|inactive
```

Manifest rows E12: **6** (4 computed above + 2 annotations in §Annotations).

---

## E13 — Dedup Domain and Tenant Boundary

### Source (`.../source.sql`) — global/scoped by domain_kind; **secret bytes present, never output**

```text
e13_store(domain_kind, tenant_label, secret_bytes, object_label)
  global  tenant-a  SECRET-XYZ  object-global
  global  tenant-b  SECRET-XYZ  object-global
  scoped  tenant-a  SECRET-XYZ  object-a
  scoped  tenant-b  SECRET-XYZ  object-b
```

- `SECRET-XYZ` is the opaque secret; **no relation selects `secret_bytes`**. Verdict `shared`/`not-shared`
  is derived from `COUNT(DISTINCT object_label)` across tenants per domain, not stored.

**global-domain-mapping** — `evaluate-global-domain-mapping.sql` / `expected-global-domain-mapping.tsv`
Columns: `tenant_label | object_label`. ORDER BY `tenant_label`. Filter `domain_kind='global'`.
```text
tenant-a|object-global
tenant-b|object-global
```

**tenant-domain-mapping** — `evaluate-tenant-domain-mapping.sql` / `expected-tenant-domain-mapping.tsv`
Columns: `tenant_label | object_label`. ORDER BY `tenant_label`. Filter `domain_kind='scoped'`.
```text
tenant-a|object-a
tenant-b|object-b
```

**shared-object-observation** — `evaluate-shared-object-observation.sql` / `expected-shared-object-observation.tsv`
Columns: `domain_kind | observation`. ORDER BY `domain_kind`.
Derivation: per domain `COUNT(DISTINCT object_label)`: 1 ⇒ shared, >1 ⇒ not-shared.
- global: {object-global} → 1 → shared. scoped: {object-a,object-b} → 2 → not-shared.
```text
global|shared
scoped|not-shared
```
No secret bytes in any row. **(G5/G8 satisfied.)**

Manifest rows E13: **4** (3 computed + 1 annotation).

---

## E14 — Stable Logical Reference Across Storage Rotation

### Source (`.../source.sql`) — pre/post rotation, logical map, prune-as-presence

```text
e14_rotation(logical_label, storage_label, version)
  logical-a  storage-v1  v1
  logical-a  storage-v2  v2
e14_present(storage_label, present)     -- old object pruned
  storage-v1  absent
  storage-v2  present
e14_logical_map(logical_label, current_storage_label)
  logical-a  storage-v2
e14_pin(storage_label, pinned)
  storage-v1  no
  storage-v2  yes
```

- Stable `logical-a` is **assumed by construction** (E14 assumption; not shown constructible).

**rotation-mapping** — `evaluate-rotation-mapping.sql` / `expected-rotation-mapping.tsv`
Columns: `logical_label | storage_label | version`. ORDER BY `version`.
```text
logical-a|storage-v1|v1
logical-a|storage-v2|v2
```

**storage-only-replay** — `evaluate-storage-only-replay.sql` / `expected-storage-only-replay.tsv`
Columns: `reference | status`. ORDER BY `reference`. Derivation: storage-only ref = storage-v1; present=absent ⇒ unavailable.
```text
storage-v1|unavailable
```

**logical-reference-replay** — `evaluate-logical-reference-replay.sql` / `expected-logical-reference-replay.tsv`
Columns: `logical_label | status`. ORDER BY `logical_label`. Derivation: logical-a→current storage-v2, present ⇒ available.
```text
logical-a|available
```

**byte-replay-boundary** — `evaluate-byte-replay-boundary.sql` / `expected-byte-replay-boundary.tsv`
Columns: `target | status | condition`. ORDER BY `target`. Derivation: v1 exact bytes need storage-v1 pinned; pin=no ⇒ unavailable.
```text
v1-exact-bytes|unavailable|old-object-not-pinned
```

Manifest rows E14: **5** (4 computed + 1 annotation).

---

## E15 — Unpinned Intermediate Requires Retained History (Correction 2 exact)

**Correction 2 transitions (used verbatim; `x:d` is the discriminating transient):**
```text
r0:{}  t1 add x:a→r1{x:a}  t2 add x:b→r2{x:a,x:b}(pinned)
t3 add x:d→r3{x:a,x:b,x:d}(requested,unpinned)  t4 remove x:d→r4{x:a,x:b}(pinned)  t5 add x:c→r5{x:a,x:b,x:c}(pinned)
pinned roots: r0,r2,r4,r5 ; requested: r3 ; hand-derived r3 = {x:a, x:b, x:d}
```
`x:d ∈ r3` but `x:d ∉ r0,r2,r4,r5`; no set-composition of pinned roots yields r3 (verified in Re-review 2).
**root-only and checkpoint-labels-only sources contain NO `x:d`** (bytes, association, or label).

### Source 1 `.../source-root-only.sql` — pinned root states only (no `x:d`, no transitions)

```text
e15_pinned_state(root_label, id, value)
  r2  x  a
  r2  x  b
  r4  x  a
  r4  x  b
  r5  x  a
  r5  x  b
  r5  x  c
e15_request(requested_root)
  r3
```

**root-only-historical** — `evaluate-root-only-historical.sql` / `expected-root-only-historical.tsv`
Columns: `requested_root | status | reason`. ORDER BY `requested_root`.
Derivation: r3 ∉ pinned root set AND no transition table present ⇒ unavailable; reason = no history retained.
```text
r3|unavailable|unpinned-state-and-history-not-retained
```

### Source 2 `.../source-labels-only.sql` — pinned checkpoint labels+states, still no transitions, no `x:d`

```text
e15_checkpoint_label(root_label, id, value)   -- same states as pinned roots; NO transition rows
  r2  x  a
  r2  x  b
  r4  x  a
  r4  x  b
  r5  x  a
  r5  x  b
  r5  x  c
e15_request(requested_root)
  r3
```

**checkpoint-labels-only** — `evaluate-checkpoint-labels-only.sql` / `expected-checkpoint-labels-only.tsv`
Columns: `requested_root | status | reason`. ORDER BY `requested_root`.
Derivation: r3 not among checkpoint labels; **transition-order table absent** ⇒ cannot interpolate ⇒ unavailable
(robust because `x:d ∉` any pinned state; not evaluator-fiat, per R1/Correction 2).
```text
r3|unavailable|transition-order-not-retained
```

### Source 3 `.../source-history.sql` — ordered transitions (holds `x:d` via t3/t4)

```text
e15_transition(seq, op, id, value)
  1  add     x  a
  2  add     x  b
  3  add     x  d
  4  remove  x  d
  5  add     x  c
e15_request(requested_seq)
  3
```

**history-replayed-state** — `evaluate-history-replayed-state.sql` / `expected-history-replayed-state.tsv`
Columns: `id | value`. ORDER BY `id, value`.
**Hand-fold t1..t3 (independent of any evaluator):**
- start `{}` → seq1 `add x:a` → `{x:a}` → seq2 `add x:b` → `{x:a, x:b}` → seq3 `add x:d` → `{x:a, x:b, x:d}`.
- r3 = fold of transitions with `seq ≤ 3` = `{x:a, x:b, x:d}`.
```text
x|a
x|b
x|d
```

Manifest rows E15: **5** (3 computed over 3 sources + 2 annotations).

---

## Declared Scope Annotations (NON-EVIDENCE — excluded from independent-derivation scope)

Per Acceptance Correction 1 (4th method class): constant rows; **not** Demonstration/Comparison/GREEN
evidence; the Exit Audit must not cite them as observations. Listed here only to pin their exact rows so
the fixture is complete. Each is one manifest row.

**E12 tag-precondition** (schema `annotation_kind | value`, ORDER BY `annotation_kind`) — `expected-tag-precondition.tsv`
```text
collision-free-minting|assumed-not-tested
same-tag-ambiguity|undetectable
```
**E12 tombstone-boundary** — `expected-tombstone-boundary.tsv`
```text
tombstone-gc|not-tested
tombstone-retained|required-by-this-fixture
```
**E13 claim-boundary** (schema `claim_kind | value`, ORDER BY `claim_kind`) — `expected-claim-boundary.tsv`
```text
confidentiality|not-tested
oracle|not-tested
security-exploit|not-tested
```
**E14 constructibility-boundary** (schema `claim_kind | value`) — `expected-constructibility-boundary.tsv`
```text
stable-logical-identity|assumed-not-proven
```
**E15 retained-inputs** (reclassified to annotation per A3; schema `annotation_kind | value`, ORDER BY `annotation_kind`) — `expected-retained-inputs.tsv`
```text
checkpoint-labels-only|pinned-root-labels-and-states-no-transitions
ordered-history|ordered-transitions-t1-t5
root-only|current-and-pinned-roots-only
```
**E15 retention-boundary** — `expected-retention-boundary.tsv`
```text
h3|qualitatively-forces-history
retention-cost|not-minimal
```

E12/E13/E14 annotations run over the same E-source; E15 annotations run over a minimal
`.../source-annotation.sql` (a comment-only source; `pairs` is prepended by `schema.sql`).

---

## Negative Controls — six mismatch mechanisms and exact markers

Each is a **separate self-test dir** (not in the main manifest count). Outer self-test green **iff** inner
`run-experiments.sh` exits **`1`** AND stdout/stderr contains the exact marker line
`not ok <marker> (output mismatch)`. Inner status `2` (SQL error) or any other diff does **not** qualify.

| E | self-test | broken evaluator mechanism | corrupted relation vs expected | marker |
|---|---|---|---|---|
| E10 | `self-test-e10-dedup-non-collapse.sh` | `GROUP BY value_bytes` only for associations | 1 row (loses `id-b`) vs `semantic-associations` 2 rows | `e10-negative-association-collapse` |
| E11 | `self-test-e11-pinned-snapshot-gc.sh` | pruner deletes reachable `content-a2` | `checkpoint-state` missing `x|y2` (or `retained-objects` short) | `e11-negative-prune-pinned-object` |
| E12 | `self-test-e12-occurrence-state-merge.sh` | merge by `(id,value)` only, drop occ tags | `merged-multiplicity` case-a = 1 vs 2 | `e12-negative-content-key-merge` |
| E13 | `self-test-e13-dedup-domain.sh` | scoped arm returns one shared object across tenants | `shared-object-observation` scoped = shared vs not-shared (no secret emitted) | `e13-negative-cross-tenant-dedup` |
| E14 | `self-test-e14-storage-identity-rotation.sh` | bind `logical-a` to `storage-v1` (storage-id as logical-id) | `logical-reference-replay` = unavailable vs available | `e14-negative-storage-id-as-logical-id` |
| E15 | `self-test-e15-unpinned-history.sh` | return current `r5` / nearest `r4` for `r3` | `root-only-historical` emits a state vs `r3\|unavailable\|…` | `e15-negative-current-for-unpinned` |

Each control fixture also obeys Selection Exclusion (no secret/sentinel bytes emitted).

---

## Forbidden sentinel strings (must be absent from EVERY expected TSV, main and NC)

A literal scan (Acceptance Selection Exclusion Gate) must confirm neither string appears in any of the 31
main expected TSVs nor any negative-control expected TSV:

- `SECRET-XYZ`  (the E13 opaque secret bytes)
- `sentinel:unselected`

Confirmed against every expected block above: **neither string occurs** (E13 emits only `object-global`,
`object-a`, `object-b`, `tenant-a`, `tenant-b`, `global`, `scoped`, `shared`, `not-shared`).

---

## Manifest row count (Global Gate 1)

| E | computed | annotation | rows |
|---|---|---|---|
| E10 | 5 | 0 | 5 |
| E11 | 6 | 0 | 6 |
| E12 | 4 | 2 | 6 |
| E13 | 3 | 1 | 4 |
| E14 | 4 | 1 | 5 |
| E15 | 3 | 2 | 5 |
| **new** | **25** | **6** | **31** |

**Old 101 (E1–E9) + 31 (E10–E15) = 132 total** main manifest evaluations. E1–E9 subset stays **101**
(independent `awk` recount); legacy `verify.sh` = 3; existing 7 + new 6 self-tests = 13 negative controls,
none counted in the 132.

---

## Circularity and internal-consistency audit

- **derive-not-declare (A1):** every discriminating verdict is computed — `collapse-loss` from grouping vs
  distinction counts; `root-completeness` from required(Ref-structure) ∖ declared; `merged-multiplicity`/
  `targeted-remove` from tag+tombstone sets; `shared-object-observation` from `COUNT(DISTINCT object)`;
  `storage-only`/`logical-reference`/`byte-replay` from presence/mapping/pin; E15 availability from
  pinned-root/transition presence. **No source stores** complete/shared/lost/unavailable/count/status.
  Case/root/object IDs are opaque. **One residual watch-point**, resolved: E11 `required` is not stored as
  "root-b is missing X"; it is derived from `is_ref` (a Ref needs its bundle) so completeness cannot be
  read back from a label.
- **Annotations (A2):** the six annotation relations are constants, labeled NON-EVIDENCE, and excluded
  above from the derivation scope; `reproducibility-boundary` byte row is **computed** (Correction 2 R2),
  not annotation.
- **Cross-dataset (A3):** E10/E11-roots/E12/E13/E14 comparisons live in one source each; E15 uses three
  computed sources + an annotation source; `retained-inputs` is an annotation, not a computed cross-source
  relation.
- **E15 discrimination (R1/Correction 2):** `x:d` is present in no pinned root and absent from the
  root-only and labels-only sources; only `source-history` holds t3/t4, so r3 is derivable **only** from
  ordered transitions — the arm is information-theoretic, not evaluator-fiat.
- **Harness feasibility:** every relation is one-source/one-evaluator with an explicit ORDER BY; no source
  redefines `pairs`; markers match `not ok <label> (output mismatch)`; status-1-**and**-marker excludes SQL
  status 2.
- **Selection Exclusion:** forbidden strings verified absent from all expected outputs.
- **Counts:** 101 preserved; 31 new; 132 total; internally consistent with the Acceptance Required-relations
  lists (5/6/6/4/5/5).

No circular expected row, no ambiguous cross-dataset relation, no impossible single-source computation, and
no secret/verdict leak was found in the pinned contract.

## Verdict

**AUTHORING CONTRACT ACCEPTED.** The source structures, opaque case IDs, per-relation column order / ORDER
BY / exact expected rows, Declared scope annotations, six negative-control mechanisms and markers, forbidden
sentinels, and the 101 + 31 = 132 count are pinned pre-execution and are internally consistent with
PLAN-E10-E15, ACCEPTANCE-E10-E15 (Corrections 1–2), and the accepted acceptance review. Fixture authoring
may proceed to implement exactly these relations; any evaluator output diverging from a row above must be
recorded RED, not silently reconciled.

## References

- [ACCEPTANCE-E10-E15.md](../ACCEPTANCE-E10-E15.md) — body + Correction 1 (derive-not-declare, annotations, schemas) + Correction 2 (E15 transient, byte row)
- [E10–E15 Acceptance Contract Review](e10-e15-acceptance-review.md) — Re-review 2 = ACCEPT (lock in effect)
- [E10–E15 Plan Review](e10-e15-plan-review.md) — Required Acceptance Gates
- [PLAN-E10-E15.md](../PLAN-E10-E15.md)
- [E6–E9 Expected-output Review](e6-e9-expected-output-review.md) — anti-circularity precedent

---

## Correction 1 — 2026-07-16T04:26:00+09:00 — E10 content-objects accidental header removed

A pre-fixture mechanical audit found that the **E10 `content-objects`** expected block above listed a
first line `content_label` followed by `shared-bytes`. That first line is a **column header**, not a data
row, and is an **accidental error**: the runner invokes `sqlite3 -noheader -tabs`, so
`SELECT DISTINCT value_bytes … ORDER BY value_bytes` emits data rows only — no header line. Every other
expected block in this review already follows that convention (column names live in the prose `Columns:`
line, outside the fence; only data rows appear inside). The original block is retained above per the
recording rule; this Correction supersedes it.

**Normative `expected-content-objects.tsv` is exactly one row:**

```text
shared-bytes
```

Columns: `content_label` (single field). ORDER BY `content_label`. No header line.

Scope of the fix, verified by re-scan of every fenced expected block in this file:

- Only `content-objects` carried the stray header; **no other main or negative-control expected block is
  affected** (E10 semantic-associations / conditional-metadata / profile-interpretation / collapse-loss and
  all E11–E15 blocks contain data rows only).
- The derivation is unchanged: distinct `value_bytes` over the E10 source = the single content object
  `shared-bytes` (the dedup GREEN — one physical object under many associations).
- `shared-bytes` remains permitted output (it is not a forbidden sentinel; the forbidden strings
  `SECRET-XYZ` and `sentinel:unselected` are still absent from every expected TSV).

**Manifest/count audit — unchanged.** The count tallies manifest rows (one per relation), not TSV lines.
`content-objects` is still one E10 relation. E10 = 5 rows; new total = 31; **old 101 + 31 = 132**;
E1–E9 subset still 101; 13 negative controls still excluded. No count changes.

The `AUTHORING CONTRACT ACCEPTED` verdict stands: this Correction removes a transcription artifact in one
expected block and introduces no new relation, source, or contract change.
