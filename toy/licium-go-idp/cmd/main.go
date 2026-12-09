package main

import (
	"context"
	"crypto/rand"
	"errors"
	"flag"
	"fmt"
	"html/template"
	"log"
	"net"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"github.com/zitadel/oidc/v3/pkg/client/rp"
	httphelper "github.com/zitadel/oidc/v3/pkg/http"
	"github.com/zitadel/oidc/v3/pkg/oidc"
	"github.com/zitadel/oidc/v3/pkg/op"
	"licium.local/toy/idp/adapter"
	"licium.local/toy/idp/store"
)

func main() {
	var dbPath, tracePath, listen string
	flag.StringVar(&dbPath, "db", "licium-toy.sqlite", "SQLite fixture path")
	flag.StringVar(&tracePath, "trace", "", "optional JSONL observation path (created mode 0600)")
	flag.StringVar(&listen, "listen", "127.0.0.1:8080", "loopback listen address")
	flag.Parse()
	if err := run(context.Background(), dbPath, tracePath, listen); err != nil {
		log.Fatal(err)
	}
}

func run(ctx context.Context, dbPath, tracePath, listen string) error {
	host, _, err := net.SplitHostPort(listen)
	if err != nil || (host != "127.0.0.1" && host != "localhost" && host != "::1") {
		return errors.New("toy IdP only accepts a loopback listen address")
	}
	if tracePath != "" {
		dbResolved, err := resolveOutputPath(dbPath)
		if err != nil {
			return err
		}
		traceResolved, err := resolveOutputPath(tracePath)
		if err != nil {
			return err
		}
		if dbResolved == traceResolved {
			return errors.New("SQLite database and trace must use different paths")
		}
	}
	var recorder *store.Recorder
	var traceFile *os.File
	if tracePath != "" {
		traceFile, err = os.OpenFile(tracePath, os.O_CREATE|os.O_WRONLY|os.O_EXCL, 0o600)
		if err != nil {
			return err
		}
		defer traceFile.Close()
		recorder = store.NewRecorder(traceFile)
	}
	repo, err := store.Open(ctx, dbPath, "D", recorder)
	if err != nil {
		return err
	}
	defer repo.Close()
	if err := seedDemoFixture(ctx, repo); err != nil {
		return err
	}
	issuer := "http://" + listen
	redirectURI := issuer + "/demo/callback"
	handler, err := newToy(issuer, redirectURI, repo)
	if err != nil {
		return err
	}
	handler, err = withDemoRP(handler, issuer, redirectURI)
	if err != nil {
		return err
	}
	server := &http.Server{Addr: listen, Handler: handler}
	log.Printf("toy OIDC OP listening at %s (synthetic fixture only)", issuer)
	return server.ListenAndServe()
}

func resolveOutputPath(path string) (string, error) {
	if path == "" {
		return "", errors.New("output path is required")
	}
	absolute, err := filepath.Abs(path)
	if err != nil {
		return "", err
	}
	resolved, err := filepath.EvalSymlinks(absolute)
	if err == nil {
		return resolved, nil
	}
	if !errors.Is(err, os.ErrNotExist) {
		return "", err
	}
	parent, err := filepath.EvalSymlinks(filepath.Dir(absolute))
	if err != nil {
		return "", err
	}
	return filepath.Join(parent, filepath.Base(absolute)), nil
}

func seedDemoFixture(ctx context.Context, repo *store.Store) error {
	for _, event := range []store.Event{
		{Kind: store.Root, ID: 1}, {Kind: store.Fact, ID: 1},
		{Kind: store.Root, ID: 2}, {Kind: store.Fact, ID: 2},
	} {
		if _, err := repo.Receive(ctx, event); err != nil {
			return err
		}
	}
	return nil
}

var demoPage = template.Must(template.New("demo").Parse(`<!doctype html>
<meta charset="utf-8"><title>Licium local OIDC demo</title>
<h1>Local OIDC demo</h1>
<p>Fixture subject: {{.Subject}}</p>
<p>Displayed values (synthetic, not an authorization decision):</p>
<ul>{{range .Values}}<li>{{.}}</li>{{end}}</ul>
<p>Strict conflict is not authority. This local test fixture is not production identity.</p>
`))

var selectionPage = template.Must(template.New("selection").Parse(`<!doctype html>
<meta charset="utf-8"><form method="post"><input type="hidden" name="id" value="{{.ID}}">
<button name="user" value="{{.Subject}}">Continue as fixture user</button></form>
`))

// withDemoRP adds a first-party local RP using the same published ZITADEL
// client package as the tests. Discovery is lazy so the HTTP server can start
// before the RP fetches metadata from its own issuer.
func withDemoRP(next http.Handler, issuer, redirectURI string) (http.Handler, error) {
	var cookieKey [64]byte
	if _, err := rand.Read(cookieKey[:]); err != nil {
		return nil, err
	}
	var once sync.Once
	var party rp.RelyingParty
	var partyErr error
	getParty := func(ctx context.Context) (rp.RelyingParty, error) {
		once.Do(func() {
			party, partyErr = rp.NewRelyingPartyOIDC(ctx, issuer, adapter.ClientID, "", redirectURI,
				[]string{oidc.ScopeOpenID},
				rp.WithPKCE(httphelper.NewCookieHandler(cookieKey[:32], cookieKey[32:], httphelper.WithUnsecure())),
				rp.WithSigningAlgsFromDiscovery(),
				rp.WithHTTPClient(&http.Client{Timeout: 10 * time.Second}),
				rp.WithUnauthorizedHandler(func(w http.ResponseWriter, _ *http.Request, _, _ string) {
					http.Error(w, "local RP flow failed", http.StatusUnauthorized)
				}),
			)
		})
		return party, partyErr
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/demo/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/demo/" || r.Method != http.MethodGet {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		_, _ = fmt.Fprint(w, `<!doctype html><meta charset="utf-8"><title>Licium local OIDC demo</title><a href="/demo/login">Sign in with the fixed synthetic user</a>`)
	})
	mux.HandleFunc("/demo/login", func(w http.ResponseWriter, r *http.Request) {
		client, err := getParty(r.Context())
		if err != nil {
			http.Error(w, "local RP discovery failed", http.StatusBadGateway)
			return
		}
		rp.AuthURLHandler(rand.Text, client).ServeHTTP(w, r)
	})
	mux.HandleFunc("/demo/callback", func(w http.ResponseWriter, r *http.Request) {
		client, err := getParty(r.Context())
		if err != nil {
			http.Error(w, "local RP discovery failed", http.StatusBadGateway)
			return
		}
		callback := rp.UserinfoCallback(func(w http.ResponseWriter, _ *http.Request,
			tokens *oidc.Tokens[*oidc.IDTokenClaims], _ string, _ rp.RelyingParty, info *oidc.UserInfo) {
			values := stringValues(info.Claims[adapter.ValuesClaim])
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			_ = demoPage.Execute(w, struct {
				Subject string
				Values  []string
			}{Subject: tokens.IDTokenClaims.GetSubject(), Values: values})
		})
		rp.CodeExchangeHandler(callback, client).ServeHTTP(w, r)
	})
	mux.Handle("/", next)
	return mux, nil
}

func stringValues(value any) []string {
	switch values := value.(type) {
	case []any:
		out := make([]string, 0, len(values))
		for _, value := range values {
			if text, ok := value.(string); ok {
				out = append(out, text)
			}
		}
		return out
	case []string:
		return append([]string(nil), values...)
	default:
		return nil
	}
}

// newToy is shared with the in-process RP integration test. The embedded OP
// router is deliberately narrowed to the endpoints used by code + PKCE.
func newToy(issuer, redirectURI string, repo *store.Store) (http.Handler, error) {
	loginURL := strings.TrimSuffix(issuer, "/") + "/select-user"
	storage, cryptoKey, err := adapter.New(repo, redirectURI, loginURL)
	if err != nil {
		return nil, err
	}
	provider, err := op.NewProvider(&op.Config{CodeMethodS256: true, CryptoKey: cryptoKey,
		SupportedScopes: []string{"openid"}}, storage,
		op.StaticIssuer(issuer), op.WithAllowInsecure())
	if err != nil {
		return nil, err
	}
	allowed := map[string]bool{
		"/.well-known/openid-configuration": true,
		"/authorize":                        true,
		"/authorize/callback":               true,
		"/oauth/token":                      true,
		"/userinfo":                         true,
		"/keys":                             true,
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/select-user", func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodGet {
			id := r.URL.Query().Get("id")
			if id == "" {
				http.Error(w, "missing authorization request", http.StatusBadRequest)
				return
			}
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			_ = selectionPage.Execute(w, struct{ ID, Subject string }{ID: id, Subject: adapter.FixtureSubject})
			return
		}
		if r.Method != http.MethodPost {
			w.Header().Set("Allow", "GET, POST")
			http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
			return
		}
		if err := r.ParseForm(); err != nil || r.Form.Get("user") != adapter.FixtureSubject {
			http.Error(w, "unknown fixture user", http.StatusBadRequest)
			return
		}
		id := r.Form.Get("id")
		if err := storage.Authenticate(id, r.Form.Get("user")); err != nil {
			http.Error(w, "authorization request not found", http.StatusBadRequest)
			return
		}
		http.Redirect(w, r, op.AuthCallbackURL(provider)(r.Context(), id), http.StatusSeeOther)
	})
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if !allowed[r.URL.Path] {
			http.NotFound(w, r)
			return
		}
		provider.ServeHTTP(w, r)
	})
	return mux, nil
}
