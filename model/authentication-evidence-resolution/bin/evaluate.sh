#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/evidence.md
# Description: evaluate a complete protocol-neutral Authentication Evidence graph
# Globals: none
# Arguments: OBJECTS_TSV REQUEST_TSV
# Outputs: one accepted or typed rejected TSV row
# Returns: zero for a well-formed evaluation including typed rejection
# State Effects: none
# Idempotency: identical object and request bytes produce identical output
set -eu
objects=$1 request=$2
[ "$(awk 'END { print NR + 0 }' "$request")" -eq 1 ] || { printf 'EVIDENCE_REQUEST_CARDINALITY\n' >&2; exit 1; }
awk -F '\t' -v OFS='\t' '
function reject(code) { print "rejected", code; exit 0 }
function add_csv(text, target,    n,i,item) {
    if (text=="" || text=="-") return
    n=split(text,item,","); for (i=1;i<=n;i++) target[item[i]]=1
}
function calc_depth(e,    n,i,p,item,d,best) {
    if (walk[e]==1) { graph_error="EVIDENCE_ANCESTRY_CYCLE"; return 0 }
    if (walk[e]==2) return depth[e]
    walk[e]=1; best=0
    if (parents[e]!="" && parents[e]!="-") {
        n=split(parents[e],item,",")
        for (i=1;i<=n;i++) { p=item[i]; d=calc_depth(p)+1; if (d>best) best=d }
    }
    walk[e]=2; depth[e]=best; return best
}
FILENAME==ARGV[1] {
    if (NF!=10) { print "EVIDENCE_OBJECT_SHAPE" > "/dev/stderr"; exit 2 }
    exists[$1]=1; kind[$1]=$2; subject[$1]=$3; predicate[$1]=$4; value[$1]=$5
    lineage[$1]=$6; target[$1]=$7; parents[$1]=$8; members[$1]=$9; rule[$1]=$10
    next
}
FILENAME==ARGV[2] {
    if (NF!=7) { print "EVIDENCE_REQUEST_SHAPE" > "/dev/stderr"; exit 2 }
    root=$1; definition=$2; profile=$3; context=$4; trust=$5; time_binding=$6; requirement=$7
}
END {
    if (!(root in exists) || kind[root]!="root") reject("EVIDENCE_REF_UNAVAILABLE")
    add_csv(members[root], in_root)
    for (id in in_root) if (!(id in exists)) reject("EVIDENCE_CLOSURE_INCOMPLETE")
    pin[definition]="definition"; pin[profile]="profile"; pin[context]="context"
    pin[trust]="trust-revision"; pin[time_binding]="time-binding"; pin[requirement]="assurance-requirement"
    for (id in pin) if (!(id in in_root) || kind[id]!=pin[id]) reject("EVIDENCE_PIN_MISMATCH")
    rank["aal1"]=1; rank["aal2"]=2; rank["aal3"]=3; min_rank=99
    for (id in in_root) if (kind[id]=="evidence") {
        evidence[id]=1; evidence_count++
        if (lineage[id]=="" || lineage[id]=="-" || rule[id]=="" || rule[id]=="-") reject("EVIDENCE_CLOSURE_INCOMPLETE")
        if (!(target[id] in in_root) || kind[target[id]]!="binding") reject("EVIDENCE_CLOSURE_INCOMPLETE")
        if (members[id]=="" || members[id]=="-") reject("EVIDENCE_CLOSURE_INCOMPLETE")
        has_provenance=0; n=split(members[id], part, ",")
        for (i=1;i<=n;i++) {
            if (!(part[i] in in_root) || !(part[i] in exists)) reject("EVIDENCE_CLOSURE_INCOMPLETE")
            if (kind[part[i]]=="fact" && subject[part[i]]==id && predicate[part[i]]=="provenance") has_provenance=1
        }
        if (!has_provenance) reject("EVIDENCE_CLOSURE_INCOMPLETE")
        if (parents[id]!="" && parents[id]!="-") {
            split(parents[id], part, ","); for (i in part) if (!(part[i] in in_root) || kind[part[i]]!="evidence") reject("EVIDENCE_CLOSURE_INCOMPLETE")
        }
        occurrences[lineage[id]]=1; bindings[target[id]]=1; authorities[subject[target[id]]]=1
        subjects[subject[id]]=1
        if (!(value[id] in rank)) reject("EVIDENCE_CLOSURE_INCOMPLETE")
        if (rank[value[id]]<min_rank) { min_rank=rank[value[id]]; min_assurance=value[id] }
    }
    if (evidence_count==0) reject("EVIDENCE_CLOSURE_INCOMPLETE")
    for (id in evidence) { d=calc_depth(id); if (graph_error!="") reject(graph_error); if (d>4) reject("EVIDENCE_SEMANTIC_LIMIT") }
    for (id in occurrences) occurrence_count++
    for (id in bindings) binding_count++
    for (id in authorities) authority_count++
    for (id in subjects) { if (result_subject=="" || id<result_subject) result_subject=id }
    selected_rule=rule[definition]
    if (selected_rule=="distinct-occurrence" && occurrence_count<2) reject("EVIDENCE_INDEPENDENCE_UNSATISFIED")
    if (selected_rule=="distinct-binding" && binding_count<2) reject("EVIDENCE_INDEPENDENCE_UNSATISFIED")
    if (selected_rule=="distinct-authority" && authority_count<2) reject("EVIDENCE_INDEPENDENCE_UNSATISFIED")
    if (selected_rule!="single" && selected_rule!="distinct-occurrence" && selected_rule!="distinct-binding" && selected_rule!="distinct-authority") reject("EVIDENCE_DEFINITION_UNSUPPORTED")
    if (!(value[requirement] in rank) || min_rank<rank[value[requirement]]) reject("EVIDENCE_ASSURANCE_UNSATISFIED")
    print "accepted", result_subject, min_assurance, evidence_count, occurrence_count, binding_count, authority_count, selected_rule, root, definition, profile, context, trust, time_binding, requirement
}
' "$objects" "$request"
