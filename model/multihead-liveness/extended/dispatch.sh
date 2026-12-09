#!/bin/sh
# Launch from repo root after D's independent CPU slot has actually drained.
# This command never restarts either the earlier F sweep or D.
set -eu
umask 077
export LC_ALL=C
d=model/prepublic-multihead-liveness/extended
if [ "$#" = 0 ]; then
  test ! -e "$d/dispatch01"
  test ! -e "$d/published-fair3-01"
  test ! -e "$d/versions-fair4-01"
  exec systemd-run --user --collect --no-ask-password --unit=licium-fable-f-extended-01 \
    --property=CPUQuota=100% --property=MemoryMax=1024M --property=MemorySwapMax=128M \
    --property=TasksMax=96 --property=LimitCORE=0 --working-directory="$PWD" \
    /bin/sh "$d/dispatch.sh" --worker
fi
test "$#" = 1 && test "$1" = --worker
t=$d/dispatch01
mkdir "$t"
sha256sum "$0" "$d/run.sh" "$d/PLAN.ja.md" >"$t/source.sha256"
printf 'case\tdriver_exit\tobserved\n' >"$t/summary.tsv"
for c in published-fair3 versions-fair4; do
  rc=0
  sh "$d/run.sh" "$c" >"$t/$c.stdout" 2>"$t/$c.stderr" || rc=$?
  out=$d/$c-01
  if [ "$rc" = 0 ] && grep -Fxq EXTENDED_LIVENESS_COMPLETED "$t/$c.stdout"; then
    verdict=exhausted
  elif [ "$rc" = 124 ] && [ -f "$out/receipt.tsv" ] &&
       awk -v c="$c" '$1==c && $2==124 && $4==7200{ok=1} END{exit !ok}' "$out/receipt.tsv"; then
    verdict=bounded-timeout
  elif [ ! -d "$out" ]; then
    verdict=prelaunch-refusal
  else
    verdict=unexpected
  fi
  printf '%s\t%s\t%s\n' "$c" "$rc" "$verdict" >>"$t/summary.tsv"
  case "$verdict" in exhausted|bounded-timeout) ;; *) exit 1;; esac
done
sha256sum --quiet -c "$t/source.sha256"
