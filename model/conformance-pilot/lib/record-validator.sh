#!/bin/sh
# shellcheck shell=sh
# tier: 3
# role: library
# SPEC: MAPPING.md
# Description: validate one mapped relation record's strict shape and partition markers
# Globals: none
# Arguments: sourced by checker and continuity commands
# Outputs: INVALID diagnostics on stderr
# Returns: nonzero from record_file when input violates the shape contract
# State Effects: reads only the supplied record; creates no files
# Idempotency: repeated validation produces the same result for unchanged input
# Shared strict record-shape checks for the pilot checker and continuity gate.
record_bad() { printf 'INVALID\t%s\n' "$1" >&2; return 1; }
record_file() {
    f=$1 mode=$2
    [ -f "$f" ] || { record_bad "MISSING_OBSERVATION $mode"; return 1; }
    [ -s "$f" ] || { record_bad "MISSING_OBSERVATION $mode"; return 1; }
    case $f in *superseded-combined-draft*) record_bad "SOURCE_UNBOUND $mode"; return 1;; esac
    last=$(tail -c 1 "$f" | od -An -t x1 | tr -d ' \n')
    [ "$last" = 0a ] || { record_bad "MALFORMED final-lf $mode"; return 1; }
    awk -F '\t' -v mode="$mode" '
      function fail(x){if (!fatal) {print "INVALID\t" x " " mode > "/dev/stderr"; fatal=1}}
      function model_group(g){return g ~ /^(input\.(checked|attempted|consumed)|repository\.(before|after)|root\.(requested|checked|attempted)|binding\.(definition|receipt|binding|semantics|shape)|head\.(checked|use)|capability\.(checked|use)|local\.delta|result\.(selected|provenance|status))$/}
      function profile_group(g){return g ~ /^(hook|raw\.(status|stderr)|channel|result\.summary)$/}
      NF<2 || $0=="" {fail("MALFORMED")}
      {
        if (fatal) next
        g=$1
        if (mode=="model" && !model_group(g)) fail("MALFORMED non-model-group " g)
        if (mode=="profile" && !profile_group(g)) fail("MALFORMED non-profile-group " g)
        if (mode=="actual" && !model_group(g) && !profile_group(g)) fail("MALFORMED unknown-group " g)
        if (g ~ /^(input\.|repository\.|root\.|binding\.|head\.|capability\.|local\.delta$|result\.status$)/ && NF!=2) fail("MALFORMED arity " g)
        if (g=="result.selected" && NF!=4) fail("MALFORMED arity " g)
        if (g=="result.provenance" && NF!=6) fail("MALFORMED arity " g)
        if (g=="channel" && NF!=3) fail("MALFORMED arity channel")
        if (g=="hook" && NF!=3) fail("MALFORMED arity hook")
        if (g=="result.summary" && NF!=5) fail("MALFORMED arity result.summary")
        if (g=="raw.status" || g=="raw.stderr") if (NF!=2) fail("MALFORMED arity " g)
        if (seen[$0]++) fail("MALFORMED duplicate " g)
        known[g]=1
        count[g]++
        if (g=="channel") { if (!($2 ~ /^(input\.(attempted|checked|consumed)|repository\.(after|before)|result\.(provenance|selected))$/) || !($3=="present")) fail("MALFORMED channel-marker " $2); channel[$2]++ }
      }
      END {
        if (NR==0) {fail("MALFORMED empty")}
        nreq=split("binding.binding binding.definition binding.receipt binding.semantics binding.shape capability.checked capability.use head.checked head.use root.requested root.checked root.attempted local.delta result.status", req, " ")
        npreq=split("hook raw.status raw.stderr result.summary", preq, " ")
        if (mode=="model" || mode=="actual") for (i=1; i<=nreq; i++) if (count[req[i]] != 1) fail("MALFORMED required-group " req[i])
        if (mode=="profile" || mode=="actual") for (i=1; i<=npreq; i++) if (count[preq[i]] != 1) fail("MALFORMED required-group " preq[i])
        if (mode=="profile" || mode=="actual") {
          nch=split("input.attempted input.checked input.consumed repository.after repository.before result.provenance result.selected", ch, " ")
          for (i=1; i<=nch; i++) if (channel[ch[i]] != 1) fail("MALFORMED channel-marker " ch[i])
        }
        if (fatal) exit 1
      }
    ' "$f" || return 1
}
