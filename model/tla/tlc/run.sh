#!/bin/sh
# Portable single-worker primary14 replay, invoked from the package root.
set -eu
export LC_ALL=C LANG=C TZ=UTC MALLOC_ARENA_MAX=2
unset CDPATH JAVA_TOOL_OPTIONS JDK_JAVA_OPTIONS _JAVA_OPTIONS CLASSPATH
umask 077

die() { printf 'tlc replay: %s\n' "$*" >&2; exit 1; }
[ "$#" -eq 1 ] || die 'usage: sh tlc/run.sh NEW_OUTPUT_DIRECTORY'
case ${JAVA_HOME:-} in /*) ;; *) die 'JAVA_HOME must be absolute';; esac
case ${TLC_JAR:-} in /*) ;; *) die 'TLC_JAR must be absolute';; esac
java=$JAVA_HOME/bin/java
[ -x "$java" ] && [ -f "$TLC_JAR" ] || die 'provision Java and TLC before replay'
for tool in awk cp mkdir prlimit sha256sum timeout; do
    command -v "$tool" >/dev/null || die "missing tool: $tool"
done
package=$(pwd -P)/tlc
cd "$package" || die 'invoke from the package root'
sha256sum --check --strict source.sha256 >/dev/null || die 'pinned model/config digest mismatch'
jar_sha=$(sha256sum <"$TLC_JAR")
jar_sha=${jar_sha%% *}
[ "$jar_sha" = 936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 ] ||
    die 'TLC jar SHA-256 mismatch (expected tla2tools 1.7.4)'
version=$(timeout -k 2s 10s "$java" -version 2>&1) || die 'Java version probe failed'
case $version in
    'openjdk version "17.0.20.1"'*'Temurin-17.0.20.1+1'*) ;;
    *) die 'expected Eclipse Temurin 17.0.20.1+1';;
esac

awk -F '\t' '
    NR == 1 { if (NF != 9 || $1 != "case" || $9 != "depth") exit 1; next }
    NF != 9 || $1 !~ /^[A-Za-z0-9-]+$/ || seen[$1]++ { exit 1 }
    $1 == "N" {
        if ($2 != "P4Judge" || $3 != 0 ||
            $4 != "NormalSafety,NormalTerminalOutput" || $5 != "-" || $8 != 0) exit 1
        next
    }
    $1 !~ /^[HM]-/ || $2 != "P4Candidate" || $3 != 12 ||
    $4 !~ /^[A-Za-z]+$/ || $5 !~ /^[A-Za-z]+$/ { exit 1 }
    END { if (NR != 15 || !seen["N"]) exit 1 }
' cases.tsv || die 'invalid case matrix'

cd ..
case $1 in /*) dest=$1;; *) dest=$(pwd -P)/$1;; esac
mkdir -- "$dest" || die 'output directory must be new and its parent must exist'
out=$(cd "$dest" && pwd -P)
printf '%s\n' "$version" >"$out/java-version.txt"
printf '%s\n' "$jar_sha" >"$out/tlc-jar.sha256"
printf 'case\tactual_exit\tinvariants\tlast_action\tgenerated\tdistinct\tqueued\tdepth\n' >"$out/results.tsv"
t=$(printf '\t')

{
    IFS= read -r _
    while IFS=$t read -r id module expected invariants action generated distinct queued depth; do
        caseout=$out/$id
        mkdir "$caseout" "$caseout/model" "$caseout/tmp"
        cp -- "$package/"*.tla "$package/$id.cfg" "$caseout/model/"
        # Confirm the config selects the stated invariant(s), including both for N.
        selected=$(awk '$1 == "INVARIANT" { printf "%s%s", s, $2; s="," }' "$caseout/model/$id.cfg")
        [ "$selected" = "$invariants" ] || die "$id: invariant config mismatch"
        rc=0
        (
            cd "$caseout/model"
            exec timeout -k 5s 900s prlimit --as=2147483648 --cpu=600 --fsize=33554432 --core=0 -- \
                "$java" -Xms32m -Xmx512m -Xss4m -XX:+UseSerialGC \
                -XX:ReservedCodeCacheSize=64m -XX:MaxMetaspaceSize=128m \
                -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
                -XX:ActiveProcessorCount=1 -XX:+ExitOnOutOfMemoryError \
                "-Djava.io.tmpdir=$caseout/tmp" "-Duser.home=$caseout/tmp" \
                -jar "$TLC_JAR" -workers 1 -fp 0 -seed 1 -fpmem 0.1 \
                -metadir "$caseout/states" -config "$id.cfg" "$module.tla"
        ) </dev/null >"$caseout/stdout" 2>"$caseout/stderr" || rc=$?
        printf '%s\n' "$rc" >"$caseout/exit"
        [ "$rc" = "$expected" ] || die "$id: expected exit $expected, got $rc (see $caseout)"
        [ ! -s "$caseout/stderr" ] || die "$id: unexpected stderr"
        awk -v rc="$rc" -v inv="$invariants" -v action="$action" \
            -v g="$generated" -v d="$distinct" -v q="$queued" -v depth="$depth" '
            $0 == "TLC2 Version 2.19 of 08 August 2024 (rev: 5a47802)" { version++ }
            /^Running breadth-first search Model-Checking with fp 0 and seed 1 with 1 worker on 1 cores / { profile++ }
            /^Error:/ {
                if (rc == 12 && $0 == "Error: Invariant " inv " is violated.") violation++
                else if (rc == 12 && $0 == "Error: The behavior up to this point is:") trace++
                else bad++
            }
            /^State [0-9]+: </ { last = $0 }
            $0 == "Model checking completed. No error has been found." { complete++ }
            /^[0-9]+ states generated, [0-9]+ distinct states found, [0-9]+ states left on queue\.$/ {
                if ($1 == g && $4 == d && $8 == q) stats++
                else bad++
            }
            /^The depth of the complete state graph search is / {
                if ($0 == "The depth of the complete state graph search is " depth ".") depths++
                else bad++
            }
            /^Finished in .* at \(/ { finished++ }
            END {
                if (version != 1 || profile != 1 || stats != 1 || depths != 1 ||
                    finished != 1 || bad) exit 1
                if (rc == 0 && (complete != 1 || last != "")) exit 1
                if (rc == 12 && (complete || violation != 1 || trace != 1 ||
                    last !~ ("^State " depth ": <" action " line [0-9]+, col [0-9]+ to line [0-9]+, col [0-9]+ of module P4Candidate>$"))) exit 1
            }
        ' "$caseout/stdout" || die "$id: semantic result mismatch (see $caseout)"
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
            "$id" "$rc" "$invariants" "$action" "$generated" "$distinct" "$queued" "$depth" >>"$out/results.tsv"
        printf 'PASS %s (TLC exit %s)\n' "$id" "$rc"
    done
} <"$package/cases.tsv"
printf 'PASS P4 TLC primary14 (14/14)\n'
