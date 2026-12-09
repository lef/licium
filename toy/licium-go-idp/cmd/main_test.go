package main

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/json"
	"errors"
	"flag"
	"io"
	"net/http"
	"net/http/cookiejar"
	"net/http/httptest"
	"net/url"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/zitadel/oidc/v3/pkg/client/rp"
	httphelper "github.com/zitadel/oidc/v3/pkg/http"
	"github.com/zitadel/oidc/v3/pkg/oidc"
	"licium.local/toy/idp/store"
)

var traceOutput = flag.String("trace-output", "", "write the synthetic validated E2E trace to this path")

type loginObservation struct {
	subject  string
	issuer   string
	claim    any
	userinfo any
	refresh  bool
}

func TestOIDCTwoStores(t *testing.T) {
	ctx := context.Background()
	var trace bytes.Buffer
	recorder := store.NewRecorder(&trace)
	dir := t.TempDir()
	newStore := func(id string) *store.Store {
		s, err := store.Open(ctx, filepath.Join(dir, id+".sqlite"), id, recorder)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { s.Close() })
		return s
	}
	d, e := newStore("D"), newStore("E")
	put := func(s *store.Store, events ...store.Event) {
		for _, ev := range events {
			if _, err := s.Receive(ctx, ev); err != nil {
				t.Fatal(err)
			}
		}
	}
	root1, root2, merge := root(1), root(2), root(3)
	fact1, fact2 := fact(1), fact(2)
	put(d, root1, fact1, root2, fact2, root2)
	put(e, fact2, root2, root1, fact1, fact1)
	left, right := runLogin(t, d), runLogin(t, e)
	if left.subject != "fixture-subject" || left.subject != right.subject || left.issuer == right.issuer {
		t.Fatal("expected same synthetic subject, distinct issuers")
	}
	want := []any{"grant", "retract"}
	for _, o := range []loginObservation{left, right} {
		if o.refresh || !reflect.DeepEqual(o.claim, want) || !reflect.DeepEqual(o.userinfo, want) {
			t.Fatalf("ID token/UserInfo claim mismatch or refresh token present: %#v", o)
		}
	}
	put(d, merge)
	put(e, merge)
	for _, s := range []*store.Store{d, e} {
		got, err := s.Evaluate(ctx)
		if err != nil || !reflect.DeepEqual(got.Heads, []int{3}) || got.Strict != "conflict" {
			t.Fatal("merge did not reduce the heads while retaining the witness")
		}
	}
	var records []traceRecord
	decoder := json.NewDecoder(bytes.NewReader(trace.Bytes()))
	for {
		var record traceRecord
		err := decoder.Decode(&record)
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			t.Fatalf("could not parse recorder output: %v", err)
		}
		records = append(records, record)
	}
	wantOps := []traceRecord{
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 1}},
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Fact, ID: 1}},
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 2}},
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Fact, ID: 2}},
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 2}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Fact, ID: 2}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 2}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 1}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Fact, ID: 1}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Fact, ID: 1}},
		{Store: "D", Op: "evaluate"}, // one frozen observation for D's token and ID Token
		{Store: "E", Op: "evaluate"}, // one frozen observation for E's token and ID Token
		{Store: "D", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 3}},
		{Store: "E", Op: "receive", Event: &store.Event{Kind: store.Root, ID: 3}},
		{Store: "D", Op: "evaluate"},
		{Store: "E", Op: "evaluate"},
	}
	if len(records) != len(wantOps) || bytes.Count(trace.Bytes(), []byte{'\n'}) != len(wantOps) {
		t.Fatalf("expected 16 actual store operations, got %d records", len(records))
	}
	for i, want := range wantOps {
		got := records[i]
		if got.Store != want.Store || got.Op != want.Op || !reflect.DeepEqual(got.Event, want.Event) {
			t.Fatalf("trace operation %d did not match actual test schedule", i+1)
		}
	}
	wantLogin := store.Result{Heads: []int{1, 2}, Basis: []int{1, 2}, Rows: [][2]int{{1, 1}, {2, 2}}, Strict: "conflict", Compatible: "complete", ConflictWitness: [][2]int{{1, 2}}}
	if !reflect.DeepEqual(records[10].Result, wantLogin) || !reflect.DeepEqual(records[11].Result, wantLogin) {
		t.Fatal("login-time token evaluations did not observe the exact complete two-branch cut")
	}
	wantMerged := store.Result{Heads: []int{3}, Basis: []int{3}, Rows: [][2]int{{3, 1}, {3, 2}}, Strict: "conflict", Compatible: "complete", ConflictWitness: [][2]int{{1, 2}}}
	if !reflect.DeepEqual(records[14].Result, wantMerged) || !reflect.DeepEqual(records[15].Result, wantMerged) {
		t.Fatal("post-merge explicit evaluations did not observe the merge cut")
	}
	if *traceOutput != "" {
		if err := os.WriteFile(*traceOutput, trace.Bytes(), 0o600); err != nil {
			t.Fatal("unable to write synthetic trace")
		}
	}
}

func TestLocalDemoEntryCompletesWithAlternateProjection(t *testing.T) {
	ctx := context.Background()
	repo, err := store.Open(ctx, filepath.Join(t.TempDir(), "single.sqlite"), "D", nil)
	if err != nil {
		t.Fatal(err)
	}
	defer repo.Close()
	for _, event := range []store.Event{root(1), fact(1)} {
		if _, err := repo.Receive(ctx, event); err != nil {
			t.Fatal(err)
		}
	}
	opServer := httptest.NewUnstartedServer(nil)
	t.Cleanup(opServer.Close)
	issuer := "http://" + opServer.Listener.Addr().String()
	redirectURI := issuer + "/demo/callback"
	handler, err := newToy(issuer, redirectURI, repo)
	if err != nil {
		t.Fatal(err)
	}
	handler, err = withDemoRP(handler, issuer, redirectURI)
	if err != nil {
		t.Fatal(err)
	}
	opServer.Config.Handler = handler
	opServer.Start()
	jar, err := cookiejar.New(nil)
	if err != nil {
		t.Fatal(err)
	}
	browser := &http.Client{Jar: jar, Timeout: 10 * time.Second}
	landing, err := browser.Get(opServer.URL + "/demo/")
	if err != nil {
		t.Fatal("demo landing page did not load")
	}
	landing.Body.Close()
	if landing.StatusCode != http.StatusOK {
		t.Fatalf("demo landing returned HTTP %d", landing.StatusCode)
	}
	selection, err := browser.Get(opServer.URL + "/demo/login")
	if err != nil {
		t.Fatal("demo login did not reach fixed-user selection")
	}
	selection.Body.Close()
	if selection.StatusCode != http.StatusOK || selection.Request.URL.Path != "/select-user" {
		t.Fatalf("demo login reached %s with HTTP %d", selection.Request.URL.Path, selection.StatusCode)
	}
	finished, err := browser.PostForm(selection.Request.URL.String(), url.Values{"user": {"fixture-subject"}})
	if err != nil {
		t.Fatal("demo code flow did not complete")
	}
	defer finished.Body.Close()
	body, err := io.ReadAll(finished.Body)
	if err != nil {
		t.Fatal("could not read demo result")
	}
	page := string(body)
	if finished.StatusCode != http.StatusOK ||
		!strings.Contains(page, "Fixture subject: fixture-subject") ||
		!strings.Contains(page, "<li>grant</li>") || strings.Contains(page, "retract") ||
		!strings.Contains(page, "Strict conflict is not authority") ||
		strings.Contains(page, "access_token") || strings.Contains(page, "id_token") {
		t.Fatalf("demo did not display only the alternate synthetic projection safely: HTTP %d %q", finished.StatusCode, page)
	}
}

func TestSelectionPageEscapesAttributePunctuation(t *testing.T) {
	repo, err := store.Open(context.Background(), filepath.Join(t.TempDir(), "escape.sqlite"), "D", nil)
	if err != nil {
		t.Fatal(err)
	}
	defer repo.Close()
	handler, err := newToy("http://127.0.0.1:8080", "http://127.0.0.1:8090/callback", repo)
	if err != nil {
		t.Fatal(err)
	}
	request := httptest.NewRequest(http.MethodGet, "/select-user?id=a%26b", nil)
	response := httptest.NewRecorder()
	handler.ServeHTTP(response, request)
	if response.Code != http.StatusOK || !strings.Contains(response.Body.String(), `value="a&amp;b"`) ||
		strings.Contains(response.Body.String(), `value="a&b"`) {
		t.Fatalf("selection page did not escape query text in an HTML attribute: %q", response.Body.String())
	}
}

func TestRunRefusesTracePathCollisionsWithoutWriting(t *testing.T) {
	temp := t.TempDir()
	existing := filepath.Join(temp, "existing.sqlite")
	want := []byte("keep these existing bytes")
	if err := os.WriteFile(existing, want, 0o600); err != nil {
		t.Fatal(err)
	}
	if err := run(context.Background(), existing, existing, "127.0.0.1:0"); err == nil {
		t.Fatal("same resolved database and trace path was accepted")
	}
	got, err := os.ReadFile(existing)
	if err != nil || !bytes.Equal(got, want) {
		t.Fatal("path-collision refusal changed the existing file")
	}

	fresh := filepath.Join(temp, "fresh.sqlite")
	if err := run(context.Background(), fresh, fresh, "127.0.0.1:0"); err == nil {
		t.Fatal("same-name new database and trace path was accepted")
	}
	if _, err := os.Lstat(fresh); !os.IsNotExist(err) {
		t.Fatal("same-name path refusal created a database or trace file")
	}

	existingTrace := filepath.Join(temp, "existing.trace.jsonl")
	if err := os.WriteFile(existingTrace, want, 0o600); err != nil {
		t.Fatal(err)
	}
	newDB := filepath.Join(temp, "new.sqlite")
	if err := run(context.Background(), newDB, existingTrace, "127.0.0.1:0"); err == nil {
		t.Fatal("existing trace path was overwritten instead of refused")
	}
	got, err = os.ReadFile(existingTrace)
	if err != nil || !bytes.Equal(got, want) {
		t.Fatal("existing trace refusal changed its bytes")
	}
	if _, err := os.Lstat(newDB); !os.IsNotExist(err) {
		t.Fatal("database was opened before refusing an existing trace path")
	}
}

type traceRecord struct {
	Store  string       `json:"store"`
	Op     string       `json:"op"`
	Event  *store.Event `json:"event,omitempty"`
	Result store.Result `json:"result"`
}

func root(id int) store.Event { return store.Event{Kind: store.Root, ID: id} }
func fact(id int) store.Event { return store.Event{Kind: store.Fact, ID: id} }

func runLogin(t *testing.T, repo *store.Store) loginObservation {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	clientMux := http.NewServeMux()
	clientServer := httptest.NewServer(clientMux)
	t.Cleanup(clientServer.Close)
	opServer := httptest.NewUnstartedServer(nil)
	t.Cleanup(opServer.Close)
	issuer := "http://" + opServer.Listener.Addr().String()
	h, err := newToy(issuer, clientServer.URL+"/callback", repo)
	if err != nil {
		t.Fatal(err)
	}
	opServer.Config.Handler = h
	opServer.Start()
	var cookieKeys [64]byte
	if _, err := rand.Read(cookieKeys[:]); err != nil {
		t.Fatal(err)
	}
	jar, err := cookiejar.New(nil)
	if err != nil {
		t.Fatal(err)
	}
	browser := &http.Client{Jar: jar, Timeout: 10 * time.Second}
	party, err := rp.NewRelyingPartyOIDC(ctx, issuer, "licium-demo", "", clientServer.URL+"/callback", []string{oidc.ScopeOpenID},
		rp.WithPKCE(httphelper.NewCookieHandler(cookieKeys[:32], cookieKeys[32:], httphelper.WithUnsecure())),
		rp.WithSigningAlgsFromDiscovery(), rp.WithHTTPClient(browser),
		rp.WithUnauthorizedHandler(func(w http.ResponseWriter, _ *http.Request, reason, _ string) {
			http.Error(w, reason, http.StatusUnauthorized)
		}))
	if err != nil {
		t.Fatal("RP discovery failed")
	}
	observed := make(chan loginObservation, 1)
	clientMux.HandleFunc("/login", rp.AuthURLHandler(rand.Text, party))
	clientMux.HandleFunc("/callback", rp.CodeExchangeHandler(rp.UserinfoCallback(func(w http.ResponseWriter, _ *http.Request,
		tokens *oidc.Tokens[*oidc.IDTokenClaims], _ string, _ rp.RelyingParty, info *oidc.UserInfo) {
		observed <- loginObservation{tokens.IDTokenClaims.GetSubject(), tokens.IDTokenClaims.GetIssuer(),
			tokens.IDTokenClaims.GetUserInfo().Claims["licium_values"], info.Claims["licium_values"], tokens.RefreshToken != ""}
		w.WriteHeader(http.StatusNoContent)
	}), party))
	page, err := browser.Get(clientServer.URL + "/login")
	if err != nil {
		t.Fatal("could not load test user selection")
	}
	page.Body.Close()
	if page.StatusCode != http.StatusOK || page.Request.URL.Path != "/select-user" {
		t.Fatalf("expected fixed-user selection, got HTTP %d", page.StatusCode)
	}
	finished, err := browser.PostForm(page.Request.URL.String(), url.Values{"user": {"fixture-subject"}})
	if err != nil {
		t.Fatal("user selection did not complete")
	}
	if finished.StatusCode != http.StatusNoContent {
		body, _ := io.ReadAll(finished.Body)
		finished.Body.Close()
		t.Fatalf("verified code exchange/UserInfo returned HTTP %d: %s", finished.StatusCode, body)
	}
	finished.Body.Close()
	select {
	case got := <-observed:
		if got.issuer != issuer {
			t.Fatal("wrong issuer")
		}
		return got
	default:
		t.Fatal("library did not deliver verified claims")
		return loginObservation{}
	}
}
