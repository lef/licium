#!/bin/sh
# No JVM. Retain the captures, clean only private dummy scratch.
set -eu
umask 077
[ "$#" -eq 1 ] || exit 64
out=$1
mkdir -- "$out" || exit 73
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
for kind in ok bad interrupted empty; do
  scratch=$temp/$kind
  mkdir "$scratch"
  rc=0
  sh "$here/record.sh" "$out/$kind" sh -eu -c '
    cd "$1"
    case $2 in
      ok|bad) printf "proof stdout\n"; printf "proof stderr\n" >&2; [ "$2" = ok ] || exit 7;;
      interrupted) printf "before stop\n"; kill -TERM "$$";;
      empty) :;;
    esac
  ' sh "$scratch" "$kind" || rc=$?
  case $kind/$rc in ok/0|bad/7|interrupted/143|empty/0) ;; *) exit 1;; esac
  rmdir "$scratch"
done
# No dispatch on reused destination or on an unusable parent.
for target in "$out/ok" "$out/bad/exit/child"; do
  rc=0
  sh "$here/record.sh" "$target" touch "$temp/dispatched" 2>/dev/null || rc=$?
  [ "$rc" -eq 73 ] && [ ! -e "$temp/dispatched" ] || exit 1
done
