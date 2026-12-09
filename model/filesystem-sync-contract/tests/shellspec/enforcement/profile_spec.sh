#!/bin/sh
# shellcheck shell=sh

Describe "pinned dev-sh Sync profile"
  setup() {
    PROJECT_ROOT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)
    PROFILE="$PROJECT_ROOT/bin/profile-check.sh"
  }
  Before 'setup'

  It "accepts the exact development profile"
    When run script "$PROFILE"
    The status should be success
    The output should include "LICIUM_SYNC_DEV_SH_PROFILE_VALID"
    The stderr should be blank
  End
End
