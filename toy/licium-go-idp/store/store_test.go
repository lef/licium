package store_test

import (
	"bytes"
	"context"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"reflect"
	"strconv"
	"strings"
	"testing"

	"licium.local/toy/idp/store"
)

var (
	root1 = store.Event{Kind: store.Root, ID: 1}
	root2 = store.Event{Kind: store.Root, ID: 2}
	merge = store.Event{Kind: store.Root, ID: 3}
	fact1 = store.Event{Kind: store.Fact, ID: 1}
	fact2 = store.Event{Kind: store.Fact, ID: 2}
)

func localStore(t *testing.T, trace *store.Recorder) (*store.Store, string) {
	t.Helper()
	path := filepath.Join(t.TempDir(), "idp.sqlite")
	s, err := store.Open(context.Background(), path, "D", trace)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { s.Close() })
	return s, path
}

func receive(t *testing.T, s *store.Store, events ...store.Event) store.Result {
	t.Helper()
	var result store.Result
	for _, e := range events {
		var err error
		result, err = s.Receive(context.Background(), e)
		if err != nil {
			t.Fatal(err)
		}
	}
	return result
}

func evaluate(t *testing.T, s *store.Store) store.Result {
	t.Helper()
	out, err := s.Evaluate(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	return out
}

func TestSameCutAndDuplicate(t *testing.T) {
	d, path := localStore(t, nil)
	e, _ := localStore(t, nil)
	left := receive(t, d, root1, fact1, root2, fact2)
	right := receive(t, e, fact2, root2, root1, fact1)
	if !reflect.DeepEqual(left, right) || !reflect.DeepEqual(left, evaluate(t, d)) {
		t.Fatal("same receive cut produced different results")
	}
	if !reflect.DeepEqual(left, receive(t, d, root2, fact2, fact2)) {
		t.Fatal("exact duplicate changed the result")
	}
	if !reflect.DeepEqual(left.Heads, []int{1, 2}) || !reflect.DeepEqual(left.Basis, left.Heads) ||
		!reflect.DeepEqual(left.Rows, [][2]int{{1, 1}, {2, 2}}) ||
		left.Strict != "conflict" || left.Compatible != "complete" ||
		!reflect.DeepEqual(left.ConflictWitness, [][2]int{{1, 2}}) ||
		!reflect.DeepEqual(left.Pairs, []store.Pair{{Key: "change", Value: "grant"}, {Key: "change", Value: "retract"}}) {
		t.Fatalf("wrong complete observation: %+v", left)
	}
	if err := d.Close(); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(path)
	if err != nil || !bytes.HasPrefix(data, []byte("SQLite format 3\x00")) {
		t.Fatal("expected a durable SQLite database")
	}
	reopened, err := store.Open(context.Background(), path, "D", nil)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { reopened.Close() })
	if after := evaluate(t, reopened); !reflect.DeepEqual(left, after) {
		t.Fatal("reopening changed the receive cut")
	}
}

func TestNoPhantomOrPartialRows(t *testing.T) {
	s, _ := localStore(t, nil)
	if base := evaluate(t, s); !reflect.DeepEqual(base.Heads, []int{0}) || !reflect.DeepEqual(base.Rows, [][2]int{{0, 0}}) {
		t.Fatal("base root/fact must be present at Init only")
	}
	if got := receive(t, s, fact2); !reflect.DeepEqual(got.Heads, []int{0}) || !reflect.DeepEqual(got.Basis, []int{0}) {
		t.Fatal("unreceived root used as a head or basis")
	}
	missing := receive(t, s, merge)
	if !reflect.DeepEqual(missing.Heads, []int{0, 3}) || missing.Strict != "incomplete" || missing.Compatible != "incomplete" ||
		len(missing.Rows)+len(missing.Pairs)+len(missing.ConflictWitness) != 0 {
		t.Fatalf("treated a missing member or intermediate root as received: %+v", missing)
	}
	if got := receive(t, s, fact1, root1); !reflect.DeepEqual(got.Heads, []int{3}) ||
		!reflect.DeepEqual(got.Rows, [][2]int{{3, 1}, {3, 2}}) || got.Strict != "conflict" || got.Compatible != "complete" {
		t.Fatalf("wrong direct-parent result: %+v", got)
	}
}

func TestTraceRecordsActualOperations(t *testing.T) {
	var out bytes.Buffer
	s, _ := localStore(t, store.NewRecorder(&out))
	receive(t, s, root1, root1)
	evaluate(t, s)
	if _, err := s.Receive(context.Background(), store.Event{Kind: store.Root, ID: 99}); err == nil {
		t.Fatal("out-of-fixture root admitted")
	}
	want := `{"store":"D","op":"receive","event":{"kind":"root","id":1},"result":{"heads":[1],"basis":[1],"rows":[],"strict":"incomplete","compatible":"incomplete","conflictWitness":[]}}` + "\n"
	want += want
	want += `{"store":"D","op":"evaluate","result":{"heads":[1],"basis":[1],"rows":[],"strict":"incomplete","compatible":"incomplete","conflictWitness":[]}}` + "\n"
	if out.String() != want {
		t.Fatal("trace lost an operation or has a wrong schema")
	}
}

func TestStoreImportBoundary(t *testing.T) {
	files, err := os.ReadDir(".")
	if err != nil {
		t.Fatal(err)
	}
	for _, f := range files {
		if f.IsDir() || !strings.HasSuffix(f.Name(), ".go") || strings.HasSuffix(f.Name(), "_test.go") {
			continue
		}
		ast, err := parser.ParseFile(token.NewFileSet(), f.Name(), nil, parser.ImportsOnly)
		if err != nil {
			t.Fatal(err)
		}
		for _, imp := range ast.Imports {
			path, _ := strconv.Unquote(imp.Path.Value)
			if path == "modernc.org/sqlite" {
				continue
			}
			if strings.Contains(strings.Split(path, "/")[0], ".") || strings.HasPrefix(path, "net/") || path == "net" || path == "C" {
				t.Errorf("store must not import a protocol engine, JWT, network, cgo, or app package: %q", path)
			}
		}
	}
}
