#!/bin/sh
# shellcheck shell=sh

Describe "heterogeneous peer backend"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    BACKEND="$PROJECT_ROOT/bin/backend.sh"
    TEST_ROOT=$(mktemp -d)
    BUNDLE="$TEST_ROOT/bundle.tsv"
    . "$PROJECT_ROOT/tests/shellspec/support/fixture_helper.sh"
    make_object_bundle "$BUNDLE"
    EXPECTED=$(sed -n 'p' "$BUNDLE")
  }
  BeforeEach 'setup'

  cleanup() {
    rm -rf "$TEST_ROOT"
  }
  AfterEach 'cleanup'

  ingest_collision() {
    _collision_status=0
    "$BACKEND" ingest "$TEST_ROOT/peer" "$TEST_ROOT/collision.tsv" || _collision_status=$?
    "$BACKEND" export "$TEST_ROOT/peer" >"$TEST_ROOT/after.tsv"
    return "$_collision_status"
  }

  Parameters
    sqlite
    flatfile
  End

  It "round-trips and deduplicates exact Objects with $1"
    "$BACKEND" init "$TEST_ROOT/peer" "$1"
    "$BACKEND" ingest "$TEST_ROOT/peer" "$BUNDLE"
    "$BACKEND" ingest "$TEST_ROOT/peer" "$BUNDLE"
    When run script "$BACKEND" export "$TEST_ROOT/peer"
    The status should be success
    The stdout should eq "$EXPECTED"
    The stderr should be blank
  End

  It "rejects an atomic bundle containing an ID collision with $1"
    "$BACKEND" init "$TEST_ROOT/peer" "$1"
    "$BACKEND" ingest "$TEST_ROOT/peer" "$BUNDLE"
    printf '%s\n' \
      'fact-new	fact	alice	phone	+61	line-phone	-	-	-	-' \
      'fact-test	fact	alice	email	changed@example.test	line-email	-	-	-	-' \
      >"$TEST_ROOT/collision.tsv"
    When call ingest_collision
    The status should be failure
    The stderr should include "E75_OBJECT_ID_COLLISION"
    The contents of file "$TEST_ROOT/after.tsv" should eq "$EXPECTED"
  End
End
