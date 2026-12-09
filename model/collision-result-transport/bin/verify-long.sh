#!/bin/sh
# Tier: 3
# Role: checkpointed exact schedule corpus verifier
# SPEC: model/ACCEPTANCE-E178-E185.md
set -eu
[ "$#" -eq 1 ] || exit 64
state=$1
c=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
mkdir -p "$state/segments"
binding_tmp=$state/binding.tmp.$$
find "$c/fixtures" "$c/expected" "$c/specs" "$c/bin" -type f -print | LC_ALL=C sort | while IFS= read -r f; do sha256sum "$f"; done | sha256sum | awk '{print $1}' >"$binding_tmp"
binding=$(cat "$binding_tmp")
if [ -f "$state/binding" ] && [ "$(cat "$state/binding")" != "$binding" ]; then
  printf '%s\n' 'E178_E185_CHECKPOINT_BINDING_MISMATCH' >&2
  exit 65
fi
mv "$binding_tmp" "$state/binding"
work=$state/current.tmp.$$
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT HUP INT TERM
executed=0
skipped=0
executor_invocations=0
missing=0
segment=0
while [ "$segment" -lt 64 ]; do
  ledger=$state/segments/$(printf '%02d' "$segment").tsv
  if [ -f "$ledger" ]; then
    awk -F '\t' -v s="$segment" -v b="$binding" 'NF==3&&$1==s&&$2==b&&$3~/^[0-9a-f]{64}$/{ok=1}END{exit !ok}' "$ledger"
    skipped=$((skipped + 1))
  else
    missing=$((missing + 1))
  fi
  segment=$((segment + 1))
done
if [ "$missing" -gt 0 ]; then
  "$c/bin/evaluate-schedules-posix.sh" "$work/posix.tsv" >/dev/null
  "$c/bin/evaluate-schedules-sqlite.sh" "$work/sqlite.tsv" >/dev/null
  executor_invocations=2
  "$c/bin/assert.sh" "$work/posix.tsv" "$work/sqlite.tsv" >/dev/null
  segment=0
  while [ "$segment" -lt 64 ]; do
    ledger=$state/segments/$(printf '%02d' "$segment").tsv
    awk -F '\t' -v s="$segment" 'NR>1&&((NR-2)%64)==s{print}' "$work/posix.tsv" | sha256sum | awk -v s="$segment" -v b="$binding" 'BEGIN{OFS="\t"}{print s,b,$1}' >"$work/ledger"
    if [ -f "$ledger" ]; then
      cmp "$ledger" "$work/ledger"
    else
      mv "$work/ledger" "$ledger"
      executed=$((executed + 1))
    fi
    segment=$((segment + 1))
  done
fi
[ "$(find "$state/segments" -type f -name '*.tsv' | wc -l | tr -d ' ')" -eq 64 ]
nice_value=$(ps -o ni= -p $$ | tr -d ' ')
io=unavailable
if command -v ionice >/dev/null 2>&1; then
  case $(ionice -p $$ 2>/dev/null || true) in *idle*) io=idle ;; esac
fi
printf 'field\tvalue\nbinding\t%s\nexecuted\t%s\nskipped\t%s\nexecutor_invocations\t%s\nobserved_nice\t%s\nobserved_io\t%s\n' "$binding" "$executed" "$skipped" "$executor_invocations" "$nice_value" "$io" >"$state/run-receipt.tmp.$$"
mv "$state/run-receipt.tmp.$$" "$state/run-receipt.tsv"
printf 'E178_E185_LONG_VALID segments=64 executed=%s skipped=%s executor_invocations=%s binding=%s\n' "$executed" "$skipped" "$executor_invocations" "$binding"
