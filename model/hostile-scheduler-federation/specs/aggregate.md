---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, scheduler, oidc, verification, aggregate
Description: E88–E101のprofile、static、behavior、evidence、negative、regressionを一commandで検証するcontract。
---

# E88–E101 Aggregate Verification

The aggregate checks the pinned shell profile, three-shell unit contract, exact expected
relations, fresh-run determinism, actual two-OP OIDC flow, intentional mismatches, and the
complete E81–E87 regression. It emits `E88_E101_ALL_VALID` only after every gate succeeds.
