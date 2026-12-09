#!/bin/sh
set -eu
cd "$(dirname "$0")"
base=../../../publication/pre-rust-89-candidate/nonvacuity
for f in N.cfg P4Judge.tla P4Expected.tla P4Candidate.tla; do
    cmp "$base/base/tlc/$f" "source/tlc/$f"
done
cmp "$base/base/successor/tlaps/proofs/P4LocalSuccess.tla" source/proof/P4LocalSuccess.tla
cmp "$base/base/successor/tlaps/proofs/P4Agreement.tla" source/proof/P4Agreement.tla
cmp "$base/extra/CrossTimeTwoPeerAgreement-drop-pin/P4Agreement.tla" source/drop/P4Agreement.tla
for k in tlc proof; do
    case $k in tlc) orig=$base/base/tlc;; proof) orig=$base/base/successor/tlaps/proofs;; esac
    sed 's/IF s = SlotE1 THEN "label-e1" ELSE SuppliedPinText]/SuppliedPinText]/' "source/$k/P4Inputs.tla" |
        cmp - "$orig/P4Inputs.tla"
    grep -Fxq '   pinText |-> IF s = SlotE1 THEN "label-e1" ELSE SuppliedPinText]' "source/$k/P4Inputs.tla"
done
for case_id in n01 path01; do
    grep -Fxq 0 "$case_id/exit"
    grep -Fxq 'Model checking completed. No error has been found.' "$case_id/log"
    grep -q ' 0 states left on queue\.$' "$case_id/log"
done
grep -Fxq '203441 states generated, 68041 distinct states found, 0 states left on queue.' n01/log
grep -Fxq 'The depth of the complete state graph search is 24.' n01/log
grep -Fxq 12 witness01/exit
grep -Fxq 'Error: Invariant NoWitness is violated.' witness01/log
for case_id in path01 witness01; do
    sed -n '/^<< "C5",/,/>>$/p' "$case_id/log" | tr -d ' \n' |
        grep -Fxq '<<"C5",17,"r-d,r-e","label-e1","r-d,r-e",FALSE,TRUE,TRUE,TRUE,TRUE,2,89,TRUE>>'
done
for case_id in local with without; do
    case $case_id in with) out=proof-with-04;; *) out=proof-$case_id-05;; esac
    case $case_id in local) count=217;; *) count=111;; esac
    grep -Fxq 0 "$out/exit"
    grep -Fxq "[INFO]: All $count obligations proved." "$out/stderr"
    test "$(grep -c ': OK$' "$out/tool-check")" = 14
done
printf '%s\n' C5_RECEIPTS_VERIFIED
