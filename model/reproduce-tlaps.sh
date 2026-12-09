#!/bin/sh
# reproduce.sh — re-run the four P4 TLAPS proofs and one negative control
# on x86_64 Linux, starting from an empty work directory.
#
# usage: reproduce.sh PROOFS_DIR WORK_DIR [EXPECT_SHA256]
#   PROOFS_DIR     directory holding P4*.tla (read only, never modified)
#   WORK_DIR       must not exist, or must be empty; everything is written here
#   EXPECT_SHA256  optional. If given, the downloaded archive must have this
#                  sha256, or the script stops before running it.
#
# The TLAPS archive comes from the upstream release tag 1.6.0-pre. That is a
# rolling tag: upstream replaces the file behind the URL, so this script cannot
# pin it. It records the sha256 and the tlapm version of what it ran in
# WORK_DIR/logs. Archives this script has passed with:
#   158116ec4d2455767585fed936a9c003dae31e982d95c5c2d9937f771a0c8147 (2026-12-09)
# A later archive may behave differently.
#
# exit 0 only if all four proofs close and the negative control is rejected.
# shellcheck shell=sh
set -eu

ARCHIVE_NAME="tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz"
ARCHIVE_URL="https://github.com/tlaplus/tlapm/releases/download/1.6.0-pre/$ARCHIVE_NAME"
EXPECT_SHA256=""
STRETCH=4
PROOF_LIMIT=600
NEGATIVE_LIMIT=1800
NEGATIVE_LINE=261

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  printf 'usage: %s PROOFS_DIR WORK_DIR [EXPECT_SHA256]\n' "$0" >&2
  exit 2
fi
if [ "$#" -eq 3 ]; then
  EXPECT_SHA256=$3
fi
if [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then
  printf 'error: this script is for Linux x86_64 only\n' >&2
  exit 2
fi
PROOFS=$(cd "$1" && pwd)
mkdir -p "$2"
WORK=$(cd "$2" && pwd)
if [ -n "$(ls -A "$WORK")" ]; then
  printf 'error: WORK_DIR is not empty\n' >&2
  exit 2
fi

mkdir "$WORK/archive" "$WORK/tool" "$WORK/logs"
SUMMARY="$WORK/summary.tsv"
printf 'case\tattempt\texit\tseconds\tverdict\n' > "$SUMMARY"

# --- tool -----------------------------------------------------------------
printf ':: downloading %s\n' "$ARCHIVE_NAME" >&2
curl -fsSL -o "$WORK/archive/$ARCHIVE_NAME" "$ARCHIVE_URL"
got=$(sha256sum "$WORK/archive/$ARCHIVE_NAME" | cut -d' ' -f1)
printf ':: archive sha256 %s\n' "$got" >&2
if [ -n "$EXPECT_SHA256" ] && [ "$got" != "$EXPECT_SHA256" ]; then
  printf 'error: archive sha256 is %s, expected %s\n' "$got" "$EXPECT_SHA256" >&2
  printf 'The release tag 1.6.0-pre is a rolling tag; upstream has replaced the file.\n' >&2
  exit 3
fi
tar -xzf "$WORK/archive/$ARCHIVE_NAME" -C "$WORK/tool"
TLAPM=$(find "$WORK/tool" -type f -name tlapm -path '*/bin/*' | head -n 1)
if [ -z "$TLAPM" ]; then
  printf 'error: tlapm binary not found in archive\n' >&2
  exit 3
fi
printf '%s  %s\n' "$got" "$ARCHIVE_NAME" > "$WORK/logs/archive.sha256"
"$TLAPM" --version > "$WORK/logs/tlapm-version.txt" 2>&1 || true
(cd "$PROOFS" && sha256sum P4*.tla) > "$WORK/logs/proofs.sha256"

# --- one run --------------------------------------------------------------
# run_one CASE ATTEMPT DIR MODULE LIMIT ; sets RC and SECS
run_one() {
  r_log="$WORK/logs/$1.$2"
  r_start=$(date +%s)
  RC=0
  mkdir -p "$WORK/cache/$1.$2"
  (cd "$3" && timeout "$5" "$TLAPM" --stretch "$STRETCH" --strict --threads 1 \
      --nofp --timing --cache-dir "$WORK/cache/$1.$2" "$4.tla") \
      > "$r_log.stdout" 2> "$r_log.stderr" || RC=$?
  SECS=$(( $(date +%s) - r_start ))
}

record() {
  printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" >> "$SUMMARY"
  printf ':: %s attempt %s: exit %s, %ss, %s\n' "$1" "$2" "$3" "$4" "$5" >&2
}

says() {
  grep -q -e "$2" "$WORK/logs/$1.stdout" "$WORK/logs/$1.stderr"
}

FAILED=0

# --- four proofs ----------------------------------------------------------
# A run that ends non-zero without tlapm reporting a failed obligation is a
# tool crash, not a proof failure. It is recorded and the module is run once
# more. A reported failed obligation, or a time limit, is final.
for pair in P4LocalSuccess:217 P4Agreement:111 P4IndependentHistories:46 P4EffectiveCut:43; do
  module=${pair%%:*}
  expect=${pair##*:}
  attempt=1
  while :; do
    dir="$WORK/run/$module.$attempt"
    mkdir -p "$dir"
    cp "$PROOFS"/P4*.tla "$dir/"
    run_one "$module" "$attempt" "$dir" "$module" "$PROOF_LIMIT"
    if [ "$RC" -eq 0 ] && says "$module.$attempt" "All $expect obligations proved"; then
      record "$module" "$attempt" "$RC" "$SECS" closed
      break
    fi
    if [ "$RC" -eq 124 ]; then
      record "$module" "$attempt" "$RC" "$SECS" time-limit
      FAILED=1
      break
    fi
    if says "$module.$attempt" "obligations\{0,1\} failed"; then
      record "$module" "$attempt" "$RC" "$SECS" proof-not-closed
      FAILED=1
      break
    fi
    if [ "$RC" -ne 0 ] && [ "$attempt" -eq 1 ]; then
      record "$module" "$attempt" "$RC" "$SECS" tool-crash-retrying
      attempt=2
      continue
    fi
    record "$module" "$attempt" "$RC" "$SECS" unexplained
    FAILED=1
    break
  done
done

# --- negative control -----------------------------------------------------
# One line of P4LocalSuccess is made false. tlapm must refuse it.
dir="$WORK/run/negative.1"
mkdir -p "$dir"
cp "$PROOFS"/P4*.tla "$dir/"
sed -e "${NEGATIVE_LINE}s/\"unused\"/\"done\"/" "$PROOFS/P4LocalSuccess.tla" > "$dir/P4LocalSuccess.tla"
changed=$(diff "$PROOFS/P4LocalSuccess.tla" "$dir/P4LocalSuccess.tla" | grep -c '^>' || true)
if [ "$changed" -ne 1 ]; then
  printf 'error: negative control edit changed %s lines, expected 1\n' "$changed" >&2
  exit 3
fi
run_one negative 1 "$dir" P4LocalSuccess "$NEGATIVE_LIMIT"
if [ "$RC" -ne 0 ] && [ "$RC" -ne 124 ] && says negative.1 "obligations\{0,1\} failed" \
    && says negative.1 "line $NEGATIVE_LINE,"; then
  record negative 1 "$RC" "$SECS" rejected-as-expected
else
  record negative 1 "$RC" "$SECS" NOT-rejected
  FAILED=1
fi

printf '\n' >&2
cat "$SUMMARY"
if [ "$FAILED" -ne 0 ]; then
  printf 'RESULT: FAIL\n'
  exit 1
fi
printf 'RESULT: PASS\n'
