#!/usr/bin/env bash
# Exercise the runner's two Go toolchains with no network: the default
# GO_VERSION at /opt/go, the pre-loaded GO_SEED_VERSION selected by a module's
# go line or GOTOOLCHAIN, and golangci-lint on a module targeting the newer one.
# shellcheck disable=SC2016 # Single-quoted commands expand inside the container.
set -euo pipefail

TAG="${1:?usage: test-runner-go.sh <image-tag>}"
DEFAULT_GO="1.26.11"
SEED_GO="1.27.4"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FIXTURES="$ROOT/tests/fixtures/go"

run() {
	docker run --rm --network none \
		-e DEFAULT_GO="$DEFAULT_GO" -e SEED_GO="$SEED_GO" \
		-e GOCACHE=/tmp/gocache -e GOLANGCI_LINT_CACHE=/tmp/golangci-cache -e GOFLAGS=-buildvcs=false \
		-v "$FIXTURES:/fixture:ro" "$TAG" -c "$1"
}

echo "▶ default toolchain and GOTOOLCHAIN in $TAG"
run '[ "$(go env GOTOOLCHAIN)" = auto ] &&
	go version | grep -qE "^go version go${DEFAULT_GO} linux/(amd64|arm64)$"'

echo "▶ a go ${DEFAULT_GO} module stays on the default toolchain"
run 'cd /fixture/go126 && go version | grep -q "go${DEFAULT_GO} " && go run . | grep -qx toolbox-go-fixture'

echo "▶ a go ${SEED_GO} module switches to the pre-loaded toolchain, offline"
run 'cd /fixture/go127 && go version | grep -q "go${SEED_GO} " && go run . | grep -qx toolbox-go-fixture'
run 'GOPROXY=off GOTOOLCHAIN=go${SEED_GO} go version | grep -q "go${SEED_GO} "'

echo "▶ golangci-lint is built with go ${SEED_GO} and lints both modules"
run 'golangci-lint version | grep -q "built with go${SEED_GO}" &&
	(cd /fixture/go126 && golangci-lint run ./...) &&
	(cd /fixture/go127 && golangci-lint run ./...)'

echo "✅ Go toolchain checks passed for $TAG"
