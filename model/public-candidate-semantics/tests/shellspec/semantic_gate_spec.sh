Describe 'public-candidate semantic components'
  PROJECT_ROOT=${SHELLSPEC_PROJECT_ROOT:-$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)}

  It 'derives normal reports under the selected shell'
    When run sh "$PROJECT_ROOT/bin/verify-normal.sh"
    The status should be success
    The output should include 'E156_E162_NORMAL_VALID'
  End

  It 'round-trips the logical cut through both backend directions'
    When run sh "$PROJECT_ROOT/bin/verify-bidirectional-ingest.sh"
    The status should be success
    The output should include 'E161_BIDIRECTIONAL_INGEST_VALID directions=2 fixtures=17 reports=5'
  End

  It 'withholds Result Prepared and Receipt artifacts on resource overflow'
    When run sh "$PROJECT_ROOT/bin/verify-resource-publication.sh"
    The status should be success
    The output should include 'E158_RESOURCE_PUBLICATION_VALID complete=3 overflow=0 executors=2'
  End

  It 'kills all eleven decision mutations'
    When run sh "$PROJECT_ROOT/bin/verify-mutations.sh"
    The status should be success
    The output should include 'E164_MUTATIONS_VALID mutations=11'
  End

  It 'deletes each retained primitive at its actual decision branch'
    When run sh "$PROJECT_ROOT/bin/verify-primitive-deletions.sh"
    The status should be success
    The output should include 'E158_PRIMITIVE_DELETIONS_VALID primitives=7 envelope_candidates=1'
  End

  It 'replays the detached archive without publication'
    When run sh "$PROJECT_ROOT/bin/verify-archive.sh"
    The status should be success
    The output should include 'E163_ARCHIVE_VALID'
  End
End
