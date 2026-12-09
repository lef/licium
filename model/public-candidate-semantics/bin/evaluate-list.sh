#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: component
# size-exception: one bounded evaluator keeps the nine representation witnesses and derived decision in one visible surface
# SPEC: specs/contract.md
# Description: derive the E157 representation matrix and List decision from frozen requirement witnesses
# Globals: LC_ALL is fixed; LICIUM_MUTATION selects none or the bounded MV11 decision mutation
# Arguments: OUTDIR
# Outputs: sequence-graph occurrence/provenance projection, representation matrix, and List decision TSVs
# Returns: zero only when all witnesses resolve and all three complete reports are produced
# State Effects: creates or replaces the three reports beneath OUTDIR
# Idempotency: repeated evaluation of the same fixtures produces byte-identical reports
set -eu

[ "$#" -eq 1 ] || {
    printf '%s\n' 'usage: evaluate-list.sh OUTDIR' >&2
    exit 64
}

LC_ALL=C
export LC_ALL
mutation=${LICIUM_MUTATION:-none}
case $mutation in
    none|MV11) ;;
    *)
        printf 'E157_MUTATION_INVALID: %s\n' "$mutation" >&2
        exit 2
        ;;
esac

root=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
out=$1
mkdir -p -- "$out"
matrix_tmp="$out/.e157-representation-matrix.tsv.tmp.$$"
decision_tmp="$out/.e157-list-decision.tsv.tmp.$$"
projection_tmp="$out/.e157-sequence-graph-projection.tsv.tmp.$$"
trap 'rm -f -- "$matrix_tmp" "$decision_tmp" "$projection_tmp"' EXIT HUP INT TERM

awk -F '\t' -v OFS='\t' -v matrix="$matrix_tmp" -v decision="$decision_tmp" -v projection="$projection_tmp" -v mutation="$mutation" '
function fail(reason, case_id, witness) {
    print "E157_WITNESS_INVALID", reason, case_id, witness > "/dev/stderr"
    failed = 1
    exit 2
}
function key(case_id, occurrence_id) {
    return case_id SUBSEP occurrence_id
}
function require_occurrence(case_id, occurrence_id, witness) {
    if (occurrence_id == "" || !((key(case_id, occurrence_id)) in occurrence_seen))
        fail("missing-occurrence", case_id, witness)
}
function verify_order(case_id, witness,    text, count, ids, i, previous, position) {
    text = witness
    gsub(/</, ",", text)
    count = split(text, ids, ",")
    if (count < 2)
        fail("invalid-order-witness", case_id, witness)
    previous = 0
    for (i = 1; i <= count; i++) {
        require_occurrence(case_id, ids[i], witness)
        position = semantic_position[key(case_id, ids[i])]
        if (position !~ /^[0-9]+$/ || (i > 1 && position <= previous))
            fail("order-witness-mismatch", case_id, witness)
        previous = position
    }
}
function verify_duplicate(case_id, witness,    sides, ids, count, i, expected) {
    if (split(witness, sides, "=") != 2)
        fail("invalid-duplicate-witness", case_id, witness)
    count = split(sides[1], ids, ",")
    if (count < 2)
        fail("invalid-duplicate-witness", case_id, witness)
    expected = sides[2]
    for (i = 1; i <= count; i++) {
        require_occurrence(case_id, ids[i], witness)
        if (element_value[key(case_id, ids[i])] != expected)
            fail("duplicate-value-mismatch", case_id, witness)
    }
}
function verify_distinct(case_id, witness,    text, count, ids, i, marker) {
    text = witness
    gsub(/!=/, ",", text)
    count = split(text, ids, ",")
    if (count < 2)
        fail("invalid-occurrence-witness", case_id, witness)
    for (i = 1; i <= count; i++) {
        require_occurrence(case_id, ids[i], witness)
        marker = case_id SUBSEP witness SUBSEP ids[i]
        if (marker in distinct_seen)
            fail("occurrence-not-distinct", case_id, witness)
        distinct_seen[marker] = 1
    }
}
function verify_provenance(case_id, witness,    count, items, pair, i) {
    count = split(witness, items, ",")
    if (count < 1)
        fail("invalid-provenance-witness", case_id, witness)
    for (i = 1; i <= count; i++) {
        if (split(items[i], pair, "@") != 2)
            fail("invalid-provenance-witness", case_id, witness)
        require_occurrence(case_id, pair[1], witness)
        if (provenance_ref[key(case_id, pair[1])] != pair[2])
            fail("provenance-witness-mismatch", case_id, witness)
    }
}
function projected_occurrences_satisfy(case_id, witness,    text, count, ids, i) {
    text = witness
    gsub(/!=/, ",", text)
    count = split(text, ids, ",")
    if (count < 1)
        fail("invalid-projected-occurrence-witness", case_id, witness)
    for (i = 1; i <= count; i++)
        if (!(key(case_id, ids[i]) in projected_occurrence))
            return 0
    return 1
}
function projected_provenance_satisfies(case_id, witness,    count, items, pair, i, k) {
    count = split(witness, items, ",")
    if (count < 1)
        fail("invalid-projected-provenance-witness", case_id, witness)
    for (i = 1; i <= count; i++) {
        if (split(items[i], pair, "@") != 2)
            fail("invalid-projected-provenance-witness", case_id, witness)
        k = key(case_id, pair[1])
        if (!(k in projected_occurrence) || projected_provenance[k] != pair[2])
            return 0
    }
    return 1
}
function verify_grouped_field(case_id, witness, field_kind,    group_count, groups, item_count, items, pair, annotated, shared, g, i, occurrence_id, expected, actual) {
    group_count = split(witness, groups, ";")
    for (g = 1; g <= group_count; g++) {
        item_count = split(groups[g], items, ",")
        annotated = 0
        shared = ""
        for (i = 1; i <= item_count; i++) {
            if (items[i] ~ /@/) {
                if (split(items[i], pair, "@") != 2)
                    fail("invalid-" field_kind "-witness", case_id, witness)
                annotated++
                shared = pair[2]
            }
        }
        if (annotated < 1 || (annotated > 1 && annotated != item_count))
            fail("invalid-" field_kind "-witness", case_id, witness)
        for (i = 1; i <= item_count; i++) {
            if (items[i] ~ /@/) {
                split(items[i], pair, "@")
                occurrence_id = pair[1]
                expected = pair[2]
            } else {
                occurrence_id = items[i]
                expected = shared
            }
            require_occurrence(case_id, occurrence_id, witness)
            actual = field_kind == "branch" ? branch_id[key(case_id, occurrence_id)] : replay_epoch[key(case_id, occurrence_id)]
            if (actual != expected)
                fail(field_kind "-witness-mismatch", case_id, witness)
        }
    }
}
function verify_requirement(case_id, required, witness, loss, kind) {
    if (required != "0" && required != "1")
        fail("invalid-required-flag", case_id, kind)
    if (required == "0") {
        if (witness != "-" || loss != "not-required")
            fail("unexpected-not-required-witness", case_id, kind)
        return
    }
    if (witness == "-" || loss == "not-required" || loss == "")
        fail("required-witness-missing", case_id, kind)
    if (kind == "semantic-order") verify_order(case_id, witness)
    else if (kind == "duplicate-multiplicity") verify_duplicate(case_id, witness)
    else if (kind == "occurrence-identity") verify_distinct(case_id, witness)
    else if (kind == "element-provenance") verify_provenance(case_id, witness)
    else if (kind == "concurrent-divergence") verify_grouped_field(case_id, witness, "branch")
    else if (kind == "historical-replay") verify_grouped_field(case_id, witness, "replay")
    else fail("unknown-requirement-kind", case_id, kind)
}
function add_loss(current, value) {
    return current == "" ? value : current ";" value
}
function positional_replay_reason(reason,    result) {
    result = reason
    if (result ~ /-not-reproducible$/)
        sub(/-not-reproducible$/, "-by-position-only", result)
    else if (result ~ /-collapses$/)
        sub(/-collapses$/, "-by-position-only", result)
    else
        fail("unsupported-replay-loss-reason", current_case, reason)
    return result
}
function invented_order_reason(use_case,    label) {
    if (use_case == "human-name-components") label = "name"
    else if (use_case == "protocol-arrays") label = "protocol"
    else if (use_case == "duplicate-elements-distinct-provenance") label = "evidence"
    else fail("unsupported-nonsemantic-order-class", current_case, use_case)
    return "semantic-" label "-order-invented"
}
function emit_representation(case_id, rank, representation, semantic_ok, duplicate_ok, occurrence_ok, provenance_ok, divergence_ok, replay_ok, invents, losses,    satisfies) {
    satisfies = semantic_ok && duplicate_ok && occurrence_ok && provenance_ok && divergence_ok && replay_ok && !invents
    if (losses == "") losses = "none"
    print case_id, rank, representation, semantic_ok, duplicate_ok, occurrence_ok, provenance_ok, divergence_ok, replay_ok, invents, satisfies, losses > matrix
    satisfying[representation] += satisfies
}
FNR == NR {
    if (FNR == 1) {
        if ($0 != "case_id\toccurrence_id\telement_type\telement_value\tsemantic_position\tprovenance_ref\tbranch_id\toperation\ttarget_occurrence_id\treplay_epoch")
            fail("occurrence-header-mismatch", "-", $0)
        print "case_id", "occurrence_id", "provenance_ref" > projection
        next
    }
    if (NF != 10 || $1 == "" || $2 == "")
        fail("invalid-occurrence-row", $1, $2)
    k = key($1, $2)
    if (k in occurrence_seen)
        fail("duplicate-occurrence-id", $1, $2)
    occurrence_seen[k] = 1
    case_occurrences[$1]++
    element_value[k] = $4
    semantic_position[k] = $5
    provenance_ref[k] = $6
    branch_id[k] = $7
    operation[k] = $8
    target_occurrence_id[k] = $9
    replay_epoch[k] = $10
    projection_value_key = $1 SUBSEP $4
    if (!(mutation == "MV11" && $1 == "e157-08" && (projection_value_key in projected_value_seen))) {
        projected_value_seen[projection_value_key] = 1
        projected_occurrence[k] = 1
        projected_provenance[k] = $6
        print $1, $2, $6 > projection
    }
    next
}
FNR == 1 {
    if ($0 != "case_id\tuse_case_class\torder_class\tsemantic_order_required\tsemantic_order_witness\tsemantic_order_loss\tduplicate_multiplicity_required\tduplicate_multiplicity_witness\tduplicate_multiplicity_loss\toccurrence_identity_required\toccurrence_identity_witness\toccurrence_identity_loss\telement_provenance_required\telement_provenance_witness\telement_provenance_loss\tconcurrent_divergence_required\tconcurrent_divergence_witness\tconcurrent_divergence_loss\thistorical_replay_required\thistorical_replay_witness\thistorical_replay_loss")
        fail("requirements-header-mismatch", "-", $0)
    print "case_id", "representation_rank", "representation", "semantic_order_observation_satisfied", "duplicate_multiplicity_observation_satisfied", "occurrence_identity_observation_satisfied", "element_provenance_observation_satisfied", "concurrent_divergence_observation_satisfied", "historical_replay_observation_satisfied", "invents_semantic_order", "satisfies_case", "exact_loss_reasons" > matrix
    next
}
{
    if (NF != 21 || $1 == "" || ($1 in requirement_seen))
        fail("invalid-requirement-row", $1, $0)
    current_case = $1
    requirement_seen[$1] = 1
    requirement_count++
    if (case_occurrences[$1] < 1)
        fail("case-has-no-occurrences", $1, "-")

    verify_requirement($1, $4, $5, $6, "semantic-order")
    verify_requirement($1, $7, $8, $9, "duplicate-multiplicity")
    verify_requirement($1, $10, $11, $12, "occurrence-identity")
    verify_requirement($1, $13, $14, $15, "element-provenance")
    verify_requirement($1, $16, $17, $18, "concurrent-divergence")
    verify_requirement($1, $19, $20, $21, "historical-replay")

    unordered_losses = ""
    if ($4 == 1) unordered_losses = add_loss(unordered_losses, $6)
    if ($7 == 1) unordered_losses = add_loss(unordered_losses, $9)
    if ($10 == 1) unordered_losses = add_loss(unordered_losses, $12)
    if ($13 == 1) unordered_losses = add_loss(unordered_losses, $15)
    if ($16 == 1) unordered_losses = add_loss(unordered_losses, $18)
    if ($19 == 1) unordered_losses = add_loss(unordered_losses, $21)
    emit_representation($1, 1, "unordered", $4 == 0, $7 == 0, $10 == 0, $13 == 0, $16 == 0, $19 == 0, 0, unordered_losses)

    invents = $3 != "semantic-identity-order"
    typed_losses = ""
    if (invents) typed_losses = add_loss(typed_losses, invented_order_reason($2))
    if ($10 == 1) typed_losses = add_loss(typed_losses, $12)
    if ($13 == 1) typed_losses = add_loss(typed_losses, $15)
    if ($16 == 1) typed_losses = add_loss(typed_losses, $18)
    if ($19 == 1) typed_losses = add_loss(typed_losses, positional_replay_reason($21))
    emit_representation($1, 2, "typed-sequence", 1, 1, $10 == 0, $13 == 0, $16 == 0, $19 == 0, invents, typed_losses)

    graph_occurrence_ok = ($10 == 0 || projected_occurrences_satisfy($1, $11))
    graph_provenance_ok = ($13 == 0 || projected_provenance_satisfies($1, $14))
    graph_losses = ""
    if (!graph_occurrence_ok) graph_losses = add_loss(graph_losses, $12)
    if (!graph_provenance_ok) graph_losses = add_loss(graph_losses, $15)
    emit_representation($1, 3, "sequence-graph", 1, 1, graph_occurrence_ok, graph_provenance_ok, 1, 1, 0, graph_losses)
}
END {
    if (failed) exit 2
    if (requirement_count != 9)
        fail("requirement-case-count", "-", requirement_count)
    for (k in occurrence_seen) {
        split(k, key_parts, SUBSEP)
        case_id = key_parts[1]
        occurrence_id = key_parts[2]
        if (!(case_id in requirement_seen))
            fail("occurrence-case-not-declared", case_id, occurrence_id)
        if ((operation[k] == "remove" || operation[k] == "reorder"))
            require_occurrence(case_id, target_occurrence_id[k], occurrence_id)
        if (branch_id[k] == "" || replay_epoch[k] == "")
            fail("occurrence-branch-or-replay-missing", case_id, occurrence_id)
    }
    print "decision_id", "case_count", "unordered_satisfying_cases", "typed_sequence_satisfying_cases", "sequence_graph_satisfying_cases", "native_list_decision", "sequence_graph_decision", "e157_gate", "exact_reason", "non_conclusions" > decision
    if (satisfying["sequence-graph"] != requirement_count) {
        if (mutation != "MV11")
            fail("sequence-graph-does-not-preserve-all-requirements", "-", satisfying["sequence-graph"])
        print "e157-list-decision", requirement_count, satisfying["unordered"] + 0, satisfying["typed-sequence"] + 0, satisfying["sequence-graph"] + 0, "not-adopted", "blocked", "blocked", "sequence-graph-loses-required-occurrence-identity-or-provenance", "typed-list-not-automatically-adopted;no-kv-pair-encoding-canonical-encoding-or-distributed-sequence-merge-rule" > decision
    } else
        print "e157-list-decision", requirement_count, satisfying["unordered"] + 0, satisfying["typed-sequence"] + 0, satisfying["sequence-graph"] + 0, "not-adopted", "allowed", "pass", "sequence-graph-preserves-all-required-observations-without-inventing-human-name-or-protocol-array-semantic-order", "no-kv-pair-encoding-canonical-encoding-or-distributed-sequence-merge-rule" > decision
}
' "$root/fixtures/e157-list-occurrences.tsv" "$root/fixtures/e157-list-requirements.tsv"

mv -- "$matrix_tmp" "$out/e157-representation-matrix.tsv"
mv -- "$decision_tmp" "$out/e157-list-decision.tsv"
mv -- "$projection_tmp" "$out/e157-sequence-graph-projection.tsv"
trap - EXIT HUP INT TERM
