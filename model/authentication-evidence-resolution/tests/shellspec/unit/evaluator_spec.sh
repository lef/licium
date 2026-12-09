Describe 'Authentication Evidence evaluator'
  root="$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../../.." && pwd)"
  evaluator="$root/bin/evaluate.sh"

  It 'accepts a complete seven-pin Evidence closure'
    When run sh "$evaluator" "$root/fixtures/placement.tsv" "$root/fixtures/placement-request.tsv"
    The status should be success
    The output should include 'accepted'
  End

  It 'rejects a relayed occurrence as independent'
    request=$(mktemp)
    printf 'root-occurrence-relay\tdef-occurrence\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$request"
    When run sh "$evaluator" "$root/fixtures/independence.tsv" "$request"
    The status should be success
    The output should equal 'rejected	EVIDENCE_INDEPENDENCE_UNSATISFIED'
    rm -f "$request"
  End

  It 'rejects cyclic Evidence ancestry'
    request=$(mktemp)
    printf 'root-cycle\tdef-single\tprofile-auth\tcontext-login\ttrust-v1\ttime-t1\treq-aal1\n' >"$request"
    When run sh "$evaluator" "$root/fixtures/ancestry.tsv" "$request"
    The status should be success
    The output should equal 'rejected	EVIDENCE_ANCESTRY_CYCLE'
    rm -f "$request"
  End
End
