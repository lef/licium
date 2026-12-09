#!/bin/sh
# One original 180s rung; run from repository root in a confirmed vacant slot.
set -eu
umask 077
export LC_ALL=C
d=model/prepublic-multihead-liveness
pkg=$d/ladder-last
out=$pkg/published-fair4-01
prior=licium-fable-f-extended-01.service
unit=licium-fable-f-ladder-last-01
cache=${LICIUM_TLC_TOOLS:-"$HOME/.cache/licium-tlc-s3"}
test "$#" -eq 1

stop() { printf 'prelaunch-refusal: %s\n' "$1" >&2; exit 75; }

resources() {
  safe=0
  awk '$1=="full"{split($2,a,"=");split($3,b,"=");ok=$2~/^avg10=[0-9.]+$/ && $3~/^avg60=[0-9.]+$/ && a[2]+0<1 && b[2]+0<2;print "full_avg10",a[2],"full_avg60",b[2]} END{exit !ok}' /proc/pressure/memory || safe=1
  awk '$1=="MemAvailable:"{ok=$2>=2560000;print "available_kB",$2} END{exit !ok}' /proc/meminfo || safe=1
  df -Pk "$pkg" | awk 'NR==2{ok=$4>=3145728;print "free_kB",$4} END{exit !ok}' || safe=1
  return "$safe"
}

preflight() {
  test ! -e "$out" && test ! -L "$out" || stop output-exists
  active=$(systemctl --user show --property=ActiveState --value "$prior") || stop unit-state-unavailable
  test "$active" = inactive || stop extended-unit-not-inactive
  for p in java tlapm; do
    rc=0
    pgrep -x "$p" >/dev/null || rc=$?
    test "$rc" = 1 || stop solver-slot-not-confirmed
  done
  sha256sum --quiet -c "$d/runs/fair-01/input.sha256" || stop original-source-pin
  sha256sum --quiet -c "$d/extended/dispatch01/source.sha256" || stop extended-runner-pin
  (cd "$cache" && sha256sum --quiet -c -) < model/prepublic-multihead/tools.sha256 || stop tool-pin
  awk -F '\t' '$1=="published-fair3" && $2==124 && $4==180 && $5=="timeout"{p++} $1=="published-fair4"{f++} END{exit !(p==1 && !f)}' \
    "$d/runs/fair-01/results.tsv" || stop original-ladder-mismatch

  pub=$d/extended/published-fair3-01
  ver=$d/extended/versions-fair4-01
  for f in "$pub" "$ver"; do
    test -f "$f/receipt.tsv" && test -f "$f/stdout" && test -f "$f/stderr" || stop missing-extended-receipt
    sha256sum --quiet -c "$f/inputs.sha256" || stop extended-input-pin
  done
  awk -F '\t' 'NR==2 && $1=="published-fair3" && $2==0 && $4==7200{ok=1} END{exit !(NR==2 && ok)}' "$pub/receipt.tsv" || stop published-three-receipt
  exhausted "$pub/stdout" 86527 || stop published-three-not-exhausted
  verdict=$(awk -F '\t' 'NR==2 && $1=="versions-fair4" && $4==7200{print $2}' "$ver/receipt.tsv")
  case "$verdict" in
    0) exhausted "$ver/stdout" 139391 || stop versions-four-not-exhausted; expected=exhausted ;;
    124) expected=bounded-timeout ;;
    *) stop versions-four-receipt ;;
  esac
  awk -F '\t' -v rc="$verdict" -v result="$expected" '
    NR==2 && $1=="published-fair3" && $2==0 && $3=="exhausted"{p=1}
    NR==3 && $1=="versions-fair4" && $2==rc && $3==result{v=1}
    END{exit !(NR==3 && p && v)}' "$d/extended/dispatch01/summary.tsv" || stop extended-dispatch-receipt
  resources >/dev/null || stop resource-guard
}

exhausted() {
  grep -qi '^Checking temporal properties for the complete state space' "$1" &&
  grep -q '^Model checking completed\. No error has been found\.' "$1" &&
  grep -Eq "^[0-9]+ states generated, $2 distinct states found, 0 states left on queue\\.$" "$1"
}

case "$1" in
  --drained)
    # Caller has independently confirmed normal prior unit termination and no
    # queued E/C/F work. Receipts and actual inactivity are checked again below.
    preflight
    exec systemd-run --user --collect --wait --no-ask-password --unit="$unit" \
      --property=CPUQuota=100% --property=MemoryMax=1024M --property=MemorySwapMax=128M \
      --property=TasksMax=96 --property=LimitCORE=0 --working-directory="$PWD" \
      /bin/sh "$pkg/run.sh" --worker
    ;;
  --worker) grep -q "/$unit.service\$" /proc/self/cgroup || stop missing-capped-service ;;
  *) exit 64 ;;
esac

preflight
mkdir "$out"
resources > "$out/start-resources" || stop resource-guard
mkdir "$out/model" "$out/model/cfg"
cp "$d/source/Delivery.tla" "$d/source/MultiHead.tla" "$out/model/"
cp "$d/source/cfg/published-fair4.cfg" "$out/model/cfg/"
for input in Delivery.tla MultiHead.tla cfg/published-fair4.cfg; do
  cmp "$out/model/$input" "$d/source/$input"
done
sha256sum "$pkg/run.sh" "$pkg/stats.awk" "$pkg/PLAN.ja.md" \
  "$out/model/Delivery.tla" "$out/model/MultiHead.tla" "$out/model/cfg/published-fair4.cfg" > "$out/inputs.sha256"
sha256sum "$d/runs/fair-01/results.tsv" "$d/runs/fair-01/input.sha256" "$d/extended/dispatch01/summary.tsv" \
  "$pub/receipt.tsv" "$pub/stdout" "$pub/stderr" "$ver/receipt.tsv" "$ver/stdout" "$ver/stderr" \
  model/prepublic-multihead/tools.sha256 > "$out/admission.sha256"
cache=$(cd "$cache" && pwd -P)
scratch=$(mktemp -d "$pkg/.states.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
start=$(date +%s)
rc=0
bwrap --unshare-all --die-with-parent --hostname fixture --clearenv --ro-bind /usr /usr \
  --symlink usr/lib /lib --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
  --ro-bind "$PWD/$out/model" /model --ro-bind "$cache" /tool --bind "$PWD/$scratch" /work \
  --chdir /model /usr/bin/timeout -k 3 180 /usr/bin/nice -n 8 \
  ../tool/jre/bin/java -Xms32m -Xmx384m -XX:+UseSerialGC -XX:ActiveProcessorCount=1 \
  -XX:+ExitOnOutOfMemoryError -Djava.io.tmpdir=../work -Duser.home=../work -Duser.name=fixture \
  -jar ../tool/tla2tools-1.7.4.jar -workers 1 -seed 1 -fp 0 -metadir ../work/states \
  -config cfg/published-fair4.cfg Delivery.tla > "$out/stdout" 2> "$out/stderr" || rc=$?
wall=$(($(date +%s)-start))
resources > "$out/end-resources" || :
state=unexpected
if grep -Eqi 'Temporal properties were violated|^Error: Invariant .* is violated' "$out/stdout"; then
  state=counterexample
elif [ "$rc" = 124 ]; then
  state=bounded-timeout
elif [ "$rc" = 0 ] && exhausted "$out/stdout" '[0-9]+'; then
  state=exhausted
fi
printf 'case\texit\twall_s\tcap_s\tdisposition\npublished-fair4\t%s\t%s\t180\t%s\n' "$rc" "$wall" "$state" > "$out/receipt.tsv"
awk -f "$pkg/stats.awk" "$out/stdout" > "$out/counts.tsv"
sha256sum "$out/stdout" "$out/stderr" > "$out/output.sha256"
sha256sum --quiet -c "$out/inputs.sha256"
sha256sum --quiet -c "$out/admission.sha256"
case "$state" in exhausted|bounded-timeout) exit 0;; *) exit 1;; esac
