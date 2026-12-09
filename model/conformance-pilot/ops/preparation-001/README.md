---
Type: EVIDENCE
Updated: 2026-09-13T01:43:28+09:00
Status: recorded
Tags: licium, conformance, preparation, evidence
Description: Static source-binding checks for the six selected S5 final-002 dash records.
---

# Preparation 001

This packet performed no evaluator, mapper, oracle, ShellSpec, guard, or
behavioral execution. It generated `data/evidence.sha256` from the finite
required-file list: S5 source manifest/run metadata, the two source fixtures,
the actual consumed-input dataflow source, six exact `request.tsv` and
`exit-status` files, all MAPPING input/observation files, and every regular
file under each selected `local.before` and
`local.after` tree. Peer database/state files were excluded. The generated
manifest contains 174 file hashes.

The six-case request/status check is recorded in
`cases-request-status.stdout`, with stderr in `cases-request-status.stderr`
and exit status `0` in `cases-request-status.exit`. It checked exact
backend/schedule/mutation values for L/E/F on flatfile and sqlite; all six
recorded exit statuses were `0`.

`evidence-manifest.sha256` records the hash of the generated manifest itself.
These hashes bind retained bytes only; they do not prove semantic meaning,
authenticity, or independence from the S5 implementation. Dictionary and
expected files are intentionally hashed at a later checkpoint.
