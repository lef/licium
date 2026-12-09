#!/bin/sh
# Private evidence only. Parent chooses a persistent parent outside scratch.
set -eu
umask 077
[ "$#" -ge 2 ] || exit 64
out=$1
shift
case $out in ''|-) exit 64;; /*) ;; *) out=$PWD/$out;; esac
mkdir -- "$out" || exit 73
# Opening a receipt is a precondition, not an afterthought to child success.
exec 3>"$out/stdout" 4>"$out/stderr"
printf '%s\n' 'no terminal receipt yet' > "$out/pending"
rc=0
# Apply stream redirection inside the subject, not to the waiting shell's
# command: dash can otherwise put its own signal diagnostic in subject stderr.
{ (exec >&3 2>&4; exec 3>&- 4>&-; exec "$@") || rc=$?; } 2>"$out/recorder-stderr"
exec 3>&- 4>&-
(cd "$out" && sha256sum stdout stderr > streams.sha256 && sha256sum --quiet -c streams.sha256)
printf '%s\n' "$rc" > "$out/exit.new"
mv -- "$out/exit.new" "$out/exit"
rm -- "$out/pending"
exit "$rc"
