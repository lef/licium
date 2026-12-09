#!/bin/sh
# One named subject, no retry. Start with a memory- and CPU-capped service.
set -eu
umask 077
export LC_ALL=C
test "$#" -eq 1
case "$1" in published-fair3) count=86527;; versions-fair4) count=139391;; *) exit 64;; esac
caseid=$1
d=model/prepublic-multihead-liveness
cache=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
sha256sum --quiet -c "$d/runs/fair-01/input.sha256"
(cd "$cache" && sha256sum --quiet -c -) <model/prepublic-multihead/tools.sha256
awk -v c="$caseid" '$1==c && $2==124 && $4==180 && $5=="timeout"{n++} END{exit n!=1}' "$d/runs/fair-01/results.tsv"
awk '$1=="full"{split($2,a,"=");split($3,b,"=");ok=a[2]+0<1 && b[2]+0<2}END{exit !ok}' /proc/pressure/memory
awk '$1=="MemAvailable:" && $2>=2560000{ok=1}END{exit !ok}' /proc/meminfo
df -Pk "$d" | awk 'NR==2 && $4>=3145728{ok=1} END{exit !ok}'
out=$d/extended/$caseid-01
mkdir "$out"
scratch=$(mktemp -d "$d/extended/.states.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
sha256sum "$0" "$d/source/Delivery.tla" "$d/source/MultiHead.tla" "$d/source/cfg/$caseid.cfg" >"$out/inputs.sha256"
start=$(date +%s)
rc=0
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv --ro-bind /usr /usr \
  --symlink usr/lib /lib --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
  --ro-bind "$PWD/$d/source" /model --ro-bind "$cache" /tool --bind "$PWD/$scratch" /work \
  --chdir /model /usr/bin/timeout -k 3 7200 /usr/bin/nice -n 8 \
  ../tool/jre/bin/java -Xms32m -Xmx384m -XX:+UseSerialGC -XX:ActiveProcessorCount=1 \
  -XX:+ExitOnOutOfMemoryError -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
  -jar ../tool/tla2tools-1.7.4.jar -workers 1 -seed 1 -fp 0 -metadir ../work/states \
  -config "cfg/$caseid.cfg" Delivery.tla >"$out/stdout" 2>"$out/stderr" || rc=$?
printf 'case\texit\twall_s\tcap_s\n%s\t%s\t%s\t7200\n' "$caseid" "$rc" "$(($(date +%s)-start))" >"$out/receipt.tsv"
sha256sum --quiet -c "$out/inputs.sha256"
test "$rc" = 0 || exit "$rc"
grep -Fq 'Checking temporal properties for the complete state space' "$out/stdout"
grep -Fq 'Model checking completed. No error has been found.' "$out/stdout"
grep -Eq "^[0-9]+ states generated, $count distinct states found, 0 states left on queue\\.$" "$out/stdout"
printf '%s\n' EXTENDED_LIVENESS_COMPLETED
