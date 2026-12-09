package main

import (
	"bufio"
	"context"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
	"time"

	"licium.local/toy/idp/store"
)

// TestIndependentOPProcesses runs this test binary twice in helper mode. Each
// child owns its SQLite file, trace, OP, and loopback listener; the existing
// runLogin helper performs the real ZITADEL RP authorization-code/PKCE flow.
func TestIndependentOPProcesses(t *testing.T) {
	type outcome struct {
		Subject  string `json:"subject"`
		Claim    any    `json:"claim"`
		UserInfo any    `json:"userinfo"`
		Refresh  bool   `json:"refresh"`
	}
	run := func(order string) outcome {
		t.Helper()
		dir := t.TempDir()
		ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
		defer cancel()
		cmd := exec.CommandContext(ctx, os.Args[0], "-test.run=^TestIndependentOPProcessHelper$")
		cmd.Env = append(os.Environ(),
			"LICIUM_PROCESS_E2E=1",
			"LICIUM_PROCESS_ORDER="+order,
			"LICIUM_PROCESS_DB="+filepath.Join(dir, "op.sqlite"),
			"LICIUM_PROCESS_TRACE="+filepath.Join(dir, "op.jsonl"),
		)
		output, err := cmd.Output()
		if err != nil {
			t.Fatalf("independent OP process failed: %v", err)
		}
		const prefix = "LICIUM_PROCESS_RESULT "
		var got outcome
		scanner := bufio.NewScanner(strings.NewReader(string(output)))
		found := false
		for scanner.Scan() {
			line := scanner.Text()
			if strings.HasPrefix(line, prefix) {
				if found {
					t.Fatal("independent OP process returned duplicate result markers")
				}
				if err := json.Unmarshal([]byte(strings.TrimPrefix(line, prefix)), &got); err != nil {
					t.Fatalf("invalid process result: %v", err)
				}
				found = true
			}
		}
		if err := scanner.Err(); err != nil || !found {
			t.Fatalf("independent OP process returned no result (scan error %v)", err)
		}
		return got
	}
	left, right := run("forward"), run("reverse")
	if left.Subject != "fixture-subject" || left.Subject != right.Subject ||
		!reflect.DeepEqual(left.Claim, right.Claim) || !reflect.DeepEqual(left.UserInfo, right.UserInfo) ||
		left.Refresh || right.Refresh {
		t.Fatalf("independent OP processes returned different subject/claims: %#v %#v", left, right)
	}
}

// TestIndependentOPProcessHelper is entered only by TestIndependentOPProcesses
// in a child test process. It intentionally emits no paths, credentials,
// tokens, or persistent receipt data.
func TestIndependentOPProcessHelper(t *testing.T) {
	if os.Getenv("LICIUM_PROCESS_E2E") != "1" {
		t.Skip("child-process helper")
	}
	ctx := context.Background()
	dbPath, tracePath := os.Getenv("LICIUM_PROCESS_DB"), os.Getenv("LICIUM_PROCESS_TRACE")
	storeID := "D"
	if os.Getenv("LICIUM_PROCESS_ORDER") == "reverse" {
		storeID = "E"
	}
	trace, err := os.OpenFile(tracePath, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0o600)
	if err != nil {
		t.Fatal(err)
	}
	repo, err := store.Open(ctx, dbPath, storeID, store.NewRecorder(trace))
	if err != nil {
		trace.Close()
		t.Fatal(err)
	}
	defer func() {
		if err := repo.Close(); err != nil {
			t.Error(err)
		}
		if err := trace.Close(); err != nil {
			t.Error(err)
		}
	}()
	events := []store.Event{root(1), fact(1), root(2), fact(2)}
	if os.Getenv("LICIUM_PROCESS_ORDER") == "reverse" {
		events = []store.Event{fact(2), root(2), fact(1), root(1)}
	}
	for _, event := range events {
		if _, err := repo.Receive(ctx, event); err != nil {
			t.Fatal(err)
		}
	}
	got := runLogin(t, repo)
	if got.subject != "fixture-subject" || !reflect.DeepEqual(got.claim, []any{"grant", "retract"}) ||
		!reflect.DeepEqual(got.userinfo, []any{"grant", "retract"}) || got.refresh {
		t.Fatalf("actual RP login returned unexpected synthetic subject/claims: %#v", got)
	}
	result, err := json.Marshal(struct {
		Subject  string `json:"subject"`
		Claim    any    `json:"claim"`
		UserInfo any    `json:"userinfo"`
		Refresh  bool   `json:"refresh"`
	}{got.subject, got.claim, got.userinfo, got.refresh})
	if err != nil {
		t.Fatal(err)
	}
	if _, err := fmt.Fprintln(os.Stdout, "LICIUM_PROCESS_RESULT "+string(result)); err != nil {
		t.Fatal(err)
	}
}
