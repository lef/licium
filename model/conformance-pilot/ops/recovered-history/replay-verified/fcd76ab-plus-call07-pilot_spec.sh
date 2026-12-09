#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test
# SPEC: MAPPING.md
# Description: retained S5 model/profile mapping and continuity controls
set -eu

setup_pilot() {
  COMPONENT=$(CDPATH='' cd -- "$(dirname "$SHELLSPEC_SPECFILE")/../.." && pwd)
  S5ROOT=$COMPONENT/../core-modeling-s5/runs/final-002/cases/dash
  PILOT_PARENT=${PILOT_RUN_DIR:?PILOT_RUN_DIR must name a persistent evidence parent}
  [ -d "$PILOT_PARENT" ] || return 1
  RUN_DIR=$PILOT_PARENT/pilot
  [ ! -e "$RUN_DIR" ] || return 1
  mkdir -p "$RUN_DIR/primary" "$RUN_DIR/controls"
  printf 'MATCH\n' >"$RUN_DIR/expected-match"
  printf 'MISMATCH\tINPUT_CONTINUITY\n' >"$RUN_DIR/expected-continuity"
  {
    printf 'MISMATCH\tMODEL\t%s\n' input.attempted input.consumed result.provenance result.selected root.attempted
    printf 'MISMATCH\tS5_PROFILE\t%s\n' result.summary
  } | LC_ALL=C sort >"$RUN_DIR/expected-f-vs-e"
}

capture() (
  cap_label=$1; shift; cap_dir=$RUN_DIR/primary/$cap_label
  [ ! -e "$cap_dir" ] || return 1; mkdir "$cap_dir"
  set +e; "$@" >"$cap_dir/stdout" 2>"$cap_dir/stderr"; cap_rc=$?; set -e
  printf '%s\n' "$cap_rc" >"$cap_dir/status"
)
assert_capture() { assert_dir=$RUN_DIR/primary/$1; [ "$(sed -n '1p' "$assert_dir/status")" = "$2" ]; }

run_primary() (
  primary_id=$1; backend=$2
  case "$backend" in flatfile) primary_root=$S5ROOT/flatfile-;; sqlite) primary_root=$S5ROOT/sqlite-;; *) return 1;; esac
  primary_l=$primary_root/late-head; primary_e=$primary_root/early-head; primary_f=$primary_root/early-head-latest
  capture "$primary_id-L-map" sh "$COMPONENT/bin/map-observation.sh" "$primary_l" || return 1
  cp "$RUN_DIR/primary/$primary_id-L-map/stdout" "$RUN_DIR/primary/$primary_id-L.actual.tsv" || return 1
  capture "$primary_id-L-check" sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/L.tsv" "$COMPONENT/expected/s5-profile/L.tsv" "$RUN_DIR/primary/$primary_id-L.actual.tsv" || return 1
  capture "$primary_id-L-continuity" sh "$COMPONENT/bin/check-continuity.sh" "$RUN_DIR/primary/$primary_id-L.actual.tsv" || return 1
  capture "$primary_id-E-map" sh "$COMPONENT/bin/map-observation.sh" "$primary_e" || return 1
  cp "$RUN_DIR/primary/$primary_id-E-map/stdout" "$RUN_DIR/primary/$primary_id-E.actual.tsv" || return 1
  capture "$primary_id-E-check" sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$RUN_DIR/primary/$primary_id-E.actual.tsv" || return 1
  capture "$primary_id-E-continuity" sh "$COMPONENT/bin/check-continuity.sh" "$RUN_DIR/primary/$primary_id-E.actual.tsv" || return 1
  capture "$primary_id-F-map" sh "$COMPONENT/bin/map-observation.sh" "$primary_f" || return 1
  cp "$RUN_DIR/primary/$primary_id-F-map/stdout" "$RUN_DIR/primary/$primary_id-F.actual.tsv" || return 1
  capture "$primary_id-F-check" sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/F.tsv" "$COMPONENT/expected/s5-profile/F.tsv" "$RUN_DIR/primary/$primary_id-F.actual.tsv" || return 1
  capture "$primary_id-F-continuity" sh "$COMPONENT/bin/check-continuity.sh" "$RUN_DIR/primary/$primary_id-F.actual.tsv" || return 1
  capture "$primary_id-F-vs-E" sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$RUN_DIR/primary/$primary_id-F.actual.tsv" || return 1
  for primary_case in L E F; do
    assert_capture "$primary_id-$primary_case-map" 0 || return 1; assert_capture "$primary_id-$primary_case-check" 0 || return 1
    if [ "$primary_case" = F ]; then assert_capture "$primary_id-F-continuity" 1 || return 1; else assert_capture "$primary_id-$primary_case-continuity" 0 || return 1; fi
    [ ! -s "$RUN_DIR/primary/$primary_id-$primary_case-map/stderr" ] || return 1; [ ! -s "$RUN_DIR/primary/$primary_id-$primary_case-check/stderr" ] || return 1
    [ "$primary_case" = F ] || [ ! -s "$RUN_DIR/primary/$primary_id-$primary_case-continuity/stderr" ] || return 1
  done
  cmp -s "$RUN_DIR/primary/$primary_id-L-check/stdout" "$RUN_DIR/expected-match" || return 1; cmp -s "$RUN_DIR/primary/$primary_id-E-check/stdout" "$RUN_DIR/expected-match" || return 1; cmp -s "$RUN_DIR/primary/$primary_id-F-check/stdout" "$RUN_DIR/expected-match" || return 1
  cmp -s "$RUN_DIR/primary/$primary_id-L-continuity/stdout" "$RUN_DIR/expected-match" || return 1; cmp -s "$RUN_DIR/primary/$primary_id-E-continuity/stdout" "$RUN_DIR/expected-match" || return 1; cmp -s "$RUN_DIR/primary/$primary_id-F-continuity/stderr" "$RUN_DIR/expected-continuity" || return 1
  [ ! -s "$RUN_DIR/primary/$primary_id-F-continuity/stdout" ] || return 1; cmp -s "$RUN_DIR/primary/$primary_id-F-vs-E/stderr" "$RUN_DIR/expected-f-vs-e" || return 1; assert_capture "$primary_id-F-vs-E" 1 || return 1; [ ! -s "$RUN_DIR/primary/$primary_id-F-vs-E/stdout" ]
)

manifest() (
  manifest_root=$1; find "$manifest_root" -type f -print | LC_ALL=C sort | while IFS= read -r manifest_path; do sha256sum "$manifest_path"; done
)
control_copy() (
  control_name=$1; control_source=$2; control_input=$RUN_DIR/controls/$control_name/input
  control_dir=$RUN_DIR/controls/$control_name
  mkdir -p "$control_input" "$control_dir/original" || return 1
  cp -R "$control_source"/. "$control_input"/ || return 1
  cp -R "$control_source"/. "$control_dir/original" || return 1
  manifest "$control_input" >"$control_dir/before.sha256" || return 1
)
record_control() (
  control_name=$1; expected_path=$2; control_input=$RUN_DIR/controls/$control_name/input
  manifest "$control_input" >"$RUN_DIR/controls/$control_name/after.sha256"
  set +e; diff -u "$RUN_DIR/controls/$control_name/before.sha256" "$RUN_DIR/controls/$control_name/after.sha256" >"$RUN_DIR/controls/$control_name/manifest.diff"; control_diff_rc=$?; set -e
  [ "$control_diff_rc" -eq 1 ] || return 1
  awk '/^[+-][0-9a-f]/{print $NF}' "$RUN_DIR/controls/$control_name/manifest.diff" | LC_ALL=C sort -u >"$RUN_DIR/controls/$control_name/changed.paths"
  [ "$(wc -l <"$RUN_DIR/controls/$control_name/changed.paths")" -eq 1 ] || return 1
  [ "$(sed -n '1p' "$RUN_DIR/controls/$control_name/changed.paths")" = "$control_input/$expected_path" ] || return 1
  set +e
  diff -ru "$RUN_DIR/controls/$control_name/original" "$control_input" >"$RUN_DIR/controls/$control_name/content.diff"
  content_rc=$?
  set -e
  [ "$content_rc" -eq 1 ] || return 1
)
run_invalid_control() (
  control_name=$1; control_reason=$2; control_input=$RUN_DIR/controls/$control_name/input; control_capture=$RUN_DIR/controls/$control_name/capture
  mkdir "$control_capture"; set +e; sh "$COMPONENT/bin/map-observation.sh" "$control_input" >"$control_capture/stdout" 2>"$control_capture/stderr"; control_rc=$?; set -e
  printf '%s\n' "$control_rc" >"$control_capture/status"; printf 'INVALID\t%s\n' "$control_reason" >"$RUN_DIR/controls/$control_name/expected.stderr"
  [ "$control_rc" -eq 1 ] && [ ! -s "$control_capture/stdout" ] || return 1; cmp -s "$control_capture/stderr" "$RUN_DIR/controls/$control_name/expected.stderr"
)
run_wrong_producer() (
  control_input=$RUN_DIR/controls/wrong-producer/input; control_capture=$RUN_DIR/controls/wrong-producer/capture; mkdir "$control_capture"
  set +e; sh "$COMPONENT/bin/map-observation.sh" "$control_input" >"$control_capture/map.stdout" 2>"$control_capture/map.stderr"; map_rc=$?; set -e; printf '%s\n' "$map_rc" >"$control_capture/map.status"; [ "$map_rc" -eq 0 ] && [ ! -s "$control_capture/map.stderr" ] || return 1; cp "$control_capture/map.stdout" "$RUN_DIR/controls/wrong-producer/actual.tsv"
  set +e; sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/E.tsv" "$COMPONENT/expected/s5-profile/E.tsv" "$RUN_DIR/controls/wrong-producer/actual.tsv" >"$control_capture/stdout" 2>"$control_capture/stderr"; control_rc=$?; set -e
  printf '%s\n' "$control_rc" >"$control_capture/status"; printf 'MISMATCH\tMODEL\tresult.provenance\n' >"$RUN_DIR/controls/wrong-producer/expected.stderr"
  [ "$control_rc" -eq 1 ] && [ ! -s "$control_capture/stdout" ] || return 1; cmp -s "$control_capture/stderr" "$RUN_DIR/controls/wrong-producer/expected.stderr"
)
run_checked_echo() (
  echo_capture=$RUN_DIR/controls/checked-echo/capture; mkdir "$echo_capture"; set +e
  sh "$COMPONENT/bin/check-observation.sh" "$COMPONENT/expected/model/F.tsv" "$COMPONENT/expected/s5-profile/F.tsv" "$RUN_DIR/controls/checked-echo/input/F.echo.tsv" >"$echo_capture/stdout" 2>"$echo_capture/stderr"; echo_rc=$?; set -e
  printf '%s\n' "$echo_rc" >"$echo_capture/status"; printf 'MISMATCH\tMODEL\tinput.consumed\n' >"$RUN_DIR/controls/checked-echo/expected.stderr"
  [ "$echo_rc" -eq 1 ] && [ ! -s "$echo_capture/stdout" ] || return 1; cmp -s "$echo_capture/stderr" "$RUN_DIR/controls/checked-echo/expected.stderr"
)
prepare_controls() (
  control_copy missing-consumed "$S5ROOT/flatfile-early-head" || return 1
  rm "$RUN_DIR/controls/missing-consumed/input/trace/consumed.input.tsv" || return 1
  record_control missing-consumed trace/consumed.input.tsv || return 1
  run_invalid_control missing-consumed 'MISSING_OBSERVATION input.consumed' || return 1
  control_copy missing-stderr "$S5ROOT/flatfile-early-head" || return 1
  rm "$RUN_DIR/controls/missing-stderr/input/stderr" || return 1
  record_control missing-stderr stderr || return 1
  run_invalid_control missing-stderr 'MISSING_OBSERVATION raw.stderr' || return 1
  control_copy wrong-producer "$S5ROOT/flatfile-early-head" || return 1
  sed 's/producer-1/producer-other/g' "$RUN_DIR/controls/wrong-producer/input/trace/provenance.tsv" >"$RUN_DIR/controls/wrong-producer/input/trace/provenance.new" || return 1
  mv "$RUN_DIR/controls/wrong-producer/input/trace/provenance.new" "$RUN_DIR/controls/wrong-producer/input/trace/provenance.tsv" || return 1
  record_control wrong-producer trace/provenance.tsv || return 1
  [ "$(wc -l <"$RUN_DIR/controls/wrong-producer/original/trace/provenance.tsv")" -eq "$(wc -l <"$RUN_DIR/controls/wrong-producer/input/trace/provenance.tsv")" ] || return 1
  run_wrong_producer || return 1
  control_copy id-only-content "$S5ROOT/flatfile-early-head" || return 1
  sed 's/Alice/Mallory/g' "$RUN_DIR/controls/id-only-content/input/trace/consumed.input.tsv" >"$RUN_DIR/controls/id-only-content/input/trace/consumed.input.new" || return 1
  mv "$RUN_DIR/controls/id-only-content/input/trace/consumed.input.new" "$RUN_DIR/controls/id-only-content/input/trace/consumed.input.tsv" || return 1
  record_control id-only-content trace/consumed.input.tsv || return 1
  run_invalid_control id-only-content 'UNMAPPED_INPUT input.consumed' || return 1
  mkdir -p "$RUN_DIR/controls/checked-echo/input" "$RUN_DIR/controls/checked-echo/original" || return 1
  cp "$RUN_DIR/primary/flatfile-F.actual.tsv" "$RUN_DIR/controls/checked-echo/input/F.actual.tsv"
  cp "$RUN_DIR/primary/flatfile-F.actual.tsv" "$RUN_DIR/controls/checked-echo/input/F.echo.tsv"
  cp "$RUN_DIR/primary/flatfile-F.actual.tsv" "$RUN_DIR/controls/checked-echo/original/F.actual.tsv"
  cp "$RUN_DIR/primary/flatfile-F.actual.tsv" "$RUN_DIR/controls/checked-echo/original/F.echo.tsv"
  manifest "$RUN_DIR/controls/checked-echo/input" >"$RUN_DIR/controls/checked-echo/before.sha256"
  awk -F '\t' -v OFS='\t' 'NR==FNR { if ($1 == "input.checked") checked[++n] = $2; next } $1 != "input.consumed" { print; next } END { if (n != 6) exit 1; for (i = 1; i <= n; i++) print "input.consumed", checked[i] }' "$RUN_DIR/primary/flatfile-F.actual.tsv" "$RUN_DIR/primary/flatfile-F.actual.tsv" >"$RUN_DIR/controls/checked-echo/input/F.echo.new" || return 1
  mv "$RUN_DIR/controls/checked-echo/input/F.echo.new" "$RUN_DIR/controls/checked-echo/input/F.echo.tsv"
  LC_ALL=C sort -o "$RUN_DIR/controls/checked-echo/input/F.echo.tsv" "$RUN_DIR/controls/checked-echo/input/F.echo.tsv"
  awk -F '\t' '$1!="input.consumed"' "$RUN_DIR/primary/flatfile-F.actual.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/nonconsumed.before"
  awk -F '\t' '$1!="input.consumed"' "$RUN_DIR/controls/checked-echo/input/F.echo.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/nonconsumed.after"
  cmp -s "$RUN_DIR/controls/checked-echo/nonconsumed.before" "$RUN_DIR/controls/checked-echo/nonconsumed.after" || return 1
  awk -F '\t' '$1=="input.checked"' "$RUN_DIR/primary/flatfile-F.actual.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/checked.before"
  awk -F '\t' '$1=="input.checked"' "$RUN_DIR/controls/checked-echo/input/F.echo.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/checked.after"
  cmp -s "$RUN_DIR/controls/checked-echo/checked.before" "$RUN_DIR/controls/checked-echo/checked.after" || return 1
  awk -F '\t' -v OFS='\t' '$1=="input.checked" { print "input.consumed", $2 }' "$RUN_DIR/primary/flatfile-F.actual.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/consumed.expected"
  awk -F '\t' '$1=="input.consumed"' "$RUN_DIR/controls/checked-echo/input/F.echo.tsv" | LC_ALL=C sort >"$RUN_DIR/controls/checked-echo/consumed.after"
  cmp -s "$RUN_DIR/controls/checked-echo/consumed.expected" "$RUN_DIR/controls/checked-echo/consumed.after" || return 1
  record_control checked-echo F.echo.tsv || return 1
  run_checked_echo || return 1
)
run_all() (
  run_primary flatfile flatfile || exit 1
  run_primary sqlite sqlite || exit 1
  prepare_controls || exit 1
  printf 'MATCH\n'
)

Describe 'model-based conformance retained S5 pilot'
  BeforeAll setup_pilot
  It 'checks both backends and all declared controls'
    When call run_all
    The status should be success
    The output should equal 'MATCH'
    The stderr should be blank
  End
End
