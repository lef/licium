#!/bin/sh
# Each workflow is independent. Never rewrite tool pins or silently pick a successor.
set -eu
export LC_ALL=C
here=$(CDPATH='' cd "$(dirname "$0")" && pwd)
[ "$#" -eq 2 ] || { echo 'usage: sh setup.sh tlc|tlaps-successor|tlaps-historical FRESH_DIR' >&2; exit 64; }
case $1 in tlc|tlaps-historical) lock=$here/tools.tsv;; tlaps-successor) lock=$here/successor.tsv;; *) exit 64;; esac
[ "$(uname -s):$(uname -m)" = Linux:aarch64 ] || { echo 'pinned toolchain requires Linux aarch64' >&2; exit 1; }
for cmd in awk curl tar sha256sum; do command -v "$cmd" >/dev/null || { echo "missing prerequisite: $cmd" >&2; exit 1; }; done
mkdir "$2"; base=$(CDPATH='' cd "$2" && pwd); mkdir "$base/downloads"
while IFS="$(printf '\t')" read -r kind url expected; do
  case "$1:$kind" in tlc:jre|tlc:tlc|tlaps-historical:tlaps|tlaps-successor:tlaps);; *) continue;; esac
  file=$base/downloads/$kind
  curl -q -fsSL --proto '=https' --proto-redir '=https' --max-time 150 --max-filesize 70000000 \
    -H 'Accept: application/octet-stream' --output "$file" "$url"
  (cd "$base/downloads" && printf '%s  %s\n' "$expected" "$kind" | sha256sum -c -) || {
    printf '%s: unexpected upstream artifact; not extracting.\n' "$1" >&2; exit 1; }
done < "$lock"
case $1 in
  tlc) archive=jre;;
  *) archive=tlaps;;
esac
mkdir "$base/$archive"
tar -xzf "$base/downloads/$archive" --strip-components=1 --no-same-owner --no-same-permissions -C "$base/$archive"
case $1 in
  tlc) cp "$base/downloads/tlc" "$base/tlc.jar"; test -x "$base/jre/bin/java";;
  *) test -x "$base/tlaps/bin/tlapm";;
esac
