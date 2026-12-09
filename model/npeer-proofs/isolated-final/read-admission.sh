#!/bin/sh
# Read only the canonical fresh and historical captures. No jobs or writes.
set -eu
export LC_ALL=C GIT_OPTIONAL_LOCKS=0 GIT_NO_REPLACE_OBJECTS=1

n=model/prepublic-p4-npeer
d=$n/isolated-final
cap=$d/capture/P4LocalSuccess
base=publication/pre-rust-89-candidate/nonvacuity
archive=publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz
proof=$base/base/successor/tlaps/proofs
pins=$base/base/successor/tlaps/tool-successor.sha256
old=$n/evidence/proof-other-original
stretch=$n/evidence/proof-stretch-effective

refuse() { printf 'N2 admission refused: %s\n' "$1" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse 'from repository root, run this reader without arguments'

# A canonical name is not enough if it is a symlink to another capture.
no_links() (
  path=$1
  while :; do
    [ ! -L "$path" ] || refuse "symlink at $path"
    case $path in */*) path=${path%/*} ;; *) break ;; esac
  done
)
require_file() { no_links "$1" && [ -f "$1" ] && [ -s "$1" ] || refuse "missing or non-regular input: $1"; }

no_links "$cap"
[ -d "$cap" ] || refuse 'canonical cold capture/P4LocalSuccess is absent (no N2)'
prefix=$(git rev-parse --show-prefix) || refuse 'repository root not available'
[ -z "$prefix" ] || refuse 'run from repository root'

matches() { cmp -s - "$1" || refuse "bytes differ: $1"; }
hash_is() (
  require_file "$2"
  sum=$(sha256sum "$2") || refuse "cannot hash $2"
  [ "${sum%% *}" = "$1" ] || refuse "pinned SHA-256 mismatch: $2"
)
from_archive() (
  require_file "$2"
  # The archive SHA-256 is pinned first; the member must equal nonempty bytes.
  tar -xOf "$archive" "./$1" | matches "$2"
)

for name in mode drain-attestation source-check tool-check code-and-pin-files.sha256 inputs.sha256 \
    settings raw-stdout raw-stderr stdout stderr exit elapsed-seconds obligation-index verdict \
    start-resources/memavailable start-resources/cpu-psi start-resources/memory-psi \
    end-resources/memavailable end-resources/cpu-psi end-resources/memory-psi; do
  require_file "$cap/$name"
done
printf '%s\n' 'original-setting; exactly one P4LocalSuccess child; no stretch' | matches "$cap/mode"
printf '%s\n' 'operator supplied --drained; competing work not machine-verifiable' | matches "$cap/drain-attestation"
printf '%s\n' 'wall-limit-seconds=120' \
  'tlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache P4LocalSuccess.tla' \
  'fresh scratch; fresh .tlacache; bwrap unshare-net; fixed source and tool pins' | matches "$cap/settings"
printf '%s\n' 'closed: original-setting LocalSuccess only' | matches "$cap/verdict"
awk 'NR == 1 && /^[0-9]+$/ { ok=1 } END { exit !(NR==1 && ok) }' "$cap/elapsed-seconds" || refuse 'invalid elapsed seconds'

hash_is dfb1bc803382e29d89d16981b787388207933301dc4e40b3107e58c9f40f768b "$archive"
hash_is b4519e61c3962c809bc61aeb20d8f5ff7fc3bf3352479ab874717edf4e1e69ae "$base/verify-base.sh"
hash_is 642d8929c4c40294aa8c64440714b73ac857419b42fe104e762ef12647095756 "$base/prove.sh"
hash_is cea832868955422272786877df735eda9c8a44578fc51cb1c4751280a08d0bec "$n/run-n2.sh"
hash_is b9bec7bc2aad33d7f9b2cb191e2fbb3114790d5ece579b61ac0479b460655282 "$d/run-once.sh"
hash_is f0cd9688fc51b1107ca463d67f2305c38db8d6a5f3f020472aca3d5a93b13503 "$pins"
hash_is f2b90a976d8cc32d4cfc165decef450bc334911a74bd0d7f10e7529603fa064a "$n/run-proof-followups.sh"
sha256sum "$base/verify-base.sh" "$base/prove.sh" "$n/run-n2.sh" "$d/run-once.sh" "$pins" | matches "$cap/code-and-pin-files.sha256"
from_archive successor/tlaps/tool-successor.sha256 "$pins"

proof_manifest() (
  for f in P4Agreement.tla P4Candidate.tla P4EffectiveCut.tla P4IndependentHistories.tla P4Inputs.tla P4LocalSuccess.tla; do
    from_archive "successor/tlaps/proofs/$f" "$proof/$f"
    sum=$(sha256sum "$proof/$f") || refuse "cannot hash copied proof source $f"
    printf '%s  ./%s\n' "${sum%% *}" "$f"
  done
)
proof_manifest | matches "$cap/inputs.sha256"
from_archive tlc/P4Candidate.tla "$base/base/tlc/P4Candidate.tla"
from_archive tlc/P4Inputs.tla "$base/base/tlc/P4Inputs.tla"
overlay=$base/base/successor/tlaps/lineage/three-spans.diff
from_archive successor/tlaps/lineage/three-spans.diff "$overlay"
cmp -s "$base/base/tlc/P4Candidate.tla" "$proof/P4Candidate.tla" || refuse 'proof/concrete Candidate differs'
diff -U0 --label P4Inputs.original --label P4Inputs.overlay "$base/base/tlc/P4Inputs.tla" "$proof/P4Inputs.tla" | matches "$overlay"

source_check() {
  printf '%s\n' "$archive: OK" \
    'All copied inputs match archive; Candidate identical; Inputs differs in exactly the published three spans.' | matches "$1"
}
tool_check() { sed 's/^[^ ]*  //; s/$/: OK/' "$pins" | matches "$1"; }
source_check "$cap/source-check"
tool_check "$cap/tool-check"

for stream in stdout stderr; do
  sed -e 's@/work/@./@g' -e 's@/tool/@tool/@g' -e 's@/tmp/@tmp/@g' "$cap/raw-$stream" | matches "$cap/$stream"
done
{
  grep -nF 'total obligations' "$cap/stdout" || :
  grep -nE 'All [0-9]+ obligations proved|[0-9]+/[0-9]+ obligations failed|Could not prove or check|File "\./P4LocalSuccess.tla"' "$cap/stderr" || :
} | matches "$cap/obligation-index"

closed() (
  receipt=$1 module=$2 generated=$3 checked=$4 prefix=$5
  printf '0\n' | matches "$receipt/exit"
  if [ "$(grep -cF 'total obligations' "$receipt/${prefix}stdout")" != 1 ] ||
     ! grep -qxF "(* module \"$module\": $generated total obligations *)" "$receipt/${prefix}stdout"; then
    refuse "$module: bad generated marker"
  fi
  if [ "$(grep -cE 'All [0-9]+ obligations proved\.' "$receipt/${prefix}stderr")" != 1 ] ||
     ! grep -qxF "[INFO]: All $checked obligations proved." "$receipt/${prefix}stderr"; then
    refuse "$module: bad closure marker"
  fi
  rc=0
  grep -qE '\[ERROR\]|Could not prove or check|obligations failed' "$receipt/${prefix}stdout" "$receipt/${prefix}stderr" || rc=$?
  [ "$rc" = 1 ] || refuse "$module: failed or unreadable proof stream"
)
closed "$cap" P4LocalSuccess 218 217 raw-

# Recognize exactly the frozen trees in PRIOR-RECEIPTS, including the red
# original EffectiveCut record; that red record is not an input to closure.
prior_tree() (
  path=$1 commit=$2 tree=$3
  no_links "$path"
  [ -d "$path" ] || refuse "missing receipt directory: $path"
  [ "$(git rev-parse --verify "$commit:$path")" = "$tree" ] || refuse 'historical tree identity mismatch'
  objects=$(find "$path" ! -type d ! -type f -print) || refuse "cannot read receipt tree: $path"
  [ -z "$objects" ] || refuse "non-regular entry: $path"
  objects=$(cd "$path" && find . -type f -print) || refuse "cannot list current receipts: $path"
  expected=$(git ls-tree -r --name-only "$tree") || refuse "cannot list pinned receipts: $path"
  [ "$(printf '%s\n' "$expected" | sort)" = "$(printf '%s\n' "$objects" | sed 's@^\./@@' | sort)" ] || refuse "receipt paths changed: $path"
  printf '%s\n' "$expected" | while IFS= read -r f; do
    [ "$(git hash-object --no-filters -- "$path/$f")" = "$(git rev-parse --verify "$tree:$f")" ] || refuse "receipt bytes changed: $path/$f"
  done
  source_check "$path/source-check"
  tool_check "$path/tool-check"
)
prior_tree "$old" 7ea453615555034d91325588971af55ca96e1081 43e45013623b30c0602ca0ef4b64b573e527ad4b
prior_tree "$stretch" 88af6fcc6cadd5ee23432f6c6bbedb1c4a098514 7a3fa4daff9874c35182d49411dedfb72f21d190

prior_settings() (
  receipt=$1 module=$2 limit=$3 tail=$4
  printf 'wall-limit-seconds=%s\ntlapm --strict --threads 1 --nofp --timing --cache-dir .tlacache %s\n' \
    "$limit" "$tail$module.tla" | matches "$receipt/settings"
  printf '%s\n' 'all target obligations reported closed' | matches "$receipt/verdict"
)
printf '%s\n' original-three | matches "$old/mode"
printf '%s\n' stretch-effective | matches "$stretch/mode"
prior_settings "$old/P4Agreement" P4Agreement 120 ' '
prior_settings "$old/P4IndependentHistories" P4IndependentHistories 120 ' '
prior_settings "$stretch/P4EffectiveCut" P4EffectiveCut 240 '--stretch 2 '
closed "$old/P4Agreement" P4Agreement 111 111 ''
closed "$old/P4IndependentHistories" P4IndependentHistories 46 46 ''
closed "$stretch/P4EffectiveCut" P4EffectiveCut 43 43 ''

printf '%s\n' \
  'P4LocalSuccess: canonical cold capture, original settings, 218 generated / 217 closed / exit 0' \
  'P4Agreement: pinned original receipt, 111 generated / 111 closed / exit 0' \
  'P4IndependentHistories: pinned original receipt, 46 generated / 46 closed / exit 0' \
  'P4EffectiveCut: pinned --stretch 2 differential receipt, 43 generated / 43 closed / exit 0' \
  'Attribution caveat: the three older receipts did not record hashes of their post-copy scratch files.' \
  'They are attributable from the original drivers and source/tool pins, not from reconstructed scratch manifests.' \
  'Mixed-setting readback only: manual N2 admission evidence; no N2 launched and no full original-settings replay claimed.'
