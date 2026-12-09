#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: model/conformance-pilot/MAPPING.md
# Description: bounded six-case mapping/checking and five observer controls
# Globals: SHELLSPEC_SPECFILE locates the pilot and retained S5 records
# Arguments: none
# Outputs: ShellSpec assertions over fresh copies and private mapped records
# Returns: zero only when every declared mapping/control disposition is observed
Describe 'bounded retained-observation conformance pilot'
  setup_path() {
    COMPONENT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)
    S5=$(CDPATH='' cd -- "$COMPONENT/../core-modeling-s5" && pwd)
    CASES="$S5/runs/final-002/cases/dash"
    RUN_DIR=${PILOT_RUN_DIR:?PILOT_RUN_DIR must retain pilot observations}
    mkdir -p "$RUN_DIR/primary" "$RUN_DIR/controls"
  }
  BeforeAll setup_path
  run_primary() {
    backend=$1 case_id=$2 expected=$3
    work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-primary.XXXXXX") || return 1
    case_dir=$CASES/$backend-$case_id
    actual=$work/actual.tsv
    record="$RUN_DIR/primary/$backend-$case_id"
    mkdir -p "$record"
    if ! sh "$COMPONENT/bin/map-observation.sh" "$case_dir" >"$actual" 2>"$record/mapper.stderr"; then return 1; fi
    cp "$actual" "$record/actual.tsv"
    sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/$expected.tsv" \
      "$COMPONENT/expected/s5-profile/$expected.tsv" "$actual" >"$record/check.stdout" 2>"$record/check.stderr"
    check_rc=$?
    printf '%s\n' "$check_rc" > "$record/check.status"
    [ "$check_rc" -eq 0 ] || return 1
    printf 'MATCH\n' > "$work/match.stdout"
    cmp -s "$record/check.stdout" "$work/match.stdout" || return 1
    [ ! -s "$record/check.stderr" ] || return 1
    if [ "$expected" = F ]; then
      if sh "$COMPONENT/bin/check-continuity.sh" "$actual" >"$record/continuity.stdout" 2>"$record/continuity.stderr"; then crc=0; else crc=$?; fi
      [ "$crc" -ne 0 ] || return 1
    else
      sh "$COMPONENT/bin/check-continuity.sh" "$actual" >"$record/continuity.stdout" 2>"$record/continuity.stderr" || return 1
      crc=0
    fi
    printf '%s\n' "$crc" > "$record/continuity.status"
    rm -rf "$work"
  }
  run_all_primary() {
    run_primary flatfile late-head L || return 1
    run_primary flatfile early-head E || return 1
    run_primary flatfile early-head-latest F || return 1
    run_primary sqlite late-head L || return 1
    run_primary sqlite early-head E || return 1
    run_primary sqlite early-head-latest F
  }
  It 'maps and checks both backends for L, E and F'
    When call run_all_primary
    The status should be success
  End
  control_copy() {
    source=$1 name=$2
    work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-control.XXXXXX") || return 1
    cp -R "$CASES/flatfile-$source" "$work/$name"
    printf '%s\n' "$work/$name"
  }
  It 'rejects missing consumed evidence as adapter INVALID'
    When call run_missing_consumed
    The status should be success
  End
  run_missing_consumed() {
    path=$(control_copy early-head missing-consumed) || return 1
    rm "$path/trace/consumed.input.tsv"
    if sh "$COMPONENT/bin/map-observation.sh" "$path" >"$path/out" 2>"$path/err"; then return 1; fi
    grep -Fx 'INVALID	MISSING_OBSERVATION input.consumed' "$path/err"
  }
  It 'reports same-count wrong producer as provenance mismatch'
    When call run_wrong_producer
    The status should be success
  End
  run_wrong_producer() {
    path=$(control_copy early-head wrong-producer) || return 1
    sed 's/producer-1/producer-other/' "$path/trace/provenance.tsv" >"$path/wrong"
    mv "$path/wrong" "$path/trace/provenance.tsv"
    actual=$path/actual.tsv
    sh "$COMPONENT/bin/map-observation.sh" "$path" >"$actual" || return 1
    if sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/E.tsv" \
      "$COMPONENT/expected/s5-profile/E.tsv" "$actual" 2>"$path/err"; then return 1; fi
    grep -Fx "$(printf 'MISMATCH\tMODEL\tresult.provenance')" "$path/err"
  }
  It 'rejects missing stderr capture as adapter INVALID'
    When call run_missing_stderr
    The status should be success
  End
  run_missing_stderr() {
    path=$(control_copy early-head missing-stderr) || return 1
    rm "$path/stderr"
    if sh "$COMPONENT/bin/map-observation.sh" "$path" >"$path/out" 2>"$path/err"; then return 1; fi
    grep -Fx 'INVALID	MISSING_OBSERVATION raw.stderr' "$path/err"
  }
  It 'rejects same-ID changed content as unmapped input'
    When call run_id_only_content
    The status should be success
  End
  run_id_only_content() {
    path=$(control_copy early-head id-only-content) || return 1
    sed 's/entity-lef\tdisplay-name\tAlice/entity-lef\tdisplay-name\tMallory/' \
      "$path/trace/consumed.input.tsv" >"$path/wrong"
    mv "$path/wrong" "$path/trace/consumed.input.tsv"
    if sh "$COMPONENT/bin/map-observation.sh" "$path" >"$path/out" 2>"$path/err"; then return 1; fi
    grep -Fx 'INVALID	UNMAPPED_INPUT input.consumed' "$path/err"
  }
  It 'rejects checked-echo control at consumed input'
    When call run_checked_echo
    The status should be success
  End
  run_checked_echo() {
    path=$(control_copy early-head-latest checked-echo) || return 1
    actual=$path/actual.tsv
    sh "$COMPONENT/bin/map-observation.sh" "$path" >"$actual" || return 1
    awk -F '\t' -v OFS='\t' '
      $1=="input.checked" {checked[++n]=$2; next}
      $1=="input.consumed" {if (!done) {for(i=1;i<=n;i++) print "input.consumed",checked[i]; done=1} next}
      {print}
    ' "$actual" | LC_ALL=C sort >"$path/echo.tsv"
    if sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/F.tsv" \
      "$COMPONENT/expected/s5-profile/F.tsv" "$path/echo.tsv" 2>"$path/err"; then return 1; fi
    grep -Fx "$(printf 'MISMATCH\tMODEL\tinput.consumed')" "$path/err"
  }
End
