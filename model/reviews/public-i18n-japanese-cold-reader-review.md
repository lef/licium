---
Type: REVIEW
Updated: 2026-07-26T18:35:00+09:00
Status: confirmed
Tags: licium, public, japanese, cold-reader, authority, review
Description: generated 80-file candidateを日本語linkだけで読んだcold-reader reject記録。
---

# Public i18n Japanese-Only Cold-Reader Review

## Isolation

The reviewer started from the Japanese section of generated `README.md` and
followed only Japanese public links under:

```text
/tmp/licium-public-i18n-cold-reader.y3paHd/tree
```

It edited no file and read no private repository、Git history、Plan、
Acceptance、or prior review.

## Verdict

```text
PUBLIC_I18N_REJECTED
```

## Blocker — Return from Historical Documents

The two superseded historical documents clearly identify themselves as
historical Japanese records:

- `docs/identity-generation-hypothesis.md`;
- `docs/licium-minimal-data-model.md`.

However、their banners link current authority only through English paths:

- `DESIGN.md`;
- `MODEL.md`;
- `EVIDENCE.md`.

A Japanese reader entering a historical document directly cannot return to
current authority without switching to English. Add Japanese authority links
to both banners while retaining the English links and historical bodies.

## Minor — E64 Inclusion Boundary

`DESIGN.ja.md` cites a finite E64 fixture in one evidence-level cell, while the
included executable package is E67–E72. The package boundary can be
reconstructed elsewhere, but the current table should explicitly say that E64
is not included in the executable slice. The English table should receive the
same clarification.

## Correctly Reconstructed

The reader correctly reconstructed:

- Licium as a design／model-validation project over values and relations;
- what exists and what does not;
- Japanese current authority;
- E67–E72 conclusions and non-conclusions;
- Pair physical and Tuple-like semantic boundaries;
- Repository／Evaluation separation;
- superseded status of the two historical documents;
- Japanese reproduction requirements and command.

All local links existed, and the aggregate completed with:

```text
6 reference-slice targeted tests and 25 negative identities passed
```

## Adjudication

The blocker and minor clarification are accepted. A new isolated tree and a
fresh Japanese-only rerun are required after correction.

## Rerun

Rerun source:

```text
/tmp/licium-public-i18n-rerun.3amTdy/tree
```

The fresh reader again started from README's Japanese section and followed
only Japanese paths. It could return from both historical documents to all
three Japanese current-authority documents. It also found the E64
non-inclusion boundary explicitly.

The reader reconstructed all seven A8 answers, found every local link, and ran
the aggregate successfully.

Final verdict:

```text
PUBLIC_I18N_ACCEPTED
blocker: none
significant: none
minor: none
```
