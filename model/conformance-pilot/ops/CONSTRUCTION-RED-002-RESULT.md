---
Type: RESULT
Updated: 2026-09-13T02:07:10+09:00
Status: recorded
Tags: licium, conformance, construction-red, evidence
Description: Raw-result handoff for the source-reviewed construction RED 002.
---

# Construction RED 002 result

Astra reviewed the retained raw output and confirmed a valid construction RED.
This is not a Licium semantic finding and does not authorize GREEN.

Evidence directory: `../runs/construction-red-002/`.

| Layer | Observed result |
| --- | --- |
| mapper stub | status 1, `INVALID<TAB>UNIMPLEMENTED` on stderr |
| ShellSpec | 1 example, 1 failure; three assertions report the same mapper cause |
| outer guard/pipeline | exit status 101, `E140_RESOURCE_GUARD_VALID` |
| raw stderr | empty at outer capture; mapper stderr appears in ShellSpec diagnostics |
| source stability | `source-before.sha256` and `source-after.sha256` cmp exit 0 |
| guard metrics | elapsed 5s; load_x100 25; memory 68%; swap 0; owned tasks 0; TMP 4KB; breach 0 |

No S5 evaluator, S5 runner/assertor, live backend, or GREEN execution was
invoked. The prior invalid construction-001 attempt remains separate.
