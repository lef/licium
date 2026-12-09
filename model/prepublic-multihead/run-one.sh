#!/bin/sh
# From repository root: sh model/prepublic-multihead/run-one.sh CASE SECONDS OUTPUT_DIR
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
tools=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
jar=tla2tools-1.7.4.jar
[ -x "$tools/jre/bin/java" ] && [ -r "$tools/$jar" ] || exit 69

mkdir -p "$out"
[ ! -e "$out/$name.log" ] && [ ! -e "$out/$name.status.tsv" ] || exit 73
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 130' INT
trap 'exit 143' HUP TERM

start=$(date +%s%3N)
status=0
timeout --kill-after=3s "${limit}s" \
  bwrap --unshare-all --new-session --die-with-parent --hostname sandbox \
    --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
    --proc /proc --dev /dev --tmpfs /work \
    --ro-bind "$PWD/$lane" /src --ro-bind "$tools/jre" /jre \
    --ro-bind "$tools/$jar" /tools/tla2tools.jar --chdir /src --clearenv \
    --setenv LC_ALL C --setenv TZ UTC \
    /jre/bin/java -Xms64m -Xmx384m -XX:+UseSerialGC -XX:-UseContainerSupport \
    -XX:ActiveProcessorCount=2 -Duser.name=runner -Duser.home=/work -Djava.io.tmpdir=/work \
    -cp /tools/tla2tools.jar tlc2.TLC -workers 1 -fp 0 -metadir /work/states \
    -config "cfg/$name.cfg" MultiHead.tla \
    >"$scratch/combined" 2>&1 || status=$?
end=$(date +%s%3N)

# Keep the original byte digest, then normalize paths for the durable transcript.
# The literal replacements also cover bwrap startup errors before namespace entry.
raw_digest=$(sha256sum <"$scratch/combined")
raw_digest=${raw_digest%% *}
awk -v root="$PWD" -v tools="$tools" -v scratch="$scratch" '
  function redact(s, from, to, k, prefix) {
    if (from == "") return s
    prefix = ""
    while ((k = index(s, from)) > 0) {
      prefix = prefix substr(s, 1, k - 1) to
      s = substr(s, k + length(from))
    }
    return prefix s
  }
  { print redact(redact(redact($0, tools, "<tool-cache>"), root, "<repo>"), scratch, "<scratch>") }
' "$scratch/combined" | sed -E -e 's@/src/@model/prepublic-multihead/@g' \
  -e 's@/work/([^[:space:]]*/)?([^/[:space:]]+\.tla)@standard-modules/\2@g' \
  -e 's@/work/@tlc-work/@g' -e 's@/jre/@jre/@g' -e 's@/tools/@tools/@g' \
  >"$out/$name.log"
printf 'case\texit\tlimit_s\telapsed_ms\traw_sha256\n%s\t%s\t%s\t%s\t%s\n' \
  "$name" "$status" "$limit" "$((end - start))" "$raw_digest" >"$out/$name.status.tsv"
exit "$status"
