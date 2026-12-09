#!/bin/sh
# Run at repository root, once per fresh source tree.
set -eu
pin=model/prepublic-p4-wider-2/pin
base=publication/pre-rust-89-candidate/nonvacuity
mkdir "$pin/source"
mkdir "$pin/source/tlc" "$pin/source/proof" "$pin/source/drop"
widen() {
    awk '
        $0 == "   pinText |-> SuppliedPinText]" {
            print "   pinText |-> IF s = SlotE1 THEN \"label-e1\" ELSE SuppliedPinText]"
            count++; next
        }
        { print }
        END { if (count != 1) exit 1 }
    ' "$1" > "$2"
}
for f in N.cfg P4Candidate.tla P4Expected.tla P4Judge.tla; do
    cp "$base/base/tlc/$f" "$pin/source/tlc/"
    cmp "$pin/source/tlc/$f" "model/prepublic-p4-wider/cases/N/$f"
done
for k in tlc proof; do
    case $k in
        tlc) original="$base/base/tlc" ;;
        proof) original="$base/base/successor/tlaps/proofs" ;;
    esac
    widen "$original/P4Inputs.tla" "$pin/source/$k/P4Inputs.tla"
done
for f in P4Candidate P4LocalSuccess P4Agreement; do
    cp "$base/base/successor/tlaps/proofs/$f.tla" "$pin/source/proof/"
done
cmp "$pin/source/tlc/P4Candidate.tla" "$pin/source/proof/P4Candidate.tla"
cp "$base/extra/CrossTimeTwoPeerAgreement-drop-pin/P4Agreement.tla" "$pin/source/drop/"
# The only dropped equality must be the pinText conjunct.
sed 's@ /\\ a.request.pinText = b.request.pinText$@@' "$pin/source/proof/P4Agreement.tla" |
    cmp - "$pin/source/drop/P4Agreement.tla"
