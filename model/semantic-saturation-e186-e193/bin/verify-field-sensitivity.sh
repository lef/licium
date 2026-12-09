#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: field-level causal sensitivity verifier
# SPEC: specs/contract.md
# Description:field-level causal sensitivity verifier
# Globals: bounded environment overrides are documented at their use sites
# Arguments: validated by the executable usage boundary
# Outputs: deterministic artifacts and stable success or failure markers
# Returns: zero only when the declared finite contract is satisfied
# State Effects: reads repository inputs and writes only declared output or temporary paths
# Idempotency: repeated execution with fresh outputs is deterministic
set -eu
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { printf 'E186_SENSITIVITY_USAGE\n' >&2; exit 64; }
work=$1
field_filter=${2:-all}
case $field_filter in all) ;; *[!0-9]*|'') printf 'E186_SENSITIVITY_FIELD_INVALID %s\n' "$field_filter" >&2; exit 64 ;; esac
[ ! -e "$work" ] || { printf 'E186_SENSITIVITY_WORK_EXISTS\n' >&2; exit 73; }
bin=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
component=$(CDPATH='' cd -- "$bin/.." && pwd)
mkdir -p "$work"
sh "$bin/evaluate-posix.sh" "$work/baseline-posix" >/dev/null
sh "$bin/evaluate-sqlite.sh" "$work/baseline-sqlite" >/dev/null

mutate_fixture() {
    source=$1 target=$2 column=$3 selector=$4 replacement=$5
    awk -F '\t' -v OFS='\t' -v path="$source" -v column="$column" -v selector="$selector" -v replacement="$replacement" '
    NR==1{for(i=1;i<=NF;i++)if($i==column)field=i;if(!field)exit 41;print;next}
    function matches( s,n){
      n=split(selector,s,":")
      if(path~/asymmetric-edges.tsv$/)return $1==s[1]&&$2==s[2]
      if(path~/distribution-payload.tsv$/)return $2==s[1]
      if(path~/relations.tsv$/)return $1==s[1]&&$2==s[2]&&$3==s[3]
      if(path~/resolution-publications.tsv$/)return $1==s[1]&&((s[2]~/^[0-9]+$/&&$2==s[2])||($3==s[2]))
      if(path~/sequence-elements.tsv$/)return $1==s[1]&&$2==s[2]&&(n<3||$6==s[3])
      return $1==s[1]
    }
    {if(matches()){$field=replacement;changed++}print}
    END{if(changed!=1)exit 42}' "$source" >"$target"
}

fields=0; posix_changed=0; sqlite_changed=0; parity=0
witness_index=0
printf 'field_ref\tdetector_scope\tposix_changed\tsqlite_changed\tmutated_parity\n' >"$work/field-details.tsv"

normalize_without_columns() {
    input=$1 forbidden=$2 output=$3
    awk -F '\t' -v OFS='\t' -v forbidden="$forbidden" '
      NR==1{n=split(forbidden,x,",");for(i=1;i<=n;i++)drop[x[i]]=1;for(i=1;i<=NF;i++)keep[i]=!drop[$i]}
      {line="";for(i=1;i<=NF;i++)if(keep[i])line=line (line==""?"":OFS) $i;print line}' "$input" >"$output"
}

project_columns() {
    input=$1 columns=$2 output=$3
    awk -F '\t' -v OFS='\t' -v columns="$columns" '
      NR==1{
        wanted_count=split(columns,wanted,",")
        for(i=1;i<=NF;i++)column_index[$i]=i
        for(i=1;i<=wanted_count;i++)if(!(wanted[i] in column_index))exit 51
      }
      {
        line=""
        for(i=1;i<=wanted_count;i++)line=line (line==""?"":OFS) $(column_index[wanted[i]])
        print line
      }' "$input" >"$output"
}

receiver_state_relation() {
    evaluator=$1 output=$2
    : >"$output"
    if [ -d "$evaluator/distribution" ]; then
        for state in "$evaluator"/distribution/forward.peer-*.tsv "$evaluator"/distribution/reverse.peer-*.tsv; do
            [ -f "$state" ] || continue
            label=${state##*/}
            awk -v l="$label" 'BEGIN{OFS="\t"}{print l,$0}' "$state" >>"$output"
        done
    else
        for state in "$evaluator"/state.forward.peer-*.tsv "$evaluator"/state.reverse.peer-*.tsv; do
            [ -f "$state" ] || continue
            label=${state##*/}
            awk -v l="$label" 'BEGIN{OFS="\t"}{print l,$0}' "$state" >>"$output"
        done
    fi
    LC_ALL=C sort "$output" >"$output.sorted"
    mv "$output.sorted" "$output"
    [ -s "$output" ]
}

while IFS="$(printf '\t')" read -r fixture column selector replacement artifact change; do
    [ "$fixture" = fixture_path ] && continue
    witness_index=$((witness_index + 1))
    if [ "$field_filter" != all ] && [ "$witness_index" -ne "$field_filter" ]; then continue; fi
    fields=$((fields + 1))
    case_dir=$work/case-$fields
    fixture_dir=$case_dir/fixtures
    mkdir -p "$fixture_dir"
    target_name=${fixture##*/}
    for source in "$component"/fixtures/*.tsv; do
        name=${source##*/}
        if [ "$name" = "$target_name" ]; then
            mutate_fixture "$source" "$fixture_dir/$name" "$column" "$selector" "$replacement"
        else
            ln -s "$source" "$fixture_dir/$name"
        fi
    done
    LICIUM_FIXTURE_DIR=$fixture_dir sh "$bin/evaluate-posix.sh" "$case_dir/posix" >/dev/null
    LICIUM_FIXTURE_DIR=$fixture_dir sh "$bin/evaluate-sqlite.sh" "$case_dir/sqlite" >/dev/null
    report=${artifact##*/}
    cmp -s "$work/baseline-posix/$report" "$case_dir/posix/$report" && { printf 'E186_POSIX_CAUSAL_FIELD_UNOBSERVED %s %s\n' "$fixture" "$column" >&2; exit 1; }
    cmp -s "$work/baseline-sqlite/$report" "$case_dir/sqlite/$report" && { printf 'E186_SQLITE_CAUSAL_FIELD_UNOBSERVED %s %s\n' "$fixture" "$column" >&2; exit 1; }
    sh "$bin/assert.sh" "$case_dir/posix/$report" "$case_dir/sqlite/$report" >/dev/null
    detector=$(awk -F '\t' -v c="$change" -v a="$report" 'NR>1&&$1==c&&$2==a{print $3 "\t" $4 "\t" $5 "\t" $6;found=1}END{if(!found)exit 1}' "$component/fixtures/field-detector-policy.tsv")
    IFS="$(printf '\t')" read -r detector_scope key_columns required_columns forbidden <<EOF
$detector
EOF
    case $detector_scope in
        portable-predicate)
            columns=$key_columns,$required_columns
            project_columns "$work/baseline-posix/$report" "$columns" "$case_dir/baseline.predicate"
            project_columns "$case_dir/posix/$report" "$columns" "$case_dir/posix.predicate"
            project_columns "$work/baseline-sqlite/$report" "$columns" "$case_dir/baseline-sqlite.predicate"
            project_columns "$case_dir/sqlite/$report" "$columns" "$case_dir/sqlite.predicate"
            cmp -s "$case_dir/baseline.predicate" "$case_dir/posix.predicate" && { printf 'E186_POSIX_REQUIRED_PREDICATE_UNOBSERVED %s %s %s %s\n' "$fixture" "$column" "$report" "$required_columns" >&2; exit 1; }
            cmp -s "$case_dir/baseline-sqlite.predicate" "$case_dir/sqlite.predicate" && { printf 'E186_SQLITE_REQUIRED_PREDICATE_UNOBSERVED %s %s %s %s\n' "$fixture" "$column" "$report" "$required_columns" >&2; exit 1; }
            ;;
        receiver-state-row)
            receiver_state_relation "$work/baseline-posix" "$case_dir/baseline-posix.state"
            receiver_state_relation "$case_dir/posix" "$case_dir/posix.state"
            receiver_state_relation "$work/baseline-sqlite" "$case_dir/baseline-sqlite.state"
            receiver_state_relation "$case_dir/sqlite" "$case_dir/sqlite.state"
            cmp -s "$case_dir/baseline-posix.state" "$case_dir/posix.state" && { printf 'E186_POSIX_RECEIVER_STATE_UNOBSERVED %s %s\n' "$fixture" "$column" >&2; exit 1; }
            cmp -s "$case_dir/baseline-sqlite.state" "$case_dir/sqlite.state" && { printf 'E186_SQLITE_RECEIVER_STATE_UNOBSERVED %s %s\n' "$fixture" "$column" >&2; exit 1; }
            ;;
        *) printf 'E186_DETECTOR_SCOPE_INVALID %s\n' "$detector_scope" >&2; exit 1 ;;
    esac
    posix_changed=$((posix_changed + 1)); sqlite_changed=$((sqlite_changed + 1)); parity=$((parity + 1))
    printf '%s:%s\t%s:%s\t1\t1\t1\n' "$fixture" "$column" "$detector_scope" "$required_columns" >>"$work/field-details.tsv"
done <"$component/fixtures/causal-witnesses.tsv"
[ "$field_filter" = all ] || [ "$fields" -eq 1 ] || { printf 'E186_SENSITIVITY_FIELD_NOT_FOUND %s\n' "$field_filter" >&2; exit 1; }
printf 'causal_field_count\tposix_changed_count\tsqlite_changed_count\tmutated_parity_count\tstatus\n%s\t%s\t%s\t%s\tFIELD_LEVEL_CAUSALITY_OBSERVED\n' "$fields" "$posix_changed" "$sqlite_changed" "$parity" >"$work/e186-field-sensitivity.tsv"
if [ "$field_filter" = all ]; then
    sh "$bin/assert.sh" "$component/expected/e186-field-sensitivity.tsv" "$work/e186-field-sensitivity.tsv"
    printf 'E186_FIELD_SENSITIVITY_VALID fields=%s backends=2\n' "$fields"
else
    printf 'E186_FIELD_CASE_VALID index=%s backends=2\n' "$field_filter"
fi
