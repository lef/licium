#!/bin/sh
# contextus-dev-sh: tier=3 role=long-verifier spec=model/semantic-composition-audit/specs/testing.md
set -eu
[ "$#" -eq 1 ] || exit 2
state=$1
mkdir -p "$state/segments"
root=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
c=$root/semantic-composition-audit

observed_nice=$(ps -o ni= -p $$ | awk '{print $1+0}')
if command -v ionice >/dev/null 2>&1; then
  observed_io=$(ionice -p $$ 2>/dev/null | awk '{print $1}')
else
  observed_io=unavailable
fi
if [ "${E170_REQUIRE_PRIORITY:-0}" -eq 1 ]; then
  [ "$observed_nice" -eq 19 ] || {
    printf 'E170_E177_PRIORITY_MISMATCH observed_nice=%s\n' "$observed_nice" >&2
    exit 1
  }
  [ "$observed_io" = idle ] || [ "$observed_io" = unavailable ] || {
    printf 'E170_E177_IO_PRIORITY_MISMATCH observed_io=%s\n' "$observed_io" >&2
    exit 1
  }
fi

input_list=$state/binding-inputs.tsv.tmp.$$
{
  find "$c/fixtures" "$c/expected" -type f -print
  printf '%s\n' \
    "$c/specs/testing.md" \
    "$c/bin/assert.sh" \
    "$c/bin/evaluate-segment-posix.sh" \
    "$c/bin/evaluate-segment-sqlite.sh" \
    "$c/bin/verify-long.sh" \
    "$c/bin/verify-resume.sh" \
    "$c/bin/run-gated.sh"
} | LC_ALL=C sort -u | while IFS= read -r input; do
  [ -f "$input" ] || { printf 'E170_E177_BINDING_INPUT_MISSING path=%s\n' "$input" >&2; exit 1; }
  sha256sum "$input"
done >"$input_list"
fingerprint=$(sha256sum "$input_list" | awk '{print $1}')

if [ -f "$state/binding.tsv" ]; then
  [ "$(awk -F '\t' '$1=="input_fingerprint"{print $2}' "$state/binding.tsv")" = "$fingerprint" ] || {
    printf 'E170_E177_CHECKPOINT_BINDING_MISMATCH\n' >&2
    exit 1
  }
else
  tmp=$state/binding.tsv.tmp.$$
  printf 'field\tvalue\ninput_fingerprint\t%s\n' "$fingerprint" >"$tmp"
  mv "$tmp" "$state/binding.tsv"
fi
mv "$input_list" "$state/binding-inputs.tsv"

ledger_value() {
  awk -F '\t' -v key="$2" '$1==key{print $2}' "$1"
}
segment_valid() {
  _segment=$1; _posix=$2; _sqlite=$3; _ledger=$4
  [ -f "$_posix" ] && [ -f "$_sqlite" ] && [ -f "$_ledger" ] || return 1
  cmp -s "$_posix" "$_sqlite" || return 1
  [ "$(ledger_value "$_ledger" input_fingerprint)" = "$fingerprint" ] || return 1
  [ "$(ledger_value "$_ledger" segment)" = "$_segment" ] || return 1
  _posix_sha=$(sha256sum "$_posix" | awk '{print $1}')
  _sqlite_sha=$(sha256sum "$_sqlite" | awk '{print $1}')
  [ "$(ledger_value "$_ledger" posix_sha256)" = "$_posix_sha" ] || return 1
  [ "$(ledger_value "$_ledger" sqlite_sha256)" = "$_sqlite_sha" ] || return 1
  awk -F '\t' -v segment="$_segment" '
    NR==1 { ok=($0=="segment\toperation\tcases\tmismatches\tcase_digest\tmismatch_digest"); next }
    $1!=segment || $3!=4096 || length($5)!=64 || length($6)!=64 { ok=0 }
    { seen[$2]++ }
    END { exit !(ok && NR==6 && seen["composition"]==1 && seen["fixed_point"]==1 && seen["projection"]==1 && seen["selection"]==1 && seen["set_union"]==1) }
  ' "$_posix"
}

executed=0
skipped=0
i=0
while [ "$i" -lt 64 ]; do
  stem=$state/segments/$(printf '%02d' "$i")
  p=$stem.posix.tsv
  s=$stem.sqlite.tsv
  ledger=$stem.complete.tsv
  if segment_valid "$i" "$p" "$s" "$ledger"; then
    skipped=$((skipped + 1))
  else
    rm -f "$p" "$s" "$ledger"
    "$c/bin/evaluate-segment-posix.sh" "$i" "$p"
    "$c/bin/evaluate-segment-sqlite.sh" "$i" "$s"
    cmp "$p" "$s"
    p_sha=$(sha256sum "$p" | awk '{print $1}')
    s_sha=$(sha256sum "$s" | awk '{print $1}')
    ledger_tmp=$ledger.tmp.$$
    printf 'field\tvalue\ninput_fingerprint\t%s\nsegment\t%s\nposix_sha256\t%s\nsqlite_sha256\t%s\n' \
      "$fingerprint" "$i" "$p_sha" "$s_sha" >"$ledger_tmp"
    mv "$ledger_tmp" "$ledger"
    segment_valid "$i" "$p" "$s" "$ledger"
    executed=$((executed + 1))
  fi
  printf 'E172_SEGMENT_VALID segment=%s\n' "$i"
  i=$((i + 1))
done

ledger_count=$(find "$state/segments" -type f -name '*.complete.tsv' | awk 'END{print NR+0}')
[ "$ledger_count" -eq 64 ] || { printf 'E170_E177_LEDGER_COUNT_MISMATCH count=%s\n' "$ledger_count" >&2; exit 1; }

actual_tmp=$state/operator-distribution.tsv.tmp.$$
awk -F '\t' 'BEGIN { OFS="\t" }
FNR==1 { next }
{
  tc[$2]+=$3; tm[$2]+=$4
  if ($1==0) { pc[$2]=$3; pm[$2]=$4 }
}
END {
  print "operation","pair_cases","pair_mismatches","triple_cases","triple_mismatches","disposition"
  split("composition fixed_point projection selection set_union",o," ")
  for(i=1;i<=5;i++) {
    d=(o[i]=="composition"||o[i]=="fixed_point")?"not-distributive":"bounded-compatible"
    print o[i],pc[o[i]],pm[o[i]],tc[o[i]],tm[o[i]],d
  }
}' "$state"/segments/*.posix.tsv >"$actual_tmp"
# Frozen expected-first TSV artifacts retain their terminating blank record.
printf '\n' >>"$actual_tmp"
mv "$actual_tmp" "$state/operator-distribution.tsv"
. "$c/bin/assert.sh"
assert_file "$c/expected/operator-distribution.tsv" "$state/operator-distribution.tsv" operator-distribution.tsv

distribution_sha=$(sha256sum "$state/operator-distribution.tsv" | awk '{print $1}')
receipt_tmp=$state/run-receipt.tsv.tmp.$$
printf 'field\tvalue\ninput_fingerprint\t%s\nsegments\t64\nexecuted\t%s\nskipped\t%s\nledger_count\t%s\noperator_distribution_sha256\t%s\nparity\tcase-and-mismatch-digests\nobserved_nice\t%s\nobserved_io\t%s\n' \
  "$fingerprint" "$executed" "$skipped" "$ledger_count" "$distribution_sha" "$observed_nice" "$observed_io" >"$receipt_tmp"
mv "$receipt_tmp" "$state/run-receipt.tsv"
printf 'E170_E177_LONG_VALID pair_cases=4096 triple_cases=262144 segments=64 executed=%s skipped=%s\n' "$executed" "$skipped"
