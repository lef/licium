#!/bin/sh
# shellcheck shell=sh
# Purpose: acquire exact third-party TLC/JRE artifacts without changing host configuration.
# Contract: PLAN.md; outputs are append-only invocation directories.
set -eu
out=${1:?fresh output directory required}
[ ! -e "$out" ] || exit 64
mkdir -p "$out"
exec >"$out/acquisition.log" 2>&1
record_exit() {
    acquisition_status=$?
    printf '%s\n' "$acquisition_status" >"$out/exit-status"
}
trap record_exit 0
cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/licium-tlc-s3
mkdir -p "$cache"
jre_archive=$cache/temurin-17.0.20.1_1-aarch64-jre.tar.gz
jar=$cache/tla2tools-1.7.4.jar
jre_url=https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.20.1%2B1/OpenJDK17U-jre_aarch64_linux_hotspot_17.0.20.1_1.tar.gz
jar_url=https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar
download() {
    [ -f "$2" ] || curl --fail --silent --show-error --location --proto '=https' \
        --max-time 60 --max-filesize 54525952 "$1" --output "$2"
}
download "$jre_url" "$jre_archive"
printf '%s  %s\n' b8efcd5acc9109fe8d35bed132499643048a257b4f6042906ece37d03c839d77 "$jre_archive" | sha256sum -c -
download "$jar_url" "$jar"
printf '%s  %s\n' bee4a54f3ee3d4afc347c3240ec2d9e93b075104 "$jar" | sha1sum -c -
[ "$(wc -c <"$jre_archive")" -eq 45989435 ]
[ "$(wc -c <"$jar")" -eq 2274532 ]
if [ ! -d "$cache/jre" ]; then
    mkdir "$cache/jre"
    tar -xzf "$jre_archive" --strip-components=1 --no-same-owner --no-same-permissions -C "$cache/jre"
fi
printf 'component\turl\tsha256\n' >"$out/artifacts.tsv"
printf 'jre\t%s\t%s\n' "$jre_url" "$(sha256sum "$jre_archive" | awk '{print $1}')" >>"$out/artifacts.tsv"
printf 'tlc\t%s\t%s\n' "$jar_url" "$(sha256sum "$jar" | awk '{print $1}')" >>"$out/artifacts.tsv"
printf '%s\n' "$cache" >"$out/cache-path"
find "$cache/jre" -type f -exec sha256sum {} + | LC_ALL=C sort >"$out/runtime-files.sha256"
printf '%s\n' ACQUISITION_COMPLETE
