#!/bin/sh
# From repository root, only in an assigned serial proof slot.
# Standalone checks at the original settings, or one labeled differential.
set -eu
mode=${1:?original-three, stretch-local, or stretch-effective required}
case $mode in original-three|stretch-local|stretch-effective) ;; *) exit 2 ;; esac
source_dir=publication/pre-rust-89-candidate/nonvacuity
tool=$(cd "${2:?pinned TLAPS directory required}" && pwd -P)
out=${3:?fresh evidence directory required}
mkdir -p "$(dirname "$out")"
mkdir "$out"
out=$(cd "$out" && pwd -P)
sh "$source_dir/verify-base.sh" > "$out/source-check"
tool_pins="$PWD/$source_dir/base/successor/tlaps/tool-successor.sha256"
(cd "$tool" && sha256sum -c "$tool_pins") > "$out/tool-check"
printf '%s\n' "$mode" > "$out/mode"

guard() {
  awk '/^MemAvailable:/ {found=($2>=2560000); print $1,$2,$3} END {exit !found}' /proc/meminfo
  awk '/^full / {a=$2; b=$3; sub(/^[^=]*=/,"",a); sub(/^[^=]*=/,"",b); found=(a<1 && b<2); print $1,$2,$3} END {exit !found}' /proc/pressure/memory
}

run_one() (
  mod=$1 generated=$2 proved=$3 limit=$4
  shift 4
  dest="$out/$mod"
  mkdir "$dest" || exit 73
  if ! guard > "$dest/start-resources"; then
    printf '%s\n' 'not-run: resource guard' > "$dest/verdict"
    exit 75
  fi
  printf 'wall-limit-seconds=%s\n' "$limit" > "$dest/settings"
  printf 'tlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache %s\n' "$* $mod.tla" >> "$dest/settings"
  work=$(mktemp -d) || exit 73
  trap 'rm -rf "$work"' EXIT
  cp "$source_dir/base/successor/tlaps/proofs/"*.tla "$work/" || exit 74
  t0=$(date +%s)
  rc=0
  bwrap --unshare-net --die-with-parent --ro-bind /usr /usr --symlink usr/bin /bin \
    --symlink usr/lib /lib --ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp \
    --ro-bind "$tool" /tool --bind "$work" /work --chdir /work --clearenv \
    --setenv LC_ALL C --setenv PATH /usr/bin:/bin --setenv HOME /tmp --setenv TMPDIR /tmp --setenv TZ UTC \
    -- timeout --kill-after=5s "${limit}s" /tool/bin/tlapm --strict --threads 1 --nofp --timing \
    --cache-dir .tlacache "$@" "$mod.tla" > "$work/stdout" 2> "$work/stderr" || rc=$?
  # Preserve all lines; normalize only the work/tool/temp path prefixes.
  for f in stdout stderr; do
    sed -e 's@/work/@./@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' "$work/$f" > "$dest/$f" || exit 74
  done
  printf '%s\n' "$rc" > "$dest/exit"
  printf '%s\n' "$(($(date +%s) - t0))" > "$dest/elapsed-seconds"
  guard > "$dest/end-resources" || :
  if [ "$rc" = 0 ] && grep -qxF "(* module \"$mod\": $generated total obligations *)" "$work/stdout" &&
    grep -qxF "[INFO]: All $proved obligations proved." "$work/stderr"; then
    printf '%s\n' 'all target obligations reported closed' > "$dest/verdict"
  else
    printf '%s\n' 'target did not reproduce expected counts and exit' > "$dest/verdict"
    exit 1
  fi
)

case $mode in
  original-three)
    all=0
    for item in 'P4Agreement 111' 'P4IndependentHistories 46' 'P4EffectiveCut 43'; do
      rc=0
      count=${item##* }
      run_one "${item% *}" "$count" "$count" 120 || rc=$?
      case $rc in 0) ;; 1) all=1 ;; *) exit "$rc" ;; esac
    done
    exit "$all" ;;
  stretch-local)
    run_one P4LocalSuccess 218 217 240 --stretch 2 ;;
  stretch-effective)
    run_one P4EffectiveCut 43 43 240 --stretch 2 ;;
esac
