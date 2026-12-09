// Package adapter implements ZITADEL's OP storage interfaces without teaching
// the Licium store anything about OIDC.
package adapter

import (
	"context"
	"crypto/rand"
	"crypto/rsa"
	"errors"
	"fmt"
	"net/url"
	"slices"
	"sync"
	"time"

	"github.com/zitadel/oidc/v3/pkg/oidc"
	"github.com/zitadel/oidc/v3/pkg/op"

	"licium.local/toy/idp/store"
)

const (
	ClientID       = "licium-demo"
	FixtureSubject = "fixture-subject"
	ValuesClaim    = "licium_values"
)

// Repository is the only Licium surface this adapter needs.
type Repository interface {
	Evaluate(context.Context) (store.Result, error)
}

// ProviderStorage exposes the required engine port and the local login action.
type ProviderStorage interface {
	op.Storage
	Authenticate(id, subject string) error
}

type Storage struct {
	mu      sync.Mutex
	repo    Repository
	auth    map[string]*authRequest
	codes   map[string]string
	tokens  map[string]tokenRecord
	signing op.SigningKey
	public  op.Key
	client  *client
}

type tokenRecord struct {
	subject string
	values  []string
	expiry  time.Time
}

type authRequest struct {
	id             string
	clientID       string
	redirectURI    string
	responseType   oidc.ResponseType
	responseMode   oidc.ResponseMode
	scopes         []string
	state          string
	nonce          string
	challenge      *oidc.CodeChallenge
	subject        string
	authTime       time.Time
	done           bool
	observedValues []string
}

type client struct {
	redirectURI string
	loginURL    string
}

func New(repo Repository, redirectURI, loginURL string) (ProviderStorage, [32]byte, error) {
	if repo == nil || redirectURI == "" || loginURL == "" {
		return nil, [32]byte{}, errors.New("repository, redirect URI, and login URL are required")
	}
	privateKey, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		return nil, [32]byte{}, err
	}
	keyID, err := randomID()
	if err != nil {
		return nil, [32]byte{}, err
	}
	var cryptoKey [32]byte
	if _, err := rand.Read(cryptoKey[:]); err != nil {
		return nil, [32]byte{}, err
	}
	c := &client{redirectURI: redirectURI, loginURL: loginURL}
	base := &Storage{
		repo:   repo,
		auth:   make(map[string]*authRequest),
		codes:  make(map[string]string),
		tokens: make(map[string]tokenRecord),
		client: c,
	}
	storage, signing, public := bindEngineKeyTypes(base, keyID, privateKey,
		op.AuthStorage.SignatureAlgorithms, op.OPStorage.GetKeyByIDAndClientID)
	base.signing, base.public = signing, public
	var _ op.CanSetUserinfoFromRequest = storage
	return storage, cryptoKey, nil
}

func randomID() (string, error) {
	var raw [24]byte
	if _, err := rand.Read(raw[:]); err != nil {
		return "", err
	}
	return fmt.Sprintf("%x", raw[:]), nil
}

func (s *Storage) Authenticate(id, subject string) error {
	if subject != FixtureSubject {
		return errors.New("unknown fixture user")
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	request, ok := s.auth[id]
	if !ok {
		return errors.New("authorization request not found")
	}
	request.subject = subject
	request.authTime = time.Now().UTC()
	request.done = true
	return nil
}

func (s *Storage) CreateAuthRequest(_ context.Context, request *oidc.AuthRequest, _ string) (op.AuthRequest, error) {
	if request.ClientID != ClientID || request.RedirectURI != s.client.redirectURI ||
		request.ResponseType != oidc.ResponseTypeCode || request.CodeChallenge == "" ||
		request.CodeChallengeMethod != oidc.CodeChallengeMethodS256 ||
		len(request.Scopes) != 1 || request.Scopes[0] != oidc.ScopeOpenID {
		return nil, oidc.ErrInvalidRequest().WithDescription("only the fixed code + PKCE S256 client is supported")
	}
	id, err := randomID()
	if err != nil {
		return nil, err
	}
	ar := &authRequest{
		id:           id,
		clientID:     request.ClientID,
		redirectURI:  request.RedirectURI,
		responseType: request.ResponseType,
		responseMode: request.ResponseMode,
		scopes:       slices.Clone(request.Scopes),
		state:        request.State,
		nonce:        request.Nonce,
		challenge:    &oidc.CodeChallenge{Challenge: request.CodeChallenge, Method: request.CodeChallengeMethod},
	}
	s.mu.Lock()
	s.auth[id] = ar
	s.mu.Unlock()
	return ar, nil
}

func (s *Storage) AuthRequestByID(_ context.Context, id string) (op.AuthRequest, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	request, ok := s.auth[id]
	if !ok {
		return nil, errors.New("authorization request not found")
	}
	return request, nil
}

func (s *Storage) AuthRequestByCode(ctx context.Context, code string) (op.AuthRequest, error) {
	s.mu.Lock()
	id, ok := s.codes[code]
	s.mu.Unlock()
	if !ok {
		return nil, errors.New("authorization code not found")
	}
	return s.AuthRequestByID(ctx, id)
}

func (s *Storage) SaveAuthCode(_ context.Context, id, code string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, ok := s.auth[id]; !ok {
		return errors.New("authorization request not found")
	}
	s.codes[code] = id
	return nil
}

func (s *Storage) DeleteAuthRequest(_ context.Context, id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.auth, id)
	for code, requestID := range s.codes {
		if requestID == id {
			delete(s.codes, code)
		}
	}
	return nil
}

func (s *Storage) CreateAccessToken(ctx context.Context, request op.TokenRequest) (string, time.Time, error) {
	ar, ok := request.(*authRequest)
	if !ok || !ar.done || ar.subject != FixtureSubject {
		return "", time.Time{}, errors.New("unsupported or unauthenticated token request")
	}
	result, err := s.repo.Evaluate(ctx)
	if err != nil {
		return "", time.Time{}, err
	}
	if result.Compatible != "complete" || len(result.Pairs) == 0 {
		return "", time.Time{}, errors.New("Licium observation is incomplete")
	}
	values := make([]string, 0, len(result.Pairs))
	for _, pair := range result.Pairs {
		if pair.Key == "change" {
			values = append(values, pair.Value)
		}
	}
	if len(values) == 0 {
		return "", time.Time{}, errors.New("Licium observation has no change values")
	}
	id, err := randomID()
	if err != nil {
		return "", time.Time{}, err
	}
	expiry := time.Now().UTC().Add(time.Minute)
	ar.observedValues = slices.Clone(values)
	s.mu.Lock()
	s.tokens[id] = tokenRecord{subject: ar.subject, values: slices.Clone(values), expiry: expiry}
	s.mu.Unlock()
	return id, expiry, nil
}

func (s *Storage) CreateAccessAndRefreshTokens(context.Context, op.TokenRequest, string) (string, string, time.Time, error) {
	return "", "", time.Time{}, oidc.ErrUnsupportedGrantType().WithDescription("refresh tokens are disabled")
}

func (s *Storage) TokenRequestByRefreshToken(context.Context, string) (op.RefreshTokenRequest, error) {
	return nil, op.ErrInvalidRefreshToken
}

func (s *Storage) TerminateSession(context.Context, string, string) error {
	return errors.New("end-session is outside this toy")
}

func (s *Storage) RevokeToken(context.Context, string, string, string) *oidc.Error {
	return oidc.ErrUnsupportedGrantType().WithDescription("revocation is outside this toy")
}

func (s *Storage) GetRefreshTokenInfo(context.Context, string, string) (string, string, error) {
	return "", "", op.ErrInvalidRefreshToken
}

func (s *Storage) SigningKey(context.Context) (op.SigningKey, error) { return s.signing, nil }

func (s *Storage) KeySet(context.Context) ([]op.Key, error) {
	return []op.Key{s.public}, nil
}

func (s *Storage) GetClientByClientID(_ context.Context, id string) (op.Client, error) {
	if id != ClientID {
		return nil, errors.New("unknown client")
	}
	return s.client, nil
}

func (s *Storage) AuthorizeClientIDSecret(_ context.Context, id, secret string) error {
	if id != ClientID || secret != "" {
		return errors.New("client authentication is not configured")
	}
	return nil
}

func (s *Storage) SetUserinfoFromScopes(context.Context, *oidc.UserInfo, string, string, []string) error {
	return nil
}

func (s *Storage) SetUserinfoFromToken(_ context.Context, info *oidc.UserInfo, tokenID, subject, _ string) error {
	s.mu.Lock()
	record, ok := s.tokens[tokenID]
	s.mu.Unlock()
	if !ok || record.subject != subject || time.Now().After(record.expiry) {
		return errors.New("userinfo token is not available")
	}
	info.Subject = subject
	setValuesClaim(info, record.values)
	return nil
}

func (s *Storage) SetIntrospectionFromToken(context.Context, *oidc.IntrospectionResponse, string, string, string) error {
	return errors.New("introspection is outside this toy")
}

func (s *Storage) GetPrivateClaimsFromScopes(context.Context, string, string, []string) (map[string]any, error) {
	return map[string]any{}, nil
}

func (s *Storage) ValidateJWTProfileScopes(context.Context, string, []string) ([]string, error) {
	return nil, oidc.ErrUnsupportedGrantType().WithDescription("JWT profile grants are disabled")
}

func (s *Storage) Health(context.Context) error { return nil }

// SetUserinfoFromRequest is an optional ZITADEL storage extension. It reuses
// the projection captured for this exact authorization request when the engine
// subsequently builds the ID Token; no second store evaluation is performed.
func (s *Storage) SetUserinfoFromRequest(_ context.Context, info *oidc.UserInfo, request op.IDTokenRequest, _ []string) error {
	ar, ok := request.(*authRequest)
	if !ok || !ar.done || ar.subject != FixtureSubject || len(ar.observedValues) == 0 {
		return errors.New("no frozen Licium projection for authorization request")
	}
	info.Subject = ar.subject
	setValuesClaim(info, ar.observedValues)
	return nil
}

func setValuesClaim(info *oidc.UserInfo, values []string) {
	if info.Claims == nil {
		info.Claims = make(map[string]any)
	}
	info.Claims[ValuesClaim] = slices.Clone(values)
}

func (r *authRequest) GetID() string  { return r.id }
func (r *authRequest) GetACR() string { return "" }
func (r *authRequest) GetAMR() []string {
	if r.done {
		return []string{"pwd"}
	}
	return nil
}
func (r *authRequest) GetAudience() []string                 { return []string{r.clientID} }
func (r *authRequest) GetAuthTime() time.Time                { return r.authTime }
func (r *authRequest) GetClientID() string                   { return r.clientID }
func (r *authRequest) GetCodeChallenge() *oidc.CodeChallenge { return r.challenge }
func (r *authRequest) GetNonce() string                      { return r.nonce }
func (r *authRequest) GetRedirectURI() string                { return r.redirectURI }
func (r *authRequest) GetResponseType() oidc.ResponseType    { return r.responseType }
func (r *authRequest) GetResponseMode() oidc.ResponseMode    { return r.responseMode }
func (r *authRequest) GetScopes() []string                   { return slices.Clone(r.scopes) }
func (r *authRequest) GetState() string                      { return r.state }
func (r *authRequest) GetSubject() string                    { return r.subject }
func (r *authRequest) Done() bool                            { return r.done }

func (c *client) GetID() string                       { return ClientID }
func (c *client) RedirectURIs() []string              { return []string{c.redirectURI} }
func (c *client) PostLogoutRedirectURIs() []string    { return nil }
func (c *client) ApplicationType() op.ApplicationType { return op.ApplicationTypeWeb }
func (c *client) AuthMethod() oidc.AuthMethod         { return oidc.AuthMethodNone }
func (c *client) ResponseTypes() []oidc.ResponseType {
	return []oidc.ResponseType{oidc.ResponseTypeCode}
}
func (c *client) GrantTypes() []oidc.GrantType        { return []oidc.GrantType{oidc.GrantTypeCode} }
func (c *client) LoginURL(id string) string           { return c.loginURL + "?id=" + url.QueryEscape(id) }
func (c *client) AccessTokenType() op.AccessTokenType { return op.AccessTokenTypeBearer }
func (c *client) IDTokenLifetime() time.Duration      { return time.Minute }
func (c *client) DevMode() bool                       { return false }
func (c *client) RestrictAdditionalIdTokenScopes() func([]string) []string {
	return func(scopes []string) []string { return slices.Clone(scopes) }
}
func (c *client) RestrictAdditionalAccessTokenScopes() func([]string) []string {
	return func(scopes []string) []string { return slices.Clone(scopes) }
}
func (c *client) IsScopeAllowed(scope string) bool     { return false }
func (c *client) IDTokenUserinfoClaimsAssertion() bool { return false }
func (c *client) ClockSkew() time.Duration             { return 0 }

var _ op.CanSetUserinfoFromRequest = (*Storage)(nil)
var _ op.Client = (*client)(nil)
var _ op.AuthRequest = (*authRequest)(nil)
