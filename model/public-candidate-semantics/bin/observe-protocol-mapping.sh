#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: test-helper
# SPEC: specs/testing.md
# Description: observe exact separation across a connected protocol-to-capstone mapping
# Globals: LC_ALL is fixed
# Arguments: MAPPING OUTFILE
# Outputs: one sorted semantic-association observation with exact identity sets and counts
# Returns: zero only for a complete mapping with one semantic association
# State Effects: creates or replaces OUTFILE
# Idempotency: identical mapping bytes produce identical observation bytes
set -eu

[ "$#" -eq 2 ] || { printf 'E162_MAPPING_OBSERVATION_USAGE\n' >&2; exit 2; }
LC_ALL=C
export LC_ALL
mapping=$1
outfile=$2
[ -f "$mapping" ] || { printf 'E162_MAPPING_OBSERVATION_INPUT_MISSING\n' >&2; exit 2; }
body=$outfile.body.$$
trap 'rm -f "$body"' EXIT HUP INT TERM

awk -F '\t' -v OFS='\t' '
    NR==1 {
        if($0!="evidence_id\tproducer_family\toccurrence_id\texternal_subject\tmapping_ref\tentity_id\tpredicate\tvalue\tprovenance_id") {
            print "E162_MAPPING_OBSERVATION_HEADER_INVALID" > "/dev/stderr"; exit 2
        }
        next
    }
    {
        if(NF!=9 || $1=="" || $2=="" || $3=="" || $5=="" || $6=="" || $7=="" || $8=="" || $9=="") {
            print "E162_MAPPING_OBSERVATION_ROW_INVALID" > "/dev/stderr"; exit 2
        }
        key=$6 SUBSEP $7 SUBSEP $8
        associations[key]=1
        if(!producer_seen[$2]++) { producers=(producers=="" ? $2 : producers "," $2); producer_count++ }
        if(!binding_seen[$5]++) { bindings=(bindings=="" ? $5 : bindings "," $5); binding_count++ }
        if(!occurrence_seen[$3]++) { occurrences=(occurrences=="" ? $3 : occurrences "," $3); occurrence_count++ }
        if(!provenance_seen[$9]++) { provenances=(provenances=="" ? $9 : provenances "," $9); provenance_count++ }
        if(tolower($6 FS $7 FS $8) ~ /(oidc|m2m|token|signature|jwt|pkce)/) protocol_core=1
        rows++
    }
    END {
        association_count=0
        for(k in associations) { association_count++; association=k }
        if(rows!=2 || association_count!=1) {
            print "E162_MAPPING_OBSERVATION_CARDINALITY" > "/dev/stderr"; exit 2
        }
        split(association,a,SUBSEP)
        print a[1],a[2],a[3],association_count,producers,producer_count,bindings,binding_count,occurrences,occurrence_count,provenances,provenance_count,(protocol_core ? 1 : 0)
    }
' "$mapping" >"$body"

{
    printf 'entity_id\tpredicate\tvalue\tsemantic_associations\tproducer_identities\tproducer_identity_count\tbinding_refs\tbinding_ref_count\toccurrence_refs\toccurrence_count\tprovenance_refs\tprovenance_count\tprotocol_vocabulary_in_core\n'
    LC_ALL=C sort "$body"
} >"$outfile"
trap - EXIT HUP INT TERM
rm -f "$body"
