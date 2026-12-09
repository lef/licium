---
Type: NOTE
Updated: 2026-09-13T01:39:07+09:00
Status: superseded
Tags: licium, conformance, expected, history
Description: Initial combined L/E/F drafts retained after model and S5-profile expectations were physically separated.
---

# Superseded combined expectation draft

These three files preserve the first combined L/E/F expectations exactly.
They predate physical separation of model/correspondence expectations from
S5-only profile expectations. They are history only and must not be passed to
the mapper, checker or any runtime join.

Current expectations are `../model/{L,E,F}.tsv` and
`../s5-profile/{L,E,F}.tsv`; their disjoint union is the complete expected
record for this adapter.
