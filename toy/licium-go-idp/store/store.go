// Package store implements the finite Versions/Roots fixture in MultiHead.tla.
// It knows neither identities nor protocols. SQLite is an implementation choice.
package store

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"io"
	"sync"

	_ "modernc.org/sqlite"
)

type Kind string

const (
	Root Kind = "root"
	Fact Kind = "fact"
)

type Event struct {
	Kind Kind `json:"kind"`
	ID   int  `json:"id"`
}

type Pair struct{ Key, Value string }

type Result struct {
	Heads           []int    `json:"heads"`
	Basis           []int    `json:"basis"`
	Rows            [][2]int `json:"rows"`
	Strict          string   `json:"strict"`
	Compatible      string   `json:"compatible"`
	ConflictWitness [][2]int `json:"conflictWitness"`
	Pairs           []Pair   `json:"-"`
}

// Recorder captures committed receives and successful explicit evaluations in
// order. Share the same Recorder across stores for one trace. Concurrent stores
// are serialized for the full observed operation; no timestamps or data pairs
// are emitted. The first writer failure invalidates the entire capture.
type Recorder struct {
	mu      sync.Mutex
	encoder *json.Encoder
	err     error
}

func NewRecorder(w io.Writer) *Recorder {
	return &Recorder{encoder: json.NewEncoder(w)}
}

type traceLine struct {
	Store  string `json:"store"`
	Op     string `json:"op"`
	Event  *Event `json:"event,omitempty"`
	Result Result `json:"result"`
}

type Store struct {
	db    *sql.DB
	id    string
	trace *Recorder
}

const fixtureSchema = `
CREATE TABLE IF NOT EXISTS roots (id INTEGER PRIMARY KEY);
CREATE TABLE IF NOT EXISTS root_parent (root_id INTEGER NOT NULL REFERENCES roots, parent_id INTEGER NOT NULL, PRIMARY KEY (root_id, parent_id));
CREATE TABLE IF NOT EXISTS root_member (root_id INTEGER NOT NULL REFERENCES roots, object_id INTEGER NOT NULL, PRIMARY KEY (root_id, object_id));
CREATE TABLE IF NOT EXISTS pair (object_id INTEGER PRIMARY KEY, key TEXT NOT NULL, value TEXT NOT NULL);
INSERT OR IGNORE INTO roots VALUES (0);
INSERT OR IGNORE INTO root_member VALUES (0, 0);
INSERT OR IGNORE INTO pair VALUES (0, 'change', 'baseline');`

// Open opens and initializes a local database. The bootstrap is Model Init,
// not a delivery. A trace matched against Init must start from a new file.
func Open(ctx context.Context, path, id string, trace *Recorder) (*Store, error) {
	if path == "" || (id != "D" && id != "E") {
		return nil, errors.New("a SQLite path and fixture store ID D or E are required")
	}
	db, err := sql.Open("sqlite", path)
	if err != nil {
		return nil, err
	}
	db.SetMaxOpenConns(1)
	if err := initialize(ctx, db); err != nil {
		db.Close()
		return nil, err
	}
	return &Store{db: db, id: id, trace: trace}, nil
}

func initialize(ctx context.Context, db *sql.DB) error {
	tx, err := db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if _, err := tx.ExecContext(ctx, fixtureSchema); err != nil {
		return err
	}
	return tx.Commit()
}

func (s *Store) Close() error { return s.db.Close() }

var errFixtureEvent = errors.New("event is outside the fixed Versions fixture")

func (s *Store) Receive(ctx context.Context, event Event) (Result, error) {
	if (event.Kind == Root && event.ID >= 1 && event.ID <= 3) ||
		(event.Kind == Fact && event.ID >= 1 && event.ID <= 2) {
		return s.observe(ctx, &event)
	}
	return Result{}, errFixtureEvent
}

func (s *Store) Evaluate(ctx context.Context) (Result, error) {
	return s.observe(ctx, nil)
}

func (s *Store) observe(ctx context.Context, event *Event) (Result, error) {
	if s.trace != nil {
		s.trace.mu.Lock()
		defer s.trace.mu.Unlock()
		if s.trace.err != nil {
			return Result{}, s.trace.err
		}
	}
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return Result{}, err
	}
	defer tx.Rollback()
	op := "evaluate"
	if event != nil {
		op = "receive"
		if err := receive(ctx, tx, *event); err != nil {
			return Result{}, err
		}
	}
	result, err := evaluate(ctx, tx)
	if err != nil {
		return Result{}, err
	}
	if err := tx.Commit(); err != nil {
		return Result{}, err
	}
	if s.trace != nil {
		s.trace.err = s.trace.encoder.Encode(traceLine{s.id, op, event, result})
		if s.trace.err != nil {
			return Result{}, s.trace.err
		}
	}
	return result, nil
}

func receive(ctx context.Context, tx *sql.Tx, e Event) error {
	if e.Kind == Fact {
		values := []string{"baseline", "grant", "retract"}
		_, err := tx.ExecContext(ctx, `INSERT OR IGNORE INTO pair VALUES (?, 'change', ?)`, e.ID, values[e.ID])
		return err
	}
	if _, err := tx.ExecContext(ctx, `INSERT OR IGNORE INTO roots VALUES (?)`, e.ID); err != nil {
		return err
	}
	parents, members := []int{0}, []int{e.ID}
	if e.ID == 3 {
		parents, members = []int{1, 2}, []int{1, 2}
	}
	for _, p := range parents {
		if _, err := tx.ExecContext(ctx, `INSERT OR IGNORE INTO root_parent VALUES (?, ?)`, e.ID, p); err != nil {
			return err
		}
	}
	for _, m := range members {
		if _, err := tx.ExecContext(ctx, `INSERT OR IGNORE INTO root_member VALUES (?, ?)`, e.ID, m); err != nil {
			return err
		}
	}
	return nil
}

func evaluate(ctx context.Context, tx *sql.Tx) (Result, error) {
	res := Result{Heads: []int{}, Basis: []int{}, Rows: [][2]int{}, Strict: "complete", Compatible: "complete", ConflictWitness: [][2]int{}, Pairs: []Pair{}}
	// Direct parents of received roots hide heads; no transitive traversal and
	// no joining against a catalog of merely possible roots.
	rows, err := tx.QueryContext(ctx, `
		SELECT r.id, m.object_id, p.key, p.value
		FROM roots r
		JOIN root_member m ON m.root_id = r.id
		LEFT JOIN pair p ON p.object_id = m.object_id
		WHERE NOT EXISTS (SELECT 1 FROM root_parent rp WHERE rp.parent_id = r.id)
		ORDER BY r.id, m.object_id`)
	if err != nil {
		return Result{}, err
	}
	defer rows.Close()
	var incomplete, grant, retract bool
	seen := map[int]bool{}
	for rows.Next() {
		var head, fact int
		var key, value sql.NullString
		if err := rows.Scan(&head, &fact, &key, &value); err != nil {
			return Result{}, err
		}
		if len(res.Heads) == 0 || res.Heads[len(res.Heads)-1] != head {
			res.Heads = append(res.Heads, head)
		}
		if !key.Valid || !value.Valid {
			incomplete = true
			continue
		}
		res.Rows = append(res.Rows, [2]int{head, fact})
		if !seen[fact] {
			res.Pairs = append(res.Pairs, Pair{key.String, value.String})
			seen[fact] = true
		}
		grant = grant || fact == 1
		retract = retract || fact == 2
	}
	if err := rows.Err(); err != nil {
		return Result{}, err
	}
	res.Basis = append(res.Basis, res.Heads...)
	if incomplete {
		res.Rows, res.Pairs = res.Rows[:0], res.Pairs[:0]
		res.Strict, res.Compatible = "incomplete", "incomplete"
	} else if grant && retract {
		res.Strict = "conflict"
		res.ConflictWitness = append(res.ConflictWitness, [2]int{1, 2})
	}
	return res, nil
}
