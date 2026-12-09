#!/bin/bash
# Build a private handoff dossier from a stopped candidate. Never launch Java.
set -euo pipefail
umask 077
export LC_ALL=C TZ=UTC
[[ $# = 2 && $1 =~ ^[a-z0-9][a-z0-9-]*$ && $2 =~ ^[a-z0-9][a-z0-9-]*$ ]]
base=$HOME/.local/state/licium/tlc-recovery/peer3-resumed
previous=$base/$1
out=$base/candidate-$2
stamp=26-12-05-06-33-01
state=$previous/work/states/$stamp
[[ -f $previous/harness-exit && $(<"$previous/disposition") != normal-complete ]]
if pgrep -x 'java|tlapm|go|z3' >/dev/null; then exit 75; fi
[[ $(stat -c %a "$previous") = 700 && ! -L $previous && -d $state && ! -L $state ]]
mkdir -- "$out"
(cd "$previous/capture" && sha256sum --strict -c capture.sha256) > "$out/capture-check"
grep '^Checkpointing completed at (' "$previous/capture/stdout" | tail -1 > "$out/checkpoint-banner"
for f in queue.chkpt P4Judge-0.chkpt P4Judge.st.chkpt vars.chkpt P4Judge-0.st; do
    [[ -f $state/$f && ! -L $state/$f ]]
done
mapfile -t header < <(od --endian=big -An -N20 -tu4 "$state/queue.chkpt" | xargs -n1)
[[ ${#header[@]} = 5 ]]
queue=${header[0]}
lo=${header[1]}
hi=${header[2]}
(( lo>0 && hi>lo && queue>0 && hi-lo<100000 ))
for ((i=lo-1; i<hi; i++)); do [[ -s $state/$i && -f $state/$i && ! -L $state/$i ]]; done
read -r pos next < <(od --endian=big -An -N16 -tu8 "$state/P4Judge-0.chkpt")
length=$(stat -c %s "$state/P4Judge-0.st")
(( pos>0 && next>0 && pos<=length && next<=length ))
[[ -z $(find "$state" ! -type d ! -type f -print -quit) ]]
(cd "$state" && find . -type f -print0 | sort -z | xargs -0 -r sha256sum) > "$out/files.sha256"
[[ -s $out/files.sha256 ]]
printf 'source_id=%s\nqueue=%s\nlo=%s\nhi=%s\nfiles=%s\nallocated_kib=%s\nmanifest_sha256=%s\n' \
    "$1" "$queue" "$lo" "$hi" "$(wc -l < "$out/files.sha256")" \
    "$(du -sk "$state" | cut -f1)" "$(sha256sum "$out/files.sha256" | cut -d' ' -f1)" > "$out/handoff"
sync -f "$out"
