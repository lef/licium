#!/bin/sh
# Static verification from repository root, including the installed cache bytes.
set -eu
export LC_ALL=C
umask 077
base=model/prepublic-p4-wider-2
d=$base/jdk-compare
sha=52bc58323d9266538a6361a3cf8365fc1186dd9510d7f33f623681c4aabb7e72
jar=936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88
cache=$HOME/.cache/licium-fable-2-jre/$sha
test "$(sha256sum < "$cache/archive" | cut -d' ' -f1)" = "$sha"
work=$(mktemp -d "$d/.scratch-verify-XXXXXXXX")
trap 'rm -rf "$work"' 0
trap 'exit 1' HUP INT TERM
tar -xzf "$cache/archive" -C "$work" --no-same-owner
diff --no-dereference -qr "$work/jdk-21.0.13.1+2-jre" "$cache/jre" >/dev/null
grep -Fqx 'JAVA_RUNTIME_VERSION="21.0.13.1+2-LTS"' "$cache/jre/release"
grep -Fqx 'OS_ARCH="aarch64"' "$cache/jre/release"
test -x "$cache/jre/bin/java"
test "$(sha256sum < "$HOME/.cache/licium-tlc-s3/tla2tools-1.7.4.jar" | cut -d' ' -f1)" = "$jar"
(cd "$base/host" && sha256sum --quiet -c ../jdk-compare/row3.sha256)
test "$(wc -l < "$d/row3.sha256")" -eq 5
test "$(sha256sum < "$d/jvm-arguments" | cut -d' ' -f1)" = 8bdf45da8d16725c2f9c45da2686ec63c4de4961f70b0811ddc786383bc14bcd
awk -F '\t' '$1=="parallel768" && $2=="Row3" && $3=="Parallel" && $4==768 && $5==1800 {n++} END{exit(n!=1)}' "$base/host/plan.tsv"
printf '%s\n' "archive_sha256=$sha" 'installed_tree=archive-content-match' \
  'release=21.0.13.1+2-LTS' 'arch=aarch64' "jar_sha256=$jar" \
  'row3_inputs=5 verified' 'jdk17_plan=parallel768 Row3 Parallel 768 1800'
