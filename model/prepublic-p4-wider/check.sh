#!/bin/sh
# Read back stored evidence; no new model search.
set -eu
base=model/prepublic-p4-wider
artifact=publication/pre-rust-89-candidate/revision-02/artifact/licium-pre-rust-89-candidate.tar.gz
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
(cd "$(dirname "$artifact")" && sha256sum --quiet -c licium-pre-rust-89-candidate.tar.gz.sha256)
for f in N.cfg P4Inputs.tla P4Candidate.tla P4Expected.tla P4Judge.tla; do
    tar xOzf "$artifact" "./tlc/$f" > "$tmp/member"
    cmp "$tmp/member" "$base/cases/N/$f"
done
for d in "$base"/cases/*; do
    cmp "$base/cases/N/N.cfg" "$d/N.cfg"
    if [ "${d##*/}" != Row3 ]; then
        cmp "$base/cases/N/P4Expected.tla" "$d/P4Expected.tla"
    fi
done
for r in "$base"/runs/*; do
    [ -d "$r" ] || continue
    case_id=${r##*/}
    if [ "$case_id" = Row3-long ]; then case_id=Row3; fi
    (cd "$base/cases/$case_id" && sha256sum --quiet -c -) < "$r/inputs.sha256"
    test -f "$r/stderr"
    test -f "$r/elapsed-seconds"
    test -f "$r/limit-seconds"
done
sh "$base/summary.sh" > "$tmp/summary"
cmp "$tmp/summary" "$base/summary.tsv"
awk -F '\t' '
  $1=="N"{ok=($2==203441 && $3==68041 && $4==0 && $5==24 && $9==0 && $10=="exhausted")}
  END {exit !ok}' "$tmp/summary"
(cd "$base" && sha256sum --quiet -c SHA256SUMS)
printf '%s\n' 'Stored source pins, baseline, oracle copies and count ledger agree.'
