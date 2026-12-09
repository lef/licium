#!/bin/sh
# Run once from repository root, after the two original baselines.
set -eu
export LC_ALL=C
umask 077
d=model/prepublic-multihead-liveness
cache=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
(cd "$cache" && sha256sum --quiet -c -) < model/prepublic-multihead/tools.sha256
cmp "$d/source/MultiHead.tla" model/prepublic-multihead/MultiHead.tla
for item in versions:3199 published:12799; do
    n=${item%:*}-b02-p02
    grep -Fq " ${item#*:} distinct states found, 0 states left on queue." "$d/runs/baseline/$n.log"
    awk 'NR==2 && $2==0{ok=1} END{exit !ok}' "$d/runs/baseline/$n.status.tsv"
done
out=$d/runs/fair-01
mkdir "$out"
sha256sum "$d"/source/*.tla "$d"/source/cfg/*.cfg "$0" >"$out/input.sha256"
printf 'case\texit\twall_s\tlimit_s\tdisposition\n' >"$out/results.tsv"
for kind in fair2 fork2 witness2 unfair2 blocked2 fair3 fair4; do
  for mode in versions published; do
    key=$mode-$kind
    # Stop that mode's ladder at its first unexhausted rung.
    if [ "$kind" = fair4 ] && ! grep -q "^$mode-fair3[[:space:]].*exhausted$" "$out/results.tsv"; then continue; fi
    limit=240
    case "$kind" in fair3|fair4) limit=180;; esac
    scratch=$(mktemp -d)
    trap 'rm -rf -- "$scratch"' EXIT
    rc=0
    # Capture from within a path-neutral namespace, never post-edit raw output.
    t=$(date +%s)
    mkdir "$out/$key"
    bwrap --unshare-all --die-with-parent --hostname fixture --clearenv --ro-bind /usr /usr \
      --symlink usr/lib /lib --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
      --ro-bind "$PWD/$d/source" /model --ro-bind "$cache" /tool --bind "$scratch" /work \
      --chdir /model /usr/bin/timeout -k 3 "$limit" /usr/bin/nice -n 8 \
      ../tool/jre/bin/java -Xms32m -Xmx384m -XX:+UseSerialGC -XX:ActiveProcessorCount=1 \
      -XX:+ExitOnOutOfMemoryError -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
      -jar ../tool/tla2tools-1.7.4.jar -workers 1 -seed 1 -fp 0 -metadir ../work/states \
      -config "cfg/$key.cfg" Delivery.tla >"$out/$key/stdout" 2>"$out/$key/stderr" || rc=$?
    wall=$(($(date +%s)-t))
    log=$out/$key/stdout
    state=unexpected
    if [ "$rc" = 124 ]; then state=timeout
    elif [ "$rc" = 0 ] && grep -q '^Model checking completed. No error has been found.' "$log" && grep -q ', 0 states left on queue.' "$log" && grep -qi 'Checking temporal properties for the complete state space' "$log"; then
        case "$kind" in fair*|fork2) state=exhausted;; esac
    elif [ "$rc" != 0 ]; then
        case "$kind" in
          witness2) if grep -q 'Invariant NoPluralFinish is violated' "$log"; then state=plural-witness; fi;;
          blocked2|unfair2) if grep -qi 'Temporal properties were violated' "$log"; then state=liveness-counterexample; fi;;
        esac
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$key" "$rc" "$wall" "$limit" "$state" >> "$out/results.tsv"
    rm -rf -- "$scratch"
    trap - EXIT
    if [ "$state" = unexpected ]; then exit 1; fi
  done
done
sha256sum --quiet -c "$out/input.sha256"
