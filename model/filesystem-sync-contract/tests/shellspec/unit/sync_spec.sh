#!/bin/sh
# shellcheck shell=sh

Describe "filesystem Sync command"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    SYNC="$PROJECT_ROOT/bin/sync.sh"
    EVALUATE="$PROJECT_ROOT/bin/evaluate.sh"
    TEST_ROOT=$(mktemp -d)
  }
  BeforeEach 'setup'
  AfterEach 'rm -rf "$TEST_ROOT"'

  It "captures a deterministic empty cut"
    mkdir -p "$TEST_ROOT/peer"
    printf '%s\n' flatfile >"$TEST_ROOT/peer/backend"
    printf '' >"$TEST_ROOT/peer/state.tsv"
    When run script "$SYNC" cut "$TEST_ROOT/peer" "$TEST_ROOT/cut" cut-0
    The status should be success
    The path "$TEST_ROOT/cut/inventory.tsv" should be file
    The stderr should be blank
  End

  It "rejects a session applied to a different receiver"
    BACKEND="$PROJECT_ROOT/../six-peer-conflict/bin/backend.sh"
    "$BACKEND" init "$TEST_ROOT/A" flatfile
    "$BACKEND" init "$TEST_ROOT/B" flatfile
    "$BACKEND" init "$TEST_ROOT/C" flatfile
    "$SYNC" cut "$TEST_ROOT/A" "$TEST_ROOT/cut-a" cut-a
    "$SYNC" cut "$TEST_ROOT/B" "$TEST_ROOT/cut-b" cut-b
    "$SYNC" plan "$TEST_ROOT/cut-a" "$TEST_ROOT/cut-b" "$TEST_ROOT/session" A B
    When run script "$SYNC" transfer "$TEST_ROOT/session" "$TEST_ROOT/C" all normal
    The status should be failure
    The stderr should include "SYNC_RECEIVER_MISBIND"
  End

  It "retains the valid per-Object prefix before an identity failure"
    BACKEND="$PROJECT_ROOT/../six-peer-conflict/bin/backend.sh"
    mkdir -p "$TEST_ROOT/bin"
    printf '%s\n' '#!/bin/sh' \
      'for file do printf "12345 99 %s\\n" "$file"; done' >"$TEST_ROOT/bin/cksum"
    chmod +x "$TEST_ROOT/bin/cksum"
    prefix_sync() { PATH="$TEST_ROOT/bin:$PATH" "$SYNC" "$@"; }
    "$BACKEND" init "$TEST_ROOT/A" flatfile
    "$BACKEND" init "$TEST_ROOT/B" flatfile
    printf '%s\n' \
      'a-safe	fact	alice	safe	accepted	line-safe	-	-	-	-' \
      'z-collision	fact	alice	collision	remote	line-remote	-	-	-	-' >"$TEST_ROOT/sender.tsv"
    printf '%s\n' \
      'z-collision	fact	alice	collision	local	line-local	-	-	-	-' >"$TEST_ROOT/receiver.tsv"
    "$BACKEND" ingest "$TEST_ROOT/A" "$TEST_ROOT/sender.tsv"
    "$BACKEND" ingest "$TEST_ROOT/B" "$TEST_ROOT/receiver.tsv"
    prefix_sync cut "$TEST_ROOT/A" "$TEST_ROOT/cut-a" cut-a
    prefix_sync cut "$TEST_ROOT/B" "$TEST_ROOT/cut-b" cut-b
    prefix_sync plan "$TEST_ROOT/cut-a" "$TEST_ROOT/cut-b" "$TEST_ROOT/session" A B
    transfer_and_check_prefix() {
      _status=0
      prefix_sync transfer "$TEST_ROOT/session" "$TEST_ROOT/B" all normal \
        2>"$TEST_ROOT/transfer.err" || _status=$?
      if ! "$BACKEND" export "$TEST_ROOT/B" | grep -q '^a-safe'; then
        printf '%s\n' SYNC_VALID_PREFIX_ROLLED_BACK >&2
        return 99
      fi
      sed -n 'p' "$TEST_ROOT/transfer.err" >&2
      return "$_status"
    }
    When call transfer_and_check_prefix
    The status should be failure
    The stderr should include "SYNC_OBJECT_ID_VARIANT"
    The stderr should not include "SYNC_VALID_PREFIX_ROLLED_BACK"
  End

  It "returns no partial View from an incomplete Root"
    BACKEND="$PROJECT_ROOT/../six-peer-conflict/bin/backend.sh"
    "$BACKEND" init "$TEST_ROOT/peer" flatfile
    printf '%s\n' \
      'root-incomplete	root	authority	-	-	-	-	-	missing-member	-' >"$TEST_ROOT/root.tsv"
    "$BACKEND" ingest "$TEST_ROOT/peer" "$TEST_ROOT/root.tsv"
    When run script "$EVALUATE" root-view "$TEST_ROOT/peer" root-incomplete
    The status should be failure
    The stdout should be blank
    The stderr should include "SYNC_ROOT_UNAVAILABLE"
  End

  It "does not treat checksum metadata as Object identity"
    mkdir -p "$TEST_ROOT/sender-peer" "$TEST_ROOT/receiver-peer" \
      "$TEST_ROOT/sender-cut" "$TEST_ROOT/receiver-cut"
    printf 'same-id\tfact\talice\tvalue\tsender\tline-s\t-\t-\t-\t-\n' \
      >"$TEST_ROOT/sender-cut/objects.tsv"
    printf 'same-id\tfact\talice\tvalue\treceiver\tline-r\t-\t-\t-\t-\n' \
      >"$TEST_ROOT/receiver-cut/objects.tsv"
    printf 'same-id\t12345\t99\n' >"$TEST_ROOT/sender-cut/inventory.tsv"
    printf 'same-id\t12345\t99\n' >"$TEST_ROOT/receiver-cut/inventory.tsv"
    printf '%s\n' cut-s >"$TEST_ROOT/sender-cut/cut-id"
    printf '%s\n' cut-r >"$TEST_ROOT/receiver-cut/cut-id"
    (CDPATH='' cd -- "$TEST_ROOT/sender-peer" && pwd) >"$TEST_ROOT/sender-cut/peer-path"
    (CDPATH='' cd -- "$TEST_ROOT/receiver-peer" && pwd) >"$TEST_ROOT/receiver-cut/peer-path"
    plan_checksum_alias() {
      "$SYNC" plan "$TEST_ROOT/sender-cut" "$TEST_ROOT/receiver-cut" \
        "$TEST_ROOT/session" A B
      if ! grep -q '^same-id' "$TEST_ROOT/session/manifest.tsv"; then
        printf '%s\n' SYNC_CHECKSUM_IDENTITY_ALIAS >&2
        return 99
      fi
    }
    When call plan_checksum_alias
    The status should be success
    The stderr should be blank
  End
End
