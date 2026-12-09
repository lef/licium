#!/bin/sh
# From repository root: sh model/prepublic-multihead/run-raw.sh CASE SECONDS OUTPUT_DIR
set -eu

lane=model/prepublic-multihead
[ "$#" -eq 3 ] || exit 64
name=$1
limit=$2
out=$3
case $name in ''|*[!a-z0-9-]*) exit 64 ;; esac
case $limit in ''|*[!0-9]*) exit 64 ;; esac
case $out in ''|/*|../*|*/../*|*/..) exit 64 ;; esac
[ "$limit" -gt 0 ] && [ -f "$lane/cfg/$name.cfg" ] || exit 64
cache=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
jar=tla2tools-1.7.4.jar
[ -x "$cache/jre/bin/java" ] && [ -r "$cache/$jar" ] || exit 69
(cd "$cache" && sha256sum --quiet -c -) < "$lane/tools.sha256"

mkdir -p "$out"
[ ! -e "$out/$name.log" ] && [ ! -e "$out/$name.status.tsv" ] || exit 73
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 130' INT
trap 'exit 143' HUP TERM

start=$(date +%s%3N)
status=0
# Only the inner process writes the raw stream. A namespace startup diagnostic
# is not a TLC stream and might contain host paths; do not collect it.
# shellcheck disable=SC2016
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv \
  --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
  --dev /dev --proc /proc --tmpfs /tmp --bind "$scratch" /work \
  --ro-bind "$PWD/$lane" /model --ro-bind "$cache/jre" /java \
  --ro-bind "$cache/$jar" /tool/tla2tools.jar --chdir /model \
  /bin/sh -c 'exec >../work/combined 2>&1
    exec ../usr/bin/timeout --kill-after=3s "$1" ../java/bin/java \
      -Xms64m -Xmx384m -XX:+UseSerialGC -XX:-UseContainerSupport \
      -XX:ActiveProcessorCount=2 -Duser.name=fixture -Duser.home=../work -Djava.io.tmpdir=../work \
      -jar ../tool/tla2tools.jar -workers 1 -fp 0 -seed 1 -metadir ../work/states \
      -config "$2" MultiHead.tla' sh "${limit}s" "cfg/$name.cfg" \
  >/dev/null 2>&1 || status=$?
end=$(date +%s%3N)

if [ -f "$scratch/combined" ]; then
  mv "$scratch/combined" "$out/$name.log"
  raw_digest=$(sha256sum <"$out/$name.log")
  raw_digest=${raw_digest%% *}
else
  printf '%s\n' 'Namespace did not produce a TLC stream.' >"$out/$name.log"
  raw_digest=NA
fi
printf 'case\texit\tlimit_s\telapsed_ms\traw_sha256\n%s\t%s\t%s\t%s\t%s\n' \
  "$name" "$status" "$limit" "$((end - start))" "$raw_digest" >"$out/$name.status.tsv"
exit "$status"
