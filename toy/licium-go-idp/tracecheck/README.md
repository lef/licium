# MultiHead trace check

`MultiHead.tla` is an exact copy of `model/prepublic-multihead/MultiHead.tla`;
`source.sha256` pins that source and the trace-spec inputs. `Mode="versions"`
and `BranchCount=2` give fixture branches 1 and 2 and merge 3. Store IDs map
deterministically to model peers (`D` → 1, `E` → 2). Receive rows must take
the original model `New` or `Repeat` action and match its complete recorded
observation. Evaluate rows are explicit read-only steps: they must match the
model observation and leave store state unchanged. OIDC requests, codes,
tokens, users, and claims are outside this model.

From the repository root, run the captured trace and negative controls with a
unique run ID:

```sh
sh toy/licium-go-idp/tracecheck/check-trace.sh \
  toy/licium-go-idp/evidence/trace.jsonl run-001
```

`run.sh` validates one JSON object per physical line, rejects duplicate keys
and unknown fields, converts the schema to TLA+, checks the pinned source/tool
hashes, then runs the pinned TLC/JRE in an isolated one-worker sandbox. The
suite retains the exact TLC stdout, commands, source and input hashes,
exit-status files, malformed-input rejection, two one-row corruptions, and a
separate two-event schedule swap whose old results remain unchanged. The
checked-in `fixtures/synthetic.jsonl` is a converter/model-development fixture,
not evidence from the Go implementation. TLC tools are expected at
`$HOME/.cache/licium-tlc-s3` or the path in `LICIUM_TLC_TOOLS`.

In the [retained intact run](runs/actual-006/intact/tlc.stdout), how do we know
that all 16 rows were consumed? The [configuration](TraceCheck.cfg) checks the
temporal property `TraceCompletes`, not just a range bound on the cursor.
The [model](TraceCheck.tla) starts the cursor at 1 and advances it by exactly
one only when the next recorded operation and its result match; completion is
cursor 17 for this trace. The log reports a completed temporal check on all
17 distinct states and exit [0](runs/actual-006/intact/exit-status).
Weak fairness here prevents the replay driver from waiting forever on a valid
next row. It cannot enable a mismatching row, and it is not an assumption
about delivery or scheduling in the real Go application.

### What if the recorder lost the last operation?

`TraceCompletes` means *end of the supplied trace*, not end of an independently
observed application run. For example, give the model only the first 15 valid
rows of the retained trace. The same first 15 steps still match; cursor 16 is
now terminal because `Len(Trace)` is 15. This follows from the definitions,
not from a separate TLC run on that prefix. A valid prefix is not evidence
that a sixteenth operation never happened.

For this particular run, the [saved-trace reader](../../../publication/pre-publication-verification-requests/response-2-20261205/read-toy-trace.sh)
checks a separately pinned 16-row artifact and its operation structure before
crediting the replay. The [store](../store/store.go) commits SQLite before
encoding its JSONL row; a writer error invalidates the capture and is returned
on later calls using the same recorder. A matching replay does not turn that
file into a crash-atomic audit log.
