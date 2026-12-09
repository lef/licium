#!/bin/sh
set -eu
pin=model/prepublic-p4-wider-2/pin
case $1 in
    local) module=P4LocalSuccess ;;
    with|without) module=P4Agreement ;;
    *) exit 64 ;;
esac
out=$pin/$2
mkdir "$out"
tool=${TLAPS_TOOL:?supply a directory matching the 14 successor tool pins}
case ${PIN_PROOF_BUDGET:-normal} in
    normal) limit=180; stretch=1 ;;
    extended) limit=420; stretch=6 ;;
    *) exit 64 ;;
esac
lock=publication/pre-rust-89-candidate/nonvacuity/base/successor/tlaps/tool-successor.sha256
(cd "$tool" && sha256sum -c -) < "$lock" > "$out/tool-check"
awk '/^MemAvailable:/{ok=$2>=1572864} END{exit !ok}' /proc/meminfo
work=$(mktemp -d "$out/work.XXXXXX")
trap 'rm -rf "$work"' EXIT
cp "$pin/source/proof/"*.tla "$work/"
if [ "$1" = without ]; then cp "$pin/source/drop/P4Agreement.tla" "$work/"; fi
(cd "$work" && sha256sum *.tla) > "$out/source.sha256"
case ${PIN_PROOF_LIMIT:-resident} in
    resident) set -- systemd-run --user --scope --quiet -p MemoryMax=512M -p MemorySwapMax=0
              inner_limit=env ;;
    address) set -- ; inner_limit='prlimit --as=536870912 --' ;;
    *) exit 64 ;;
esac
rc=0
"$@" bwrap --unshare-all --hostname fixture --die-with-parent --clearenv \
  --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/bin /bin --ro-bind /etc /etc \
  --proc /proc --dev /dev --tmpfs /tmp --ro-bind "$tool" /tool --bind "$work" /work \
  --chdir /work --setenv HOME /tmp --setenv TMPDIR /tmp --setenv LC_ALL C \
  --setenv PATH /usr/bin:/bin --setenv TZ UTC -- timeout -k 5 "$limit" \
  nice -n 12 $inner_limit /tool/bin/tlapm --strict --threads 1 --nofp \
  --stretch "$stretch" --timing --cache-dir .tlacache "$module.tla" > "$work/stdout" 2> "$work/stderr" || rc=$?
for stream in stdout stderr; do
    sed -e 's@/work/@./@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' "$work/$stream" > "$out/$stream"
done
printf '%s\n' "$rc" > "$out/exit"
exit "$rc"
