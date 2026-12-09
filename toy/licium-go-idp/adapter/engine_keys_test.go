package adapter

import (
	"context"
	"go/parser"
	"go/token"
	"io/fs"
	"path/filepath"
	"strconv"
	"strings"
	"testing"

	"github.com/zitadel/oidc/v3/pkg/op"
)

func TestToyDirectSourceImports(t *testing.T) {
	// These are the toy's three Go package roots. Test imports count too.
	for _, dir := range []string{".", "../cmd", "../store"} {
		err := filepath.WalkDir(dir, func(path string, entry fs.DirEntry, err error) error {
			if err != nil || entry.IsDir() || !strings.HasSuffix(path, ".go") {
				return err
			}
			file, err := parser.ParseFile(token.NewFileSet(), path, nil, parser.ImportsOnly)
			if err != nil {
				return err
			}
			for _, spec := range file.Imports {
				name, err := strconv.Unquote(spec.Path.Value)
				if err != nil {
					return err
				}
				switch {
				case name == "C":
					t.Errorf("%s: toy must not import cgo", path)
				case strings.HasPrefix(name, "licium.local/toy/idp/"),
					strings.HasPrefix(name, "github.com/zitadel/oidc/v3/"), name == "modernc.org/sqlite":
					// Local code or one of the two allowed external modules.
				default:
					if root, _, _ := strings.Cut(name, "/"); strings.Contains(root, ".") {
						t.Errorf("%s: unexpected direct import %q", path, name)
					}
				}
			}
			return nil
		})
		if err != nil {
			t.Fatal(err)
		}
	}
}

func TestEngineKeyAndCapabilityBoundary(t *testing.T) {
	ctx := context.Background()
	configured, _, err := New(&testRepository{}, "http://127.0.0.1/callback", "http://127.0.0.1/select-user")
	if err != nil {
		t.Fatal(err)
	}
	var provider op.Storage = configured
	// The engine detects this optional interface on the concrete storage.
	if _, ok := provider.(op.CanSetUserinfoFromRequest); !ok {
		t.Fatal("engine cannot see the optional frozen-claim hook")
	}
	if _, ok := provider.(op.ClientCredentialsStorage); ok {
		t.Fatal("client credentials must remain disabled")
	}
	if _, ok := provider.(op.TokenExchangeStorage); ok {
		t.Fatal("token exchange must remain disabled")
	}
	if _, ok := provider.(op.DeviceAuthorizationStorage); ok {
		t.Fatal("device authorization must remain disabled")
	}

	algorithms, err := provider.SignatureAlgorithms(ctx)
	if err != nil || len(algorithms) != 1 || string(algorithms[0]) != "RS256" {
		t.Fatal("expected RS256 as the sole advertised signing algorithm")
	}
	signing, err := provider.SigningKey(ctx)
	if err != nil || signing == nil || signing.ID() == "" || signing.SignatureAlgorithm() != algorithms[0] {
		t.Fatal("signing key does not match discovery")
	}
	if _, err := op.SignerFromKey(signing); err != nil {
		t.Fatal("engine does not accept the generated signing key")
	}
	keys, err := provider.KeySet(ctx)
	if err != nil || len(keys) != 1 || keys[0].ID() != signing.ID() || keys[0].Algorithm() != algorithms[0] || keys[0].Use() != "sig" {
		t.Fatal("public key does not match the signing key and discovery")
	}
	if k, err := provider.GetKeyByIDAndClientID(ctx, signing.ID(), ClientID); k != nil || err == nil {
		t.Fatal("request-object key lookup must remain disabled")
	}
}
