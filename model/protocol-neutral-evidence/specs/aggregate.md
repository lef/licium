---
Type: SPEC
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, verification, protocol-neutrality, e118, e124
Description: E118–E124 aggregate execution contract。
---

# Aggregate Verification

`verify.sh`はactual OIDCとactual Ed25519を含む二fresh runsを実行し、frozen expected relationsと全保持
artifactsをbyte比較する。`verify-all.sh`はprofile、static checks、三shell ShellSpec、mutantsを加える。
`verify-exit.sh`はE111–E117 full gateを加える。runnerはraw protocol artifactsを保持outputへ複製しない。
