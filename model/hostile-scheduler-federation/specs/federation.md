---
Type: SPEC
Updated: 2026-08-09T00:00+09:00
Status: active
Tags: licium, oidc, federation, evidence
Description: two-OP broker flow and pinned Licium closure comparison contract.
---

# Federation Comparison

OP-B acts as an RP of OP-A and as an OP to RP-C. Both legs use Authorization Code and S256
PKCE. `openid-client` owns OIDC validation. OP-B stores only protocol-neutral evidence and
issues its own subject. The closure experiment synchronizes only Root-pinned public Objects;
credentials and upstream tokens are forbidden from the projection.
