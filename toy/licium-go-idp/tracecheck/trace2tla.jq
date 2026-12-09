def nums: "{" + (map(tostring) | join(", ")) + "}";
def pairset:
  "{" + (map("<<" + (.[0] | tostring) + ", " + (.[1] | tostring) + ">>") | join(", ")) + "}";
def event_tla:
  if .kind == "root" then "Root(" + (.id | tostring) + ")"
  elif .kind == "fact" then "Fact(" + (.id | tostring) + ")"
  else error("unsupported event kind") end;
def row_tla:
  "[store |-> \"" + .store + "\", op |-> \"" + .op + "\", " +
  (if .op == "receive" then "event |-> " + (.event | event_tla) + ", " else "" end) +
  "result |-> [heads |-> " + (.result.heads | nums) +
  ", basis |-> " + (.result.basis | nums) +
  ", rows |-> " + (.result.rows | pairset) +
  ", strict |-> \"" + .result.strict + "\", compatible |-> \"" + .result.compatible +
  "\", conflictWitness |-> " + (.result.conflictWitness | pairset) + "]]";
def sorted_unique_ints:
  type == "array" and all(.[]; type == "number" and floor == .) and . == (unique | sort);
def sorted_unique_pairs:
  type == "array" and
  all(.[]; type == "array" and length == 2 and all(.[]; type == "number" and floor == .)) and
  . == (unique | sort_by([.[0], .[1]]));
def exact_keys($want): (keys | sort) == ($want | sort);
def valid_result:
  type == "object" and
  exact_keys(["heads", "basis", "rows", "strict", "compatible", "conflictWitness"]) and
  (.heads | sorted_unique_ints) and (.basis | sorted_unique_ints) and
  (.rows | sorted_unique_pairs) and (.conflictWitness | sorted_unique_pairs) and
  (.strict == "incomplete" or .strict == "complete" or .strict == "conflict") and
  (.compatible == "incomplete" or .compatible == "complete");
def valid_event:
  type == "object" and exact_keys(["kind", "id"]) and
  (.kind == "root" or .kind == "fact") and (.id | type == "number" and floor == .);

if type != "array" or length == 0 then error("trace must contain at least one JSONL row") else . end
| to_entries
| map(. as $entry | .value as $row |
  if ($row | type) != "object" then error("row \($entry.key + 1): expected object")
  elif ($row.op == "receive" and ($row | exact_keys(["store", "op", "event", "result"]))) then
    if ($row.event | valid_event) and ($row.result | valid_result) and
       ($row.store == "D" or $row.store == "E") and
       ($row.event.kind != "root" or $row.event.id == 1 or $row.event.id == 2 or $row.event.id == 3) and
       ($row.event.kind != "fact" or $row.event.id == 1 or $row.event.id == 2)
    then $row else error("row \($entry.key + 1): invalid receive row") end
  elif ($row.op == "evaluate" and ($row | exact_keys(["store", "op", "result"]))) then
    if ($row.result | valid_result) and ($row.store == "D" or $row.store == "E")
    then $row else error("row \($entry.key + 1): invalid evaluate row") end
  else error("row \($entry.key + 1): unexpected keys or operation") end)
| "------------------------------ MODULE TraceData ------------------------------\nEXTENDS MultiHead\nTrace == <<\n" +
  (map(row_tla) | join(",\n")) +
  "\n>>\n============================================================================="
