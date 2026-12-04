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

# CI jobs often run the image as a non-root user with their own writable
# caches. They cannot write the image module cache, so they use the stable
# /opt/go<SEED_GO> path with GOTOOLCHAIN=local instead of switching.
run_nonroot() {
	docker run --rm --network none --user 1001:1001 \
		-e DEFAULT_GO="$DEFAULT_GO" -e SEED_GO="$SEED_GO" -e HOME=/tmp/home \
		-e GOPATH=/tmp/gopath -e GOMODCACHE=/tmp/gopath/pkg/mod -e GOCACHE=/tmp/gocache \
		-e GOLANGCI_LINT_CACHE=/tmp/golangci-cache -e GOFLAGS=-buildvcs=false -e GOTOOLCHAIN=local \
		-v "$FIXTURES:/fixture:ro" "$TAG" -c "export PATH=/opt/go\${SEED_GO}/bin:\$PATH; $1"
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

echo "▶ as uid 1001 with its own module cache, /opt/go${SEED_GO} is go ${SEED_GO}, offline"
run_nonroot '[ "$(id -u)" = 1001 ] &&
	go version | grep -q "go${SEED_GO} " &&
	[ "$(command -v gofmt)" = "/opt/go${SEED_GO}/bin/gofmt" ] &&
	[ "$(go env GOMODCACHE)" = /tmp/gopath/pkg/mod ] &&
	cd /fixture/go127 && go mod download && go vet ./... && go test -count=1 ./... &&
	go run . | grep -qx toolbox-go-fixture && gofmt -l . | (! grep .) &&
	golangci-lint run ./...'

echo "▶ as uid 1001 the image module cache is read-only, and a go ${SEED_GO} module still switches"
docker run --rm --network none --user 1001:1001 -e SEED_GO="$SEED_GO" -e GOCACHE=/tmp/gocache \
	-v "$FIXTURES:/fixture:ro" "$TAG" -c \
	'! touch "$(go env GOMODCACHE)/probe" 2>/dev/null && cd /fixture/go127 && go version | grep -q "go${SEED_GO} "'

echo "✅ Go toolchain checks passed for $TAG"
