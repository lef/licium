#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: plumbing
# SPEC: specs/executor.md
# Description: derive normalized ten-field Repository Objects from frozen fixtures
# Globals: none
# Arguments: object class and any class-specific fixture output path
# Outputs: normalized ten-field Repository Object TSV rows
# Returns: zero for a supported class and nonzero with E140_BUILD_USAGE otherwise
# State Effects: may write the caller-selected phase map and reads frozen fixtures
# Idempotency: repeated execution over the same fixtures produces identical rows
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$script_dir/.." && pwd)

emit() {
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$@"
}

case "${1:-}" in
    common)
        phase_map=${2:?phase map required}
        awk -F '\t' 'FNR > 1 && NF {
            printf "%s\tdefinition\t%s\tsemantics\t%s\t%s\tshape=%s;caps=%s\t-\t-\t-\n", $1,$2,$3,$4,$5,$6
        }' "$root/fixtures/definitions.tsv"
        awk -F '\t' 'FNR > 1 && NF {
            phase = ($1 == "def-left" || $1 == "def-right") ? "partition" :
                    ($1 == "def-merge" ? "merge" : "base")
            print phase "\t" $1
        }' "$root/fixtures/definitions.tsv" >"$phase_map"
        awk -F '\t' 'NR > 1 && NF {
            split($4, p, /;/)
            if ($2 == "root") {
                parents="-"
                if (p[1] ~ /^parents=/) { sub(/^parents=/, "", p[1]); parents=(p[1] == "" ? "-" : p[1]) }
                printf "%s\troot\t%s\tcontains\t%s\t-\t-\t%s\t-\t-\n", $1,$3,$4,parents
            } else {
                printf "%s\tpublication\t%s\tpublishes\t%s\t-\t-\t-\t-\t-\n", $1,$3,p[1]
            }
        }' "$root/fixtures/roots-publications.tsv"
        awk -F '\t' 'NR > 1 && NF {
            phase=($1=="r0" ? "base" : ($1=="r-merge" || $1=="pub-merge" ? "merge" : "partition"))
            print phase "\t" $1
        }' "$root/fixtures/roots-publications.tsv" >>"$phase_map"
        ;;
    receipts)
        awk -F '\t' '
            FILENAME == ARGV[1] && FNR > 1 && NF {
                caps[$1]=$6; shape[$1]=$5; sem[$1]=$3; next
            }
            FILENAME == ARGV[2] && FNR > 1 && NF {
                rid=$7
                printf "rs:%s\treceipt_scalar\t%s\tdefinition\t%s\tsemantics=%s\tvalidator=%s\t-\t-\tshape=%s;result=%s\n", rid,rid,$4,sem[$4],$5,shape[$4],$8
                printf "rf:%s\treceipt_finding\t%s\tfinding\t%s\t-\t-\t-\t-\t-\n", rid,rid,$9
                n=split(caps[$4], c, /,/)
                for (i=1;i<=n;i++) printf "rc:%s:%s\treceipt_capability\t%s\trequires\t%s\t-\t-\t-\t-\t-\n", rid,c[i],rid,c[i]
                printf "ro:%s\tvalidator_output\t%s\trun\t%s\tproducer\t%s\t-\t-\t-\n", rid,rid,$6,$3
            }
        ' "$root/fixtures/definitions.tsv" "$root/fixtures/validation-events.tsv"
        ;;
    *) printf '%s\n' E140_BUILD_USAGE >&2; exit 1 ;;
esac
