#!/bin/sh
# From the repo root. Fresh fixed evidence directory. Does not install tools.
set -eu
export LC_ALL=C
umask 077
p=model/prepublic-multihead-to-p4
d=$p/free-schedule
cache=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
sha256sum --quiet -c "$d/input.sha256"
(cd "$cache" && sha256sum --quiet -c -) <model/prepublic-multihead/tools.sha256
for m in P4Inputs P4Candidate P4Expected P4Judge; do
  cmp "$p/bridge/tlc/$m.tla" "model/prepublic-p4-wider/cases/N/$m.tla"
done
awk '$1=="full" {split($2,a,"="); split($3,b,"="); ok=a[2]+0<1 && b[2]+0<2} END{exit !ok}' /proc/pressure/memory
awk '$1=="MemAvailable:" && $2>=2560000 {ok=1} END{exit !ok}' /proc/meminfo
df -Pk "$d" | awk 'NR==2 && $4>=3145728{ok=1} END{exit !ok}'
out=$d/run01
mkdir "$out"
mkdir "$out/model"
cp "$p"/bridge/tlc/*.tla "$d/FreeP4.tla" "$d/free.cfg" "$out/model/"
sha256sum "$out"/model/* "$0" > "$out/inputs.sha256"
work=$(mktemp -d "$d/.scratch.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
start=$(date +%s)
rc=0
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv --ro-bind /usr /usr \
  --symlink usr/lib /lib --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
  --ro-bind "$PWD/$out/model" /model --ro-bind "$cache" /tool --bind "$PWD/$work" /work \
  --chdir /model timeout -k 3 900 /usr/bin/nice -n 8 ../tool/jre/bin/java \
  -Xms32m -Xmx384m -XX:+UseSerialGC -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
  -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture -jar ../tool/tla2tools-1.7.4.jar \
  -workers 1 -seed 1 -fp 0 -metadir ../work/states -config free.cfg FreeP4.tla \
  > "$out/stdout" 2>"$out/stderr" || rc=$?
printf 'exit\twall_s\tcap_s\n%s\t%s\t900\n' "$rc" "$(($(date +%s)-start))" >"$out/status.tsv"
sha256sum --quiet -c "$out/inputs.sha256"
test "$rc" = 0
grep -Fq 'Model checking completed. No error has been found.' "$out/stdout"
grep -Eq '^[0-9]+ states generated, 68045 distinct states found, 0 states left on queue\.$' "$out/stdout"
grep -Fxq 'The depth of the complete state graph search is 28.' "$out/stdout"
printf '%s\n' FREE_P4_COUNTS_MATCH
