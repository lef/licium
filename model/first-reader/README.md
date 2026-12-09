# First-time reader reproductions: records

Before publishing, the package in [`../tla/`](../tla/) was handed to a
reader that had not seen the project and was given only the package and an
empty output directory, to see whether the README alone was enough to
reproduce the results. The files are copied unmodified from the
working repository. Links in them that point outside this directory do not
resolve here, and some lines are notes addressed to the LLMs that worked on
the project.

| Path | What it is |
|---|---|
| `first-attempt/FIRST-READER.ja.md`, `first-attempt/first-reader/` | The first candidate. The reader reproduced the TLC results, but the first TLAPS run left one obligation of the agreement proof unproved. Kept because it is what led to the revision. |
| `revision-02/RESULT.ja.md`, `revision-02/first-reader/` | The revised package, which is the one in `../tla/`. On Ubuntu 24.04 ARM64 with the network cut, the four proofs closed in 105 seconds (217, 111, 46 and 43 obligations). |

## What they do not show

- One reader, one machine, one TLAPS build. That build has since been
  replaced upstream and cannot be fetched from the same URL today.
- The reader worked in an environment prepared by the project. This is not
  an independent reproduction by an outside person.
- The later finding that the proofs need `--stretch 4` on a busy machine is
  not part of these records; see the top-level README and
  [`../reproduce-tlaps.sh`](../reproduce-tlaps.sh).
