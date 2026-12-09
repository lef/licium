#!/bin/sh
# Independent consumer: does not invoke or source the producer.
set -eu
[ "$#" = 1 ] || exit 64
archive=$1
compare() (cd "$1" && [ ! -e pending ] && [ ! -L pending ] &&
  for f in stdout stderr exit streams.sha256; do
    [ -f "$f" ] && [ ! -L "$f" ] || return 1
  done &&
  sha256sum stdout stderr | cmp -s - streams.sha256 &&
  printf '%s\n' "$2" | cmp -s - exit &&
  printf '%b' "$3" | cmp -s - stdout &&
  printf '%b' "$4" | cmp -s - stderr)
out='proof stdout\n' err='proof stderr\n'
compare "$archive/ok" 0 "$out" "$err"
compare "$archive/bad" 7 "$out" "$err"
compare "$archive/interrupted" 143 'before stop\n' ''
compare "$archive/empty" 0 '' ''
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cp -R -- "$archive/ok" "$tmp/missing"
rm -- "$tmp/missing/stderr"
if compare "$tmp/missing" 0 "$out" "$err"; then exit 1; fi
cp -R -- "$archive/ok" "$tmp/altered"
printf 'changed\n' > "$tmp/altered/stdout"
if compare "$tmp/altered" 0 "$out" "$err"; then exit 1; fi
(cd "$tmp/altered" && sha256sum stdout stderr > streams.sha256)
if compare "$tmp/altered" 0 "$out" "$err"; then exit 1; fi
printf '%s\n' 'Readback: ok/bad/interrupted/empty exact streams and statuses; missing, changed, and rehashed changed copies rejected.'
