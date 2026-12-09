#!/bin/sh
set -eu
pin=model/prepublic-p4-wider-2/pin
proof=$pin/source/proof
test ! -e "$pin/PinFacts.tla"
{
    printf '%s\n' '---------------- MODULE PinFacts ----------------' 'EXTENDS P4Judge'
    sed -n '/^SentinelSeparated ==/,/^Keys ==/{ /^Keys ==/!p; }' "$proof/P4LocalSuccess.tla"
    sed -n '/^EqualInputs(a,b) ==/,/^LEMMA CutEquality/{ /^LEMMA CutEquality/!p; }' "$proof/P4Agreement.tla"
    sed -n '/^EqualInputs(a,b) ==/,/^Agree(a,b) ==/{ /^Agree(a,b) ==/!p; }' "$pin/source/drop/P4Agreement.tla" |
        sed 's/^EqualInputs(/EqualExceptPin(/'
    printf '%s\n' '================================================='
} > "$pin/PinFacts.tla"
