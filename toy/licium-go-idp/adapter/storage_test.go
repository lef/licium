package adapter

import (
	"context"
	"reflect"
	"testing"

	"github.com/zitadel/oidc/v3/pkg/oidc"
	"github.com/zitadel/oidc/v3/pkg/op"
	"licium.local/toy/idp/store"
)

type testRepository struct {
	result store.Result
	calls  int
}

func (r *testRepository) Evaluate(context.Context) (store.Result, error) {
	r.calls++
	return r.result, nil
}

func TestTokenAndUserinfoUseFrozenStoreObservation(t *testing.T) {
	repo := &testRepository{result: store.Result{
		Compatible: "complete",
		Pairs:      []store.Pair{{Key: "change", Value: "only-this-value"}},
	}}
	request := &authRequest{id: "request", subject: FixtureSubject, done: true}
	storage := &Storage{repo: repo, tokens: make(map[string]tokenRecord)}
	tokenID, _, err := storage.CreateAccessToken(context.Background(), request)
	if err != nil {
		t.Fatal(err)
	}
	if repo.calls != 1 {
		t.Fatalf("expected one Licium observation for token creation, got %d", repo.calls)
	}
	idTokenInfo := &oidc.UserInfo{}
	if err := storage.SetUserinfoFromRequest(context.Background(), idTokenInfo, request, nil); err != nil {
		t.Fatal(err)
	}
	userinfo := &oidc.UserInfo{}
	if err := storage.SetUserinfoFromToken(context.Background(), userinfo, tokenID, FixtureSubject, ""); err != nil {
		t.Fatal(err)
	}
	want := []string{"only-this-value"}
	if !reflect.DeepEqual(idTokenInfo.Claims[ValuesClaim], want) ||
		!reflect.DeepEqual(userinfo.Claims[ValuesClaim], want) ||
		idTokenInfo.Subject != FixtureSubject || userinfo.Subject != FixtureSubject {
		t.Fatalf("ID Token and UserInfo did not reuse the frozen store observation: ID=%v userinfo=%v", idTokenInfo.Claims, userinfo.Claims)
	}
	if repo.calls != 1 {
		t.Fatalf("claim projection re-evaluated the store %d times", repo.calls)
	}
	var _ op.IDTokenRequest = request
}
