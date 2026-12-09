#!/bin/sh
# One prospective original-setting P4LocalSuccess attempt. From repository root.
set -eu

[ "$#" -eq 2 ] && [ "$1" = --drained ] || {
  echo 'usage: sh model/prepublic-p4-npeer/isolated-final/run-once.sh --drained TOOL_TLAPS_DIRECTORY' >&2
  exit 2
}

d=model/prepublic-p4-npeer/isolated-final
source_dir=publication/pre-rust-89-candidate/nonvacuity
bundle=$d/capture
out=$bundle/P4LocalSuccess
tool=$(cd "$2" && pwd -P)

[ ! -e "$bundle" ] && [ ! -L "$bundle" ] || {
  echo 'canonical capture already exists; no retry or overwrite' >&2
  exit 73
}

pressure_low() {
  awk '/^MemAvailable:/ {ok=($2 >= 2560000)} END {exit !ok}' /proc/meminfo &&
  awk '/^full / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); ok=(a<1 && b<2)} END {exit !ok}' /proc/pressure/memory &&
  awk '/^some / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); ok=(a<10 && b<10)} END {exit !ok}' /proc/pressure/cpu
}

# Two low-pressure samples are admission checks, not a proof of isolation.
pressure_low || { echo 'host pressure too high at first sample' >&2; exit 75; }
sleep 30
pressure_low || { echo 'host pressure too high at second sample' >&2; exit 75; }

# Verify the frozen archive, overlay, and pinned TLAPM/backends before claiming the one attempt.
sh "$source_dir/verify-base.sh" >/dev/null
tool_pins=$PWD/$source_dir/base/successor/tlaps/tool-successor.sha256
(cd "$tool" && sha256sum -c "$tool_pins") >/dev/null
pressure_low || { echo 'host pressure rose before attempt' >&2; exit 75; }

mkdir "$bundle" || { echo 'canonical capture claimed by another process' >&2; exit 73; }
mkdir "$out"
printf '%s\n' 'original-setting; exactly one P4LocalSuccess child; no stretch' > "$out/mode"
printf '%s\n' 'operator supplied --drained; competing work not machine-verifiable' > "$out/drain-attestation"
sh "$source_dir/verify-base.sh" > "$out/source-check"
(cd "$tool" && sha256sum -c "$tool_pins") > "$out/tool-check"
sha256sum "$source_dir/verify-base.sh" "$source_dir/prove.sh" \
  model/prepublic-p4-npeer/run-n2.sh "$d/run-once.sh" \
  "$source_dir/base/successor/tlaps/tool-successor.sha256" > "$out/code-and-pin-files.sha256"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$source_dir/base/successor/tlaps/proofs/"*.tla "$work/"
(cd "$work" && sha256sum ./*.tla) > "$out/inputs.sha256"
printf '%s\n' 'wall-limit-seconds=120' \
  'tlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache P4LocalSuccess.tla' > "$out/settings"
printf '%s\n' 'fresh scratch; fresh .tlacache; bwrap unshare-net; fixed source and tool pins' >> "$out/settings"

capture_resources() {
  dest=$1
  sed -n '/^MemAvailable:/p' /proc/meminfo > "$dest/memavailable"
  cp /proc/pressure/cpu "$dest/cpu-psi"
  cp /proc/pressure/memory "$dest/memory-psi"
}
mkdir "$out/start-resources" "$out/end-resources"
capture_resources "$out/start-resources"
t0=$(date +%s)
rc=0
(
  cd "$work"
  bwrap --unshare-net --die-with-parent --ro-bind /usr /usr --symlink usr/bin /bin \
    --symlink usr/lib /lib --ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp \
    --ro-bind "$tool" /tool --bind "$work" /work --chdir /work --clearenv \
    --setenv LC_ALL C --setenv PATH /usr/bin:/bin --setenv HOME /tmp \
    --setenv TMPDIR /tmp --setenv TZ UTC \
    -- timeout --kill-after=5s 120s /tool/bin/tlapm --strict --threads 1 --nofp \
    --timing --cache-dir .tlacache P4LocalSuccess.tla
) > "$out/raw-stdout" 2> "$out/raw-stderr" || rc=$?
printf '%s\n' "$rc" > "$out/exit"
printf '%s\n' "$(($(date +%s) - t0))" > "$out/elapsed-seconds"
capture_resources "$out/end-resources"
for f in stdout stderr; do
  sed -e 's@/work/@./@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' \
    "$out/raw-$f" > "$out/$f"
done
{
  grep -nF 'total obligations' "$out/stdout" || :
  grep -nE 'All [0-9]+ obligations proved|[0-9]+/[0-9]+ obligations failed|Could not prove or check|File "\./P4LocalSuccess.tla"' "$out/stderr" || :
} > "$out/obligation-index"

if [ "$rc" -eq 0 ] &&
  grep -qxF '(* module "P4LocalSuccess": 218 total obligations *)' "$out/stdout" &&
  grep -qxF '[INFO]: All 217 obligations proved.' "$out/stderr"; then
  printf '%s\n' 'closed: original-setting LocalSuccess only' > "$out/verdict"
else
  printf '%s\n' 'unproved: no further attempt under this package' > "$out/verdict"
  exit 1
fi
