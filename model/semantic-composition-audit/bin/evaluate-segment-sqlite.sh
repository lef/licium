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

sqlite3 -noheader -tabs :memory: <<SQL >"$tmpdir/cases.tsv"
WITH RECURSIVE
g(n) AS (VALUES(0) UNION ALL SELECT n+1 FROM g WHERE n<63),
bits(bit,src,dst) AS (VALUES(0,0,1),(1,0,2),(2,1,0),(3,1,2),(4,2,0),(5,2,1)),
names(op,output_kind,ord) AS (VALUES('composition','binary-edge-set',1),('fixed_point','binary-edge-set',2),('projection','unary-node-set',3),('selection','binary-edge-set',4),('set_union','binary-edge-set',5)),
triples(a,b,c) AS (SELECT $segment,b.n,c.n FROM g b CROSS JOIN g c),
members(a,b,c,which,m) AS (
  SELECT a,b,c,1,a FROM triples UNION ALL
  SELECT a,b,c,2,b FROM triples UNION ALL
  SELECT a,b,c,3,c FROM triples
),
edges(a,b,c,which,src,dst) AS (
  SELECT a,b,c,which,src,dst FROM members JOIN bits ON ((m >> bit) & 1)=1
),
merged_edges(a,b,c,src,dst) AS (SELECT DISTINCT a,b,c,src,dst FROM edges),
composition(a,b,c,which,src,dst) AS (
  SELECT e1.a,e1.b,e1.c,e1.which,e1.src,e2.dst
  FROM edges e1 JOIN edges e2
    ON e1.a=e2.a AND e1.b=e2.b AND e1.c=e2.c
   AND e1.which=e2.which AND e1.dst=e2.src
  GROUP BY 1,2,3,4,5,6
),
merged_composition(a,b,c,src,dst) AS (
  SELECT e1.a,e1.b,e1.c,e1.src,e2.dst
  FROM merged_edges e1 JOIN merged_edges e2
    ON e1.a=e2.a AND e1.b=e2.b AND e1.c=e2.c AND e1.dst=e2.src
  GROUP BY 1,2,3,4,5
),
paths(a,b,c,which,src,dst) AS (
  SELECT * FROM edges UNION
  SELECT p.a,p.b,p.c,p.which,p.src,e.dst
  FROM paths p JOIN edges e
    ON p.a=e.a AND p.b=e.b AND p.c=e.c AND p.which=e.which AND p.dst=e.src
),
merged_paths(a,b,c,src,dst) AS (
  SELECT * FROM merged_edges UNION
  SELECT p.a,p.b,p.c,p.src,e.dst
  FROM merged_paths p JOIN merged_edges e
    ON p.a=e.a AND p.b=e.b AND p.c=e.c AND p.dst=e.src
),
relations(op,a,b,c,side,src,dst) AS (
  SELECT 'set_union',a,b,c,'parts',src,dst FROM edges UNION
  SELECT 'set_union',a,b,c,'merged',src,dst FROM merged_edges UNION
  SELECT 'selection',a,b,c,'parts',src,dst FROM edges WHERE src=0 UNION
  SELECT 'selection',a,b,c,'merged',src,dst FROM merged_edges WHERE src=0 UNION
  SELECT 'projection',a,b,c,'parts',0,dst FROM edges WHERE src=0 UNION
  SELECT 'projection',a,b,c,'merged',0,dst FROM merged_edges WHERE src=0 UNION
  SELECT 'composition',a,b,c,'parts',src,dst FROM composition UNION
  SELECT 'composition',a,b,c,'merged',src,dst FROM merged_composition UNION
  SELECT 'fixed_point',a,b,c,'parts',src,dst FROM paths UNION
  SELECT 'fixed_point',a,b,c,'merged',src,dst FROM merged_paths
),
aggregated(op,a,b,c,side,mask) AS (
  SELECT op,a,b,c,side,sum(DISTINCT (1 << (src*3+dst)))
  FROM relations GROUP BY op,a,b,c,side
),
cases AS (
  SELECT t.a,t.b,t.c,n.op,n.output_kind,n.ord,
         coalesce(m.mask,0) merged_mask,
         coalesce(p.mask,0) parts_mask
  FROM triples t CROSS JOIN names n
  LEFT JOIN aggregated m ON m.op=n.op AND m.a=t.a AND m.b=t.b AND m.c=t.c AND m.side='merged'
  LEFT JOIN aggregated p ON p.op=n.op AND p.a=t.a AND p.b=t.b AND p.c=t.c AND p.side='parts'
)
SELECT a,b,c,op,output_kind,merged_mask,parts_mask,merged_mask!=parts_mask
FROM cases ORDER BY b,c,ord;
SQL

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
