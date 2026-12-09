# B trace-check attempt ledger

This ledger keeps harness/tool-development failures distinct from model
counterexamples. `actual-006` is the final retained TLC suite in the committed
checkpoint. `actual-005` also passed TLC and controls but was superseded because
generated TLA had a blank line at EOF and failed `git diff --check`; it remains
an uncommitted local attempt, not the selected final receipt. `actual-001`–
`actual-004` likewise remain uncommitted local attempts and are not presented
as proof.

| Attempt | TLC / suite status | Classification | Relevant source hash |
|---|---|---|---|
| `actual-001` | TLC exit 150 | Converter emitted a JSON-quoted TLA module; parser failure, not model evidence. | run `4cf6ff9a2fd05bc361e274a8892c6f74a5861bce0311918ef439a9bf1bbc4d1c`; TraceCheck `b501ebd5ab84d027f9c96957dffd51a6d6348f0d5252b4e12b1ceb87ca18d2ed` |
| `actual-002` | TLC exit 150 | Trace module parsed; semantic analysis found missing `Sequences` import for `Len`. | run `02f998ed091f2047427b133c933a20090ce67390ae5bbb7e4cc8b501bfa8e998`; TraceCheck `b501ebd5ab84d027f9c96957dffd51a6d6348f0d5252b4e12b1ceb87ca18d2ed` |
| `actual-003` | Intact TLC exit 0; suite stopped | TLC completed with 18 generated / 17 distinct states. Harness incorrectly required TLC stdout to print the property name `TraceCompletes`; no model failure. | run `02f998ed091f2047427b133c933a20090ce67390ae5bbb7e4cc8b501bfa8e998`; TraceCheck `667ec4020273648b0a6194583ffa7938e5f2545e3259255f0e0ad18b692439b0` |
| `actual-004` | Suite exit 0 | TLC and negative controls passed. The malformed-input diagnostic escaped to launcher stderr with an environment path, so this attempt is not included as a publication receipt. The launcher was changed to capture a relative-input diagnostic. | run `02f998ed091f2047427b133c933a20090ce67390ae5bbb7e4cc8b501bfa8e998`; check `0eeb210c3d2821a261f8e701da4325adc1631346f207534f150345dde8c466e4` |
| `actual-005` | Suite exit 0 | All checks passed, but generated TLA had one blank line at EOF and failed `git diff --check`; retained locally, not used for the checkpoint. | run `4743fc3551a8155112f44748f68c5d0ca98f015d0ef373243aa11596e670908b`; check `c9ff2ab7c162028f713506c7ef132196d811d1047241667f5920e35d4819d805`; TraceCheck `667ec4020273648b0a6194583ffa7938e5f2545e3259255f0e0ad18b692439b0` |
| `actual-006` | Suite exit 0 | Final byte-clean isolated check: intact completes; two distinct one-row result corruptions deadlock; event-multiset-preserving swap with old results deadlocks; extra-field and duplicate-key inputs are rejected before TLC. | run `4743fc3551a8155112f44748f68c5d0ca98f015d0ef373243aa11596e670908b`; check `c9ff2ab7c162028f713506c7ef132196d811d1047241667f5920e35d4819d805`; TraceCheck `667ec4020273648b0a6194583ffa7938e5f2545e3259255f0e0ad18b692439b0` |

Other implementation-debug observations: the first RP attempt failed because
UserInfo lacked `sub`; the next reached UserInfo but omitted the custom ID Token
claim because the client scope filter dropped `openid`; both were fixed and the
final integration test passes. A JSON decoder initially treated the JSONL file
as one document and was replaced by a streaming decoder. These are protocol
adapter/test-harness fixes, not store-model counterexamples. The Go test result
retained in this checkpoint is the final full `go test ./...` pass only.
