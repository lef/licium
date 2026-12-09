#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: model/conformance-pilot/MAPPING.md
# Description: one vertical retained-E construction path from raw case through mapper output file to the independent checker
# Globals: SHELLSPEC_SPECFILE locates the component; TMPDIR optionally locates private scratch
# Arguments: none
# Outputs: ShellSpec construction result; mapper/checker output is captured by ShellSpec
# Returns: zero only after the complete normal E observation maps and matches both expected partitions
# State Effects: creates and removes one private scratch directory; retained evidence is read-only
# Idempotency: identical sources and retained evidence exercise the same finite construction boundary
Describe 'language-neutral retained-observation construction boundary'
  setup_path() {
    COMPONENT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)
    CASE="$COMPONENT/../core-modeling-s5/runs/final-002/cases/dash/flatfile-early-head"
  }
  run_vertical_E() {
    work=$(mktemp -d "${TMPDIR:-/tmp}/conformance-pilot-construction.XXXXXX") || return 1
    actual=$work/actual.tsv
    sh "$COMPONENT/bin/map-observation.sh" "$CASE" >"$actual"
    rc=$?
    if [ "$rc" -eq 0 ]; then
      sh "$COMPONENT/bin/check-observation.sh" \
        "$COMPONENT/expected/model/E.tsv" \
        "$COMPONENT/expected/s5-profile/E.tsv" \
        "$actual"
      rc=$?
    fi
    rm -rf "$work"
    return "$rc"
  }
  BeforeAll setup_path
  It 'maps and checks one complete normal E observation'
    When call run_vertical_E
    The status should be success
    The output should equal 'MATCH'
    The stderr should be blank
  End
End
