---
Type: SPEC
Updated: 2026-08-09T00:00:00+09:00
Status: active
Tags: licium, dev-sh, profile, protocol-neutrality
Description: E118–E124 shell、Node、OpenSSL execution profile。
---

# Development Profile

POSIX shellはpinned contextus-dev-sh profileを使用する。actual OIDCは既存Node 22.22.2 project、M2M
fixture verificationはOpenSSL 3.5.5を使用する。このversion pinはexperiment再現用であり、Core crypto
suiteの採用ではない。
