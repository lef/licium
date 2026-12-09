#!/bin/sh
# contextus-dev-sh: tier=3 role=long-evaluator spec=model/semantic-composition-audit/specs/testing.md
set -eu
[ "$#" -eq 2 ] || exit 2
segment=$1
outfile=$2
case $segment in ''|*[!0-9]*) exit 2;; esac
[ "$segment" -le 63 ] || exit 2
[ ! -e "$outfile" ] || exit 73

tmpdir=$outfile.tmp.$$
mkdir -p "$tmpdir"
trap 'rm -rf "$tmpdir"' EXIT HUP INT TERM

# Canonical case rows are part of the parity evidence. Equal totals alone are
# insufficient: both complete and mismatching case identities are hashed.
awk -v a="$segment" '
BEGIN {
  OFS="\t"; p[0]=1; for(i=1;i<10;i++) p[i]=p[i-1]*2
  op[1]="composition"; op[2]="fixed_point"; op[3]="projection"; op[4]="selection"; op[5]="set_union"
  for (b=0;b<64;b++) for (c=0;c<64;c++) {
    merged_source=uni(uni(a,b,6),c,6)
    for (n=1;n<=5;n++) {
      name=op[n]
      merged=eval(name,merged_source)
      parts=uni(uni(eval(name,a),eval(name,b),9),eval(name,c),9)
      output_kind=(name=="projection"?"unary-node-set":"binary-edge-set")
      print a,b,c,name,output_kind,merged,parts,(merged!=parts)
    }
  }
}
function bit(m,k) { return int(m/p[k])%2 }
function uni(x,y,n, r,k) { r=0; for(k=0;k<n;k++) if(bit(x,k)||bit(y,k)) r+=p[k]; return r }
function edge(m,i,j,k) {
  if(i==j) return 0
  if(i==0&&j==1) k=0; else if(i==0&&j==2) k=1
  else if(i==1&&j==0) k=2; else if(i==1&&j==2) k=3
  else if(i==2&&j==0) k=4; else k=5
  return bit(m,k)
}
function eval(name,m, r,i,j,k,reach) {
  r=0
  if(name=="set_union") { for(i=0;i<3;i++) for(j=0;j<3;j++) if(edge(m,i,j)) r+=p[i*3+j]; return r }
  if(name=="selection") { for(j=0;j<3;j++) if(edge(m,0,j)) r+=p[j]; return r }
  if(name=="projection") { for(j=0;j<3;j++) if(edge(m,0,j)) r+=p[j]; return r }
  if(name=="composition") { for(i=0;i<3;i++) for(k=0;k<3;k++) { for(j=0;j<3;j++) if(edge(m,i,j)&&edge(m,j,k)) { r+=p[i*3+k]; break } } return r }
  delete reach
  for(i=0;i<3;i++) for(j=0;j<3;j++) if(edge(m,i,j)) reach[i SUBSEP j]=1
  for(k=0;k<3;k++) for(i=0;i<3;i++) for(j=0;j<3;j++) if(reach[i SUBSEP k]&&reach[k SUBSEP j]) reach[i SUBSEP j]=1
  for(i=0;i<3;i++) for(j=0;j<3;j++) if(reach[i SUBSEP j]) r+=p[i*3+j]
  return r
}
' >"$tmpdir/cases.tsv"

printf 'segment\toperation\tcases\tmismatches\tcase_digest\tmismatch_digest\n' >"$tmpdir/report.tsv"
for operation in composition fixed_point projection selection set_union; do
  awk -F '\t' -v op="$operation" '$4==op' "$tmpdir/cases.tsv" >"$tmpdir/$operation.all"
  awk -F '\t' '$8==1' "$tmpdir/$operation.all" >"$tmpdir/$operation.mismatch"
  cases=$(awk 'END{print NR+0}' "$tmpdir/$operation.all")
  mismatches=$(awk 'END{print NR+0}' "$tmpdir/$operation.mismatch")
  case_digest=$(sha256sum "$tmpdir/$operation.all" | awk '{print $1}')
  mismatch_digest=$(sha256sum "$tmpdir/$operation.mismatch" | awk '{print $1}')
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$segment" "$operation" "$cases" "$mismatches" "$case_digest" "$mismatch_digest" >>"$tmpdir/report.tsv"
done
mv "$tmpdir/report.tsv" "$outfile"
trap - EXIT HUP INT TERM
rm -rf "$tmpdir"
