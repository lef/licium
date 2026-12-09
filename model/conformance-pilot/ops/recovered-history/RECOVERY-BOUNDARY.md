# Pilot-spec recovery boundary

Updated: 2026-09-13T05:05+09:00

## Exact payload inventory

The 20 files in `raw-session-calls/` were extracted from
`$HOME/.codex/sessions/2026/09/12/rollout-2026-09-12T21-38-52-01a095a0-b6c4-76d3-9973-e2be0c9c3424.jsonl`
with a jq selection requiring `response_item`, `custom_tool_call`, input
prefix `const patch`, and `pilot_spec.sh`. They are ordered by JSONL
appearance/timestamp and preserve the complete input payload. The four failed
tool results are calls 03, 06, 11, and 19; the other sixteen source-matching
calls completed. Call 20 completed but updated recovery documentation rather
than the pilot source.

## Isolated replay

The exact successful payloads 01, 02, 04, 05, 07–10, and 12–18 were decoded
and applied in order with `apply_patch` under `/tmp/luna-replay-1789243450/`.
No repository file was a patch target. The resulting pilot source SHA-256
was `c550ef238948b75ca63542c846fa37a29b15adac71e7cdf0439ec5558ef4773b`,
Git blob SHA-1 `33d3e35961a2d933975206ee9a6330eb7286a7f0`; it matches none of
the known committed pilot blobs. Replay stopped after call 18; failed calls
were not silently treated as edits.

For a known Git starting point, `git archive 4e1dd94` was unpacked into
`/tmp/luna-known-1789243511/tree/`. Its source SHA-256 was
`f88c769842cef7f67d7ec738db8d829194b088239e61a3e2c1642e08c2ccbcae` and its
Git blob SHA-1 was `bbadc1c1e97373cc6d98d0ed26d6c8f17a70c1af`. Applying the
exact call-19 payload there returned status 1 with `Invalid patch: The last
line of the patch must be '*** End Patch'`; the known snapshot remained
byte-identical.

Intermediate replay hashes (file SHA-256 / Git blob SHA-1) are:

```text
01 9788d3213cfce93e6cbf753d52ceac0af0f1aaed7644d51e72573973a0890bb1 / 82228f615014b3428124f974133740881faa3551
02 cc097e8bc7e112c1b954f5ae2841a26fd865b5746c0beac01f2f350946ccb8db / 54ec32e27985d3da94c52339ffe57bc74f020dbd
05 96d557b44a9f77af640ea006162c00be576c8aca92e5ea734e804c1be6e819cd / 62e33fb26d99f535b765734c442a7004fe1c6003
07 ad5b5d862f82bf3b212e637a1edc3c6877eb851151452722f82d1489e2ec5e70 / 323865831306e4c8818c678d8b927d509b6c2086
08 198112568915b56092b3f28a096df91e043c744ba036a09c4f9983837638a67a / d637f25fa08eabe0f85e593b93f788a51969be4b
09 7b90b33fa9733422555778d44051217b775d37e41ca7ca97438ef522a388d202 / 78d7599c99ee107c5d7bbca1ab458a216a7c4b55
10 b0fc9a26953085be428909118408e1bd616541d9584a45759ff6d63e43d7e4a2 / 216eccadc3325273a5a19557062b5c0c682cedc2
12 8277c15e28ad6fab7b7f5856ae397d2b835d218b9b540ce2b76078746431886a / 14e8ac3aa52285dbe266e49c2e325bc18c0fc349
13 9bf2da68d88f60fbe283884adb70d2ca0a191571f40d88b903a21e0638eccef5 / 032914374df0758d3c0012fa52ca64ed8b5dd6b3
14 f073ff792d6de64b17a54288ec76fd5aec353b3f287bdcc19d497bc7d6e24170 / cbc1bda2fc6c59e1c1299cd545ac94c2d754e882
15 aa54bf7167a09b3ecacacd3d542fb7aa706478980c9942c42342a592c7712a9c / ad7840e6e1db1aa132095db3a9495b0ff5aaa0a6
16 5a8662b9ca58e6eff9ccfd252288be80d5fa34624226a8766828beac1835c348 / 752ee85c274e9ea78fc942d1e2987797d3172e84
17/18 c550ef238948b75ca63542c846fa37a29b15adac71e7cdf0439ec5558ef4773b / 33d3e35961a2d933975206ee9a6330eb7286a7f0
```

Known committed source blobs are `ceaa2f7` (`122fd133...`),
`3ee3ec0` (`f77ceb08...`), `fcd76ab` (`9534e9e2...`), `122d5f3`
(`ab2942ea...`), and `4e1dd94` (`bbadc1c1...`). None equals the isolated
replay result.

## Boundary table

| Boundary | Evidence | Result |
|---|---|---|
| 01→02, 04→05, 07→18 | exact payload, successful tool result, isolated apply | verified replay of those payloads from an empty reconstruction tree |
| 03, 06, 11 | exact payload and explicit failed apply result | exact patch available; applicable base/context not established |
| 19 | exact payload, explicit malformed-patch failure, known 4e1dd94 base | exact patch available; failed before source mutation |
| committed snapshots | Git blobs and isolated hashes | known snapshots verified; no byte-equal reconstructed revision |
| any unrecorded edits or alternate session | bounded selected JSONL only | exact record missing; no loss claim follows |

The replay proves a bounded chain of tool-input applications, not complete
recovery of every historical working-tree revision.
