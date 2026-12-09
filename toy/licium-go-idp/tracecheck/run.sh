#!/bin/sh
# Validates and checks one JSONL trace with the frozen MultiHead module.
set -eu
umask 077
export LC_ALL=C LANG=C TZ=UTC
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS JDK_JAVA_OPTIONS

trace=${1:?usage: sh run.sh TRACE.jsonl NEW_OUTPUT_DIR}
out=${2:?usage: sh run.sh TRACE.jsonl NEW_OUTPUT_DIR}
repo=$(git rev-parse --show-toplevel)
trace=$(realpath -- "$trace")
out=$(realpath -m -- "$out")
case "$out/" in "$repo"/toy/licium-go-idp/tracecheck/runs/*/) ;; *)
	printf '%s\n' 'output must be a new child of toy/licium-go-idp/tracecheck/runs/' >&2
	exit 64 ;;
esac
[ -f "$trace" ] || { printf '%s\n' 'trace file is missing' >&2; exit 66; }
[ ! -e "$out" ] || { printf '%s\n' 'output directory must be new' >&2; exit 73; }
mkdir -p "$(dirname -- "$out")"
mkdir "$out"

here=$repo/toy/licium-go-idp/tracecheck
cache=${LICIUM_TLC_TOOLS:-${XDG_CACHE_HOME:-$HOME/.cache}/licium-tlc-s3}
jar=$cache/tla2tools-1.7.4.jar
java=$cache/jre/bin/java
pin=$repo/model/prepublic-multihead-tlaps/original/tools.sha256
cp -- "$trace" "$out/trace.jsonl"
cp -- "$here/TraceCheck.tla" "$here/TraceCheck.cfg" "$out/"
cp -- "$repo/model/prepublic-multihead/MultiHead.tla" "$out/"
(cd "$repo" && sha256sum -c "$here/source.sha256") >"$out/source-check.stdout"
(cd "$cache" && sha256sum -c "$pin") >"$out/tool-check.stdout"
(cd "$repo" && sha256sum \
	toy/licium-go-idp/tracecheck/run.sh \
	toy/licium-go-idp/tracecheck/check-trace.sh \
	toy/licium-go-idp/tracecheck/trace2tla.jq \
	toy/licium-go-idp/tracecheck/TraceCheck.tla \
	toy/licium-go-idp/tracecheck/TraceCheck.cfg \
	toy/licium-go-idp/tracecheck/source.sha256) >"$out/inputs.sha256"

# jq slurp mode enforces one strict schema-checked JSON value per line and
# writes an explicit TraceData module. No shell interpolation enters TLA.
line_no=0
: >"$out/converter.stderr"
while IFS= read -r line || [ -n "$line" ]; do
	line_no=$((line_no + 1))
	[ -n "$line" ] || { printf 'blank JSONL row: %s\n' "$line_no" >&2; exit 65; }
	printf '%s\n' "$line" | jq -e -s 'length == 1 and (.[0] | type == "object")' \
		>/dev/null 2>>"$out/converter.stderr"
	printf '%s\n' "$line" | jq --stream -s '
		[.[] | select(length == 2) | .[0] | tojson] as $paths |
		if ($paths | unique | length) == ($paths | length) then true
		else error("duplicate JSON object key") end' \
		>/dev/null 2>>"$out/converter.stderr"
done <"$out/trace.jsonl"
[ "$line_no" -gt 0 ] || { printf '%s\n' 'empty trace' >&2; exit 65; }
(cd "$out" && jq -r -e -s -f "$here/trace2tla.jq" trace.jsonl \
	>TraceData.tla 2>>converter.stderr)
(cd "$out" && sha256sum MultiHead.tla TraceCheck.tla TraceCheck.cfg TraceData.tla) >"$out/model-copies.sha256"
expected=$(awk '$2 == "model/prepublic-multihead/MultiHead.tla" {print $1}' "$here/source.sha256")
copied=$(sha256sum "$out/MultiHead.tla" | awk '{print $1}')
[ -n "$expected" ] && [ "$expected" = "$copied" ]
(cd "$out" && sha256sum trace.jsonl TraceData.tla) >"$out/trace-and-data.sha256"

cat >"$out/command.txt" <<'EOF'
bwrap --unshare-all --die-with-parent --new-session --hostname licium-toy-trace \
  --cap-drop ALL --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib \
  --ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp \
  --ro-bind "$cache" /tool --bind "$out" /work --chdir /work --clearenv \
  --setenv PATH /usr/bin:/bin --setenv LC_ALL C --setenv LANG C --setenv TZ UTC \
  --setenv HOME /tmp --setenv TMPDIR /tmp \
  /usr/bin/timeout --kill-after=5s 120s /tool/jre/bin/java \
    -XX:+UseSerialGC -XX:ActiveProcessorCount=1 -Xms32m -Xmx256m -Xss4m \
    -cp /tool/tla2tools-1.7.4.jar tlc2.TLC -workers 1 -seed 1 -fp 0 \
    -metadir states -config TraceCheck.cfg TraceCheck.tla
EOF
if [ -n "${LICIUM_TLC_TOOLS:-}" ]; then
	printf '%s\n' 'tool-location=LICIUM_TLC_TOOLS' >>"$out/command.txt"
else
	printf '%s\n' 'tool-location=default licium-tlc-s3 cache' >>"$out/command.txt"
fi
printf 'jar-sha256=' >>"$out/command.txt"
sha256sum "$jar" | awk '{print $1}' >>"$out/command.txt"
rc=0
bwrap --unshare-all --die-with-parent --new-session --hostname licium-toy-trace \
	--cap-drop ALL --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib \
	--ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp \
	--ro-bind "$cache" /tool --bind "$out" /work --chdir /work --clearenv \
	--setenv PATH /usr/bin:/bin --setenv LC_ALL C --setenv LANG C --setenv TZ UTC \
	--setenv HOME /tmp --setenv TMPDIR /tmp \
	/usr/bin/timeout --kill-after=5s 120s /tool/jre/bin/java \
		-XX:+UseSerialGC -XX:ActiveProcessorCount=1 -Xms32m -Xmx256m -Xss4m \
		-cp /tool/tla2tools-1.7.4.jar tlc2.TLC -workers 1 -seed 1 -fp 0 \
		-metadir states -config TraceCheck.cfg TraceCheck.tla >"$out/tlc.stdout" 2>&1 || rc=$?
printf '%s\n' "$rc" >"$out/exit-status"
exit "$rc"
