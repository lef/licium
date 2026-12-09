#!/bin/sh
set -eu
[ "$#" -eq 2 ] || exit 64
if ! cmp -s "$1" "$2"; then
  diff -u "$1" "$2" >&2 || true
  exit 1
fi
printf 'PASS %s\n' "$(basename "$1")"
