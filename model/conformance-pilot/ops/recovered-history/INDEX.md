# Pilot-spec recovered patch text

Provenance: exact `apply_patch` input blocks still present in the active agent
conversation tool-call text. These are not filesystem rollout records, are not
independently timestamped, and do not constitute a reconstructed historical
source file. Tool-call identifiers were not available in the retained context.

- `001-layout-and-snapshots.patch`: persistent parent/pilot layout, backend
  path correction, literal-tab expectations, original control snapshots and
  recursive content diff.
- The later blocks (echo cardinality, primary propagation, echo originals, and
  control row assertions) remain visible in this agent's active conversation
  context but are not duplicated into files because the main agent identified
  the authoritative raw session record covering the same source-edit calls.

Earlier draft blocks, overwritten source versions, and any intermediate edits
not represented below are missing from this bounded conversation record and are
not reconstructed here.
