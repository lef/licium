#!/usr/bin/env bash
# Observe only fresh full14 raw logs. Never invoke the W5/W6 slot drivers.
set -euo pipefail
umask 027
export PATH=/usr/bin:/bin LC_ALL=C LANG=C TZ=UTC
repo=$(pwd -P)
here=$repo/model/prepublic-p4-full14
p4=$repo/model/core-reference-semantics-preparation/cycle-01/p4
q=$p4/ops/qualification
pre=$q/batch-14/preflight/reproduction14-successor-20261201
map=$q/batch-14/preflight/reproduction14-20261009-01/reproduction-cases.tsv
base=$pre/PRIMARY-BASELINE.tsv
observer=$q/observer-bookkeeping-20261009-01/corrected-observer-20261201/ops/observe.sh
recorder=$q/record-command.sh
id=${1:?raw run ID required}
batch=${2:?unique observer batch ID required}
[[ $id =~ ^[a-zA-Z0-9_-]+$ && $batch =~ ^[a-zA-Z0-9_-]+$ && $# == 2 ]]
raw=$here/runs/$id
[[ -f $raw/end.utc ]]
out=$raw/observer/$batch
mkdir -p "$raw/observer"
mkdir "$out"
mkdir "$out/cases"

head=$(<"$raw/head")
date -u +%FT%T.%NZ > "$out/start.utc"
printf '%s\n' "$repo" > "$out/cwd"
source_blob=$(git rev-parse "$head:${pre#"$repo/"}/final-observer-source.sha256")
tool_blob=$(git rev-parse "$head:${pre#"$repo/"}/final-observer-tool.tsv")
printf '%s\t%s\n' source "$source_blob" tool "$tool_blob" > "$out/manifest-blobs.tsv"
git cat-file blob "$source_blob" > "$out/qualified-source.tsv"
git cat-file blob "$tool_blob" > "$out/qualified-tool.tsv"
sha256sum "$here/observe-full14.sh" > "$out/observer-runner.sha256"
awk -F '\t' '{ print $1 "  " $2 }' "$out/qualified-source.tsv" > "$out/qualified-source.sha256"
awk -F '\t' '{ print $1 "  " $2 }' "$out/qualified-tool.tsv" > "$out/qualified-tool.sha256"
sha256sum -c "$out/qualified-source.sha256" > "$out/source-check.before"
sha256sum -c "$out/qualified-tool.sha256" > "$out/tool-check.before"
printf '%s\n' $'case\tsearch_rc\tobserver_rc\trecorder_rc\tpost_binding\tseal_rc\tcompare_rc\texact_report\tfinding\thealth\tstate\tclassification' > "$out/summary.tsv"

hash() { local digest; digest=$(sha256sum -- "$1"); printf '%s' "${digest%% *}"; }

while IFS=$'\t' read -r order case_id _cfg _digest _entry _mode _fault _target _dup _invariant _rc _kind _prior _prior_case expect_rel; do
    [[ $order != order ]] || continue
    run=$raw/cases/$case_id
    dst=$out/cases/$case_id
    mkdir "$dst"
    if [[ ! -f $run/exit ]] || [[ -f $run/guard ]]; then
        printf '%s\t-\t-\t-\t-\t-\t-\t-\t-\t-\t-\tRAW_NOT_COMPLETED\n' "$case_id" >> "$out/summary.tsv"
        continue
    fi
    raw_rc=$(<"$run/exit")
    baseline=$(awk -F '\t' -v c="$case_id" '$2==c {print $4 "\t" $8; n++} END {exit n!=1}' "$base")
    IFS=$'\t' read -r expected_rc expected_sha <<< "$baseline"
    if [[ $raw_rc != "$expected_rc" ]]; then
        printf '%s\t%s\t-\t-\t-\t-\t-\t-\t-\t-\t-\tRAW_STATUS_MISMATCH\n' "$case_id" "$raw_rc" >> "$out/summary.tsv"
        continue
    fi
    expect=$q/observer-real-trace/$expect_rel
    [[ $(hash "$expect") == "$expected_sha" ]]
    sha256sum -c "$run/output.sha256" > "$dst/raw-check.before"
    rec=$dst/record
    mkdir "$rec"
    cp -- "$expect" "$dst/expected.stdout"
    # Inputs to this particular observation in addition to the reviewed
    # fixed CLI, helpers, and oracle. The manifest binds every byte directly.
    cp -- "$out/qualified-source.tsv" "$dst/source.tsv"
    for input in "$run/stdout" "$run/stderr" "$run/exit" "$run/command.shell" \
        "$run/time.txt" "$run/process-group.after" "$raw/source/$case_id.cfg" \
        "$raw/source.sha256" "$run/output.sha256" "$dst/expected.stdout"; do
        printf '%s\t%s\n' "$(hash "$input")" "$input"
    done >> "$dst/source.tsv"
    rid=full14-observe-$case_id
    printf 'record_id\texpected_raw_exit\tsource_manifest_sha256\ttool_manifest_sha256\n%s\t0\t%s\t%s\n' \
        "$rid" "$(hash "$dst/source.tsv")" "$(hash "$out/qualified-tool.tsv")" > "$rec/index.tsv"
    rec_rc=0
    "$recorder" "$rec" "$rid" "$dst/source.tsv" "$out/qualified-tool.tsv" -- \
        /usr/bin/prlimit --as=268435456 --cpu=60 --fsize=8388608 --core=0 -- \
        /usr/bin/timeout --signal=TERM --kill-after=7s 90s /bin/sh "$observer" "$case_id" "$raw_rc" "$run/stdout" \
        > "$dst/recorder.stdout" 2> "$dst/recorder.stderr" || rec_rc=$?
    printf '%s\n' "$rec_rc" > "$dst/recorder.exit"
    obs_rc=MISSING post=MISSING seal_rc=0 compare_rc=0 exact=NO classification=INCONCLUSIVE
    sealed=$rec/$rid
    if [[ -f $sealed/seal.sha256 ]]; then
        (cd "$sealed" && sha256sum -c seal.sha256) > "$dst/seal-check" 2>&1 || seal_rc=$?
    else
        seal_rc=1
    fi
    [[ ! -f $sealed/raw_exit ]] || obs_rc=$(<"$sealed/raw_exit")
    [[ ! -f $sealed/post_binding ]] || post=$(<"$sealed/post_binding")
    /bin/sh "$pre/compare-w5-report.sh" "$dst/expected.stdout" "$sealed/stdout" \
        > "$dst/compare.stdout" 2> "$dst/compare.stderr" || compare_rc=$?
    printf '%s\n' "$compare_rc" > "$dst/compare.exit"
    if cmp -s "$dst/expected.stdout" "$sealed/stdout"; then exact=YES; fi
    IFS=$'\t' read -r finding health state < <(awk -F '\t' 'NR==1 && NF==10 {print $5 "\t" $7 "\t" $9; found=1} END {if(!found) print "-\t-\t-"}' "$sealed/stdout" 2>/dev/null || printf -- '-\t-\t-\n')
    if [[ $rec_rc == 0 && $obs_rc == 0 && $post == MATCH && $seal_rc == 0 && $compare_rc == 0 && ! -s $sealed/stderr ]]; then
        classification=FROZEN_CONTRACT_MATCH
    fi
    sha256sum -c "$run/output.sha256" > "$dst/raw-check.after"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$case_id" "$raw_rc" "$obs_rc" "$rec_rc" "$post" "$seal_rc" "$compare_rc" "$exact" "$finding" "$health" "$state" "$classification" \
        >> "$out/summary.tsv"
done < "$map"
sha256sum -c "$out/qualified-source.sha256" > "$out/source-check.after"
sha256sum -c "$out/qualified-tool.sha256" > "$out/tool-check.after"
date -u +%FT%T.%NZ > "$out/end.utc"
