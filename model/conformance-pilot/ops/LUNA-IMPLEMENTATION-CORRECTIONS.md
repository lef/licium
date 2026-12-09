# Luna implementation corrections

This retained source-review note records mechanical corrections applied after
the `11113b4`/`0258b84` review. It is not a behavioral result.

- Record validation now fails immediately for missing, empty, superseded, or
  non-final-LF inputs; scalar groups and the seven channel markers are exact
  one-row sets, with duplicate/unknown groups rejected.
- Checker differences retain all differing groups and classify each as
  `MODEL` or `S5_PROFILE`; continuity uses the same final-LF/shape gate.
- Mapping rejects symlinks and compares complete local tree inventories and
  contents; nonempty stderr and changed local state are adapter `INVALID`
  observations, not semantic mismatches.

Expected/model/profile bytes remain unchanged. No behavioral suite or GREEN
run is represented by this note.
