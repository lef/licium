------------------------------ MODULE TraceData ------------------------------
EXTENDS MultiHead
Trace == <<
[store |-> "D", op |-> "receive", event |-> Root(1), result |-> [heads |-> {1}, basis |-> {1}, rows |-> {}, strict |-> "incomplete", compatible |-> "incomplete", conflictWitness |-> {}]],
[store |-> "D", op |-> "receive", event |-> Fact(1), result |-> [heads |-> {1}, basis |-> {1}, rows |-> {<<1, 1>>}, strict |-> "complete", compatible |-> "complete", conflictWitness |-> {}]],
[store |-> "D", op |-> "receive", event |-> Root(2), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {}, strict |-> "incomplete", compatible |-> "incomplete", conflictWitness |-> {}]],
[store |-> "D", op |-> "receive", event |-> Fact(2), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "D", op |-> "receive", event |-> Root(2), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "E", op |-> "receive", event |-> Fact(2), result |-> [heads |-> {0}, basis |-> {0}, rows |-> {<<0, 0>>}, strict |-> "complete", compatible |-> "complete", conflictWitness |-> {}]],
[store |-> "E", op |-> "receive", event |-> Root(2), result |-> [heads |-> {2}, basis |-> {2}, rows |-> {<<2, 2>>}, strict |-> "complete", compatible |-> "complete", conflictWitness |-> {}]],
[store |-> "E", op |-> "receive", event |-> Root(1), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {}, strict |-> "incomplete", compatible |-> "incomplete", conflictWitness |-> {}]],
[store |-> "E", op |-> "receive", event |-> Fact(1), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "E", op |-> "receive", event |-> Fact(1), result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "D", op |-> "evaluate", result |-> [heads |-> {1, 2, 99}, basis |-> {1, 2, 99}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "E", op |-> "evaluate", result |-> [heads |-> {1, 2}, basis |-> {1, 2}, rows |-> {<<1, 1>>, <<2, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "D", op |-> "receive", event |-> Root(3), result |-> [heads |-> {3}, basis |-> {3}, rows |-> {<<3, 1>>, <<3, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "E", op |-> "receive", event |-> Root(3), result |-> [heads |-> {3}, basis |-> {3}, rows |-> {<<3, 1>>, <<3, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "D", op |-> "evaluate", result |-> [heads |-> {3}, basis |-> {3}, rows |-> {<<3, 1>>, <<3, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]],
[store |-> "E", op |-> "evaluate", result |-> [heads |-> {3}, basis |-> {3}, rows |-> {<<3, 1>>, <<3, 2>>}, strict |-> "conflict", compatible |-> "complete", conflictWitness |-> {<<1, 2>>}]]
>>
=============================================================================
