#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: implementation-unit test
# SPEC: model/conformance-pilot/MAPPING.md
# Description: strict record-shape controls; these are adapter checks, not Core cases
Describe 'strict pilot record shape controls'
  setup_shape() {
    COMPONENT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)
    [ -d "${PILOT_RUN_DIR:?PILOT_RUN_DIR must retain shape controls}" ] || return 1
    RUN_DIR=$PILOT_RUN_DIR/record
    BASE="$RUN_DIR/shape-controls/base.tsv"
    mkdir -p "$RUN_DIR/shape-controls"
    LC_ALL=C sort "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" > "$BASE"
  }
  shape_run() {
    name=$1
    model=$2
    profile=$3
    actual=$4
    dir="$RUN_DIR/shape-controls/$name"
    mkdir -p "$dir"
    set +e
    sh "$COMPONENT/bin/check-observation.sh" "$model" "$profile" "$actual" >"$dir/stdout" 2>"$dir/stderr"
    rc=$?
    set -e
    printf '%s\n' "$rc" >"$dir/exit-status"
    printf 'INVALID\t%s\n' "$5" >"$dir/expected.stderr"
    [ "$rc" -eq 1 ] || return 1
    [ ! -s "$dir/stdout" ] || return 1
    cmp -s "$dir/expected.stderr" "$dir/stderr"
  }
  run_missing_root() {
    dir="$RUN_DIR/shape-controls/missing-root"; mkdir -p "$dir"
    awk -F '\t' '$1 != "root.requested"' "$BASE" > "$dir/actual.tsv"
    shape_run missing-root "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$dir/actual.tsv" 'MALFORMED required-group root.requested actual'
  }
  run_duplicate_root() {
    dir="$RUN_DIR/shape-controls/duplicate-root"; mkdir -p "$dir"
    { cat "$BASE"; printf 'root.requested\tR1\n'; } | LC_ALL=C sort > "$dir/actual.tsv"
    shape_run duplicate-root "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$dir/actual.tsv" 'MALFORMED required-group root.requested actual'
  }
  run_unknown_channel() {
    dir="$RUN_DIR/shape-controls/unknown-channel"; mkdir -p "$dir"
    { cat "$BASE"; printf 'channel\tunknown\tpresent\n'; } | LC_ALL=C sort > "$dir/actual.tsv"
    shape_run unknown-channel "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$dir/actual.tsv" 'MALFORMED channel-marker unknown actual'
  }
  run_superseded() {
    shape_run superseded "$COMPONENT/expected/superseded-combined-draft/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$BASE" 'SOURCE_UNBOUND model'
  }
  run_missing_lf() {
    dir="$RUN_DIR/shape-controls/missing-lf"; mkdir -p "$dir"
    bytes=$(wc -c < "$BASE"); head -c $((bytes - 1)) "$BASE" > "$dir/actual.tsv"
    shape_run missing-lf "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$dir/actual.tsv" 'MALFORMED final-lf actual'
  }
  run_empty() {
    dir="$RUN_DIR/shape-controls/empty"; mkdir -p "$dir"; : > "$dir/actual.tsv"
    shape_run empty "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$dir/actual.tsv" 'MISSING_OBSERVATION actual'
  }
  BeforeAll setup_shape
  It 'rejects a missing required root scalar'
    When call run_missing_root
    The status should be success
  End
  It 'rejects a duplicate scalar with a different value'
    When call run_duplicate_root
    The status should be success
  End
  It 'rejects an unknown channel marker'
    When call run_unknown_channel
    The status should be success
  End
  It 'rejects superseded expected input'
    When call run_superseded
    The status should be success
  End
  It 'rejects a missing final LF'
    When call run_missing_lf
    The status should be success
  End
  It 'rejects an empty record'
    When call run_empty
    The status should be success
  End
End
