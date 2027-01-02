# goneat-tools Docker Image
# Code quality and formatting tools: Prettier, Biome, yamlfmt, shfmt, checkmake, actionlint, jq, yq, ripgrep, taplo
# Base: node:22-alpine for Prettier + Alpine pkgs for others
# Multi-arch: linux/amd64 + linux/arm64
#
# Build targets:
# - slim: tool payload only (no runner baseline)
# - runner (default): slim + runner baseline packages

# Version pins
#
# Go pins. The runner ships two Go toolchains:
# - GO_VERSION, extracted to /opt/go, is the default `go`.
# - GO_SEED_VERSION is pre-loaded in the module cache; a module whose go.mod
#   declares it, or GOTOOLCHAIN=go<GO_SEED_VERSION>, switches to it offline.
# GO_IMAGE builds the bundled Go tools (goneat, sfetch, yamlfmt, shfmt, ...) and
# must carry the same Go patch version as GO_VERSION. GO_LINT_IMAGE builds
# golangci-lint and must carry GO_SEED_VERSION: golangci-lint refuses to analyse
# a module whose Go version is newer than the Go it was built with, so it is
# built with the newest toolchain the runner ships.
ARG GO_IMAGE=golang:1.26.12-alpine@sha256:d8fb4fff81351d1107e8cf6e1e542e556dcb78bb55e70631c65813e4a4e685dd
ARG GO_LINT_IMAGE=golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1
ARG NODE_IMAGE=node:22.23.4-alpine@sha256:ce8d97f7cfc7c5386421eb932df20a29df99b1a7f469f6157d5c9956702ffadc
ARG YAMLFMT_VERSION=v0.21.0
ARG SHFMT_VERSION=v3.15.0
ARG CHECKMAKE_VERSION=v0.3.2
ARG ACTIONLINT_VERSION=v1.7.12
ARG PRETTIER_VERSION=3.9.6
ARG BIOME_VERSION=2.5.15
# Overrides the npm bundled in the node base. See the npm stage below for the
# maintenance obligation this pin creates.
ARG NPM_VERSION=12.2.3
ARG NPM_INTEGRITY=sha512-ovmNRRe76Jvcp1E6iOePQ6H9Zr4XMOrqgfaeGNhtRvP3XSl2Lo/a9C1N5/jRlLLrsqCem/omgGdZHpZ5a6yn1Q==
# Alpine 3.24 package; glibc runners ship the upstream jq 1.8.2 binary with
# per-architecture checksums.
ARG JQ_VERSION=1.8.2-r0
# Security pins for the openssl libs bundled in the node base. The pinned
# node:22.23.4-alpine digest ships 3.5.8-r0 and `apk add` does not upgrade
# satisfied dependencies, so an explicit pin is required to pull the patched
# 3.5.10-r0 from the Alpine 3.24 repos (validate-apk-pins verifies availability).
ARG LIBSSL_VERSION=3.5.10-r0
ARG LIBCRYPTO_VERSION=3.5.10-r0
# musl/musl-utils: security pin (CVE-2026-107891); the pinned node alpine digest ships 1.2.6-r2.
ARG MUSL_VERSION=1.2.6-r5
# zlib: security pin (CVE-2026-85091); the pinned node alpine digest ships 1.3.2-r0.
ARG ZLIB_VERSION=1.4-r0
# busybox/busybox-binsh/ssl_client: security pin (CVE-2026-140044); the pinned node
# alpine digest ships 1.37.0-r31.
ARG BUSYBOX_VERSION=1.37.0-r35
# sqlite-libs: security pin; pulled by python3 in the runner stage.
ARG SQLITE_LIBS_VERSION=3.54.1-r2
ARG YQ_VERSION=4.53.3-r2
ARG RIPGREP_VERSION=15.1.0-r0
ARG TAPLO_VERSION=0.10.0-r0

# DX tools (Go)
ARG GONEAT_VERSION=v0.6.13
ARG SFETCH_VERSION=v0.4.15
ARG SHELLSENTRY_VERSION=v0.1.7
ARG GOLANGCI_LINT_VERSION=v2.14.0

# Runner-baseline pinned packages (subset)
ARG BASH_VERSION=5.3.9-r1
ARG GIT_VERSION=2.54.1-r0
ARG CURL_VERSION=8.23.0-r0

# Non-runner tool pins
ARG MINISIGN_VERSION=0.12-r2

# Toolchain pins (runner-only)
ARG GO_VERSION=1.26.12
ARG GO_SHA256_AMD64=625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f
ARG GO_SHA256_ARM64=f9d17b1a3568a74cf5ff519f43de64dd6b90460fb0fc875324b3df8aba991428
# golang.org/toolchain module h1 hashes, as recorded in the Go checksum database.
ARG GO_SEED_VERSION=1.27.5
ARG GO_SEED_H1_AMD64=h1:sPYjVmg/vHAi/rEghTfQ5CSKqd8QbAv6L5gH4KGPkms=
ARG GO_SEED_H1_ARM64=h1:xqtd9UKflCdYzddKKf91/hK230lMTqlPHPimV/aLMlw=
ARG RUST_VERSION=1.94.1
ARG RUSTUP_VERSION=1.28.2
ARG RUST_TARGETS="x86_64-unknown-linux-gnu x86_64-unknown-linux-musl aarch64-unknown-linux-gnu aarch64-unknown-linux-musl x86_64-apple-darwin aarch64-apple-darwin x86_64-pc-windows-gnu"
ARG ZIG_VERSION=0.15.2
ARG ZIG_SHA256_AMD64=02aa270f183da276e5b5920b1dac44a63f1a49e55050ebde3aecc9eb82f93239
ARG ZIG_SHA256_ARM64=958ed7d1e00d0ea76590d27666efbf7a932281b3d7ba0c6b01b0ff26498f667f
ARG SYFT_VERSION=v1.58.0
ARG GRYPE_VERSION=v0.124.0
ARG SYFT_SHA256_AMD64=8bf6b1b9f1cd0b9eaca595f8f4b45f5d2815850a5b0f78d31fac0023772d24e8
ARG SYFT_SHA256_ARM64=3d9c44f7ce58599d3bd81461dfec1db79d0df5590485376831b079896448b1e2
ARG GRYPE_SHA256_AMD64=eac3d7bfde660dcf286c32da3e470e1dd957fe5fe31bf4b32967587b35fb28fe
ARG GRYPE_SHA256_ARM64=aa47fcf12b17facbb55c7d620ce2eb819e2bc4a2fd3f1b5a67c416532cb5f145
ARG CARGO_DENY_VERSION=0.20.2
ARG CARGO_AUDIT_VERSION=0.22.2
ARG CARGO_AUDIT_SHA256_AMD64=7fb9497f8594b389e5fce5ef9b92db08432996895b2e0c5a0167a69ed445c428
ARG CARGO_AUDIT_SHA256_ARM64=c6603814ddaa45e51263dafd31c0ac98808f688d26f7395804f9670b0fd599dd
ARG CARGO_ZIGBUILD_VERSION=0.20.1
ARG CARGO_NEXTEST_VERSION=0.9.122
ARG CBINDGEN_VERSION=0.29.0
ARG UV_VERSION=0.13.4
# sha256 of the uv 0.13.4 Linux wheels for aarch64/x86_64 (manylinux/musllinux); pip --require-hashes accepts any listed hash.
ARG UV_WHEEL_SHA256="e90ab42825587821096cb0d071e387468da38cfa22818c91f9c0b3c0453048e8 05e4332791b4d55b6dde8695b7fa6079b26991519f44760887c5dfbd5ca4fe53 7b3cdf868e5415631fe797b648c0d6945d38d388f23367bdd0b6332e80a1fcb0 52b5c753a7c2d5f8323a70bb4c93118988356331d0758afa6446c81f974e7196"
ARG MATURIN_VERSION=1.11.5
ARG PYTEST_VERSION=9.1.1
ARG RUFF_VERSION=0.15.22
ARG NAPI_RS_CLI_VERSION=3.5.1

# Stage 1: Build Go tools (yamlfmt, shfmt, checkmake, actionlint, goneat, sfetch)
FROM ${GO_IMAGE} AS go-builder

# Build-only dependency: required for some `go install` VCS fetches.
RUN apk add --no-cache git

ARG YAMLFMT_VERSION
ARG SHFMT_VERSION
ARG CHECKMAKE_VERSION
ARG ACTIONLINT_VERSION
ARG GONEAT_VERSION
ARG SFETCH_VERSION
RUN go install github.com/google/yamlfmt/cmd/yamlfmt@${YAMLFMT_VERSION} && \
    go install mvdan.cc/sh/v3/cmd/shfmt@${SHFMT_VERSION} && \
    go install github.com/checkmake/checkmake/cmd/checkmake@${CHECKMAKE_VERSION} && \
    go install github.com/rhysd/actionlint/cmd/actionlint@${ACTIONLINT_VERSION} && \
    go install -ldflags "-X github.com/fulmenhq/goneat/pkg/buildinfo.BinaryVersion=${GONEAT_VERSION}" github.com/fulmenhq/goneat@${GONEAT_VERSION} && \
    go install github.com/3leaps/sfetch@${SFETCH_VERSION}

# License/notice staging for Go-installed tools
# (Copied into final image under /licenses/github/*)
RUN set -eux; \
    mkdir -p \
      /licenses/github/google/yamlfmt /licenses/github/mvdan/sh /licenses/github/checkmake/checkmake /licenses/github/rhysd/actionlint \
      /licenses/github/fulmenhq/goneat /licenses/github/3leaps/sfetch; \
    mkdir -p \
      /notices/github/google/yamlfmt /notices/github/mvdan/sh /notices/github/checkmake/checkmake /notices/github/rhysd/actionlint \
      /notices/github/fulmenhq/goneat /notices/github/3leaps/sfetch; \
    GOMODCACHE="$(go env GOMODCACHE)"; \
    copy_license() { pattern="$1" dest="$2"; \
      set -- $pattern; \
      [ -f "$1" ] || { echo "missing LICENSE: $pattern" >&2; exit 1; }; \
      cp "$1" "$dest"; \
    }; \
    copy_notice() { moddir_pattern="$1" destdir="$2"; \
      set -- $moddir_pattern; \
      moddir="$1"; \
      for f in NOTICE NOTICE.txt NOTICE.md; do \
        if [ -f "$moddir/$f" ]; then cp "$moddir/$f" "$destdir/NOTICE"; fi; \
      done; \
    }; \
    copy_license "${GOMODCACHE}/github.com/google/yamlfmt@${YAMLFMT_VERSION}/LICENSE" /licenses/github/google/yamlfmt/LICENSE; \
    copy_license "${GOMODCACHE}/mvdan.cc/sh/v3@${SHFMT_VERSION}/LICENSE" /licenses/github/mvdan/sh/LICENSE; \
    copy_license "${GOMODCACHE}/github.com/checkmake/checkmake@*/LICENSE" /licenses/github/checkmake/checkmake/LICENSE; \
    copy_license "${GOMODCACHE}/github.com/rhysd/actionlint@${ACTIONLINT_VERSION}/LICENSE*" /licenses/github/rhysd/actionlint/LICENSE; \
    copy_license "${GOMODCACHE}/github.com/fulmenhq/goneat@${GONEAT_VERSION}/LICENSE" /licenses/github/fulmenhq/goneat/LICENSE; \
    copy_license "${GOMODCACHE}/github.com/3leaps/sfetch@${SFETCH_VERSION}/LICENSE" /licenses/github/3leaps/sfetch/LICENSE; \
    copy_notice "${GOMODCACHE}/github.com/google/yamlfmt@${YAMLFMT_VERSION}" /notices/github/google/yamlfmt; \
    copy_notice "${GOMODCACHE}/mvdan.cc/sh/v3@${SHFMT_VERSION}" /notices/github/mvdan/sh; \
    copy_notice "${GOMODCACHE}/github.com/checkmake/checkmake@*" /notices/github/checkmake/checkmake; \
    copy_notice "${GOMODCACHE}/github.com/rhysd/actionlint@${ACTIONLINT_VERSION}" /notices/github/rhysd/actionlint; \
    copy_notice "${GOMODCACHE}/github.com/fulmenhq/goneat@${GONEAT_VERSION}" /notices/github/fulmenhq/goneat; \
    copy_notice "${GOMODCACHE}/github.com/3leaps/sfetch@${SFETCH_VERSION}" /notices/github/3leaps/sfetch; \
    chmod -R a+rX /licenses /notices

# Stage 1b: Build shellsentry (runner-only)
FROM ${GO_IMAGE} AS shellsentry-builder
RUN apk add --no-cache git
ARG SHELLSENTRY_VERSION
RUN go install github.com/3leaps/shellsentry@${SHELLSENTRY_VERSION}
RUN set -eux; \
    mkdir -p \
      /out/bin \
      /out/licenses/github/3leaps/shellsentry \
      /out/notices/github/3leaps/shellsentry; \
    cp /go/bin/shellsentry /out/bin/shellsentry; \
    GOMODCACHE="$(go env GOMODCACHE)"; \
    cp "${GOMODCACHE}/github.com/3leaps/shellsentry@${SHELLSENTRY_VERSION}/LICENSE" \
      /out/licenses/github/3leaps/shellsentry/LICENSE; \
    cp "${GOMODCACHE}/github.com/3leaps/shellsentry@${SHELLSENTRY_VERSION}/NOTICE" \
      /out/notices/github/3leaps/shellsentry/NOTICE; \
    chmod -R a+rX /out

# Stage 1b2: Build golangci-lint v2 (runner-only)
# Built with the newest Go the runner ships (GO_SEED_VERSION, via GO_LINT_IMAGE)
# so it can analyse modules targeting either runner toolchain. golangci-lint
# refuses a module whose Go version is newer than its build Go ("language
# version too low"), the failure pattern behind the namelens issue against
# v0.3.5.
# License: GPL-3.0-only (runner is copyleft-by-design per README).
FROM ${GO_LINT_IMAGE} AS golangci-lint-builder
RUN apk add --no-cache git
ARG GOLANGCI_LINT_VERSION
RUN go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@${GOLANGCI_LINT_VERSION}
RUN set -eux; \
    mkdir -p \
      /out/bin \
      /out/licenses/github/golangci/golangci-lint; \
    [ -f /go/bin/golangci-lint ] || { echo "golangci-lint binary not at /go/bin/golangci-lint" >&2; ls -la /go/bin >&2; exit 1; }; \
    cp /go/bin/golangci-lint /out/bin/golangci-lint; \
    GOMODCACHE="$(go env GOMODCACHE)"; \
    cp "${GOMODCACHE}/github.com/golangci/golangci-lint/v2@${GOLANGCI_LINT_VERSION}/LICENSE" \
      /out/licenses/github/golangci/golangci-lint/LICENSE; \
    chmod -R a+rX /out

# Stage 1c: Fetch SBOM tools (runner-only)
FROM ${NODE_IMAGE} AS sbom-fetcher
ARG SYFT_VERSION
ARG GRYPE_VERSION
ARG SYFT_SHA256_AMD64
ARG SYFT_SHA256_ARM64
ARG GRYPE_SHA256_AMD64
ARG GRYPE_SHA256_ARM64
RUN apk add --no-cache ca-certificates curl tar gzip
RUN set -eux; \
    mkdir -p \
      /out/bin \
      /out/licenses/github/anchore/syft \
      /out/licenses/github/anchore/grype \
      /out/notices/github/anchore/syft \
      /out/notices/github/anchore/grype; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/syft/${SYFT_VERSION}/LICENSE" \
      -o /out/licenses/github/anchore/syft/LICENSE; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/grype/${GRYPE_VERSION}/LICENSE" \
      -o /out/licenses/github/anchore/grype/LICENSE; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/syft/${SYFT_VERSION}/NOTICE" \
      -o /out/notices/github/anchore/syft/NOTICE || true; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/grype/${GRYPE_VERSION}/NOTICE" \
      -o /out/notices/github/anchore/grype/NOTICE || true; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) ARCH="amd64" ;; \
      aarch64) ARCH="arm64" ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    case "${ARCH}" in \
      amd64) SYFT_SHA256="${SYFT_SHA256_AMD64}"; GRYPE_SHA256="${GRYPE_SHA256_AMD64}" ;; \
      arm64) SYFT_SHA256="${SYFT_SHA256_ARM64}"; GRYPE_SHA256="${GRYPE_SHA256_ARM64}" ;; \
    esac; \
    curl -fsSL "https://github.com/anchore/syft/releases/download/${SYFT_VERSION}/syft_${SYFT_VERSION#v}_linux_${ARCH}.tar.gz" -o /tmp/syft.tar.gz; \
    echo "${SYFT_SHA256}  /tmp/syft.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/syft.tar.gz -C /out/bin syft; \
    rm /tmp/syft.tar.gz; \
    curl -fsSL "https://github.com/anchore/grype/releases/download/${GRYPE_VERSION}/grype_${GRYPE_VERSION#v}_linux_${ARCH}.tar.gz" -o /tmp/grype.tar.gz; \
    echo "${GRYPE_SHA256}  /tmp/grype.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/grype.tar.gz -C /out/bin grype; \
    rm /tmp/grype.tar.gz; \
    chmod +x /out/bin/syft /out/bin/grype; \
    chmod -R a+rX /out/licenses /out/notices

# Stage 1d: Fetch Zig (runner-only)
FROM ${NODE_IMAGE} AS zig-fetcher
ARG ZIG_VERSION
ARG ZIG_SHA256_AMD64
ARG ZIG_SHA256_ARM64
RUN apk add --no-cache ca-certificates curl tar xz
RUN set -eux; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) ZIG_ARCH="x86_64"; ZIG_SHA256="${ZIG_SHA256_AMD64}" ;; \
      aarch64) ZIG_ARCH="aarch64"; ZIG_SHA256="${ZIG_SHA256_ARM64}" ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    ZIG_TARBALL="zig-${ZIG_ARCH}-linux-${ZIG_VERSION}.tar.xz"; \
    curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/${ZIG_TARBALL}" -o /tmp/zig.tar.xz; \
    echo "${ZIG_SHA256}  /tmp/zig.tar.xz" | sha256sum -c -; \
    mkdir -p /out/zig; \
    tar -xJf /tmp/zig.tar.xz -C /out/zig --strip-components=1; \
    rm /tmp/zig.tar.xz; \
    mkdir -p /out/licenses/zig; \
    if [ -f /out/zig/LICENSE ]; then cp /out/zig/LICENSE /out/licenses/zig/LICENSE; fi; \
    chmod -R a+rX /out

# Stage 1e: Fetch Go toolchain (runner-only)
FROM ${NODE_IMAGE} AS go-fetcher
ARG GO_VERSION
ARG GO_SHA256_AMD64
ARG GO_SHA256_ARM64
RUN apk add --no-cache ca-certificates curl tar
RUN set -eux; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) GO_ARCH="amd64"; GO_SHA256="${GO_SHA256_AMD64}" ;; \
      aarch64) GO_ARCH="arm64"; GO_SHA256="${GO_SHA256_ARM64}" ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    GO_TARBALL="go${GO_VERSION}.linux-${GO_ARCH}.tar.gz"; \
    curl -fsSL "https://go.dev/dl/${GO_TARBALL}" -o /tmp/go.tar.gz; \
    echo "${GO_SHA256}  /tmp/go.tar.gz" | sha256sum -c -; \
    mkdir -p /out/go; \
    tar -xzf /tmp/go.tar.gz -C /out/go --strip-components=1; \
    rm /tmp/go.tar.gz; \
    mkdir -p /out/licenses/go; \
    if [ -f /out/go/LICENSE ]; then cp /out/go/LICENSE /out/licenses/go/LICENSE; fi; \
    chmod -R a+rX /out

# Stage 1e2: Pre-load the GO_SEED_VERSION toolchain (runner-only)
# The runner's own go (GO_VERSION) downloads the golang.org/toolchain module
# through the Go module proxy and verifies it against the Go checksum database;
# the h1 hash is also pinned per arch. The cached checksum-database lookups are
# kept: go refuses to switch toolchains when checksum verification is disabled.
# The module zip is dropped after extraction; go uses the extracted tree and the
# .ziphash. The second step proves the offline switch with no network.
FROM go-fetcher AS go-toolchain-seeder
ARG GO_SEED_VERSION
ARG GO_SEED_H1_AMD64
ARG GO_SEED_H1_ARM64
ENV GOPATH=/seed/gopath \
    GOCACHE=/tmp/gocache \
    GOTOOLCHAIN=auto
RUN set -eux; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) GO_ARCH="amd64"; GO_SEED_H1="${GO_SEED_H1_AMD64}" ;; \
      aarch64) GO_ARCH="arm64"; GO_SEED_H1="${GO_SEED_H1_ARM64}" ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    GOTOOLCHAIN="go${GO_SEED_VERSION}" /out/go/bin/go version | \
      grep -qx "go version go${GO_SEED_VERSION} linux/${GO_ARCH}"; \
    dl="${GOPATH}/pkg/mod/cache/download/golang.org/toolchain/@v"; \
    mod="v0.0.1-go${GO_SEED_VERSION}.linux-${GO_ARCH}"; \
    [ "$(cat "${dl}/${mod}.ziphash")" = "${GO_SEED_H1}" ]; \
    rm -f "${dl}/${mod}.zip" "${dl}/${mod}.lock"; \
    rm -rf /tmp/gocache; \
    chmod -R a+rX "${GOPATH}"
RUN --network=none set -eux; \
    GOPROXY=off GOTOOLCHAIN="go${GO_SEED_VERSION}" /out/go/bin/go version | \
      grep -q "^go version go${GO_SEED_VERSION} "; \
    rm -rf /tmp/gocache

# Stage 1f: Install Rust toolchain + cargo tools (runner-only)
FROM ${NODE_IMAGE} AS rustup-builder
ARG RUST_VERSION
ARG RUSTUP_VERSION
ARG RUST_TARGETS
ARG CARGO_DENY_VERSION
ARG CARGO_AUDIT_VERSION
ARG CARGO_ZIGBUILD_VERSION
ARG CARGO_NEXTEST_VERSION
ARG CBINDGEN_VERSION
ENV RUSTUP_HOME=/opt/rustup \
    CARGO_HOME=/opt/cargo \
    PATH=/opt/cargo/bin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
RUN apk add --no-cache ca-certificates curl build-base
RUN set -eux; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) RUSTUP_HOST="x86_64-unknown-linux-musl" ;; \
      aarch64) RUSTUP_HOST="aarch64-unknown-linux-musl" ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/${RUSTUP_HOST}/rustup-init" -o /tmp/rustup-init; \
    chmod +x /tmp/rustup-init; \
    /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain "${RUST_VERSION}" --default-host "${RUSTUP_HOST}"; \
    rm /tmp/rustup-init; \
    rustup component add rustfmt clippy; \
    for target in ${RUST_TARGETS}; do rustup target add "${target}"; done; \
    mkdir -p /out/licenses/rust; \
    TOOLCHAIN_DIR="${RUSTUP_HOME}/toolchains/${RUST_VERSION}-${RUSTUP_HOST}"; \
    for license in LICENSE-APACHE LICENSE-MIT; do \
      if [ -f "${TOOLCHAIN_DIR}/${license}" ]; then \
        cp "${TOOLCHAIN_DIR}/${license}" "/out/licenses/rust/${license}"; \
      elif [ -f "${TOOLCHAIN_DIR}/share/doc/rust/${license}" ]; then \
        cp "${TOOLCHAIN_DIR}/share/doc/rust/${license}" "/out/licenses/rust/${license}"; \
      else \
        curl -fsSL "https://raw.githubusercontent.com/rust-lang/rust/${RUST_VERSION}/${license}" \
          -o "/out/licenses/rust/${license}"; \
      fi; \
    done; \
    chmod -R a+rX /out/licenses

# Stage 1g: Fetch cargo tools (runner-only)
FROM ${NODE_IMAGE} AS cargo-tools-fetcher
ARG CARGO_DENY_VERSION
ARG CARGO_AUDIT_VERSION
ARG CARGO_AUDIT_SHA256_AMD64
ARG CARGO_AUDIT_SHA256_ARM64
ARG CARGO_ZIGBUILD_VERSION
ARG CARGO_NEXTEST_VERSION
ARG CBINDGEN_VERSION
RUN apk add --no-cache ca-certificates curl tar gzip xz
RUN set -eux; \
    mkdir -p \
      /out/bin \
      /out/licenses/crates/cargo-deny \
      /out/licenses/crates/cargo-audit \
      /out/licenses/crates/cargo-zigbuild \
      /out/licenses/crates/cargo-nextest \
      /out/licenses/crates/cbindgen; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
      x86_64) \
        DENY_ARCH="x86_64-unknown-linux-musl"; \
        AUDIT_ARCH="x86_64-unknown-linux-musl"; AUDIT_SHA256="${CARGO_AUDIT_SHA256_AMD64}"; \
        ZIGBUILD_ARCH="x86_64-unknown-linux-musl"; \
        NEXTEST_ARCH="x86_64-unknown-linux-musl"; \
        CBINDGEN_ASSET="cbindgen-ubuntu22.04"; \
        ;; \
      aarch64) \
        DENY_ARCH="aarch64-unknown-linux-musl"; \
        AUDIT_ARCH="aarch64-unknown-linux-gnu"; AUDIT_SHA256="${CARGO_AUDIT_SHA256_ARM64}"; \
        ZIGBUILD_ARCH="aarch64-unknown-linux-musl"; \
        NEXTEST_ARCH="aarch64-unknown-linux-gnu"; \
        CBINDGEN_ASSET="cbindgen-ubuntu22.04-aarch64"; \
        ;; \
      *) echo "Unsupported arch: ${UNAME_ARCH}" >&2; exit 1 ;; \
    esac; \
    fetch_and_verify() { url="$1" sha_url="$2" output="$3"; \
      curl -fsSL "$url" -o "$output"; \
      if [ -n "$sha_url" ]; then \
        sha="$(curl -fsSL "$sha_url" | cut -d' ' -f1)"; \
        echo "${sha}  ${output}" | sha256sum -c -; \
      fi; \
    }; \
    extract_binary() { archive="$1" binary="$2" dest="$3" license_dest="$4" require_license="$5"; \
      rm -rf /tmp/extract; \
      mkdir -p /tmp/extract "$license_dest"; \
      tar -xzf "$archive" -C /tmp/extract; \
      if [ -f "/tmp/extract/${binary}" ]; then \
        cp "/tmp/extract/${binary}" "$dest"; \
      else \
        for path in /tmp/extract/*/"${binary}"; do \
          if [ -f "$path" ]; then cp "$path" "$dest"; break; fi; \
        done; \
      fi; \
      [ -f "$dest" ] || { echo "missing ${binary} in ${archive}" >&2; exit 1; }; \
      if [ "${require_license}" = "1" ]; then \
        found=0; \
        for dir in /tmp/extract /tmp/extract/*; do \
          for file in "$dir"/LICENSE* "$dir"/COPYING*; do \
            if [ -f "$file" ]; then cp "$file" "$license_dest/$(basename "$file")"; found=1; fi; \
          done; \
        done; \
        [ "$found" -eq 1 ] || { echo "missing LICENSE for ${binary}" >&2; exit 1; }; \
      fi; \
    }; \
    fetch_and_verify \
      "https://github.com/EmbarkStudios/cargo-deny/releases/download/${CARGO_DENY_VERSION}/cargo-deny-${CARGO_DENY_VERSION}-${DENY_ARCH}.tar.gz" \
      "https://github.com/EmbarkStudios/cargo-deny/releases/download/${CARGO_DENY_VERSION}/cargo-deny-${CARGO_DENY_VERSION}-${DENY_ARCH}.tar.gz.sha256" \
      /tmp/cargo-deny.tar.gz; \
    extract_binary /tmp/cargo-deny.tar.gz cargo-deny /out/bin/cargo-deny /out/licenses/crates/cargo-deny 1; \
    rm /tmp/cargo-deny.tar.gz; \
    fetch_and_verify \
      "https://github.com/RustSec/rustsec/releases/download/cargo-audit/v${CARGO_AUDIT_VERSION}/cargo-audit-${AUDIT_ARCH}-v${CARGO_AUDIT_VERSION}.tgz" \
      "" \
      /tmp/cargo-audit.tgz; \
    echo "${AUDIT_SHA256}  /tmp/cargo-audit.tgz" | sha256sum -c -; \
    extract_binary /tmp/cargo-audit.tgz cargo-audit /out/bin/cargo-audit /out/licenses/crates/cargo-audit 1; \
    rm /tmp/cargo-audit.tgz; \
    fetch_and_verify \
      "https://github.com/rust-cross/cargo-zigbuild/releases/download/v${CARGO_ZIGBUILD_VERSION}/cargo-zigbuild-v${CARGO_ZIGBUILD_VERSION}.${ZIGBUILD_ARCH}.tar.gz" \
      "https://github.com/rust-cross/cargo-zigbuild/releases/download/v${CARGO_ZIGBUILD_VERSION}/cargo-zigbuild-v${CARGO_ZIGBUILD_VERSION}.${ZIGBUILD_ARCH}.tar.gz.sha256" \
      /tmp/cargo-zigbuild.tar.gz; \
    extract_binary /tmp/cargo-zigbuild.tar.gz cargo-zigbuild /out/bin/cargo-zigbuild /out/licenses/crates/cargo-zigbuild 0; \
    rm /tmp/cargo-zigbuild.tar.gz; \
    curl -fsSL "https://raw.githubusercontent.com/rust-cross/cargo-zigbuild/v${CARGO_ZIGBUILD_VERSION}/LICENSE" \
      -o /out/licenses/crates/cargo-zigbuild/LICENSE; \
    fetch_and_verify \
      "https://github.com/nextest-rs/nextest/releases/download/cargo-nextest-${CARGO_NEXTEST_VERSION}/cargo-nextest-${CARGO_NEXTEST_VERSION}-${NEXTEST_ARCH}.tar.gz" \
      "https://github.com/nextest-rs/nextest/releases/download/cargo-nextest-${CARGO_NEXTEST_VERSION}/cargo-nextest-${CARGO_NEXTEST_VERSION}-${NEXTEST_ARCH}.sha256" \
      /tmp/cargo-nextest.tar.gz; \
    extract_binary /tmp/cargo-nextest.tar.gz cargo-nextest /out/bin/cargo-nextest /out/licenses/crates/cargo-nextest 0; \
    rm /tmp/cargo-nextest.tar.gz; \
    curl -fsSL "https://raw.githubusercontent.com/nextest-rs/nextest/cargo-nextest-${CARGO_NEXTEST_VERSION}/LICENSE-APACHE" \
      -o /out/licenses/crates/cargo-nextest/LICENSE-APACHE; \
    curl -fsSL "https://raw.githubusercontent.com/nextest-rs/nextest/cargo-nextest-${CARGO_NEXTEST_VERSION}/LICENSE-MIT" \
      -o /out/licenses/crates/cargo-nextest/LICENSE-MIT; \
    fetch_and_verify \
      "https://github.com/mozilla/cbindgen/releases/download/${CBINDGEN_VERSION}/${CBINDGEN_ASSET}" \
      "" \
      /out/bin/cbindgen; \
    chmod +x /out/bin/cargo-deny /out/bin/cargo-audit /out/bin/cargo-zigbuild /out/bin/cargo-nextest /out/bin/cbindgen; \
    curl -fsSL "https://raw.githubusercontent.com/mozilla/cbindgen/${CBINDGEN_VERSION}/LICENSE" \
      -o /out/licenses/crates/cbindgen/LICENSE; \
    chmod -R a+rX /out/licenses

# Stage 2: Fetch curated license texts (kept out of runtime layers)
FROM ${NODE_IMAGE} AS license-fetcher
ARG MINISIGN_VERSION
RUN apk add --no-cache ca-certificates curl
RUN set -eux; \
    MINISIGN_UPSTREAM_VERSION="${MINISIGN_VERSION%%-r*}"; \
    mkdir -p /licenses/github/jedisct1/minisign; \
    curl -fsSL "https://raw.githubusercontent.com/jedisct1/minisign/${MINISIGN_UPSTREAM_VERSION}/LICENSE" \
      -o /licenses/github/jedisct1/minisign/LICENSE; \
    chmod -R a+rX /licenses

# Stage 3: slim variant (tools only)
FROM ${NODE_IMAGE} AS slim
ARG PRETTIER_VERSION
ARG BIOME_VERSION
ARG JQ_VERSION
ARG LIBSSL_VERSION
ARG LIBCRYPTO_VERSION
ARG MUSL_VERSION
ARG ZLIB_VERSION
ARG BUSYBOX_VERSION
ARG YQ_VERSION
ARG RIPGREP_VERSION
ARG TAPLO_VERSION
ARG MINISIGN_VERSION

# Install non-runner Alpine packages (libssl3/libcrypto3 are explicit security
# pins — see the ARG block above for why they do not ride in on the base)
RUN apk add --no-cache \
    jq=${JQ_VERSION} \
    libssl3=${LIBSSL_VERSION} \
    libcrypto3=${LIBCRYPTO_VERSION} \
    musl=${MUSL_VERSION} \
    musl-utils=${MUSL_VERSION} \
    zlib=${ZLIB_VERSION} \
    busybox=${BUSYBOX_VERSION} \
    busybox-binsh=${BUSYBOX_VERSION} \
    ssl_client=${BUSYBOX_VERSION} \
    yq-go=${YQ_VERSION} \
    ripgrep=${RIPGREP_VERSION} \
    taplo=${TAPLO_VERSION} \
    minisign=${MINISIGN_VERSION}

# Standard location for license texts and notices (transparency / compliance support)
RUN mkdir -p \
      /licenses/github /licenses/alpine /licenses/npm /licenses/pypi /licenses/zig /licenses/go /licenses/rust /licenses/crates \
      /notices/github /notices/alpine /notices/npm && \
    if [ -d /usr/share/licenses ]; then \
      cp -a /usr/share/licenses/. /licenses/alpine/; \
    fi && \
    chmod -R a+rX /licenses /notices

# Update the npm bundled in the node base image.
#
# node:22 ships npm 10.9.x, whose *bundled* dependency tree carries HIGH and
# CRITICAL advisories (tar, sigstore, brace-expansion). Those packages are not
# ours -- they live under /usr/local/lib/node_modules/npm/node_modules -- so the
# only ways to clear them are to wait for the base image to refresh its npm, or
# to update npm ourselves. We update.
#
# MAINTENANCE OBLIGATION: this pin overrides whatever npm the base ships, so it
# can silently go BACKWARDS if the base later bundles a newer npm than
# ${NPM_VERSION}. On every node base digest bump, re-verify that this pin is
# still >= the base's bundled npm, and drop this stage entirely once the base
# catches up. See RELEASE_CHECKLIST.md ("Pinned npm override").
ARG NPM_VERSION
ARG NPM_INTEGRITY
# The npm tarball is fetched with the base npm, checked against the committed
# sha512 integrity ${NPM_INTEGRITY}, and installed from the local file. npm
# bundles its own dependencies, so the install fetches nothing else.
RUN set -eux; \
    WORK="$(mktemp -d)"; \
    cd "${WORK}"; \
    npm pack "npm@${NPM_VERSION}" --silent >/dev/null; \
    ACTUAL="sha512-$(node -e 'process.stdout.write(require("crypto").createHash("sha512").update(require("fs").readFileSync(process.argv[1])).digest("base64"))' "npm-${NPM_VERSION}.tgz")"; \
    test "${ACTUAL}" = "${NPM_INTEGRITY}"; \
    npm install -g "./npm-${NPM_VERSION}.tgz"; \
    cd /; \
    rm -rf "${WORK}"; \
    npm cache clean --force; \
    mkdir -p /licenses/npm/npm; \
    cp /usr/local/lib/node_modules/npm/LICENSE /licenses/npm/npm/LICENSE; \
    chmod -R a+rX /licenses/npm

# Install Prettier and Biome globally
RUN npm install -g prettier@${PRETTIER_VERSION} @biomejs/biome@${BIOME_VERSION} && \
    npm cache clean --force && \
    # Capture top-level license files from installed npm packages
    mkdir -p /licenses/npm/prettier /licenses/npm/biome && \
    if [ -f /usr/local/lib/node_modules/prettier/LICENSE ]; then \
      cp /usr/local/lib/node_modules/prettier/LICENSE /licenses/npm/prettier/LICENSE; \
    fi && \
    for f in LICENSE-APACHE LICENSE-MIT; do \
      if [ -f "/usr/local/lib/node_modules/@biomejs/biome/$f" ]; then \
        cp "/usr/local/lib/node_modules/@biomejs/biome/$f" "/licenses/npm/biome/$f"; \
      fi; \
    done && \
    chmod -R a+rX /licenses/npm

# Copy Go tools from builder
COPY --from=go-builder /go/bin/yamlfmt /usr/local/bin/yamlfmt
COPY --from=go-builder /go/bin/shfmt /usr/local/bin/shfmt
COPY --from=go-builder /go/bin/checkmake /usr/local/bin/checkmake
COPY --from=go-builder /go/bin/actionlint /usr/local/bin/actionlint
COPY --from=go-builder /go/bin/goneat /usr/local/bin/goneat
COPY --from=go-builder /go/bin/sfetch /usr/local/bin/sfetch

# Copy staged Go tool licenses/notices
COPY --from=go-builder /licenses/github/ /licenses/github/
COPY --from=go-builder /notices/github/ /notices/github/

# Copy curated license texts
COPY --from=license-fetcher /licenses/github/jedisct1/minisign/LICENSE /licenses/github/jedisct1/minisign/LICENSE

# Create non-root user for security (node:alpine provides 'node' user)
# /work owned by node user for volume mounts
RUN mkdir -p /work && chown node:node /work

WORKDIR /work
USER node
ENTRYPOINT ["/bin/sh"]

# Stage 4: runner variant (default)
FROM slim AS runner

ARG BASH_VERSION
ARG GIT_VERSION
ARG CURL_VERSION
ARG SQLITE_LIBS_VERSION
ARG UV_VERSION
ARG UV_WHEEL_SHA256
ARG MATURIN_VERSION
ARG PYTEST_VERSION
ARG RUFF_VERSION
ARG NAPI_RS_CLI_VERSION

USER root


# Install runner baseline packages
RUN apk add --no-cache \
    bash=${BASH_VERSION} \
    git=${GIT_VERSION} \
    curl=${CURL_VERSION} \
    sqlite-libs=${SQLITE_LIBS_VERSION} \
    build-base \
    pkgconf \
    python3 \
    py3-pip \
    yamllint \
    gcompat \
    ca-certificates \
    coreutils \
    findutils \
    diffutils \
    make \
    tar \
    gzip \
    xz \
    unzip \
    zip \
    openssh-client

ENV CARGO_HOME=/opt/cargo \
    RUSTUP_HOME=/opt/rustup \
    GOPATH=/opt/gopath \
    PATH=/opt/go/bin:/opt/cargo/bin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    CGO_ENABLED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1

COPY --from=go-fetcher /out/go /opt/go
COPY --from=go-fetcher /out/licenses/go/LICENSE /licenses/go/LICENSE
COPY --from=go-toolchain-seeder /seed/gopath /opt/gopath
COPY --from=zig-fetcher /out/zig /opt/zig
COPY --from=zig-fetcher /out/licenses/zig/LICENSE /licenses/zig/LICENSE
COPY --from=rustup-builder /opt/cargo /opt/cargo
COPY --from=rustup-builder /opt/rustup /opt/rustup
COPY --from=rustup-builder /out/licenses/rust /licenses/rust
COPY --from=cargo-tools-fetcher /out/bin/cargo-deny /usr/local/bin/cargo-deny
COPY --from=cargo-tools-fetcher /out/bin/cargo-audit /usr/local/bin/cargo-audit
COPY --from=cargo-tools-fetcher /out/bin/cargo-zigbuild /usr/local/bin/cargo-zigbuild
COPY --from=cargo-tools-fetcher /out/bin/cargo-nextest /usr/local/bin/cargo-nextest
COPY --from=cargo-tools-fetcher /out/bin/cbindgen /usr/local/bin/cbindgen
COPY --from=cargo-tools-fetcher /out/licenses/crates /licenses/crates
COPY --from=sbom-fetcher /out/bin/syft /usr/local/bin/syft
COPY --from=sbom-fetcher /out/bin/grype /usr/local/bin/grype
COPY --from=sbom-fetcher /out/licenses/github/anchore/ /licenses/github/anchore/
COPY --from=sbom-fetcher /out/notices/github/anchore/ /notices/github/anchore/
COPY --from=shellsentry-builder /out/bin/shellsentry /usr/local/bin/shellsentry
COPY --from=shellsentry-builder /out/licenses/github/3leaps/shellsentry/LICENSE /licenses/github/3leaps/shellsentry/LICENSE
COPY --from=shellsentry-builder /out/notices/github/3leaps/shellsentry/NOTICE /notices/github/3leaps/shellsentry/NOTICE
COPY --from=golangci-lint-builder /out/bin/golangci-lint /usr/local/bin/golangci-lint
COPY --from=golangci-lint-builder /out/licenses/github/golangci/golangci-lint/LICENSE /licenses/github/golangci/golangci-lint/LICENSE

RUN set -eux; \
    ln -s /opt/zig/zig /usr/local/bin/zig; \
    mkdir -p /opt/gopath; \
    UV_REQ="$(mktemp)"; \
    printf 'uv==%s' "${UV_VERSION}" > "${UV_REQ}"; \
    for h in ${UV_WHEEL_SHA256}; do printf ' --hash=sha256:%s' "$h" >> "${UV_REQ}"; done; \
    echo >> "${UV_REQ}"; \
    python3 -m pip install --no-cache-dir --require-hashes --no-deps --only-binary=:all: -r "${UV_REQ}"; \
    rm -f "${UV_REQ}"; \
    python3 -m pip install --no-cache-dir maturin==${MATURIN_VERSION} pytest==${PYTEST_VERSION} ruff==${RUFF_VERSION}; \
    npm install -g @napi-rs/cli@${NAPI_RS_CLI_VERSION}; \
    mkdir -p /licenses/npm/napi-rs; \
    if [ -f /usr/local/lib/node_modules/@napi-rs/cli/LICENSE ]; then \
      cp /usr/local/lib/node_modules/@napi-rs/cli/LICENSE /licenses/npm/napi-rs/LICENSE; \
    elif [ -f /usr/local/lib/node_modules/@napi-rs/cli/LICENSE.md ]; then \
      cp /usr/local/lib/node_modules/@napi-rs/cli/LICENSE.md /licenses/npm/napi-rs/LICENSE; \
    fi; \
    python3 - <<'PY'
import importlib.metadata as md
from pathlib import Path
import shutil

def copy_license(package, destination):
    dist = md.distribution(package)
    files = list(dist.files or [])
    candidates = [f for f in files if f.name.lower().startswith("license")]
    if not candidates:
        raise SystemExit(f"missing license for {package}")
    source = dist.locate_file(candidates[0])
    Path(destination).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(source, destination)

copy_license("uv", "/licenses/pypi/uv/LICENSE")
copy_license("maturin", "/licenses/pypi/maturin/LICENSE")
copy_license("pytest", "/licenses/pypi/pytest/LICENSE")
copy_license("ruff", "/licenses/pypi/ruff/LICENSE")
PY

RUN chmod -R a+rX /licenses /notices /opt && \
    chown -R node:node /opt/gopath /opt/cargo /opt/rustup /opt/go /opt/zig

# Stable path to the pre-loaded GO_SEED_VERSION toolchain, for jobs that run as
# another user (for example --user 1001:1001) or keep their own writable module
# cache, where the go command cannot switch from the image cache. Such jobs put
# /opt/go<GO_SEED_VERSION>/bin first on PATH and set GOTOOLCHAIN=local. The
# path is a symlink to the extracted toolchain module, so it adds no size.
ARG GO_SEED_VERSION
RUN set -eux; \
    case "$(uname -m)" in \
      x86_64) GO_ARCH="amd64" ;; \
      aarch64) GO_ARCH="arm64" ;; \
      *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;; \
    esac; \
    ln -s "/opt/gopath/pkg/mod/golang.org/toolchain@v0.0.1-go${GO_SEED_VERSION}.linux-${GO_ARCH}" "/opt/go${GO_SEED_VERSION}"; \
    GOTOOLCHAIN=local "/opt/go${GO_SEED_VERSION}/bin/go" version | \
      grep -qx "go version go${GO_SEED_VERSION} linux/${GO_ARCH}"; \
    test -x "/opt/go${GO_SEED_VERSION}/bin/gofmt"

USER node
