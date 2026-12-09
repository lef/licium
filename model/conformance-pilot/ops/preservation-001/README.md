---
Type: CHECK
Updated: 2026-09-13T03:20:00+09:00
Status: recorded
Description: Read-only manifest and construction-spec binding check for construction-red-001.
---

No behavioral test was run. Exact command output is in `stdout.txt`; stderr
was empty and `exit-status.tsv` records the checks.

The retained before/after manifests compare equal. Their construction-spec
entry (`54c9714f…437109`) matches the spec blob at `893a358…f6229`, not the
corrected blob at `9fd688d…24ebd`. The current working-tree construction spec
matches the separately supplied `41fbb3a…f56f` blob. The manifests therefore
bind the same pre-correction spec on both sides; they do not bind the later
corrected spec, and no execution order is reconstructed from that fact.
