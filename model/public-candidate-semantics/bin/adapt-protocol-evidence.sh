#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: adapter
# SPEC: specs/contract.md
# Description: map verified eleven-role Evidence into the protocol-neutral E162 capstone input
# Globals: LC_ALL is fixed; LICIUM_E162_MAPPING_MUTATION selects bounded targeted controls
# Arguments: VERIFIED_EVIDENCE MAPPING_POLICY OUTPUT
# Outputs: one sorted E162 evidence-mapping TSV
# Returns: zero only for complete, uniquely mapped Evidence occurrences
# State Effects: creates or replaces OUTPUT
# Idempotency: identical Evidence and policy produce identical bytes
set -eu

[ "$#" -eq 3 ] || { printf 'E162_CAPSTONE_ADAPTER_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
evidence=$1
policy=$2
output=$3
[ -f "$evidence" ] && [ -f "$policy" ] || { printf 'E162_CAPSTONE_ADAPTER_INPUT_MISSING\n' >&2; exit 2; }
mutation=${LICIUM_E162_MAPPING_MUTATION:-none}
case $mutation in
    none|collapse-producer|collapse-binding) ;;
    *) printf 'E162_CAPSTONE_ADAPTER_MUTATION_INVALID: %s\n' "$mutation" >&2; exit 2 ;;
esac
body=$output.body.$$
trap 'rm -f "$body"' EXIT HUP INT TERM

awk -F '\t' -v OFS='\t' -v policy="$policy" -v evidence="$evidence" -v mutation="$mutation" '
    FILENAME==policy {
        if(FNR==1) {
            if($0!="evidence_id\toccurrence_id\tbinding_ref\tproducer_identity\tsource_entity_id\tsource_predicate\tsource_value_type\tsource_value\ttarget_entity_id\ttarget_predicate\ttarget_value") {
                print "E162_CAPSTONE_POLICY_HEADER_INVALID" > "/dev/stderr"; exit 2
            }
            next
        }
        if(NF!=11 || $1=="" || $2=="" || $3=="" || $4=="") {
            print "E162_CAPSTONE_POLICY_ROW_INVALID" > "/dev/stderr"; exit 2
        }
        semantic=$5 SUBSEP $6 SUBSEP $7 SUBSEP $8
        binding=$1 SUBSEP $2 SUBSEP $3 SUBSEP semantic
        if(binding in target_entity) { print "E162_CAPSTONE_POLICY_AMBIGUOUS" > "/dev/stderr"; exit 2 }
        producer_identity[binding]=$4
        target_entity[binding]=$9; target_predicate[binding]=$10; target_value[binding]=$11
        policy_rows++
        next
    }
    FILENAME==evidence {
        if(NF!=11) { print "E162_CAPSTONE_EVIDENCE_SHAPE_INVALID" > "/dev/stderr"; exit 2 }
        semantic=$2 SUBSEP $3 SUBSEP $4 SUBSEP $5
        binding=$1 SUBSEP $6 SUBSEP $7 SUBSEP semantic
        if(!(binding in target_entity)) { print "E162_CAPSTONE_MAPPING_UNAVAILABLE" > "/dev/stderr"; exit 2 }
        if(seen_evidence[$1]++ || seen_occurrence[$6]++) { print "E162_CAPSTONE_EVIDENCE_DUPLICATE" > "/dev/stderr"; exit 2 }
        producer=producer_identity[binding]; binding_ref=$7
        if(mutation=="collapse-producer") producer="adapter-collapsed"
        if(mutation=="collapse-binding") binding_ref="binding-collapsed"
        print $1,producer,$6,"redacted",binding_ref,target_entity[binding],target_predicate[binding],target_value[binding],$11
        used_policy[binding]=1
        mapped++
        next
    }
    END {
        used=0
        for(binding in used_policy) used++
        if(mapped!=2 || policy_rows!=2 || used!=policy_rows) {
            print "E162_CAPSTONE_EVIDENCE_CARDINALITY" > "/dev/stderr"; exit 2
        }
    }
' "$policy" "$evidence" >"$body"

{
    printf 'evidence_id\tproducer_family\toccurrence_id\texternal_subject\tmapping_ref\tentity_id\tpredicate\tvalue\tprovenance_id\n'
    LC_ALL=C sort "$body"
} >"$output"
trap - EXIT HUP INT TERM
rm -f "$body"
printf 'E162_PROTOCOL_EVIDENCE_ADAPTED occurrences=2\n'
