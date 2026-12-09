#!/bin/sh
# Standalone bounded TLC check of the two real P4 Root literals only.
set -eu
export LC_ALL=C TZ=UTC
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
label=${1:?new-label}
case $label in *[!a-zA-Z0-9_-]*|'') exit 64;; esac
tool=${LICIUM_TLC_HOME:-"$HOME/.cache/licium-tlc-s3"}
java=$tool/jre/bin/java; jar=$tool/tla2tools-1.7.4.jar
p=$here/../core-reference-semantics-preparation/cycle-01/p4
out=$here/runs/$label; mkdir -p "$here/runs"; mkdir "$out"
cp "$p/P4Inputs.tla" "$p/P4Expected.tla" "$here/LiteralBridge.tla" "$here/run.sh" "$out/"
cd "$out"
printf '%s  %s\n' \
  0d9e8f6380c4a3ecfa79851f911394a9c7df2687b152b9ae0d38d23f71448182 P4Inputs.tla \
  dc5531fd07e4940f22827e65f37dd478d745fad277acfb78572455629da7e3cb P4Expected.tla \
  936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 "$jar" \
  185fdd3e40d7736c600cb948403f77fd3421e8877e2ff13271673f28a501531f "$java" | sha256sum -c - > pins.check
sha256sum LiteralBridge.tla run.sh > verifier.sha256
"$java" -version > java.version 2>&1
for c in healthy reached empty-parser drop-lf; do
  mkdir "$c"
  cp "$here/$c.cfg" "$c/case.cfg"; sha256sum "$c/case.cfg" > "$c/source.sha256"
  dir=$(mktemp -d)
  set -- "$java" -Xms32m -Xmx192m -Xss2m -XX:+UseSerialGC -cp "$jar" tlc2.TLC \
    -workers 1 -fp 0 -seed 1 -metadir "$dir/states" -config "$c/case.cfg" LiteralBridge.tla
  printf '%s\n' "$@" > "$c/argv"; date -u '+%FT%TZ' > "$c/start.utc"; rc=0
  timeout -k 2s 50s "$@" > "$c/stdout" 2> "$c/stderr" || rc=$?
  printf '%s\n' "$rc" > "$c/exit"; date -u '+%FT%TZ' > "$c/end.utc"
  rm -rf -- "$dir"
  case $c in
    healthy) test "$rc" -eq 0; grep -Fq 'Model checking completed. No error has been found.' "$c/stdout"; grep -Fq '2 distinct states found, 0 states left on queue.' "$c/stdout";;
    reached) target=NoCheckedWitness;;
    empty-parser) target=ExactMembers;;
    drop-lf) target=ExactBytes;;
  esac
  if test "$c" != healthy; then
    test "$rc" -eq 12; grep -Fxq "Error: Invariant $target is violated." "$c/stdout"
    grep -Fxq 'checked = TRUE' "$c/stdout" || grep -Fxq '/\ checked = TRUE' "$c/stdout"
  fi
  printf '%s\t%s\n' "$c" "$rc"
done
