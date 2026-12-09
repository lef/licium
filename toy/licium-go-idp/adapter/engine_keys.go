package adapter

import (
	"context"
	"crypto/rsa"
	"errors"

	"github.com/zitadel/oidc/v3/pkg/op"
)

const rs256 = "RS256"

// engineKeyStorage supplies the two required methods that name types owned by
// the engine's JOSE dependency. All other methods are the toy's own storage.
type engineKeyStorage[A ~string, J any] struct{ *Storage }

func (s *engineKeyStorage[A, J]) SignatureAlgorithms(context.Context) ([]A, error) {
	return []A{A(rs256)}, nil
}

func (s *engineKeyStorage[A, J]) GetKeyByIDAndClientID(context.Context, string, string) (*J, error) {
	return nil, errors.New("request objects are outside this toy")
}

type signingKey[A ~string] struct {
	id  string
	key *rsa.PrivateKey
}

func (s signingKey[A]) SignatureAlgorithm() A { return A(rs256) }
func (s signingKey[A]) Key() any              { return s.key }
func (s signingKey[A]) ID() string            { return s.id }

type publicKey[A ~string] struct {
	id  string
	key *rsa.PublicKey
}

func (k publicKey[A]) ID() string   { return k.id }
func (k publicKey[A]) Algorithm() A { return A(rs256) }
func (k publicKey[A]) Use() string  { return "sig" }
func (k publicKey[A]) Key() any     { return k.key }

// Infer A and J from the OP's public method expressions without calling them.
// Only the caller, after inference, assigns these concrete ports to OP interfaces.
func bindEngineKeyTypes[A ~string, J any](base *Storage, keyID string, private *rsa.PrivateKey,
	_ func(op.AuthStorage, context.Context) ([]A, error),
	_ func(op.OPStorage, context.Context, string, string) (*J, error),
) (*engineKeyStorage[A, J], signingKey[A], publicKey[A]) {
	return &engineKeyStorage[A, J]{base}, signingKey[A]{keyID, private}, publicKey[A]{keyID, &private.PublicKey}
}
