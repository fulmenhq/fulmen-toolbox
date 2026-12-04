# goneat-tools Images

Purpose: Polyglot code quality, formatting, linting, and build toolkit for CI and local runs.

This doc is intentionally conceptual. It does not enumerate pinned versions (to avoid drift). For the definitive inventory, use:

- `manifests/tools.json` at the release tag (SSOT for curated tools/pins)
- the published SBOM assets for that release (artifact-level truth)

## Variants

- `ghcr.io/fulmenhq/goneat-tools-slim-musl` — Code quality tools only (no build toolchains, no runner baseline)
- `ghcr.io/fulmenhq/goneat-tools-runner-musl` — Full polyglot runner (Alpine/musl)
- `ghcr.io/fulmenhq/goneat-tools-runner-glibc` — Full polyglot runner (Debian/glibc, recommended for arm64)
- Compatibility alias: `ghcr.io/fulmenhq/goneat-tools:*` points to `goneat-tools-runner-musl:*`

See `docs/images/tag-taxonomy.md` for canonical tags and alias mappings.

## What's included

### Code Quality Tools (all variants)

- **Formatting**: Prettier, Biome, yamlfmt, shfmt, taplo
- **Linting**: actionlint, checkmake, yamllint (runner only)
- **Utilities**: jq, yq, ripgrep, minisign, goneat, sfetch

### Polyglot Build Toolchains (runner variants only)

| Toolchain       | Capabilities                                                                                                                         |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| **Rust**        | rustup, rustc, cargo, rustfmt, clippy, 7 cross-compilation targets                                                                   |
| **Cargo tools** | cargo-deny, cargo-audit, cargo-zigbuild, cargo-nextest, cbindgen                                                                     |
| **Go**          | Go 1.26.11 at `/opt/go` (default) and Go 1.27.4 pre-loaded (`/opt/go1.27.4`); CGO_ENABLED=1; `golangci-lint` v2 built with Go 1.27.4 |
| **Zig**         | Cross-compilation backend for cargo-zigbuild                                                                                         |
| **Python**      | python3, uv, maturin (PyO3/Rust bindings), pytest, ruff (lint + format)                                                              |
| **Node**        | npm, napi-rs CLI for native addon builds                                                                                             |
| **SBOM**        | syft, grype                                                                                                                          |
| **Shell**       | shellsentry                                                                                                                          |

### Runner Variant Comparison

| Feature       | `-runner-musl`   | `-runner-glibc`       |
| ------------- | ---------------- | --------------------- |
| Base          | Alpine 3.24      | Debian bookworm-slim  |
| libc          | musl             | glibc                 |
| CGO           | Yes (build-base) | Yes (build-essential) |
| cargo-audit   | amd64 only       | amd64 + arm64         |
| cargo-nextest | amd64 only       | amd64 + arm64         |

**Recommendation**: Use `-runner-glibc` for full toolchain support on arm64.

> **Go build environment — `CGO_ENABLED=1` is preset.** The runner images set
> `CGO_ENABLED=1` so native cgo builds work out of the box. This overrides Go's
> per-target default of `0`, so a plain `go build` for a non-native
> `GOOS`/`GOARCH` fails (`gcc: error: unrecognized command-line option '-m64'`).
> When building static or cross-compiled binaries, set `CGO_ENABLED=0`
> explicitly (and use `:=`/`override`, not `?=`, in Makefiles — the image env
> otherwise silently wins). See
> [Container Usage Patterns → Troubleshooting](../user-guide/container-usage-patterns.md#go-cross-compilation-fails-with-gcc-error-unrecognized-command-line-option--m64).

> **Go 1.27 — two toolchains.** The default `go` is Go 1.26.11 at `/opt/go`.
> Go 1.27.4 is pre-loaded and verified at build time. Jobs that run as the image
> user with the image `GOPATH`/`GOMODCACHE` switch to it automatically when
> `go.mod` declares exactly `go 1.27.4` (or `GOTOOLCHAIN=go1.27.4`). Jobs that
> run as another user (for example `--user 1001:1001`) or use their own module
> cache put `/opt/go1.27.4/bin` first on `PATH` and set `GOTOOLCHAIN=local`;
> `go` and `gofmt` are then Go 1.27.4 with no download. Do not use
> `actions/setup-go` or `GOSUMDB=off` with either approach. Tools that call
> `gofmt` directly use the first `gofmt` on `PATH`.

> **Python lint/format parity — `ruff` is included.** `goneat format` and
> `goneat assess` auto-detect Python sources and dispatch to `ruff`, so the
> runners ship it pinned alongside python3/uv/maturin/pytest. This matters from
> goneat v0.5.15 onward: standalone `goneat format` **fails closed** when a
> formatter required by the selected files is unavailable, rather than
> completing with silently incomplete coverage. A runner without `ruff` would
> therefore fail any job that formats `.py` files. `goneat assess` reports
> unavailable optional language tools as skipped coverage, but Rust formatting
> with missing cargo or rustfmt fails closed when Rust is in scope. Clippy
> execution errors also fail the lint category, and
> `--ignore-missing-tools` remains the explicit degradation path for standalone
> formatting.

## How to see what's included (definitively)

### Option A: Use the release SBOM (recommended)

Each release publishes SBOM assets. For v0.3.0+ releases, musl images include the libc dimension in the image name:

- `sbom-goneat-tools-runner-musl-<version>.json`
- `sbom-goneat-tools-slim-musl-<version>.json`

Download and inspect:

```bash
FULMEN_TOOLBOX_RELEASE_TAG=v<version>
VERSION=<version>
curl -LO "https://github.com/fulmenhq/fulmen-toolbox/releases/download/${FULMEN_TOOLBOX_RELEASE_TAG}/sbom-goneat-tools-runner-musl-${VERSION}.json"

jq -r '.packages[]?.name' sbom-goneat-tools-runner-musl-${VERSION}.json | sort -u | head
```

### Option B: Generate an SBOM from the image you pulled

```bash
syft ghcr.io/fulmenhq/goneat-tools-runner-musl:v<version> -o spdx-json > sbom.json
```

### Option C: Quick interactive spot-check

```bash
# Code quality tools
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-musl:v<version> -c "prettier --version && biome --version && yamlfmt --version"

# Polyglot toolchains
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-glibc:v<version> -c "rustc --version && go version && zig version && python3 --version"

# Python lint/format parity
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-glibc:v<version> -c "ruff --version"
```

## Maintainer tooling: local manifest-derived catalog

For maintainers, `make catalog` generates a local markdown inventory from the manifest SSOT (written under `dist/`, which is gitignored):

```bash
make catalog
make catalog IMAGE=goneat-tools-runner-musl
```

## GitHub Actions runner permissions (container jobs)

GitHub-hosted `ubuntu-latest` runners often mount the workspace under `__w` owned by UID 1001.
If you run as a non-root user inside a job container, this can cause permission errors.

Recommended pattern:

```yaml
jobs:
  quality:
    runs-on: ubuntu-latest
    container:
      image: ghcr.io/fulmenhq/goneat-tools-runner-musl:latest
      options: --user 1001
    steps:
      - uses: actions/checkout@v4
      - run: prettier --check "**/*.{md,json,yml,yaml}"
```

Fallback (less secure):

```yaml
container:
  image: ghcr.io/fulmenhq/goneat-tools-runner-musl:latest
  options: --user root
```
