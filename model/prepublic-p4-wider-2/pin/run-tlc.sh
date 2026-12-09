#!/bin/sh
# Repository root; new output leaf per invocation.
set -eu
pin=model/prepublic-p4-wider-2/pin
case $1 in
    N) module=P4Judge; config=N; limit=900 ;;
    path|witness) module=PinWitness; config=$1; limit=60 ;;
    *) exit 64 ;;
esac
out=$pin/$2
mkdir "$out"
cache=${TLC_CACHE:-$HOME/.cache/licium-tlc-s3}
lock=model/core-reference-semantics-preparation/cycle-01/p4/ops/qualification/m-partial-arrival-discovery-tools.sha256
awk -F '\t' '$1=="tlc-jar"{print $4 "  tla2tools-1.7.4.jar"} $1~/^runtime:/{print $4 "  jre/" substr($1,9)}' "$lock" > "$out/tool.sha256"
(cd "$cache" && sha256sum -c -) < "$out/tool.sha256" > "$out/tool-check"
awk '/^MemAvailable:/{ok=$2>=1572864} END{exit !ok}' /proc/meminfo
work=$(mktemp -d "$out/work.XXXXXX")
trap 'rm -rf "$work"' EXIT
cp "$pin/source/tlc/"* "$work/"
if [ "$module" = PinWitness ]; then
    cp "$pin/PinWitness.tla" "$pin/$config.cfg" "$pin/PinFacts.tla" "$work/"
fi
(cd "$work" && sha256sum *.tla "$config.cfg") > "$out/source.sha256"
rc=0
bwrap --unshare-all --hostname fixture --die-with-parent --clearenv \
  --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin \
  --proc /proc --dev /dev --tmpfs /tmp --ro-bind "$cache" /tool \
  --bind "$work" /work --chdir /work --setenv HOME /tmp --setenv LC_ALL C \
  -- timeout -k 5 "$limit" nice -n 12 /tool/jre/bin/java -Xms32m -Xmx256m -Xss2m \
     -XX:+UseSerialGC -XX:ReservedCodeCacheSize=32m -XX:MaxMetaspaceSize=96m \
     -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError -Duser.name=fixture \
     -jar /tool/tla2tools-1.7.4.jar -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
     -metadir states -config "$config.cfg" "$module.tla" > "$work/log" 2>&1 || rc=$?
sed -e 's@/work/@./@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' \
    -e '/^Running breadth-first /s/ \[pid:.*/ [platform details suppressed]./' "$work/log" > "$out/log"
printf '%s\n' "$rc" > "$out/exit"
exit "$rc"
