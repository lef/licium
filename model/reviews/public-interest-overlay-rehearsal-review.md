---
Type: REVIEW
Updated: 2026-07-26T16:50:00+09:00
Status: confirmed
Tags: licium, public, promotion, overlay, rehearsal, review
Description: public baselineとpublic-interest v1 overlayのread-only独立review。
---

# Public-Interest Overlay Rehearsal Review

## Scope

The reviewer inspected the current public baseline and private candidate
read-only. It did not edit, commit, or push either repository.

## Reproduced Evidence

- public `main == origin/main` at
  `f4dd8b9307dd382ab287f365c12a78299104230b`;
- 69 additions and 3 replacements;
- `LICENSE` collision is byte-identical;
- two unlisted public documents are retained;
- zero deletions and zero mode changes;
- all relative Markdown links resolve in the 75-file union;
- E67–E72 passes with 6 experiments, 30 relations, and 25 negative
  identities;
- all 33 shell files retain mode `100755`.

## Finding 1 — Historical Documents

Severity: blocker before public promotion.

`docs/licium-minimal-data-model.md` retains an older purge／GC model and calls
Identity generation and property-tested merge behavior `Implemented`.
`docs/identity-generation-hypothesis.md` retains an older Rust-spike and
reachability／GC experiment order.

The replacement README and DESIGN define a newer GC-free current boundary,
limit implementation evidence to the disposable SQLite slice, and do not link
the retained documents as current authority. However, the retained documents
themselves have no visible historical or superseded marker. The private
promotion warning is invisible to public readers.

Recommended gate: add both files to the authorized overlay with a visible
historical／superseded banner and current-document links, or explicitly
authorize archive／deletion. Silent retention is not a coherent public
documentation set.

## Finding 2 — `mktemp`

Severity: minor before final diff.

The candidate reproduction guide describes `mktemp` as an ordinary POSIX
utility. It is common but not POSIX-specified. Reword the requirement as a
POSIX shell, common Unix utilities including `mktemp`, and `sqlite3`.

## Verdict

The mechanical overlay is reproducible and executable. Publication remains
blocked only on the historical-document disposition and the minor dependency
wording correction, followed by regeneration of the exact final diff.

## Adjudication

Recorded: 2026-07-26T16:55:00+09:00

- Finding 1: accepted and remains unresolved. Public promotion stays blocked.
- Finding 2: accepted and corrected in the private candidate. Isolated
  verification and two-run overlay determinism passed after the correction.

The corrected evidence identifiers are recorded in the
[Overlay Rehearsal](../../publication/public-interest-v1/REHEARSAL.md).
