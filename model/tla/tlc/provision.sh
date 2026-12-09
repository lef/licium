#!/bin/sh
# Install only the two pinned TLC replay dependencies in a fresh directory.
set -eu
export LC_ALL=C
umask 077
here=$(CDPATH='' cd "$(dirname "$0")" && pwd -P)
die() { printf 'tlc provisioning: %s\n' "$*" >&2; exit 1; }
[ "$#" -eq 1 ] || [ "$#" -eq 3 ] || die 'usage: sh tlc/provision.sh FRESH_DIR [JRE_ARCHIVE TLC_JAR]'
[ "$(uname -s):$(uname -m)" = Linux:aarch64 ] || die 'tool lock is for Linux aarch64 only'
awk -F '\t' '
  NF != 3 || $2 !~ /^https:\/\/github\.com\// || $3 !~ /^[0-9a-f]+$/ || length($3) != 64 { bad=1 }
  (NR == 1 && $1 != "jre") || (NR == 2 && $1 != "tlc") { bad=1 }
  END { if (bad || NR != 2) exit 1 }
' "$here/tools.tsv" || die 'invalid tool lock'
mkdir -- "$1"
base=$(CDPATH='' cd -- "$1" && pwd -P)
mkdir "$base/downloads" "$base/jre"
tab=$(printf '\t')
while IFS="$tab" read -r component url sha; do
  target=$base/downloads/$component
  if [ "$#" -eq 1 ]; then
    curl -q -fsSL --proto '=https' --proto-redir '=https' --max-time 150 --max-filesize 70000000 --output "$target" "$url"
  else
    case $component in jre) cp -- "$2" "$target";; tlc) cp -- "$3" "$target";; esac
  fi
  (cd "$base/downloads" && printf '%s  %s\n' "$sha" "$component" | sha256sum --strict -c -)
done < "$here/tools.tsv"
tar -xzf "$base/downloads/jre" --strip-components=1 --no-same-owner --no-same-permissions -C "$base/jre"
cp "$base/downloads/tlc" "$base/tlc.jar"
test -x "$base/jre/bin/java"
