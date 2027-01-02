# Changelog

Adheres to Keep a Changelog format. Versions follow semver.

## Unreleased

## 0.5.21 - 2027-01-01

### Changed

- **`goneat` `v0.6.12` → `v0.6.13`** in `goneat-tools-slim-musl`, `goneat-tools-runner-musl`, and `goneat-tools-runner-glibc` (cooling exception in `docs/operations/2027-01-01-cooling-exception.md` until `2027-01-07T17:37:11Z`).
- **`syft` `v1.57.2` → `v1.58.0`** and **`grype` `v0.122.1` → `v0.124.0`** across both full `goneat-tools` runners and all three `sbom-tools` images (both cooled, with per-architecture SHA256 verification).
- **`yq` `v4.54.3` → `v4.55.1`** in `goneat-tools-runner-glibc` and `sbom-tools-runner-glibc` (cooled, SHA256-verified per architecture), clearing its Go `stdlib` and `golang.org/x/net` findings.
- **OS security pins**:
  - Alpine 3.24 (`goneat-tools` musl images): `busybox`, `busybox-binsh`, and `ssl_client` `1.37.0-r32` → `1.37.0-r35`; `musl` and `musl-utils` `1.2.6-r3` → `1.2.6-r5` (cooling exception until `2027-01-06T00:37:25Z`); `sqlite-libs` pinned to `3.54.1-r2` in `goneat-tools-runner-musl` (cooling exception until `2027-01-06T16:22:45Z`).
  - Debian `bookworm-security` (`goneat-tools-runner-glibc` and `sbom-tools-runner-glibc`): `libexpat1` pinned to `2.5.0-1+deb12u6`, and `login` / `passwd` pinned to `1:4.13.1+dfsg1-0+deb12u1` (`CVE-2026-150246`).
- **Residual findings**: rechecked npm-bundled `tar 7.5.22` in `docs/operations/2026-12-03-residual-findings-exception.md` (added `CVE-2026-140118` and `CVE-2026-140119`, recheck `2027-01-15`), and recorded upstream `syft`/`grype`/`trivy` Go-binary findings (`CVE-2026-97044`, `97048`, `97049`, `97050`, `97053`) in `docs/operations/2027-01-01-residual-findings-exception.md` and `.trivyignore` (recheck `2027-01-15`).
- **GitHub Actions workflows**: updated SHA-pinned action references across `.github/workflows/*.yml` to current Node 24 majors (`actions/checkout` v7.0.1, `actions/setup-go` v7.1.0, `actions/upload-artifact` v7.0.2, `actions/download-artifact` v8.0.2, `actions/cache/{restore,save}` v6.1.0, `docker/setup-qemu-action` v4.4.0, `docker/setup-buildx-action` v4.4.1, `docker/login-action` v4.8.0, `docker/build-push-action` v7.4.0, `sigstore/cosign-installer` v4.1.4).
- **Shell script hygiene**: replaced `pipefail` + `grep -q` pipelines with here-strings / process substitution across `scripts/` to satisfy ShellCheck `SC2337`.

## 0.5.20 - 2026-12-11

### Changed

- **`goneat` `v0.6.11` → `v0.6.12`** in `goneat-tools-slim-musl`, `goneat-tools-runner-musl`, and `goneat-tools-runner-glibc` (cooling exception in `docs/operations/2026-12-11-cooling-exception.md` until `2026-12-18T17:46:51Z`).
- **Go `1.26.11` → `1.26.12`** and **Go seed `1.27.4` → `1.27.5`** across all Go builder digests, runner toolchains, `manifests/tools.json`, and Go runner fixtures (`GO-2026-7039`, `GO-2026-7049`, `GO-2026-7051`, `GO-2026-7052`, `GO-2026-7038`; cooling exceptions in `docs/operations/2026-12-11-cooling-exception.md` until `2026-12-15T16:43:40Z` for Go/bookworm and `2026-12-18T10:23:10Z` for Alpine builders).
- **`trivy` `v0.76.2` → `v0.77.0`** in `sbom-tools-slim-musl`, `sbom-tools-runner-musl`, and `sbom-tools-runner-glibc`.
- **Debian `util-linux` `2.38.1-5+deb12u4`** security pins added to `sbom-tools-runner-glibc` and `goneat-tools-runner-glibc` (`CVE-2026-53613`).
- `make release-upload` reads `docs/releases/<tag>.md`, copies it into a private temporary directory, uploads that copy as the `release-notes-<tag>.md` asset, checks the uploaded asset against it and publishes it as the release description. A missing, empty or symlinked notes file stops the upload before anything is uploaded; nothing is written to `dist/release`. `make release-notes` now only checks that the notes file exists, and `FULMEN_TOOLBOX_RELEASE_NOTES_REQUIRED` is gone. A malformed tag is refused before anything runs.

## 0.5.19 - 2026-12-07

### Added

- **`make validate-exceptions`** (`scripts/validate_exceptions.py`) checks every `docs/operations/*-exception.md` record: front matter with `title`, a `date` matching the file name and a non-empty `approved_by` GitHub handle. Each cooling exception needs at least one cooling window (a table row with Published and Until, or `published_at` for a single pin), each exactly 7 days, and a UTC `until` equal to the latest window end; malformed tables and repeated front matter keys fail. A missing or unreadable directory, and symlinked, nested or misnamed records, fail. Residual-findings exceptions need `status` `open` (with a `recheck` date) or `closed` (with a `closed` date). It runs in the validate workflow, which now also runs on `docs/operations` changes, and in `make quality` and `make check-quick`. `make release-tag` and `make release-tag-push` refuse while it fails, or while an open residual-findings record's `recheck` date has passed.
- **`make release-verify-cosign`** (`release-verify.sh cosign`) runs `release-verify-digests`, then verifies the cosign signature on the index and on each platform manifest, and each platform's SPDX attestation, for every name the signed manifests list, against the release workflow identity at the tag.

### Changed

- `validate-apt-pins` checks the pins against the digest-pinned runtime base of each glibc runner (`NODE_IMAGE` for `goneat-tools-runner-glibc`, `DEBIAN_IMAGE` for `sbom-tools-runner-glibc`) instead of floating tags, on `linux/amd64` and `linux/arm64`, and matches each pin exactly against the version table instead of as a substring. It runs `apt-get update` once per base and platform, and runs in the validate workflow.
- Residual findings: npm 12.2.3 is still the newest npm release and still bundles `tar` 7.5.22; the waiver in `docs/operations/2026-12-03-residual-findings-exception.md` stands until the 2026-12-17 recheck. The rescan adds one finding from the same batch, CVE-2026-140229 (HIGH, fixed in tar 8.0.0), to the record and `.trivyignore`. Image tool pins are unchanged from v0.5.18.
- `RELEASE_CHECKLIST.md`: pre-flight items for cooling exceptions, residual-findings rechecks, an unwaived image scan, `make pr-final` and per-branch registry names; a rerun note for GHCR `PROTOCOL_ERROR`; concrete post-release verification (assets, `release-verify-cosign` from a fresh download, published runner tests as uid 1001).

## 0.5.18 - 2026-12-04

### Changed

- **`goneat` `v0.6.10` → `v0.6.11`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks). goneat v0.6.11 is inside the 7-day cooling window. The exception runs until 2026-12-11T21:16:03Z (`docs/operations/2026-12-04-cooling-exception.md`).
- **`shfmt` `v3.13.1` → `v3.15.0`** in the musl slim image and both full runners (Dockerfile ARGs, `manifests/tools.json`, image README). shfmt v3.15.0 is inside the 7-day cooling window. The exception runs until 2026-12-08T14:26:00Z. shfmt 3.15 indents some continuation lines differently from 3.13; shell scripts formatted with one version can be reported by the other.
- `.goneat/assess.yaml`: shfmt runs in check mode (`fix: false`), so assess reports shell formatting differences without rewriting files.

## 0.5.17 - 2026-12-04

### Added

- **Go `1.27.4` toolchain** in both full goneat runners, beside the default Go `1.26.11` at `/opt/go`. The `golang.org/toolchain` module for `go1.27.4` is pre-loaded in the runner module cache (`/opt/gopath/pkg/mod`) with the cached Go checksum database lookups, so a module whose `go.mod` declares `go 1.27.4` (or a `toolchain` line), or `GOTOOLCHAIN=go1.27.4`, switches to it with no download. The image build verifies the module against the Go checksum database and against per-architecture `h1:` hashes (`GO_SEED_H1_AMD64`, `GO_SEED_H1_ARM64`), then checks the switch with no network. `GOTOOLCHAIN` stays unset (`auto`). `/opt/go1.27.4` is a stable path (a symlink to the extracted toolchain) for jobs that run as another user or keep their own module cache: they put `/opt/go1.27.4/bin` first on `PATH` and set `GOTOOLCHAIN=local`. New `scripts/test-runner-go.sh` (`make test-goneat-tools-runner-go`, `make test-goneat-tools-runner-glibc-go`, part of `test-all`) runs both toolchains and golangci-lint offline on `go 1.26.11` and `go 1.27.4` fixtures, as the image user and as `--user 1001:1001` with its own caches.

### Changed

- **golangci-lint `v2.14.0`** in both full runners is built with Go `1.27.4` from a new `GO_LINT_IMAGE` builder (`golang:1.27.4-alpine` / `golang:1.27.4-bookworm`, digest-pinned), so it lints modules targeting either runner toolchain. The other bundled Go tools, including goneat, are still built with `GO_IMAGE` (Go `1.26.11`). `validate-pins` checks the new pins and that `GO_IMAGE` and `GO_LINT_IMAGE` carry the `go` and `go-seed-toolchain` patch versions.
- **`goneat` `v0.6.9` → `v0.6.10`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks). goneat v0.6.10 is inside the 7-day cooling window. The exception runs until 2026-12-10T20:12:23Z (`docs/operations/2026-12-03-cooling-exception.md`).
- **`npm` `12.2.2` → `12.2.3`** in the musl slim image and both full runners, installed after its sha512 integrity matches `NPM_INTEGRITY`.
- **`syft` `v1.57.1` → `v1.57.2`** and **`grype` `v0.121.3` → `v0.122.1`** on both full runners and all three sbom-tools images, with per-architecture SHA256 pins.
- **OS security pins** in the musl goneat images: `libcrypto3` and `libssl3` `3.5.9-r1` → `3.5.10-r0` (OpenSSL 3.5.10 security release). Alpine no longer serves 3.5.9-r1. 3.5.10-r0 is inside the cooling window; the exception runs until 2026-12-08T15:27:55Z.
- **OS security pins** for CVE-2026-140044: `busybox`, `busybox-binsh` and `ssl_client` `1.37.0-r32` in the musl goneat images (Alpine 3.24) and `1.37.0-r15` in the musl sbom-tools images (Alpine 3.21), one `BUSYBOX_VERSION` ARG per image family. Both are inside the cooling window; the exceptions run until 2026-12-08T09:54:04Z and 2026-12-08T09:53:54Z.
- **Debian bookworm-security pins** in both glibc runners: `libpam0g`, `libpam-modules`, `libpam-modules-bin` and `libpam-runtime` `1.5.2-6+deb12u3` (CVE-2025-6020), `libzstd1` `1.5.4+dfsg2-5+deb12u1` (CVE-2026-124851) and `zlib1g` `1:1.2.13.dfsg-1+deb12u1` (CVE-2026-85091). libzstd1 and zlib1g are inside the cooling window; the exceptions run until 2026-12-04T18:23:29Z and 2026-12-06T12:43:01Z. `validate-pins` checks the new apk and apt pins against `manifests/tools.json`.
- **Residual findings.** npm 12.2.3, the newest npm release, bundles `tar` 7.5.22, which carries 19 HIGH findings fixed only in newer tar releases. They are recorded in `docs/operations/2026-12-03-residual-findings-exception.md` and waived in `.trivyignore` until 2026-12-17.
- `cve-scan` workflow: the tag-membership check reads the tag list through process substitution instead of a pipe into `grep -q`.

## 0.5.16 - 2026-11-20

### Changed

- **`goneat` `v0.6.8` → `v0.6.9`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks). goneat v0.6.9 is inside the 7-day cooling window. The exception runs until 2026-11-27T14:34:44Z (`docs/operations/2026-11-20-cooling-exception.md`).
- **`npm` `12.2.1` → `12.2.2`** in the musl slim image and both full runners, installed after its sha512 integrity matches `NPM_INTEGRITY`. npm 12.2.2 bundles undici 6.29.1, so the undici overlay step, the `UNDICI_*` ARGs, the `undici` manifest entry and its `validate-pins` checks are removed.
- **Go `1.26.10` → `1.26.11`** for the Go toolchain in both full runners and the `golang` builder images. Built-image checks assert the Go version.
- **`syft` `v1.56.0` → `v1.57.1`** and **`grype` `v0.121.1` → `v0.121.3`** on both full runners and all three sbom-tools images, and **`trivy` `v0.76.1` → `v0.76.2`** on the sbom-tools images, with per-architecture SHA256 pins. syft and grype use golang.org/x/net v0.62.0, and grype v0.121.3 no longer vendors docker/docker; the `CVE-2026-34040` entry is removed from `.trivyignore`. Built-image checks assert the trivy version.
- **Alpine 3.24 `git` `2.54.0-r0` → `2.54.1-r0`** in `goneat-tools-runner-musl`.
- **OS security pins** in the musl goneat images: `libcrypto3` and `libssl3` `3.5.9-r0` → `3.5.9-r1` (Alpine no longer serves 3.5.9-r0; cooling exception until 2026-11-25T23:31Z), and `zlib` `1.4-r0` (CVE-2026-85091).
- **Alpine 3.21 `jq` `1.7.1-r0` → `1.8.2-r0`** in the musl sbom-tools images. Alpine 3.21 no longer serves 1.7.1-r0; cooling exception until 2026-11-22T23:21Z.
- **`yq` `v4.53.3` → `v4.54.3`** in both glibc runners. The release binary is now verified against pinned per-architecture SHA256 values. The `CVE-2026-39822` and `CVE-2026-56852` entries are removed from `.trivyignore`.
- **`jq` `1.8.1` → `1.8.2`** in `sbom-tools-runner-glibc`. The release binary is now verified against the same pinned per-architecture SHA256 values as `goneat-tools-runner-glibc`.
- **Residual findings closed.** `docs/operations/2026-11-02-residual-findings-exception.md` records that a 2026-11-20 linux/arm64 scan with no `.trivyignore` finds no fixable HIGH/CRITICAL findings in the goneat-tools and sbom-tools images.

## 0.5.15 - 2026-11-10

### Changed

- **`goneat` `v0.6.6` → `v0.6.8`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks). goneat v0.6.8 is inside the 7-day cooling window. The exception runs until 2026-11-17T17:29:02Z (`docs/operations/2026-11-10-goneat-cooling-exception.md`).
- **`sfetch` `v0.4.14` → `v0.4.15`** in the musl slim image and both full goneat runners (Dockerfile ARGs and `manifests/tools.json`). sfetch v0.4.15 was published at 2026-10-24T19:11:33Z (module proxy time), outside the cooling window.
- **`npm` `12.0.1` → `12.2.1`** in the musl slim image and both full runners. npm 12.2.1 bundles the brace-expansion release that fixes CVE-2026-14257. The `.trivyignore` entry for it is removed. The npm tarball is installed only after its sha512 integrity matches the committed `NPM_INTEGRITY` value.
- **Alpine 3.24 `curl` `8.22.0-r0` → `8.23.0-r0`** in `goneat-tools-runner-musl` (Dockerfile ARG, `manifests/tools.json`, runner smoke check, and image README). Alpine 3.24 no longer serves 8.22.0-r0 on amd64 or arm64 (#35).
- **`uv` `0.9.28` → `0.13.4`** in both full goneat runners (Dockerfile ARGs and `manifests/tools.json`). uv 0.13.4 carries the bundled CA store fix for GHSA-hq85-5cpj-mr62 and was published 2026-10-20T15:11:02Z, outside the cooling window. uv is installed with `pip --require-hashes` against the committed sha256 of the uv 0.13.4 Linux amd64 and arm64 wheels. The repository's smoke tests only run `uv --version`. CI jobs that use the runner's `uv` (for example `uv venv`, `uv pip` or `uv lock`) get the uv 0.10 to 0.13 behavior changes: venv clearing, index and hash handling, archive validation, and the default Python version.
- **undici overlay in npm's bundled tree.** npm 12.2.1 bundles undici 6.29.0, which carries CVE-2026-109383, CVE-2026-109869 and CVE-2026-87018. The slim image and both full runners unpack the registry tarball for undici 6.29.1 (published 2026-10-15T14:19:28Z) over npm's copy after checking its pinned sha512 integrity. The `undici` entry in `manifests/tools.json` records the removal condition: remove the overlay when the npm pin moves to a release that bundles undici 6.29.1 or newer. npm 12.2.2 (published 2026-11-04T23:02:59Z) bundles undici 6.29.1 but is inside the 7-day cooling window until 2026-11-11T23:02:59Z. `validate-pins` checks the new ARGs.
- **`syft` `v1.54.1` → `v1.56.0`** and **`grype` `v0.120.1` → `v0.121.1`** on both full goneat runners and all three sbom-tools images (both published 2026-11-02). Both are built with go1.27.3 and use go-jose v4.1.6, which clears their Go standard-library and go-jose findings. The release tarballs are now verified against pinned per-architecture SHA256 values, the same check trivy already had. grype still vendors docker/docker v28.5.2 (CVE-2026-41567 and CVE-2026-42306 have no fixed version; CVE-2026-34040 stays waived in `.trivyignore`). See `docs/operations/2026-11-02-residual-findings-exception.md`.
- **OS security pins.** `musl` and `musl-utils` `1.2.6-r3` (CVE-2026-107891) in the musl slim image and musl runner, and `apt` and `libapt-pkg6.0` `2.6.2` (CVE-2026-109518, DSA-6607-1) in both glibc runners. The pinned base images ship the vulnerable builds, so the explicit pins pull the patched packages. Both fixes were published more than 7 days ago. Manifest entries, `validate-pins`, and the apk/apt availability checks cover them.
- **Base image digests** for the sbom-tools images move to `alpine:3.21@sha256:ee16d92f96db08d9d2d07da48555a27f3a69d8f0759021dbc601195ed0d2b5bd` (Docker Hub push 2026-10-23T05:24:18Z) and `debian:bookworm-slim@sha256:7ff6ba31527b9e336162fa061746c366c4b2032f4d2cff2078bea43f78efe3f8` (the `bookworm-20261020-slim` build, push 2026-10-21T01:36:39Z). Both were pushed more than 7 days before adoption. The newer `bookworm-20261027-slim` build was pushed 2026-10-28 and is not adopted. Alpine 3.21 reached end of life on 2026-11-01 and receives no further security updates.
- **Residual findings.** `docs/operations/2026-11-02-residual-findings-exception.md` records the HIGH/CRITICAL findings that remain in the upstream syft, grype, trivy and glibc yq binaries and in Alpine zlib, why the newest releases still carry them, and a 2026-11-16 recheck date. It is not a cooling exception; it was approved by @3leapsdave on 2026-11-10.
- **`gpg` and `gpg-agent` `2.2.40-1.1+deb12u2`** are pinned in `goneat-tools-runner-glibc`, with manifest entries, `validate-pins` checks, and smoke coverage (#37).
- Manifest CI runs `make validate-licenses` in a dedicated `validate-licenses` job, in parallel with schema/pin checks and the PR image build. Successful results are cached by input hash (`manifests/tools.json`, image sources, the checker script, Makefile) plus cache schema version `v1`. A cache miss, restore error, or invalid sentinel always runs the full check (#36).

## 0.5.14 - 2026-10-22

### Changed

- **`sfetch` `v0.4.13` → `v0.4.14`** in the musl slim image and both full goneat runners (Dockerfile ARGs and `manifests/tools.json`).
- **`shellsentry` `v0.1.5` → `v0.1.7`** in both full goneat runners and both sbom-tools runners (Dockerfile ARGs and `manifests/tools.json`). The repository tool catalog installs the same tag. goneat stays at `v0.6.6`. sfetch v0.4.14 and shellsentry v0.1.7 are inside the 7-day cooling window. The exception runs until 2026-10-29T12:23:37Z (`docs/operations/2026-10-22-sfetch-shellsentry-cooling-exception.md`).

## 0.5.13 - 2026-10-21

### Changed

- **Go `1.26.9` → `1.26.10`.** The musl slim image rebuilds its Go-built tools with Go 1.26.10. Both full goneat runners ship the Go 1.26.10 toolchain at `/opt/go` (`GO_VERSION`, tarball SHA256, and the coupled `GO_IMAGE`). This includes the Go 1.26.10 standard-library fix for CVE-2026-111943 (`crypto/x509`). The slim image does not ship `/opt/go` or golangci-lint.
- **`goneat` `v0.6.5` → `v0.6.6`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks).
- **Node base digests** move to `node:22.23.4-alpine` and `node:22.23.4-bookworm-slim`. The images stay on the Node 22 line. The npm 12.0.1 override stays.
- **`golangci-lint` `v2.12.2` → `v2.14.0`** on both full runners. Built in-runner against Go 1.26.10.
- **sbom-tools `shellsentry`** is rebuilt with the same Go 1.26.10 builder images. `shellsentry` stays at `v0.1.5`.
- **`trivy` `v0.75.0` → `v0.76.1`** on the sbom-tools images. The Linux archives are SHA256-checked in the Dockerfiles. The cooling exception runs until 2026-10-28T11:18:34Z (`docs/operations/2026-10-21-trivy-v0761-cooling-exception.md`). syft stays at `v1.54.1` and grype stays at `v0.120.1`.

## 0.5.12 - 2026-10-20

### Changed

- **`biome` `2.3.11` → `2.5.15`** in the musl slim image and both full runners (Dockerfile ARGs, `manifests/tools.json`, image README, and built-image version checks). goneat stays at `v0.6.5`. Biome 2.5 can reformat TypeScript, JavaScript, and JSON relative to 2.3. A `biome.json` `$schema` for an older release is reported as a mismatch, and `linter.rules.recommended` is reported as deprecated in favor of `preset`.
- **Alpine `curl` `8.14.1-r2` → `8.14.1-r3`** in `sbom-tools-runner-musl` (Dockerfile ARG and `manifests/tools.json`). Alpine 3.21 publishes `-r3` on x86_64 and aarch64 and no longer serves `-r2`. The curl version is unchanged. `validate-apk-pins` checks every apk pin on linux/amd64 and linux/arm64, and the validate workflow runs that check.

## 0.5.11 - 2026-10-17

### Changed

- **`goneat` `v0.6.4` → `v0.6.5`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version checks). goneat v0.6.5 fixes false "incomplete Rust license inventory" failures in `goneat dependencies --licenses`.
- **Alpine `yq-go` `4.53.3-r1` → `4.53.3-r2`** in the musl slim image (Dockerfile ARG, `manifests/tools.json`, image README, runner checks). Alpine rebuilt the package and no longer serves `-r1`; the yq version is unchanged.
- **Release stays a draft until signed.** A `draft-release` job creates the GitHub release as a draft before any manifest job uploads release assets; manifest jobs upload into it and hand digests and per-platform SBOMs to the cosign job as workflow artifacts. `make release-upload` checks manifests before and after upload, verifies against the committed release keys, and publishes with `docs/releases/<tag>.md` as the notes. A failed check leaves the release a draft.

## 0.5.10 - 2026-10-14

### Changed

- **`goneat` `v0.6.3` → `v0.6.4`** and **`sfetch` `v0.4.9` → `v0.4.13`** in the musl slim image and both full runners (Dockerfile ARGs, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version greps).
- **`syft` `v1.54.0` → `v1.54.1`** and **`grype` `v0.120.0` → `v0.120.1`** on goneat runners and sbom-tools. The grype `docker/docker` waiver in `.trivyignore` is re-dated; v0.120.1 still vendors v28.5.2.
- **Release verification** reads the release keys committed in `keys/expected-fingerprints.txt`, `docs/security/release-signing-keys.asc` and `docs/security/release-minisign.pub` from the release tag, requires the tag to be signed by the pinned signing subkey, and never trusts keys in `dist/release`. `FULMEN_TOOLBOX_PGP_FINGERPRINT` is removed; `FULMEN_TOOLBOX_RELEASE_PIN_REF` and `FULMEN_TOOLBOX_RELEASE_TRUST=env` are explicit overrides.
- **`make release-sign`** signs checksum manifests only. It checks the operator keys against the pin before touching any signature, signs into a staging directory, verifies there, and then promotes. Local cosign signing and the partial-run toggles are removed.
- **Image signing** covers the multi-arch index and every platform manifest under every published name; each platform manifest is attested with its own SBOM. The release publishes `DIGESTS-<image>` and `sbom-<image>-<version>-<os>-<arch>.json`; the single per-image SBOM is no longer published.

### Added

- `scripts/image-digests.sh`, `scripts/cosign-release.sh`, `scripts/verify-release-pgp.sh`, `make release-verify-pin`, `make test-release-verify`, and the `Release trust` workflow (pin check plus release-tag and release-verify tests).

## 0.5.9 - 2026-10-12

### Changed

- **`goneat` `v0.6.2` → `v0.6.3`** in the musl slim image and both full runners (`ARG GONEAT_VERSION`, Makefile bootstrap minimum, `manifests/tools.json`, image README, and built-image version greps).

### Notes

- Go stays at 1.26.9. goneat v0.6.3 changes no tool pins, so syft, grype and other scanner pins are unchanged.
- goneat v0.6.3 compiles embedded schemas on first use, and reports gosec and govulncheck as not applicable in projects without a Go module. The runners do not ship gosec or govulncheck.
- Consumers pinned to `:v0.5.8` should retag after GA; `:latest` / `:v0` move on GA.

## 0.5.8 - 2026-10-10

### Changed

- **`goneat` `v0.6.1` → `v0.6.2`** in the musl slim image and both full runners (`ARG GONEAT_VERSION`, Makefile bootstrap minimum, and `manifests/tools.json`).
- **Go toolchain `1.26.6` → `1.26.9`** on slim and both full goneat-tools runners (`GO_VERSION` + tarball checksums + the coupled `GO_IMAGE` builder digest, kept in sync). Builder digests are pinned to `golang:1.26.9-alpine` / `golang:1.26.9-bookworm`.
- **Scanners lockstep with goneat v0.6.2 `.goneat/tools.yaml`:** `syft` `v1.50.0` → `v1.54.0` and `grype` `v0.116.1` → `v0.120.0` on goneat runners and sbom-tools. `trivy` `v0.72.0` → `v0.75.0` on sbom-tools (cooling: `min_age_days` 7; v0.75.0 published 2026-10-01).
- musl `libssl3`/`libcrypto3` remain **`3.5.9-r0`** (already on main via #23; Alpine 3.24 still serves that revision). Other apk/apt pins are unchanged.
- Dropped trivy-only `.trivyignore` waivers cleared by trivy v0.75.0 (`CVE-2026-50151`, `GHSA-hrxh-6v49-42gf`) and Go-stdlib waivers whose fix line is older than syft/grype/trivy's current toolchains. Residual waivers remain for yq, golangci-lint, grype's vendored `docker/docker`, and the npm brace-expansion pin.

### Notes

- Image contents change for goneat-tools (slim + both runners) and sbom-tools (slim + both runners). Consumers pinned to `:v0.5.7` should retag after GA; `:latest` / `:v0` move on GA. The release workflow republishes the full seven-image matrix on both architectures.
- amd64/arm64 medium runners (`ubuntu-latest-x64-m` / `ubuntu-latest-arm64-m`) already landed on main via #23; this cut does not change `runs-on` lines.
- Rust 1.94.1, cargo-deny 0.20.2, cargo-audit 0.22.2, and other non-listed tool pins stay unchanged.

## 0.5.7 - 2026-09-28

### Changed

- **`goneat` `v0.6.0` → `v0.6.1`** in the musl slim image and both full runners. The Go install now stamps the binary version so `goneat version` reports the pinned release rather than `dev`. Rust format checks now invoke cargo fmt, clippy execution errors fail the lint assessment, and assessment/hooks no longer hide category errors; linked worktree handling and bundled Go dependency security fixes are included.
- **`cargo-deny` `0.19.0` → `0.20.2` and `cargo-audit` `0.22.0` → `0.22.2`** in both runners. Cargo-deny uses upstream checksums; cargo-audit archives are SHA256-verified against pinned release asset digests on supported platforms. The existing musl arm64 cargo-audit limitation remains (upstream has no aarch64 musl binary).
- **musl `curl` `8.21.0-r0` → `8.22.0-r0` and `yq-go` `4.53.3-r0` → `4.53.3-r1`** after Alpine 3.24 package revisions rotated out; manifest and Dockerfile pins remain synchronized.
- Added Rust format/clippy/error-path smoke tests for both runners and exact goneat/scanner version assertions. Aligned the local Makefile bootstrap minimum with goneat v0.6.1.

### Notes

- Image contents change for the three goneat-tools variants. Consumers pinned to `:v0.5.6` can retag after GA; `:latest` / `:v0` move on GA. The release workflow republishes the full seven-image matrix on both architectures.
- Previously untested Rust formatting or suppressed category execution failures can now fail CI. Scanner execution errors in the security category are still logged rather than fail-closed; this release does not claim otherwise. Other tool, OS and base-image pins stay unchanged except for the forced Alpine package revisions above.

## 0.5.6 - 2026-09-02

### Changed

- **`goneat` `v0.5.16` -> `v0.6.0`** on `goneat-tools-slim-musl` and both full runners (`ARG GONEAT_VERSION` + `manifests/tools.json`).
- **musl `jq` `1.8.1-r0` -> `1.8.2-r0`** after Alpine 3.24 rotated the prior package revision out of its repositories. All other tool, OS, and base-image pins are unchanged.
- Applied goneat v0.6.0's whitespace-only Markdown table formatting to existing documentation.

### Notes

- Image contents change this cut. Consumers pinned to `:v0.5.4` should retag to pick up goneat v0.6.0. Floating `:latest` / `:v0` move on GA.
- v0.5.5 was not released. Its workflow failed before manifest publication, and this release supersedes it.

## 0.5.5 - Not released (2026-09-01)

This release candidate was not published. Its workflow failed before manifest publication and was superseded by v0.5.6.

## [0.5.4] - 2026-09-01

### Changed

- **Go toolchain `1.26.5` → `1.26.6`** on slim and both full goneat-tools runners (`GO_VERSION` + tarball checksums + the coupled `GO_IMAGE` builder digest, kept in sync). Builder digests are pinned to the patch-specific `golang:1.26.6-alpine` / `golang:1.26.6-bookworm` tags (verified `go1.26.6`); the floating `golang:1.26-*` tags have moved to 1.26.7. Clears the Go-stdlib HIGH advisory cluster embedded in every in-runner-built binary and the shipped `/opt/go`.
- **Node base digests refreshed** (`node:22-alpine`, `node:22-bookworm-slim`) to digests shipping node 22.23.2 (was 22.23.1; clears 3 HIGH). Base npm is 10.9.8, still below the pinned npm 12.0.1 override — override stays.
- **`jq` `1.8.1` → `1.8.2`** on `goneat-tools-runner-glibc` (upstream binary), now **checksum-verified per-arch in the build** (`JQ_SHA256_AMD64`/`JQ_SHA256_ARM64` + `sha256sum -c`); SHA256s recorded in `manifests/tools.json`. The shared glibc jq row was split so `sbom-tools-runner-glibc` stays at 1.8.1.

### Notes

- Image **contents** change this cut. Consumers pinned to `:v0.5.3` should retag to pick up the Go 1.26.6 stdlib fixes. Floating `:latest` / `:v0` move on GA.
- **musl jq held at `1.8.1-r0`**: Alpine 3.24 does not carry jq 1.8.2 yet (`validate-apk-pins` green against upstream); bump when it lands.
- **musl `libssl3`/`libcrypto3` pinned to `3.5.8-r0`**: the pinned node:22-alpine digest bundles 3.5.7-r0 and `apk add` does not upgrade satisfied dependencies; explicit apk pins pull the patched build from the Alpine 3.24 repos, clearing `CVE-2026-63073` (CRITICAL) + 7 HIGH per lib.
- **Residuals (not clean)**: prebuilt syft/grype/yq binaries retain Go stdlib HIGHs (upstream-built with older Go); goneat embedded module advisories (go-git/x/crypto/x/mod) ride the next goneat pin; Debian bookworm OS criticals on the glibc runner are no-fix upstream (base migration deferred); musl jq held at 1.8.1-r0.
- goneat **unchanged at `v0.5.16`**; Rust, ruff, biome, uv, pytest, and scanners unchanged.

## [0.5.3] - 2026-08-31

### Changed

- **`prettier` `3.8.0` → `3.9.6`** on slim and both full goneat-tools runners (`ARG PRETTIER_VERSION` + `manifests/tools.json`). Aligns the image with goneat v0.5.16 foundation recommended version. Markdown/JSON format output may differ from 3.8.0.
- **`actionlint` `v1.7.10` → `v1.7.12`** on slim and both full runners.
- **`shfmt` `v3.12.0` → `v3.13.1`** on slim and both full runners.
- **`golangci-lint` `v2.12.1` → `v2.12.2`** on both full runners (not slim). Still built in-runner against the pinned Go toolchain (1.26.5). Not a jump to 2.13.x.
- **`scripts/validate-pins.sh`** now checks `ARG GOLANGCI_LINT_VERSION` against `tools.json` on both goneat-tools Dockerfiles.

### Notes

- Image **contents** change this cut. Consumers pinned to `:v0.5.2` must retag to pick up the new formatter/linter pins.
- OS APK/APT pins, goneat (`v0.5.16`), Rust, ruff, biome, uv, cargo-deny, and scanners are **unchanged**.

## [0.5.2] - 2026-08-19

### Changed

- **Rust toolchain `1.92.0` → `1.94.1`** on `goneat-tools-runner-{glibc,musl}` (`ARG RUST_VERSION` + rustc/cargo/rustfmt/clippy in `manifests/tools.json`). rustup still installs this as the default toolchain; the image does **not** set `RUSTUP_TOOLCHAIN`, so a consumer `rust-toolchain.toml` continues to win. Slim images remain Rust-free. Existing 7 rustup targets and rustfmt/clippy components are unchanged. 1.94.1 is the floor needed for crates whose transitive `rust-version` is 1.94.1 (notably AWS SDK / smithy 1.3+); this is not a jump to current stable.
- **`goneat` `v0.5.15` → `v0.5.16`** on slim and both full runners. v0.5.16 is a dogfood pin of goneat's own CI onto toolbox `v0.5.1`; formatter fail-closed behavior is unchanged from v0.5.15.
- **`pytest` `9.0.2` → `9.1.1`** on both full runners (pip pin + `tools.json`).

### Notes

- Image **contents** change this cut (unlike v0.5.1, which was release-pipeline hygiene only). Consumers pinned to `:v0.5.1` must retag to pick up the new toolchain.
- OS APK/APT pins are **unchanged**.
- rustfmt and clippy are not covered by the Rust language stability promise; `goneat format --check` / clippy-deny-warnings on older repos may differ from 1.92.0 output.

## [0.5.1] - 2026-07-31

### Fixed

- **Release manifest matrix concurrency** — `max-parallel: 2` on the `manifest` job in `.github/workflows/release.yml`. Full 7-way concurrent alias/manifest publish hit GHCR write throttling (HTTP 429 on blob upload / manifest PUT) on both `v0.5.0-rc.1` and `v0.5.0`; re-running a single failed cell alone always passed. Caps concurrent GHCR writes while keeping release wall-clock reasonable.
- **`docker buildx imagetools create` retry/backoff** — up to 5 attempts with exponential sleep (15s → 30s → 60s → 120s) plus full jitter, **only** when the failure looks like GHCR throttle (429 / `toomanyrequests`) or transient 5xx. Auth, 403, missing digests, and other permanent errors fail immediately (no backoff burn). Pairs with `max-parallel` rather than replacing it.

### Notes

- Image contents are unchanged from v0.5.0. This is a release-pipeline hygiene cut so the next content release does not re-hit the same throttle.

## [0.5.0] - 2026-07-30

### Added

- **`zip` CLI** in `goneat-tools-runner-{glibc,musl}` (alongside the existing `unzip`). Closes a packaging gap where release tooling building a Windows `.zip` failed with `zip: command not found` (the image shipped `python3` but no `zip`). Reported from a downstream consumer (`forge-microtool-gimlet`) validating against `goneat-tools-runner-glibc:v0.4.2`.
- **`scripts/validate-apt-pins.sh` + `make validate-apt-pins`** — the apt analog of `validate-apk-pins`. Verifies that apt security pins in `manifests/tools.json` are available in the Debian repos (incl. bookworm-security) and warns when a newer candidate exists. Wired into `make quality`. Establishes a deterministic OS-security-pin model on the glibc runners (previously apt packages were installed unpinned).
- **`ruff` in `goneat-tools-runner-{glibc,musl}`** (pinned to `0.15.22`, goneat's recommended foundation version). `goneat format` / `goneat assess` auto-detect Python sources and dispatch to `ruff`; the runners previously shipped python3/uv/maturin/pytest but not the formatter goneat actually invokes, so any repository that added `.py` files failed in hosted CI. Reported by a downstream consumer running against `goneat-tools-runner-glibc`.
- **Python lint/format e2e coverage** — `make test-goneat-tools-runner-python` (and its `-glibc` twin) via `scripts/test-runner-python.sh`, backed by `tests/fixtures/python/{good,bad}`. Asserts that `goneat format --check` passes on a ruff-clean fixture and fails on an unformatted one **for format drift rather than for a missing executable** — the distinction that separates a working ruff from an absent one. `tests/fixtures/python/bad/` is listed in a new `.goneatignore` so the repository's own formatting runs cannot quietly fix the fixture.
- **`GO_VERSION` pin validation** — `scripts/validate-pins.sh` now checks the Go toolchain version in both goneat runner Dockerfiles against `manifests/tools.json`. This pin was previously unchecked, and the manifest had silently drifted to `1.26.2` while the Dockerfiles carried `1.26.4`.

### Changed

- **`libgnutls30` security-pinned to `3.7.9-2+deb12u7`** on both glibc runners (`goneat-tools-runner-glibc`, `sbom-tools-runner-glibc`), closing CRITICAL `CVE-2026-33845` / `CVE-2026-42010` and HIGH `CVE-2026-33846` / `CVE-2026-3833` / `CVE-2026-42009`. The bookworm-slim base lags the security repo (ships `deb12u6`); a base-digest refresh alone cannot close this — the explicit apt pin forces the patched build. Pin presence is enforced by `validate-pins`, availability by `validate-apt-pins`.
- **Go toolchain `1.26.2 → 1.26.5`** (`GO_VERSION` + checksums + the coupled `GO_IMAGE` builder digest, kept in sync) on both goneat runners. Rebuilds the in-house Go tools (goneat, golangci-lint, shfmt, yamlfmt, checkmake, actionlint, shellsentry) and ships the patched `/opt/go` toolchain, clearing the Go-stdlib CVE class embedded in those binaries.
- **`goneat v0.5.9 → v0.5.15`** — picks up patched `go-git` (v5.19.0), `go-billy` (v5.9.0), and OpenTelemetry (v1.43.0) dependencies, clearing `CVE-2026-44973`, `CVE-2026-45022`, `CVE-2026-29181`, `CVE-2026-39883`. (v0.5.13/v0.5.14 were drop-ins over v0.5.12 — YAML check/apply fidelity + markdown-lint additions; CVE-relevant deps unchanged.)
- **Behavior change — `goneat format` now fails closed on a missing formatter.** As of goneat v0.5.15, standalone `goneat format` preflights the external formatters it would dispatch to and exits non-zero if one is unavailable, instead of completing with silently incomplete coverage. `goneat assess` still reports such files as skipped, and `--ignore-missing-tools` opts out. This is why `ruff` ships in the same release: without it, a repository containing `.py` files would go from _quietly unformatted_ to a _hard CI failure_ on upgrade. Consumers who relied on the previous silent-skip for a formatter that is not installed in their own pipeline should expect a new failure and either install the tool or pass `--ignore-missing-tools`.
- **Bundled scanner/tool bumps** to clear vendored-dependency CVEs (grpc, docker/cli, containerd, go-git, OpenTelemetry, and their stdlib): `syft v1.41.1 → v1.50.0`, `grype v0.107.1 → v0.116.1`, `trivy v0.69.3 → v0.72.0` (sbom-tools), `yq v4.49.2 → v4.53.3` (glibc fetched binary). Updated in lockstep across the Dockerfiles and `manifests/tools.json`. syft and grype were initially held one release back for soak time; they were subsequently adopted because `v1.50.0`/`v0.116.1` carry `google.golang.org/grpc v1.82.1`, which closes `GHSA-hrxh-6v49-42gf`.
- **`sfetch v0.4.5 → v0.4.9` and `shellsentry v0.1.4 → v0.1.5`** — both pick up `golang.org/x/crypto v0.54.0`, clearing nine HIGH advisories (`CVE-2026-39828`/`-39829`/`-39830`/`-39831`/`-39832`/`-39835`/`-42508`/`-46595`/`-46597`). The two binaries carried the same CVE set from different `x/crypto` versions, so both had to move before any of the nine cleared.
- **`npm` pinned to `12.0.1`** on both goneat runners, overriding the npm bundled in the node base image. The base's npm 10.9.x bundles a dependency tree carrying CRITICAL `CVE-2026-59873` (`tar`) plus HIGH `CVE-2026-59874`, `CVE-2026-48815` (`sigstore`) and `CVE-2026-13149` (`brace-expansion`); those packages live under `/usr/local/lib/node_modules/npm/node_modules/` and are unreachable except by updating npm itself. Covered by `validate-pins` and `manifests/tools.json`. This pin must be re-verified on every node base digest bump and dropped once the base catches up — see `RELEASE_CHECKLIST.md`.
- **musl `yq-go` `4.49.2-r6 → 4.53.3-r0`**, converging the musl runner with the glibc binary pin (`v4.53.3`). The previous release noted that no newer build existed in the alpine repos; one has since landed.
- **Alpine runner base moved `3.23 → 3.24`** (`node:22-alpine` upstream rebase, now Alpine 3.24.1), which rotated the packaged versions of several pinned apk packages: `bash 5.3.3-r1 → 5.3.9-r1`, `curl 8.19.0-r0 → 8.21.0-r0`, `git 2.52.0-r0 → 2.54.0-r0`, `minisign 0.12-r1 → 0.12-r2`. Caught deterministically by `make validate-apk-pins`. (sbom-tools stays on `alpine:3.21`; its pins are unaffected.)
- **Final-stage base image digests refreshed** so the runtime bases rebuild on patched OS package sets: `node:22-alpine`, `node:22-bookworm-slim` (goneat musl/glibc), `debian:bookworm-slim` (sbom glibc + valkey), and the `golang:1.26-{alpine,bookworm}` builders. Lockstep across `manifests/tools.json` and the Dockerfiles. The two glibc images had drifted onto _different_ `debian:bookworm-slim` digests and are now converged. (`alpine:3.21` was already current.)

### Notes

- **`CGO_ENABLED=1` runner preset documented.** The `-runner-{glibc,musl}` images preset `CGO_ENABLED=1` (intentional — the runner is CGO-capable). This overrides Go's per-target default of `0`, so a plain `go build` for a non-native `GOOS`/`GOARCH` fails (`gcc: error: unrecognized command-line option '-m64'`), and a Makefile `CGO_ENABLED ?= 0` is silently overridden by the image env. Consumers building static or cross-compiled binaries should set `CGO_ENABLED=0` explicitly (use `:=`/`override`, not `?=`). See `docs/user-guide/container-usage-patterns.md` and `docs/images/goneat-tools.md`. Whether to drop the preset entirely is tracked in #14 for a future minor.
- **CVE posture:** this release sweeps every _actionable_ HIGH/CRITICAL on the published images (OS security pin + toolchain + bundled-tool bumps). Two residual categories remain, neither a regression: (1) the _no-fix_ class already excluded by the cve-scan gate (`ignore-unfixed: true`) — dominated by `linux-libc-dev` (kernel-header package; not applicable in-container) plus Debian won't-fix entries (`zlib1g` CVE-2023-45853, `libsqlite3`) and unfixed-upstream `python3.11`/`perl`; and (2) a small set of findings that are fixed in a dependency but for which **no upstream release of the prebuilt tool ships the fix yet** — currently one `grype` vendored dependency (`docker/docker`, unchanged through the newest `v0.116.1`) and `picomatch` inside the node base's bundled npm. We ship the latest reviewed upstream version of each; these are tracked with time-boxed, rationale-bearing entries in `.trivyignore` (review by 2026-10-28) and will be dropped as upstream rebuilds land. The eight `yq` Go-stdlib entries carried previously have been **dropped** — `yq v4.53.3` is built with go1.26.4, past the fix line.
- First tagged release to carry the post-v0.4.2 CI/curation fixes (#6 trivy-action pin, #7 RELEASE_CHECKLIST hardening, #11 valkey curation parity, #12 cve-scan hardening).

## [0.4.2] - 2026-05-18

### Changed

- **`.github/workflows/release.yml`** — split the previous single `release` job into three jobs (`build` → `manifest` → `cosign`). Per-arch builds now run on **native runners** (`ubuntu-latest-m` for amd64, `ubuntu-latest-arm64-s` for arm64) and push by digest only; a new `manifest` aggregator job composes the multi-arch manifest at every canonical and alias tag via `docker buildx imagetools create`. Removes QEMU emulation from the release path entirely. Motivated by v0.4.1's `goneat-tools-runner-musl` arm64 build failing with exit-132 (SIGILL) during qemu-user aarch64 emulation — Azure VM physical-host placement lottery that re-runs could not reliably escape.
- **`images/goneat-tools/Dockerfile`** — `CURL_VERSION` 8.17.0-r1 → 8.19.0-r0, `YQ_VERSION` 4.49.2-r5 → 4.49.2-r6. Forced by alpine 3.23 (`node:22-alpine` base) package-repo rotation between v0.4.1 (2026-05-05) and now; the older pins are no longer available upstream. Caught and fixed deterministically thanks to the rc.1 dry-run of the workflow change.
- **`manifests/tools.json`** — corresponding canonical `curl` and `yq-go` version entries bumped to match.

### Added

- **Pre-release tag guard** in the release workflow's tag-computation step: when `$VERSION` contains a `-` (e.g. `v0.4.2-rc.1`), publish only the exact `:v$VERSION` tag and skip `:latest` / `:v<major>`; mark the GitHub release as prerelease and non-latest. Removes a long-standing foot-gun where any pre-release tag would have moved consumer-visible floating tags.

### Removed

- **v0.4.1 GitHub Release page** — deleted to avoid showing a partial release (the `goneat-tools-runner-musl:v0.4.1` image was never published due to the SIGILL). The `v0.4.1` git tag remains in history for traceability. Consumers should resolve to `:v0.4.2` (or `:v0` / `:latest`) for the full image set.

### Notes

- Image content for the 5 successfully-published v0.4.1 image variants is functionally identical to v0.4.2 modulo the two apk pin bumps in `goneat-tools-runner-musl`. Consumers tracking `:v0` see no functional delta beyond those package revisions.
- The `:v0` and `:latest` floating tags for `goneat-tools-runner-musl` were stuck on the v0.4.0 digest since v0.4.1's partial-release; v0.4.2 unblocks them.
- arm64 release wall-clock dropped from ≈1h+ (per-image QEMU emulation) to ≈12 min native at the largest image (`goneat-tools-runner-glibc`). Per-arch jobs run in parallel; net release wall-clock substantially reduced.

## [0.4.1] - 2026-05-05

### Added

- **`include_prereleases` workflow_dispatch input** on `cve-scan.yml`: when set true, widens tag regex to also include `vX.Y.Z-*` (RC, beta) for one-shot manual scans. Cron behavior unchanged (prereleases still excluded).
- **AGENTS.md "Post-Mutation Tree Check" section**: mandatory `git status` after running mutating make targets (`pr-final`, `fmt-sh`) so agent runs don't silently leave drift behind.

### Changed

- **`.github/workflows/cve-scan.yml`** tracker rendering now reports both per-cell sum and unique-CVE count: `**Total findings:** N (M unique CVE IDs)`. Per-image visibility unchanged; the unique count answers the "how many root issues" question without mental dedup. (Per namelens v0.4.0 PR review.)
- **Makefile**: `.PHONY:` block rewritten from a single backslash-continuation directive to multiple grouped directives so `checkmake`'s `phonydeclared` rule parses correctly. Sixteen previously-missing target names added in the audit.
- **`.goneat/assess.yaml`**: re-enabled `make.checkmake` with `max_body_length=120` and `min_phony_targets=[all, clean]` (`test` dropped because this repo uses `test-all`). Disabled in v0.4.0 because of the `phonydeclared` parser issue; the Makefile rewrite resolves it.
- **`images/goneat-tools{-glibc,}/Dockerfile`**: comment block above `ARG GO_IMAGE` documenting the `GO_IMAGE` ↔ `GO_VERSION` coupling so future Go-toolchain bumps don't desync builder Go vs runtime Go.
- **Markdown italic style** in `RELEASE_NOTES.md` / `docs/releases/v0.4.0.md` / `docs/images/goneat-tools.md` normalized to triplet baseline (`_foo_` not `*foo*`). Cosmetic only.

### Notes

No image-content changes. Consumers tracking `:v0` see no functional delta vs v0.4.0; this is repo hygiene.

## [0.4.0] - 2026-05-04

### Added

- **golangci-lint v2.12.1** bundled in `goneat-tools-runner-{musl,glibc}`. Built in-runner against the pinned Go (1.26.2) so consumer configs targeting that Go version no longer hit "language version too low". License: GPL-3.0-only (runner is copyleft-by-design). NOT included in slim variants.
- **Scheduled trivy CVE-scan workflow** (`.github/workflows/cve-scan.yml`). Twice-weekly (Mon/Thu 06:00 UTC) scan of all 6 published image variants × 3 tags (`:latest` + 2 most recent pinned semver) = 18 cells. Aggregates findings into a single rolling tracker issue labeled `cve-watch`. `workflow_dispatch` supports severity override + dry-run for synthetic tests.
- **YAML config triplet**: `.yamlfmt`, `.yamllint`, `.goneat/assess.yaml` aligned with the goneat appnote on yaml-format-lint-alignment. Sets `pad_line_comments: 2` explicitly to avoid yamlfmt-vs-yamllint oscillation.
- **`make pr-final`**: strict local gate that runs `goneat format` then `goneat assess --check --categories format,lint,security --fail-on medium`.
- `.trivyignore` placeholder for CVE allowlist with rationale + review-by date format.

### Changed

- Repo-wide cosmetic format normalization to the new yaml triplet baseline (markdown table padding, JSON array expansion). No semantic content changes; suitable for `.git-blame-ignore-revs` if desired.

### Migration

⚠ Consumers using `golangci/golangci-lint-action@v7` (or any separate `go install`/install-script step) inside the runner: **drop the separate install step** to use the bundled binary. The bundled binary is the only one built against the runner's pinned Go. See `docs/releases/v0.4.0.md` for migration guidance.

## [0.3.5] - 2026-05-02

### Changed

- **Go pin** 1.26.1 → 1.26.2 (clears CVE-2026-33810 high; unblocks downstream consumers whose `golangci-lint` configs target `go 1.26.2`).
- **Builder image digests** refreshed for `golang:1.26-bookworm` and `golang:1.26-alpine` (now resolve to Go 1.26.2).
- **yq-go (apk)** 4.49.2-r4 → 4.49.2-r5 (Alpine package revision; r4 no longer available upstream).

## [0.3.4] - 2026-03-25

### Changed

- **goneat** v0.5.8 → v0.5.9 (bug fixes)
- **Go pin** 1.26 → 1.26.1 (eliminate dependency vulnerability noise)
- **bootstrap-tools.sh**: Refactored to arg-based interface with env var overrides

## [0.3.3] - 2026-03-18

### Changed

- **Tool updates (6 packages)**:
  - `goneat` v0.5.2 → v0.5.8
  - `sfetch` v0.4.1 → v0.4.5
  - `shellsentry` v0.1.1 → v0.1.4
  - `trivy` v0.69.0 → v0.69.3 (v0.69.0 ARM64 release asset unavailable upstream)
  - `yq-go` (apk) 4.49.2-r2 → 4.49.2-r4 (Alpine package revision)
  - Go builder 1.25 → 1.26.1 (required for shellsentry v0.1.4)
- **AGENTS.md**: Tightened agentic attribution standard; added Default Role and Identity rows, required `noreply@3leaps.net` in `Co-Authored-By`, updated example to Claude Sonnet 4.6.

## [0.3.2] - 2026-02-04

### Changed

- **Tool updates (13 packages)**:
  - `sfetch` v0.4.0 → v0.4.1 (bug fix: 403 errors on certain GitHub asset downloads)
  - `goneat` v0.4.4 → v0.5.2
  - `prettier` 3.7.4 → 3.8.0 (Angular v21.1 support)
  - `biome` 2.3.8 → 2.3.11
  - `yamlfmt` v0.20.0 → v0.21.0 (stdin reading fixes)
  - `actionlint` v1.7.9 → v1.7.10 (ubuntu-slim runner support)
  - `checkmake` 0.2.2 → v0.3.2 (repo moved to checkmake/checkmake)
  - `syft` v1.39.0 → v1.41.1 (CycloneDX bug fixes)
  - `grype` v0.104.3 → v0.107.1 (DB schema v6 improvements)
  - `trivy` v0.68.1 → v0.69.0
  - `cargo-nextest` 0.9.120 → 0.9.122 (pager support)
  - `uv` 0.9.24 → 0.9.28 (OpenSSL 3.5.5 security fixes)
  - `yq-go` (apk) 4.49.2-r1 → 4.49.2-r2

### Fixed

- Updated checkmake import path after upstream repo migration from `mrtazz/checkmake` to `checkmake/checkmake`.

## [0.3.1] - 2026-01-12

### Added

- **Polyglot runner toolchains**: goneat-tools runners now include full build toolchains:
  - Rust 1.92.0 via rustup with 7 cross-compilation targets (linux gnu/musl, darwin, windows-gnu)
  - Cargo tools: cargo-deny, cargo-audit, cargo-zigbuild, cargo-nextest, cbindgen
  - Go 1.25.5 with CGO support
  - Zig 0.15.2 for cross-compilation
  - Python 3 + uv, maturin, pytest
  - Node/TypeScript: napi-rs CLI for native addon builds
  - SBOM tools: syft + grype included in runners
- **Subsystems framework**: New `subsystems/` taxonomy element for multi-container coordinated deployments:
  - `subsystems/echo-proxy-fixture`: Evaluation-scale nginx + echo backend stack
  - `subsystems/authentik-idp`: Enterprise IdP (Authentik) with blueprints, presets, OIDC
  - `schemas/subsystem-manifest.schema.json`: JSON Schema for MANIFEST.yaml validation
  - `make validate-subsystems`: CI validation for subsystem manifests and compose files
  - `docs/standards/subsystem-standard.md`: Normative specification
- **Build infrastructure**:
  - `docker-bake.hcl`: Parallel multi-image builds with shared cache
  - `make prove*` targets: Fast local validation (native arch parallel builds)
  - Local cache support: `make prove CACHE=1` for faster rebuilds
- **Developer tooling**:
  - `make bootstrap`: Uses sfetch -> goneat trust chain to install foundation tools
  - `.goneat/tools.yaml`: Scoped tool definitions for reproducible local environments
  - `docs/user-guide/preflight.md`: Prerequisites documentation
- **shellsentry**: Added to goneat/sbom runner images for static shell script risk assessment.

### Changed

- Replaced manual prereqs checking with goneat doctor tools for consistent cross-platform tool management.
- Container runtime tools (docker, colima) are now advisory-only in bootstrap; users install manually.
- Bumped `goneat` to v0.4.4.
- Bumped `sfetch` to v0.4.0.
- Bumped `syft` to v1.39.0, `grype` to v0.104.3 in sbom images.

### Known Limitations

- **arm64 musl runners**: `cargo-audit` and `cargo-nextest` skip on arm64 musl (upstream glibc-only binaries). Use `-runner-glibc` for full toolchain on arm64.

## [0.3.0] - 2026-01-05

### Added

- **Canonical tag taxonomy (ADR-0006)**: Image names now include libc dimension (`-runner-musl`, `-slim-musl`, `-runner-glibc`). Short-name aliases remain for compatibility.
- **Application image class**: New `manifests/apps.json` schema and `schemas/app-manifest.schema.json` for server/service images (distinct from tool images).
- **valkey-server-glibc**: First application image — Valkey (Redis-compatible) key-value store as vendor-image repack.
- **server_minimal_apt profile**: Minimal baseline for production server images (`ca-certificates`, `tzdata`).
- **Image taxonomy standard**: `docs/standards/image-taxonomy.md` as normative reference for naming conventions.

### Changed

- Renamed tool images to canonical form: `goneat-tools-runner` → `goneat-tools-runner-musl`, etc.
- Release and build workflows updated to publish canonical tags with alias mappings.
- Marked `scripts/release.sh` as legacy (v0.2.x era); CI workflow is the canonical release path.

### Fixed

- Tool manifest schema now enforces valid image ID patterns (`^[a-z0-9][a-z0-9-]*$`).

## [0.2.4] - 2026-01-03

- Bumped `goneat` to v0.4.2.
- Bumped `sfetch` to v0.3.2.

## Older Releases

For earlier history, see GitHub Releases: https://github.com/fulmenhq/fulmen-toolbox/releases

[Unreleased]: https://github.com/fulmenhq/fulmen-toolbox/compare/v0.4.2...HEAD
[0.4.2]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.4.2
[0.4.1]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.4.1
[0.4.0]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.4.0
[0.3.5]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.5
[0.3.4]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.4
[0.3.3]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.3
[0.3.2]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.2
[0.3.1]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.1
[0.3.0]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.3.0
[0.2.4]: https://github.com/fulmenhq/fulmen-toolbox/releases/tag/v0.2.4
