---
Type: REVIEW
Updated: 2026-07-26T17:15:00+09:00
Status: confirmed
Tags: licium, public, historical, superseded, cold-reader, review
Description: generated 75-file candidateだけを読んだhistorical bannerのfresh cold-reader review。
---

# Historical Banner Cold-Reader Review

## Isolation

The reviewer read exclusively from the generated candidate at:

```text
/tmp/licium-public-overlay-banner.FNE2R3/candidate
```

It did not inspect the private repository, public baseline, Git history, prior
reviews, Plan, Acceptance, or promotion records. It edited no file.

## Questions and Findings

### Current authority

The reader identified the following as current authority:

- `docs/DESIGN.md`;
- `docs/MODEL.md`;
- `docs/EVIDENCE.md`.

The root README consistently directs readers to these documents and to the
reference-slice reproduction guide.

### Historical ambiguity

The reader found that neither `docs/identity-generation-hypothesis.md` nor
`docs/licium-minimal-data-model.md` can reasonably be mistaken for current
design, roadmap, or implementation status when read from the top.

Both have:

- `Status: superseded`;
- an immediate bold banner saying that the document is a historical design
  record and not current design;
- links to all three current-authority documents;
- explicit notice that preserved Rust-spike, experiment-order, GC, or
  implementation-status material is historical.

### Current substance

The reader reconstructed Licium as a discussion-stage design and
model-validation project, not a stable specification, production IdP, or
completed authentication／authorization product.

It identified the disposable POSIX-shell and SQLite E67–E72 reference slice as
the executable substance and correctly found no Rust／Cargo workspace,
production service, real Spanner conformance, or protocol server.

### Links and execution

All local Markdown links in the candidate resolved.

The reader ran:

```text
sh model/run-reference-slice-tests.sh
```

It exited `0` with:

```text
6 reference-slice targeted tests and 25 negative identities passed
```

## Severity

```text
blocker:     none
significant: none
minor:       none
```

## Verdict

```text
BANNER_COLD_READER_ACCEPTED
```
