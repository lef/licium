#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: exact inherited-evidence binding verifier
# SPEC: specs/contract.md
# Description:exact inherited-evidence binding verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -eq 0 ] || { printf 'E186_INHERITED_USAGE\n' >&2; exit 64; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
repo=$(CDPATH='' cd -- "$component/../.." && pwd)
tab=$(printf '\t')
rows=0
while IFS="$tab" read -r acceptance base path blob marker evidence_path evidence_blob claim; do
    [ "$acceptance" = acceptance_id ] && continue
    actual=$(git -C "$repo" rev-parse "$base:$path")
    [ "$actual" = "$blob" ] || { printf 'E186_INHERITED_BLOB_MISMATCH %s\n' "$path" >&2; exit 1; }
    git -C "$repo" show "$base:$path" | grep -Fq "$marker" || { printf 'E186_INHERITED_MARKER_MISSING %s\n' "$marker" >&2; exit 1; }
    [ "$(git -C "$repo" rev-parse "$base:$evidence_path")" = "$evidence_blob" ] || { printf 'E186_INHERITED_EVIDENCE_BLOB_MISMATCH %s\n' "$evidence_path" >&2; exit 1; }
    git -C "$repo" show "$base:$evidence_path" | awk -F '\t' '
      $1=="RT01"&&$2=="KNOWLEDGE_CUT_MISMATCH"{seen[1]=1}
      $1=="RT02"&&$2=="DEFINITION_MISMATCH"{seen[2]=1}
      $1=="RT03"&&$2=="PROFILE_MISMATCH"{seen[3]=1}
      $1=="RT04"&&$2=="CONTEXT_MISMATCH"{seen[4]=1}
      $1=="RT05"&&$2=="SEMANTICS_MISMATCH"{seen[5]=1}
      $1=="RT06"&&$2=="AUTHORITY_DECISION_MISMATCH"{seen[6]=1}
      $1=="RT07"&&$2=="RECEIPT_CLOSURE_MISMATCH"{seen[7]=1}
      $1=="RT08"&&$2=="EVALUATOR_SEMANTICS_MISMATCH"{seen[8]=1}
      END{for(i=1;i<=8;i++)if(!seen[i])exit 1}' || { printf 'E186_INHERITED_PREDICATE_MISSING %s\n' "$evidence_path" >&2; exit 1; }
    [ "$claim" = eight-axis-pin-validation ] || { printf 'E186_INHERITED_CLAIM_INVALID %s\n' "$claim" >&2; exit 1; }
    rows=$((rows + 1))
done <"$component/fixtures/inherited-evidence.tsv"
[ "$rows" -eq 1 ] || { printf 'E186_INHERITED_ROW_COUNT %s\n' "$rows" >&2; exit 1; }
printf 'E186_INHERITED_EVIDENCE_VALID rows=1 claim=eight-axis-pin-validation predicates=8\n'
