# Release Notes

## v0.5.21 (2027-01-01)

**goneat v0.6.13, Syft v1.58.0, Grype v0.124.0, OS security pins, GitHub Actions Node 24 refresh**

Updates `goneat` to v0.6.13, `syft` to v1.58.0 (cooled), and `grype` to v0.124.0 (cooled) across the `goneat-tools` and `sbom-tools` families, refreshes Alpine 3.24 (`busybox` `1.37.0-r35`, `musl` `1.2.6-r5`, `sqlite-libs` `3.54.1-r2`) and Debian `bookworm-security` (`libexpat1` `2.5.0-1+deb12u6`) security pins, and advances all SHA-pinned GitHub Actions workflow actions to Node 24 majors. Cooling exceptions for `goneat` v0.6.13, `sqlite-libs` `3.54.1-r2`, and `musl` `1.2.6-r5` are recorded in `docs/operations/2027-01-01-cooling-exception.md`, the last ending `2027-01-07T17:37:11Z`.

### Changes

| Area                     | Change                                                                                                        |
| ------------------------ | ------------------------------------------------------------------------------------------------------------- |
| slim + both full runners | `goneat` `v0.6.12` → `v0.6.13`                                                                                |
| runners + sbom-tools     | `syft` `v1.57.2` → `v1.58.0`, `grype` `v0.122.1` → `v0.124.0`                                                 |
| both glibc runners       | `yq` `v4.54.3` → `v4.55.1`; Debian `libexpat1` `2.5.0-1+deb12u6`, `login`/`passwd` `1:4.13.1+dfsg1-0+deb12u1` |
| musl goneat images       | `busybox*` `1.37.0-r35`, `musl*` `1.2.6-r5`; runner `sqlite-libs` `3.54.1-r2`                                 |
| workflows                | SHA-pinned GitHub Actions updated to Node 24 majors                                                           |

### Upgrade notes

Consumers pinned to `:v0.5.20` can move to `:v0.5.21` after GA. Full detail: `docs/releases/v0.5.21.md`.

## v0.5.20 (2026-12-11)

**goneat v0.6.12, Go 1.26.12 / 1.27.5, Trivy v0.77.0, Debian util-linux fix**

Updates `goneat` to v0.6.12, Go to 1.26.12 (with pre-loaded 1.27.5 seed toolchain and `golangci-lint` built on 1.27.5), `trivy` to v0.77.0 (cooled), and security-pins Debian bookworm `util-linux` packages to `2.38.1-5+deb12u4` (`CVE-2026-53613`) across both glibc runners. `syft` (v1.57.2), `grype` (v0.122.1), and `shfmt` (v3.15.0) remain at their latest cooled versions. Cooling exceptions for `goneat` v0.6.12 and Go 1.26.12 / 1.27.5 are recorded in `docs/operations/2026-12-11-cooling-exception.md`, the last ending `2026-12-18T17:46:51Z`.

### Changes

| Area                     | Change                                                    |
| ------------------------ | --------------------------------------------------------- |
| slim + both full runners | `goneat` `v0.6.11` → `v0.6.12`                            |
| all Go builders/runners  | Go `1.26.11` → `1.26.12`, seed Go `1.27.4` → `1.27.5`     |
| sbom-tools images        | `trivy` `v0.76.2` → `v0.77.0`                             |
| both glibc runners       | Debian `util-linux` `2.38.1-5+deb12u4` (`CVE-2026-53613`) |
| release tooling          | `make release-upload` uploads and verifies release notes  |

### Upgrade notes

Consumers pinned to `:v0.5.19` can move to `:v0.5.20` after GA. Full detail: `docs/releases/v0.5.20.md`.

## v0.5.19 (2026-12-07)

**Release tooling: exception record checks, cosign release verification**

Image tool pins are unchanged from v0.5.18; the images are rebuilt from the same pins. `make validate-exceptions` checks the exception records in `docs/operations` (front matter, a non-empty `approved_by`, dates, cooling windows and residual-findings status); it runs in the validate workflow and `make quality`, and `make release-tag` and `make release-tag-push` refuse while it fails or while an open residual-findings recheck date has passed. `make release-verify-cosign` verifies the cosign signatures and SPDX attestations of every published name against the release workflow identity at the tag. `validate-apt-pins` checks the glibc runner pins against their digest-pinned bases on amd64 and arm64. npm 12.2.3 is still the newest npm release and still bundles `tar` 7.5.22; the rescan adds one finding from the same batch, CVE-2026-140229 (HIGH, fixed in tar 8.0.0), to the residual-findings record and `.trivyignore`. The waiver runs until the 2026-12-17 recheck.

### Changes

| Area            | Change                                                   |
| --------------- | -------------------------------------------------------- |
| release tooling | `make validate-exceptions`, gating release tag and push  |
| release tooling | `make release-verify-cosign`                             |
| validate        | APT pins checked on amd64 and arm64 against pinned bases |
| images          | no tool pin changes                                      |

### Upgrade notes

Consumers pinned to `:v0.5.18` can retag to `:v0.5.19` after GA; tool versions are unchanged. Full detail: `docs/releases/v0.5.19.md`.

## v0.5.18 (2026-12-04)

**goneat v0.6.11, shfmt v3.15.0**

The musl slim image and both full goneat runners ship goneat v0.6.11 and shfmt v3.15.0. goneat v0.6.11 recommends shfmt 3.15.0, so formatting checks in the images match local tooling on that version. shfmt 3.15 indents some continuation lines differently from 3.13.1; scripts formatted with one version can be reported by the other. Both pins are inside the 7-day cooling window; the exceptions are in `docs/operations/2026-12-04-cooling-exception.md`, the last ending 2026-12-11T21:16:03Z. The npm-bundled `tar` residual findings from v0.5.17 are unchanged: npm 12.2.3 is still the newest npm release, and the waiver runs until the 2026-12-17 recheck.

### Changes

| Area                     | Change                         |
| ------------------------ | ------------------------------ |
| slim + both full runners | `goneat` `v0.6.10` → `v0.6.11` |
| slim + both full runners | `shfmt` `v3.13.1` → `v3.15.0`  |
| repository assess        | shfmt in check mode            |

### Upgrade notes

Consumers pinned to `:v0.5.17` should retag to `:v0.5.18` after GA. Repositories that format shell scripts with shfmt 3.13 locally may see formatting reports from the images; format with shfmt 3.15.0 or use forms both versions agree on. Full detail: `docs/releases/v0.5.18.md`.

## v0.5.17 (2026-12-04)

**Go 1.27.4 toolchain, goneat v0.6.10, npm 12.2.3, syft v1.57.2, grype v0.122.1, OS security pins**

Both full goneat runners now carry two Go toolchains. Go 1.26.11 at `/opt/go` stays the default `go`. Go 1.27.4 is pre-loaded in the module cache and verified at build time, so a module declaring `go 1.27.4`, or `GOTOOLCHAIN=go1.27.4`, switches to it with no network. Jobs that run as another user or keep their own module cache use the stable path `/opt/go1.27.4` instead. golangci-lint v2.14.0 is built with Go 1.27.4 and lints modules targeting either version; the other bundled Go tools are still built with Go 1.26.11. The musl slim image and both full runners ship goneat v0.6.10 and npm 12.2.3. syft moves to v1.57.2 and grype to v0.122.1. The musl goneat images pin OpenSSL 3.5.10-r0; Alpine no longer serves 3.5.9-r1. The musl images pin busybox (CVE-2026-140044), and both glibc runners pin patched Debian libpam, libzstd1 and zlib1g. goneat v0.6.10, OpenSSL 3.5.10-r0, busybox, libzstd1 and zlib1g are inside the 7-day cooling window; the exceptions are in `docs/operations/2026-12-03-cooling-exception.md`, the last ending 2026-12-10T20:12:23Z. npm 12.2.3, the newest npm release, bundles tar 7.5.22 with 19 HIGH findings that no npm release fixes yet; they are recorded in `docs/operations/2026-12-03-residual-findings-exception.md` and waived in `.trivyignore` until 2026-12-17.

### Changes

| Area                     | Change                                                        |
| ------------------------ | ------------------------------------------------------------- |
| both full runners        | Go `1.27.4` pre-loaded beside default Go `1.26.11`            |
| both full runners        | golangci-lint `v2.14.0` built with Go `1.27.4`                |
| slim + both full runners | `goneat` `v0.6.9` → `v0.6.10`                                 |
| slim + both full runners | `npm` `12.2.2` → `12.2.3`                                     |
| runners + sbom-tools     | `syft` `v1.57.1` → `v1.57.2`, `grype` `v0.121.3` → `v0.122.1` |
| musl slim + musl runner  | `libcrypto3`, `libssl3` `3.5.9-r1` → `3.5.10-r0`              |
| all musl images          | `busybox`, `busybox-binsh`, `ssl_client` security pins        |
| both glibc runners       | `libpam*`, `libzstd1`, `zlib1g` bookworm-security pins        |

### Upgrade notes

Consumers pinned to `:v0.5.16` should retag to `:v0.5.17` after GA. Modules that need Go 1.27 should declare `go 1.27.4`. Jobs that run as a non-root CI user (for example `--user 1001:1001`) or set their own `GOMODCACHE` put `/opt/go1.27.4/bin` first on `PATH` and set `GOTOOLCHAIN=local`. A newer patch line, such as `go 1.27.5`, is not pre-loaded; the go command downloads it at run time when the network allows. Full detail: `docs/releases/v0.5.17.md`.

## v0.5.16 (2026-11-20)

**goneat v0.6.9, Go 1.26.11, npm 12.2.2, syft v1.57.1, grype v0.121.3, trivy v0.76.2**

The musl slim image and both full goneat runners ship goneat v0.6.9 and npm 12.2.2. npm 12.2.2 bundles undici 6.29.1, so the undici overlay is removed. goneat v0.6.9 is inside the 7-day cooling window. The exception runs until 2026-11-27T14:34:44Z. Go moves to 1.26.11, and syft v1.57.1, grype v0.121.3 and trivy v0.76.2 clear their remaining findings; grype no longer vendors docker/docker. The musl goneat images pin OpenSSL 3.5.9-r1 (cooling exception until 2026-11-25T23:31Z) and zlib 1.4-r0 (CVE-2026-85091). The musl sbom-tools images pin Alpine 3.21 jq 1.8.2-r0 (cooling exception until 2026-11-22T23:21Z). Alpine replaced the earlier OpenSSL and jq builds, which are no longer served. The glibc images ship yq v4.54.3, now SHA256-verified per architecture. `.trivyignore` has no entries, and `docs/operations/2026-11-02-residual-findings-exception.md` is closed: a linux/arm64 scan with no ignore file finds no fixable HIGH/CRITICAL findings. `goneat-tools-runner-musl` pins Alpine `git` 2.54.1-r0.

### Changes

| Area                         | Change                                                 |
| ---------------------------- | ------------------------------------------------------ |
| slim + both full runners     | `goneat` `v0.6.8` → `v0.6.9`                           |
| slim + both full runners     | `npm` `12.2.1` → `12.2.2`; undici overlay removed      |
| both full runners + builders | Go `1.26.10` → `1.26.11`                               |
| runners + sbom-tools         | `syft` `v1.57.1`, `grype` `v0.121.3`                   |
| sbom-tools                   | `trivy` `v0.76.1` → `v0.76.2`                          |
| musl slim + musl runner      | `libcrypto3`, `libssl3` `3.5.9-r1`; `zlib` `1.4-r0`    |
| musl sbom-tools              | Alpine 3.21 `jq` `1.7.1-r0` → `1.8.2-r0`               |
| both glibc runners           | `yq` `v4.53.3` → `v4.54.3`, SHA256-verified            |
| sbom-tools glibc runner      | `jq` `1.8.1` → `1.8.2`, SHA256-verified                |
| goneat-tools-runner-musl     | Alpine `git` `2.54.0-r0` → `2.54.1-r0`                 |
| `.trivyignore`               | CVE-2026-34040, CVE-2026-39822, CVE-2026-56852 removed |

### Upgrade notes

Consumers pinned to `:v0.5.15` should retag to `:v0.5.16` after GA. Full detail: `docs/releases/v0.5.16.md`.

## v0.5.15 (2026-11-10)

**goneat v0.6.8, sfetch v0.4.15, npm 12.2.1, uv 0.13.4, undici 6.29.1 overlay**

The musl slim image and both full goneat runners ship goneat v0.6.8, sfetch v0.4.15, and npm 12.2.1. npm 12.2.1 fixes CVE-2026-14257 (brace-expansion), and its `.trivyignore` entry is removed. goneat v0.6.8 is inside the 7-day cooling window. The exception runs until 2026-11-17T17:29:02Z. The full runners ship uv 0.13.4 (GHSA-hq85-5cpj-mr62), and all three goneat images overlay undici 6.29.1 over the copy bundled in npm. syft v1.56.0 and grype v0.121.1 are built with go1.27.3 and go-jose v4.1.6, which clears their standard-library and go-jose findings, and their tarballs are now SHA256-pinned. `musl` 1.2.6-r3 and `apt` 2.6.2 are pinned to clear CVE-2026-107891 and CVE-2026-109518. The remaining findings in syft, grype, trivy, the glibc yq binary and Alpine zlib are recorded in `docs/operations/2026-11-02-residual-findings-exception.md` (approved 2026-11-10). The sbom-tools images move to Alpine 3.21 and Debian bookworm-slim base digests pushed more than 7 days ago. Alpine 3.21 reached end of life on 2026-11-01. `goneat-tools-runner-musl` pins Alpine 3.24 `curl` 8.23.0-r0, and `goneat-tools-runner-glibc` pins `gpg` and `gpg-agent` 2.2.40-1.1+deb12u2. License checks run in a cached parallel CI job.

### Changes

| Area                      | Change                                              |
| ------------------------- | --------------------------------------------------- |
| slim + both full runners  | `goneat` `v0.6.6` → `v0.6.8`                        |
| slim + both full runners  | `sfetch` `v0.4.14` → `v0.4.15`                      |
| slim + both full runners  | `npm` `12.0.1` → `12.2.1` (CVE-2026-14257)          |
| slim + both full runners  | undici `6.29.0` → `6.29.1` overlay in npm's tree    |
| both full runners         | `uv` `0.9.28` → `0.13.4`                            |
| runners + sbom-tools      | `syft` `v1.56.0`, `grype` `v0.121.1`, SHA256-pinned |
| musl slim + musl runner   | `musl`, `musl-utils` pinned at `1.2.6-r3`           |
| both glibc runners        | `apt`, `libapt-pkg6.0` pinned at `2.6.2`            |
| sbom-tools                | Alpine 3.21 and Debian bookworm-slim digests        |
| goneat-tools-runner-musl  | Alpine `curl` `8.22.0-r0` → `8.23.0-r0`             |
| goneat-tools-runner-glibc | `gpg`, `gpg-agent` pinned at `2.2.40-1.1+deb12u2`   |
| CI                        | `validate-licenses` job, parallel and cached        |

### Upgrade notes

Consumers pinned to `:v0.5.14` should retag to `:v0.5.15` after GA. Full detail: `docs/releases/v0.5.15.md`.

## v0.5.14 (2026-10-22)

**sfetch v0.4.14, shellsentry v0.1.7**

The musl slim image and both full goneat runners ship sfetch v0.4.14. Both full goneat runners and both sbom-tools runners ship shellsentry v0.1.7. goneat stays at v0.6.6. Both tags are inside the 7-day cooling window. The exception runs until 2026-10-29T12:23:37Z. Go 1.26.10, Node 22.23.4, golangci-lint 2.14.0, trivy v0.76.1, syft v1.54.1, and grype v0.120.1 are unchanged.

### Changes

| Area                                       | Change                            |
| ------------------------------------------ | --------------------------------- |
| slim + both full runners                   | `sfetch` `v0.4.13` → `v0.4.14`    |
| both full runners + both sbom-tools images | `shellsentry` `v0.1.5` → `v0.1.7` |
| goneat                                     | Unchanged at **v0.6.6**           |

### Upgrade notes

Consumers pinned to `:v0.5.13` should retag to `:v0.5.14` after GA. Full detail: `docs/releases/v0.5.14.md`.

## v0.5.13 (2026-10-21)

**Go 1.26.10, goneat v0.6.6, Node 22.23.4**

The musl slim image rebuilds its Go-built tools with Go 1.26.10 and ships goneat v0.6.6 and Node 22.23.4. Both full goneat runners ship the Go 1.26.10 toolchain and golangci-lint 2.14.0. Go 1.26.10 includes the standard-library fix for CVE-2026-111943 (`crypto/x509`). The sbom-tools images ship trivy v0.76.1 and rebuild shellsentry v0.1.5 with Go 1.26.10. syft v1.54.1 and grype v0.120.1 are unchanged.

### Changes

| Area                     | Change                                                                               |
| ------------------------ | ------------------------------------------------------------------------------------ |
| slim                     | Go-built tools rebuilt with Go 1.26.10                                               |
| both full runners        | Go toolchain `1.26.9` → `1.26.10` (`/opt/go`, tarball checksums, coupled `GO_IMAGE`) |
| slim + both full runners | `goneat` `v0.6.5` → `v0.6.6`                                                         |
| slim + both full runners | Node bases pin `22.23.4`                                                             |
| both full runners        | `golangci-lint` `v2.12.2` → `v2.14.0`, built against Go 1.26.10                      |
| sbom-tools               | `shellsentry` `v0.1.5` rebuilt with Go 1.26.10                                       |
| sbom-tools               | `trivy` `v0.75.0` → `v0.76.1`                                                        |

### Upgrade notes

Consumers pinned to `:v0.5.12` should retag to `:v0.5.13` after GA. Building or installing goneat from this image requires Go 1.26.10 or later. Full detail: `docs/releases/v0.5.13.md`.

## v0.5.12 (2026-10-20)

**biome 2.5.15**

The musl slim image and both full goneat runners ship biome 2.5.15. goneat stays at v0.6.5. syft v1.54.1, grype v0.120.1, trivy v0.75.0, and Go 1.26.9 are unchanged. `sbom-tools-runner-musl` moves Alpine curl to `8.14.1-r3` on x86_64 and aarch64. The other sbom-tools images and valkey-server are rebuilt with unchanged contents.

### Changes

| Area                                         | Change                                                       |
| -------------------------------------------- | ------------------------------------------------------------ |
| `goneat-tools-slim-musl` + both full runners | `biome` `2.3.11` → `2.5.15`                                  |
| `sbom-tools-runner-musl`                     | Alpine `curl` `8.14.1-r2` → `8.14.1-r3` (both architectures) |
| goneat                                       | Unchanged at **v0.6.5**                                      |

### Upgrade notes

Consumers pinned to `:v0.5.11` should retag to `:v0.5.12` after GA. Biome 2.5 can reformat TypeScript, JavaScript, and JSON relative to 2.3; re-run format on trees that biome checks, and point `biome.json` `$schema` at 2.5.15. `linter.rules.recommended` is reported as deprecated in favor of `preset`. Full detail: `docs/releases/v0.5.12.md`.

## v0.5.11 (2026-10-17)

**goneat v0.6.5, release stays a draft until signed**

The musl slim image and both full goneat runners ship goneat v0.6.5. syft v1.54.1, grype v0.120.1 and trivy v0.75.0 are unchanged. Go stays at 1.26.9; sbom-tools and valkey-server are rebuilt with unchanged contents. The GitHub release stays a draft until its signatures are uploaded and verified.

### Changes

| Area                                         | Change                                                                                                |
| -------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `goneat-tools-slim-musl` + both full runners | `goneat` `v0.6.4` → `v0.6.5` (Rust license inventory matches cargo-deny)                              |
| Release workflow                             | Release created as a draft; `make release-upload` publishes only after the signatures verify in place |

### Upgrade notes

Consumers pinned to `:v0.5.10` should retag to `:v0.5.11` after GA. Verify with the release workflow identity at the tag. Full detail: `docs/releases/v0.5.11.md`.

## v0.5.10 (2026-10-14)

**goneat v0.6.4, pinned release keys, every image platform signed**

The musl slim image and both full goneat runners ship goneat v0.6.4 and sfetch v0.4.13. The goneat runners and the sbom-tools images ship syft v1.54.1 and grype v0.120.1. Go stays at 1.26.9; valkey-server is rebuilt with unchanged contents. Release keys are committed in the repository, and each image's multi-arch index and every platform manifest is signed under every published name.

### Changes

| Area                                         | Change                                                                                                                 |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `goneat-tools-slim-musl` + both full runners | `goneat` `v0.6.3` → `v0.6.4`; `sfetch` `v0.4.9` → `v0.4.13`                                                            |
| goneat runners + sbom-tools                  | `syft` `v1.54.0` → `v1.54.1`; `grype` `v0.120.0` → `v0.120.1`                                                          |
| Release verification                         | Keys committed in `keys/` and `docs/security/`; verification reads them from the signed release tag                    |
| Image signing                                | Index and every platform manifest signed under every name; per-platform SBOM attestations; `DIGESTS-<image>` published |

### Upgrade notes

Consumers pinned to `:v0.5.9` should retag to `:v0.5.10` after GA. Verify with the release workflow identity at the tag. Full detail: `docs/releases/v0.5.10.md`.

## v0.5.9 (2026-10-12)

**goneat v0.6.3**

The musl slim image and both full runners ship goneat v0.6.3. Go stays at 1.26.9, and the other tool pins are unchanged.

### Changes

| Area                                         | Change                       |
| -------------------------------------------- | ---------------------------- |
| `goneat-tools-slim-musl` + both full runners | `goneat` `v0.6.2` → `v0.6.3` |

### Upgrade notes

Consumers pinned to `:v0.5.8` should retag to `:v0.5.9` after GA. The release workflow builds and publishes all seven image variants on amd64 and arm64 and advances `:latest` / `:v0` aliases. Full detail: `docs/releases/v0.5.9.md`.

## v0.5.8 (2026-10-10)

**goneat v0.6.2, Go 1.26.9, and scanner lockstep**

The musl slim image and both full runners ship goneat v0.6.2 and Go 1.26.9. syft and grype move with goneat v0.6.2's `.goneat/tools.yaml` pins; trivy on sbom-tools moves to v0.75.0 after the 7-day cooling window. musl libssl3/libcrypto3 stay at 3.5.9-r0. Medium amd64/arm64 runners already landed on main via #23.

### Changes

| Area                                         | Change                                                                              |
| -------------------------------------------- | ----------------------------------------------------------------------------------- |
| `goneat-tools-slim-musl` + both full runners | `goneat` `v0.6.1` → `v0.6.2`                                                        |
| slim + both full runners                     | Go toolchain `1.26.6` → `1.26.9` (version + tarball checksums + coupled `GO_IMAGE`) |
| goneat runners + sbom-tools                  | `syft` `v1.50.0` → `v1.54.0`; `grype` `v0.116.1` → `v0.120.0`                       |
| sbom-tools                                   | `trivy` `v0.72.0` → `v0.75.0`                                                       |
| musl slim + runner                           | `libssl3`/`libcrypto3` remain `3.5.9-r0` (confirmed still current in Alpine 3.24)   |
| CI runners                                   | amd64/arm64 medium labels already on main via #23; no `runs-on` change in this cut  |

### Upgrade notes

Consumers pinned to `:v0.5.7` should retag to `:v0.5.8` after GA. The release workflow builds and publishes all seven image variants on amd64 and arm64, including unchanged valkey content, and advances `:latest` / `:v0` aliases. Full detail: `docs/releases/v0.5.8.md`.

## v0.5.7 (2026-09-28)

**goneat v0.6.1 and Rust runner scanner refresh**

The musl slim image and both full runners ship goneat v0.6.1. The full runners also ship cargo-deny 0.20.2 and cargo-audit 0.22.2. Alpine 3.24 rotated the musl curl and yq-go package revisions. Rust 1.94.1, Go 1.26.6 and other tool, OS and base-image pins are unchanged.

### Changes

| Area                                         | Change                                                                                            |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `goneat-tools-slim-musl` + both full runners | `goneat` `v0.6.0` → `v0.6.1`                                                                      |
| Both full runners                            | `cargo-deny` `0.19.0` → `0.20.2`; `cargo-audit` `0.22.0` → `0.22.2`                               |
| musl slim + runner / musl runner             | `yq-go` `4.53.3-r0` → `4.53.3-r1` / `curl` `8.21.0-r0` → `8.22.0-r0` (Alpine repository rotation) |
| Local validation                             | Exact version checks and Rust format/clippy/error-path fixture smoke tests                        |

### Upgrade notes

`goneat format` and `goneat assess` now check Rust formatting with cargo fmt. Clippy failures (including Cargo errors) fail lint assessment; invalid assessment config, unknown categories and category errors in hooks no longer pass silently. Repositories may need to fix newly exposed formatting, lint or configuration failures. Lint and security categories also run when some optional tools are unavailable, reporting skipped coverage instead of omitting categories. **Security scanner execution errors are still logged rather than failing the security category.** Goneat also fixes linked worktree state and refreshes vulnerable Go dependencies.

Cargo-audit still has no upstream aarch64-musl binary. Use the glibc arm64 runner when cargo-audit must execute; the musl arm64 smoke test explicitly treats it as unavailable. Cargo-deny is available on both architectures in both runners. Full scanner archive/architecture and checksum details are in `docs/releases/v0.5.7.md`.

Consumers pinned to `:v0.5.6` should retag to `:v0.5.7` after GA. The release workflow builds and publishes all seven image variants on amd64 and arm64, including unchanged sbom-tools and valkey content, and advances `:latest` / `:v0` aliases. Full detail: `docs/releases/v0.5.7.md`.

## v0.5.6 (2026-09-02)

**goneat v0.6.0 runner pin**

Image contents change. Rebuilds the goneat-tools images with goneat v0.6.0 and the newly available musl jq 1.8.2 package. All other tool, OS, and base-image pins remain unchanged from v0.5.4.

### Changes

| Area                                         | Change                             |
| -------------------------------------------- | ---------------------------------- |
| `goneat-tools-slim-musl` + both full runners | **`goneat` `v0.5.16` -> `v0.6.0`** |
| musl slim + runner                           | **`jq` `1.8.1-r0` -> `1.8.2-r0`**  |
| Other pins                                   | Unchanged from v0.5.4.             |

Existing Markdown tables also receive whitespace-only formatting from goneat v0.6.0.

### Updated Images

goneat-tools slim + both full runners rebuild. sbom-tools and valkey images are unchanged in content (retag only if the release matrix republishes them). Floating tags `:latest` / `:v0` move on GA.

### Upgrade notes

Consumers pinned to `:v0.5.4` should retag to `:v0.5.6` to pick up goneat v0.6.0 and musl jq 1.8.2. The image layout and bundled command paths are unchanged.

### Non-goals (this cut)

All other tool, OS-package, and base-image updates.

v0.5.5 was not released. Its workflow failed before manifest publication, and this release supersedes it.

Full detail: `docs/releases/v0.5.6.md`.

## v0.5.5 - Not released (2026-09-01)

This release candidate was not published. Its workflow failed before manifest publication and was superseded by v0.5.6.

## v0.5.4 (2026-09-01)

**Go 1.26.6 runner rebuild + security pin refresh**

Image contents change. Rebuilds the goneat-tools images with Go 1.26.6 — clearing the Go-stdlib HIGH advisory cluster carried by every in-runner-built binary and the shipped `/opt/go` — plus refreshed node base digests (node 22.23.2) and the checksum-verified jq 1.8.2 binary on the glibc runner. goneat stays at v0.5.16.

### Changes

| Area                        | Change                                                                                                                                                                                                                                  |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Go toolchain                | **`1.26.5` → `1.26.6`** (version + tarball checksums + coupled `GO_IMAGE`) on slim + both full runners                                                                                                                                  |
| Builder digests             | Pinned to patch-specific `golang:1.26.6-alpine` / `golang:1.26.6-bookworm` (floating `1.26-*` tags already at 1.26.7)                                                                                                                   |
| Node bases                  | Digest refresh on both images → node **22.23.2** (base npm 10.9.8 < pinned 12.0.1 → npm override stays)                                                                                                                                 |
| `goneat-tools-runner-glibc` | **`jq` `1.8.1` → `1.8.2`** upstream binary, **checksum-verified per-arch in the build**                                                                                                                                                 |
| musl `jq`                   | **Held at `1.8.1-r0`** — Alpine 3.24 has no 1.8.2 package yet                                                                                                                                                                           |
| goneat                      | Unchanged at **v0.5.16**.                                                                                                                                                                                                               |
| musl `libssl3`/`libcrypto3` | **Pinned to `3.5.8-r0`** — the pinned node:22-alpine digest bundles 3.5.7-r0 and `apk add` does not upgrade satisfied dependencies, so explicit apk pins pull the patched build, clearing `CVE-2026-63073` (CRITICAL) + 7 HIGH per lib. |

### Updated Images

goneat-tools slim + both full runners rebuild. sbom-tools and valkey images are unchanged in content (retag only if the release matrix republishes them). Floating tags `:latest` / `:v0` move on GA.

### Known residuals (not clean)

- Prebuilt `syft`/`grype`/`yq` binaries retain Go stdlib HIGHs (upstream ships them built with older Go).
- Embedded module advisories in `goneat` (go-git, x/crypto, x/mod) — owned by the goneat dependency-refresh task, re-embedded on the next goneat pin bump.
- Debian bookworm OS criticals on the glibc runner (`curl`, `libc6`, `perl`, `libssh2-1`, `openssh-client`) — no-fix upstream in bookworm; base migration deferred to its own cut.
- musl jq held at `1.8.1-r0` until Alpine 3.24 publishes 1.8.2.

### Upgrade notes

Consumers pinned to `:v0.5.3` should retag to `:v0.5.4` for the Go 1.26.6 toolchain and stdlib fixes. No interface change — same binaries and paths, patched builds. Downstream consumers (including goneat's CI) retag their runner references to `:v0.5.4` after GA.

### Non-goals (this cut)

Debian trixie migration, Alpine rebase beyond 3.24, sbom-tools rebuild, syft/grype/yq bumps, golangci-lint 2.13, biome 2.5.x, ruff 0.16, cargo-deny 0.20, goneat newer than v0.5.16.

Full detail: `docs/releases/v0.5.4.md`.

## v0.5.3 (2026-08-31)

**Runner content pins — Prettier 3.9.6 + goneat-aligned linter patches**

Image contents change. Rebuilds the goneat-tools images so hosted CI ships Prettier 3.9.6 (goneat v0.5.16 recommended) instead of 3.8.0, and folds three matching patch alignments into the same rebuild.

### Changes

| Area                     | Change                                               |
| ------------------------ | ---------------------------------------------------- |
| slim + both full runners | **`prettier` `3.8.0` → `3.9.6`**                     |
| slim + both full runners | **`actionlint` `v1.7.10` → `v1.7.12`**               |
| slim + both full runners | **`shfmt` `v3.12.0` → `v3.13.1`**                    |
| both full runners        | **`golangci-lint` `v2.12.1` → `v2.12.2`** (not slim) |
| OS APK/APT pins          | Unchanged.                                           |
| goneat                   | Unchanged at **v0.5.16**.                            |

### Updated Images

goneat-tools slim + both full runners rebuild. sbom-tools and valkey images are unchanged in content (retag only if the release matrix republishes them). Floating tags `:latest` / `:v0` move on GA.

### Upgrade notes

Consumers pinned to `:v0.5.2` must move to `:v0.5.3` to get the new pins. Prettier 3.9.x may rewrite Markdown/JSON differently than 3.8.0 — re-run format on consumer trees.

### Non-goals (this cut)

Biome, uv, ruff 0.16, cargo-deny 0.20, shfmt 3.14, golangci-lint 2.13, scanners, OS pin refreshes, and goneat newer than v0.5.16.

Full detail: `docs/releases/v0.5.3.md`.

## v0.5.2 (2026-08-19)

**Runner content pins — Rust 1.94.1, goneat v0.5.16, pytest 9.1.1**

Image contents change. v0.5.1 was pipeline-only; this cut rebuilds the goneat-tools images so CI runners can compile crates whose transitive `rust-version` is 1.94.1, and folds two already-reviewed companion pins into the same rebuild.

### Changes

| Area                                    | Change                                                                                                                                                                    |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `goneat-tools-runner-{glibc,musl}`      | **Rust `1.92.0` → `1.94.1`** (rustc, cargo, rustfmt, clippy). rustup default toolchain only — no `RUSTUP_TOOLCHAIN` env. Slim stays Rust-free. 7 cross targets unchanged. |
| `goneat-tools-slim-musl` + both runners | **`goneat` `v0.5.15` → `v0.5.16`**. Fail-closed formatter preflight is unchanged from v0.5.15.                                                                            |
| `goneat-tools-runner-{glibc,musl}`      | **`pytest` `9.0.2` → `9.1.1`**.                                                                                                                                           |
| OS APK/APT pins                         | Unchanged.                                                                                                                                                                |

### Updated Images

goneat-tools slim + both full runners rebuild. sbom-tools and valkey images are unchanged in content (retag only if the release matrix republishes them). Floating tags `:latest` / `:v0` move on GA.

### Upgrade notes

Consumers pinned to `:v0.5.1` must move to `:v0.5.2` to get the new toolchain. rustfmt/clippy may emit different diagnostics or formatting than 1.92.0. Repos that pin an older channel in `rust-toolchain.toml` can still rustup-install that channel; the image default is 1.94.1.

### Non-goals (this cut)

Prettier/Biome, uv, ruff, cargo-deny, scanner (syft/grype/trivy), and OS pin refreshes. Not a jump to Rust 1.97. Slim does not gain Rust.

Full detail: `docs/releases/v0.5.2.md`.

## v0.5.1 (2026-07-31)

**Release-pipeline hygiene — manifest matrix concurrency + imagetools retry**

No image content change from v0.5.0. Hardens the release workflow against GHCR write throttling observed when composing multi-arch manifests and copying aliases under full 7-way concurrency.

### Changes

| Area                                             | Change                                                                                                             |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| `.github/workflows/release.yml` (`manifest` job) | **`max-parallel: 2`** on the strategy matrix — lowers concurrent GHCR blob/manifest writes                         |
| Compose step (`docker buildx imagetools create`) | **429/5xx-only retry** with exponential backoff + jitter (5 attempts, 15s base); permanent errors fail immediately |

### Updated Images

All images rebuilt and re-tagged as `v0.5.1` (content identical to v0.5.0). Floating tags `:latest` / `:v0` move on GA.

### Verification

Workflow change only; validated against the v0.5.0 failure mode (3/7 concurrent manifests failed on 429; single-cell re-run passed).

Full detail: `docs/releases/v0.5.1.md`.

## v0.5.0 (2026-07-30)

**Runner content delta + full fixable-CVE sweep — `ruff` Python parity, `zip`, `CGO_ENABLED` docs, deterministic OS-security pins, Go 1.26.5, scanner/tool currency**

First image-content rebuild since v0.4.x. Started as a downstream ask (add `zip`, document `CGO_ENABLED`) and was deliberately widened — since any image touch forces a full rebuild + downstream adoption cascade — to sweep every **fixable** HIGH/CRITICAL CVE across the image set. All six images scan to **0 fixable HIGH/CRITICAL** (trivy `--ignore-unfixed`, with documented `.trivyignore` exceptions). Versioned minor: `ruff` and `zip` are new tools consumers can rely on.

> **Read this before upgrading.** goneat v0.5.15 changes `goneat format` to **fail closed** when an external formatter it would dispatch to is missing, rather than completing with silently incomplete coverage. `ruff` ships in this release for exactly that reason — without it, any repository containing `.py` files would move from _quietly unformatted_ to a _hard CI failure_. If your pipeline depends on a formatter that is not installed, expect a new failure and either install it or pass `--ignore-missing-tools`. `goneat assess` is unaffected and still reports such files as skipped.

### Changes

| Area                                                      | Change                                                                                                                                                                                                                                                                                                                               |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `goneat-tools-runner-{glibc,musl}`                        | **`ruff 0.15.22` added** — the Python formatter/linter `goneat` dispatches to. The runners shipped python3/uv/maturin/pytest but not `ruff`, so any repository with `.py` files failed in hosted CI. Matches goneat's recommended foundation version. Not added to the slim images.                                                  |
| `goneat-tools-runner-{glibc,musl}`                        | **`zip` CLI added** (beside `unzip`). Closes a Windows-`.zip` packaging gap.                                                                                                                                                                                                                                                         |
| Docs (`container-usage-patterns.md`, `goneat-tools.md`)   | **`CGO_ENABLED=1` documented** — preset is intentional (CGO-capable runner); set `CGO_ENABLED=0` (use `:=`/`override`) for static/cross builds. Revisiting the preset tracked in #14.                                                                                                                                                |
| `goneat-tools-glibc`, `sbom-tools-glibc`                  | **`libgnutls30` pinned to `3.7.9-2+deb12u7`** (CRITICAL CVE-2026-33845/42010 + 3 HIGH). Base lags the security repo; explicit apt pin forces the patched build.                                                                                                                                                                      |
| `scripts/validate-apt-pins.sh` + `make validate-apt-pins` | **New** deterministic apt-security-pin validator (apt analog of `validate-apk-pins`); wired into `make quality`. `validate-pins` enforces pin presence. First `source:"apt"` entry in `tools.json`.                                                                                                                                  |
| Go toolchain                                              | **`1.26.2 → 1.26.5`** (version + checksums + coupled `GO_IMAGE`); clears Go-stdlib CVEs in the in-house tools + shipped `/opt/go`.                                                                                                                                                                                                   |
| `goneat`                                                  | **`v0.5.9 → v0.5.15`** — patched go-git/go-billy/OpenTelemetry deps, plus the fail-closed formatter behavior described above.                                                                                                                                                                                                        |
| `syft`/`grype`/`trivy`/`yq`                               | **`v1.41.1→v1.50.0` / `v0.107.1→v0.116.1` / `v0.69.3→v0.72.0` / `v4.49.2→v4.53.3`** (glibc yq); clear vendored-dependency CVEs. syft/grype were initially held one release back for soak time, then adopted once `v1.50.0`/`v0.116.1` were confirmed to carry `grpc v1.82.1` (closes `GHSA-hrxh-6v49-42gf`).                         |
| `sfetch`/`shellsentry`                                    | **`v0.4.5→v0.4.9` / `v0.1.4→v0.1.5`** — both move to `x/crypto v0.54.0`, clearing nine HIGH advisories. The two carried the same CVE set from different `x/crypto` versions, so both had to move before any cleared.                                                                                                                 |
| `npm` (goneat runners)                                    | **Pinned to `12.0.1`**, overriding the node base's bundled npm 10.9.x whose dependency tree carries a CRITICAL (`tar`) plus HIGH `sigstore`/`brace-expansion` advisories. Those live inside npm's own `node_modules` and are unreachable except by updating npm. Re-verify on every base digest bump; drop once the base catches up. |
| musl runner base                                          | **Alpine `3.23 → 3.24.1`** via the `node:22-alpine` upstream rebase, rotating four pinned apk packages (`bash`, `curl`, `git`, `minisign`) and `yq-go → 4.53.3-r0` — the musl `yq` now converges with the glibc binary pin. (`sbom-tools` stays on `alpine:3.21`.)                                                                   |
| Final-stage base digests                                  | Refreshed (`node:22-alpine`, `node:22-bookworm-slim`, `alpine:3.21`, `debian:bookworm-slim`) — rebuild on patched OS package sets. The two glibc images had drifted onto different `debian:bookworm-slim` digests and are now converged.                                                                                             |

### Updated Images

All six tool images rebuilt; `valkey-server-glibc` unchanged (base already current). No interface change beyond the new `ruff` and `zip` binaries and patched package/tool versions — but note the `goneat format` behavior change called out above.

### CVE posture

All six images scan to **0 fixable HIGH/CRITICAL**. Residuals: (1) no-fix class gate-excluded by `ignore-unfixed: true` (`linux-libc-dev` kernel headers not-applicable, Debian won't-fix, unfixed-upstream python/perl); (2) fixes that exist in a dependency but ship in no upstream release of the tool we carry — embedded Go stdlib in the prebuilt `syft`/`grype`/`trivy`/`yq` binaries, `x/text` in `golangci-lint`/`yq`/`trivy`, `docker/docker` vendored by `grype`, `oras-go` and `grpc` vendored by `trivy`, and `brace-expansion` inside the pinned npm. We are on the latest release of every one of these. Tracked via time-boxed `.trivyignore` entries (review by 2026-10-30), each attributed to the specific binary carrying it and re-verified against this build.

### Verification

`make quality` green (incl. new `validate-apt-pins`); all six images built; `make test-all` green — including the new Python parity e2e, which asserts that `goneat format --check` fails on an unformatted fixture for _format drift_ rather than for a missing executable, so a `ruff`-less image cannot pass it vacuously; trivy `--ignore-unfixed` = 0 HIGH/CRITICAL on all six images. Validated via a `v0.5.0-rc.1` prerelease (pilot: `forge-microtool-gimlet`) before GA.

Full detail: `docs/releases/v0.5.0.md`.

## v0.4.2 (2026-05-18)

**Release-Pipeline Hygiene — Native arm64 Runners + Forced apk Pin Refresh**

CI plumbing release. No new tools, no Dockerfile architecture changes, no API or interface delta for consumers — but the release pipeline itself was rebuilt: per-arch builds now run on native runners instead of QEMU-emulated amd64, eliminating the qemu-user aarch64 SIGILL roulette that left v0.4.1 partially published. Two tightly-scoped apk pin bumps were also forced by alpine 3.23 upstream rotation between v0.4.1 and now.

### Changes

| Area                             | Change                                                                                                                                                                                                                                                                                                                                           |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `.github/workflows/release.yml`  | Single `release` job → three jobs (`build` per-arch × 14 cells / `manifest` aggregator × 7 / `cosign` × 7). amd64 cells on `ubuntu-latest-m`, arm64 cells on `ubuntu-latest-arm64-s`. Per-arch push-by-digest; `docker buildx imagetools create` composes the multi-arch manifest at every canonical and alias tag. No QEMU in the release path. |
| Pre-release tag guard            | New: when `$VERSION` contains `-` (e.g. `v0.4.2-rc.1`), publish only `:v$VERSION` and skip `:latest` / `:v<major>`; mark release as prerelease + non-latest. Removes a long-standing foot-gun.                                                                                                                                                   |
| `images/goneat-tools/Dockerfile` | `CURL_VERSION` 8.17.0-r1 → 8.19.0-r0; `YQ_VERSION` 4.49.2-r5 → 4.49.2-r6. Forced by alpine upstream rotation.                                                                                                                                                                                                                                    |
| `manifests/tools.json`           | Canonical `curl` and `yq-go` entries bumped to match.                                                                                                                                                                                                                                                                                            |
| **v0.4.1 release page**          | Deleted. Tag remains in git history; consumers should resolve to `:v0.4.2`.                                                                                                                                                                                                                                                                      |

### Updated Images

- `goneat-tools-runner-musl` — curl 8.17.0-r1 → 8.19.0-r0, yq-go 4.49.2-r5 → 4.49.2-r6 (alpine 3.23 forced bumps). **Re-publishes the image that v0.4.1 failed to ship**; `:v0` and `:latest` floats unstick from the v0.4.0 digest.
- `goneat-tools-slim-musl` — same yq-go bump (no curl in slim variant).
- All 7 other image variants: no content change vs v0.4.1.

### Verification

```bash
# Confirm goneat-tools-runner-musl is now published at v0.4.2 (was missing on v0.4.1):
docker pull ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.4.2

# Confirm multi-arch manifest contains both amd64 and arm64:
docker buildx imagetools inspect ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.4.2

# Confirm bumped pin versions inside the image:
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.4.2 curl --version | head -1
# expect: curl 8.19.0 ...
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.4.2 yq --version
# expect: yq (https://github.com/mikefarah/yq/) version v4.49.2
```

### Breaking Changes

None.

### Operational Notes

- Release wall-clock is substantially shorter under native runners. Reference data point: the largest image (`goneat-tools-runner-glibc`) arm64 build took ~1h+ under QEMU on v0.4.0; native took ~12 min on the rc.1 dry-run.
- The rc.1 dry-run (since deleted) successfully validated 12 of 14 build cells before surfacing the alpine pin drift; the manifest aggregator was separately validated locally before tagging v0.4.2.

## v0.4.1 (2026-05-05)

**Hygiene Patch — namelens Review Nits + Makefile checkmake Re-Enable**

No image-content changes. Consumers tracking `:v0` see no functional delta vs v0.4.0; this release is repo hygiene driven by the namelens devlead's v0.4.0 PR review plus our own v0.4.0-deferred Makefile cleanup.

### Changes

| Area                | Change                                                                                                                                                                                                     |
| ------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `cve-scan` workflow | Tracker now reports `**Total findings:** N (M unique CVE IDs)` so readers don't have to dedup mentally. New `include_prereleases` `workflow_dispatch` input for one-shot RC scans (cron unchanged).        |
| `Makefile`          | `.PHONY:` block rewritten as multiple grouped directives so `checkmake` parses correctly; 16 previously-missing targets added. `checkmake` re-enabled in `.goneat/assess.yaml` with `max_body_length=120`. |
| `Dockerfile` ARGs   | Comment block above `ARG GO_IMAGE` documents the `GO_IMAGE` ↔ `GO_VERSION` coupling so future Go bumps don't desync builder Go vs runtime Go.                                                              |
| `AGENTS.md`         | New "Post-Mutation Tree Check" mandatory section: agents must `git status` after running mutating make targets (`pr-final`, `fmt-sh`).                                                                     |

### Updated Images

None. Image content identical to v0.4.0.

### Verification

```bash
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-glibc:v0.4.1 \
  golangci-lint --version
# expect: golangci-lint has version 2.12.1 built with go1.26.2
```

## v0.4.0 (2026-05-04)

**Runner Self-Sufficiency — golangci-lint Bundled, Plus Scheduled CVE Scan + YAML Hygiene**

`goneat-tools-runner-{musl,glibc}` now ship `golangci-lint v2.12.1` pre-built against the runner's pinned Go (1.26.2). This closes the recurring "user `go install`s a Go-built linter inside the runner and inherits an older Go" failure pattern that produced the v0.3.5 unblock for namelens — and that namelens reproduced post-v0.3.5 because their CI cache still held an older binary. Three deliverables in this release: D1 (golangci-lint bundling, headline), D2 (scheduled CVE scan), D3 (YAML config triplet + `make pr-final`).

### Tool Version Updates

| Tool          | Previous      | Current | Notes                                                                                                              |
| ------------- | ------------- | ------- | ------------------------------------------------------------------------------------------------------------------ |
| golangci-lint | (not bundled) | v2.12.1 | Built in-runner against Go 1.26.2; runner image is copyleft-by-design (per README). NOT included in slim variants. |

### ⚠ Migration: drop separate `golangci-lint` install steps

If your CI workflow installs `golangci-lint` _inside_ this runner via any of the patterns below, **the bundled binary is bypassed and you may continue to hit the "language version too low" error** that v0.3.5 was meant to solve:

- `golangci/golangci-lint-action@v7` (or any `golangci-lint-action` version)
- `go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@<ver>`
- Hand-rolled `curl ... | sh` install scripts

The fix landing in v0.4.0 is only realized when you **drop the separate install step** and call `golangci-lint` directly. Suggested replacement:

```yaml
# Before (bypasses bundled binary):
- uses: golangci/golangci-lint-action@v7
  with:
    version: v2.12.1

# After (uses bundled binary built against runner's Go 1.26.2):
- run: golangci-lint run ./...
```

If your config targets a Go version newer than the runner's pinned Go, you'll still hit the version mismatch — pin to a runner whose Go is `>=` your config target. As of v0.4.0 that's Go 1.26.2.

### New ops surfaces

- **CVE-scan workflow** (`.github/workflows/cve-scan.yml`): runs trivy twice weekly against published runner + sbom-tools images (`:latest` plus the two most recent pinned semver tags per variant). Findings update a single rolling tracking issue rather than spawning per-finding noise. `workflow_dispatch` supports severity override + dry-run for synthetic tests.
- **YAML config triplet**: `.yamlfmt`, `.yamllint`, `.goneat/assess.yaml` land with explicit `pad_line_comments: 2`. New `make pr-final` strict local gate runs `goneat format` then `goneat assess --check --categories format,lint,security --fail-on medium` so maintainers catch drift before pushing.

### Updated Images

| Image                       | New Content                                     |
| --------------------------- | ----------------------------------------------- |
| `goneat-tools-runner-musl`  | golangci-lint v2.12.1 (built against Go 1.26.2) |
| `goneat-tools-runner-glibc` | golangci-lint v2.12.1 (built against Go 1.26.2) |
| `goneat-tools-slim-musl`    | unchanged (golangci-lint is runner-only)        |

### Image Size Delta

- `goneat-tools-runner-{glibc,musl}`: ~+30 MB compressed, ~+110 MB uncompressed (golangci-lint binary is unstripped Go).
- `goneat-tools-slim-musl`: unchanged.

### Breaking Changes

None for `goneat-tools-slim-musl` or `sbom-tools-*` consumers. For `goneat-tools-runner-*` consumers: the bundled `golangci-lint` is the recommended path; existing separate-install patterns continue to work but bypass the v0.4.0 fix (see Migration above).

### Verification

```bash
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-glibc:v0.4.0 \
  golangci-lint --version
# expect: golangci-lint has version 2.12.1 built with go1.26.2
```

## v0.3.5 (2026-05-02)

**Go 1.26.2 Patch — CVE-2026-33810 Remediation**

Bumps the runner Go toolchain from 1.26.1 to 1.26.2 to clear CVE-2026-33810 (high) and unblock downstream consumers whose `golangci-lint` configs target `go 1.26.2`. No behavior change beyond the toolchain bump.

### Tool Version Updates

| Tool        | Previous  | Current   | Notes                                                                           |
| ----------- | --------- | --------- | ------------------------------------------------------------------------------- |
| Go pin      | 1.26.1    | 1.26.2    | Clears CVE-2026-33810 (high); unblocks `golangci-lint` configs targeting 1.26.2 |
| yq-go (apk) | 4.49.2-r4 | 4.49.2-r5 | Alpine package revision; r4 no longer available upstream                        |

### Updated Images

| Image                       | Updated Tools          |
| --------------------------- | ---------------------- |
| `goneat-tools-runner-musl`  | Go pin, builder digest |
| `goneat-tools-slim-musl`    | builder digest         |
| `goneat-tools-runner-glibc` | Go pin, builder digest |

### Breaking Changes

None. Existing image references continue to work. Consumers tracking `:v0` get the fix automatically; explicit pinners should bump to `:v0.3.5`.

### Verification

```bash
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-glibc:v0.3.5 go version
# expect: go version go1.26.2 linux/<arch>
```

## v0.3.4 (2026-03-25)

**Goneat Patch + Bootstrap Refactor**

Bumps goneat to v0.5.9 for bug fixes, pins Go to 1.26.1 to clear dependency vulnerability noise, and refactors `bootstrap-tools.sh` to an arg-based interface.

### Tool Version Updates

| Tool   | Previous | Current | Notes                              |
| ------ | -------- | ------- | ---------------------------------- |
| goneat | v0.5.8   | v0.5.9  | Bug fixes                          |
| Go pin | 1.26     | 1.26.1  | Eliminates dep vulnerability noise |

### Infrastructure

- **`scripts/bootstrap-tools.sh`**: Refactored from env-only to arg-based interface with env var overrides for better ergonomics and discoverability.

### Updated Images

| Image                       | Updated Tools  |
| --------------------------- | -------------- |
| `goneat-tools-runner-musl`  | goneat, Go pin |
| `goneat-tools-slim-musl`    | goneat, Go pin |
| `goneat-tools-runner-glibc` | goneat, Go pin |

### Breaking Changes

None. Existing image references continue to work.

### Verification

```bash
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.3.4 sh -c "goneat version"
```

## v0.3.3 (2026-03-18)

**Tool Updates + Go Builder Bump**

This release updates 6 packages across goneat-tools and sbom-tools images and bumps the Go builder to 1.26.1.

### Tool Version Updates

| Tool        | Previous  | Current   | Notes                                    |
| ----------- | --------- | --------- | ---------------------------------------- |
| goneat      | v0.5.2    | v0.5.8    | Feature release                          |
| sfetch      | v0.4.1    | v0.4.5    | Patch release                            |
| shellsentry | v0.1.1    | v0.1.4    | Requires Go 1.26.1+                      |
| trivy       | v0.69.0   | v0.69.3   | v0.69.0 ARM64 asset unavailable upstream |
| yq-go (apk) | 4.49.2-r2 | 4.49.2-r4 | Alpine package revision                  |
| Go builder  | 1.25      | 1.26.1    | Required for shellsentry v0.1.4          |

### Updated Images

| Image                       | Updated Tools                                  |
| --------------------------- | ---------------------------------------------- |
| `goneat-tools-runner-musl`  | goneat, sfetch, shellsentry, yq-go, Go builder |
| `goneat-tools-slim-musl`    | goneat, sfetch, yq-go, Go builder              |
| `goneat-tools-runner-glibc` | goneat, sfetch, shellsentry, Go builder        |
| `sbom-tools-runner-musl`    | shellsentry, trivy, Go builder                 |
| `sbom-tools-runner-glibc`   | shellsentry, trivy, Go builder                 |

### Breaking Changes

None. Existing image references continue to work.

### Verification

```bash
docker run --rm ghcr.io/fulmenhq/goneat-tools-runner-musl:v0.3.3 sh -c "goneat version && sfetch --version && shellsentry --version"
docker run --rm ghcr.io/fulmenhq/sbom-tools-runner-musl:v0.3.3 sh -c "trivy version && shellsentry --version"
```

## v0.3.2 (2026-02-04)

**Tool Updates + Bug Fixes**

This release updates 13 packages across goneat-tools and sbom-tools images, including a critical bug fix for sfetch and security updates for uv.

### Critical Fix

- **sfetch v0.4.1**: Fixes 403 errors that occurred when downloading certain GitHub release assets.

### Security Updates

- **uv 0.9.28**: Includes OpenSSL 3.5.5 security fixes.

### Tool Version Updates

| Tool          | Previous  | Current   | Notes                             |
| ------------- | --------- | --------- | --------------------------------- |
| sfetch        | v0.4.0    | v0.4.1    | Bug fix: GitHub asset 403s        |
| goneat        | v0.4.4    | v0.5.2    | Feature release                   |
| prettier      | 3.7.4     | 3.8.0     | Angular v21.1 support             |
| biome         | 2.3.8     | 2.3.11    | Patch fixes                       |
| yamlfmt       | v0.20.0   | v0.21.0   | stdin reading fixes               |
| actionlint    | v1.7.9    | v1.7.10   | ubuntu-slim runner support        |
| checkmake     | 0.2.2     | v0.3.2    | Repo moved to checkmake/checkmake |
| syft          | v1.39.0   | v1.41.1   | CycloneDX bug fixes               |
| grype         | v0.104.3  | v0.107.1  | DB schema v6 improvements         |
| trivy         | v0.68.1   | v0.69.0   | Patch update                      |
| cargo-nextest | 0.9.120   | 0.9.122   | Pager support                     |
| uv            | 0.9.24    | 0.9.28    | OpenSSL security fixes            |
| yq-go (apk)   | 4.49.2-r1 | 4.49.2-r2 | Alpine package revision           |

### Breaking Changes

None. Existing image references continue to work.

### Migration Notes

- **checkmake**: Upstream repository moved from `mrtazz/checkmake` to `checkmake/checkmake`. No action required for image users; the tool works identically.

## v0.3.1 (2026-01-12)

**Polyglot Runner + Subsystems + Developer Tooling**

This release expands goneat-tools runners into full polyglot CI images, introduces the subsystems framework for multi-container deployments, and improves local development workflows.

### Polyglot Runner Toolchains

The goneat-tools runner images now include complete build toolchains for multi-language projects:

| Toolchain       | Version | Capabilities                                                     |
| --------------- | ------- | ---------------------------------------------------------------- |
| **Rust**        | 1.92.0  | rustup, rustfmt, clippy, 7 cross-compilation targets             |
| **Cargo tools** | —       | cargo-deny, cargo-audit, cargo-zigbuild, cargo-nextest, cbindgen |
| **Go**          | 1.25.5  | CGO_ENABLED=1, full toolchain                                    |
| **Zig**         | 0.15.2  | Cross-compilation backend for cargo-zigbuild                     |
| **Python**      | 3.11+   | uv, maturin (PyO3/Rust bindings), pytest                         |
| **Node**        | 22.x    | npm, napi-rs CLI for native addon builds                         |
| **SBOM**        | —       | syft 1.39.0, grype 0.104.3                                       |

### Subsystems Framework

New `subsystems/` taxonomy element for multi-container coordinated deployments:

- **`echo-proxy-fixture`**: Evaluation-scale nginx + echo backend (fast smoke testing)
- **`authentik-idp`**: Enterprise IdP with blueprints, presets, OIDC discovery
- **Schema validation**: `schemas/subsystem-manifest.schema.json` for MANIFEST.yaml
- **CI integration**: `make validate-subsystems` validates manifests and compose files
- **Standard**: `docs/standards/subsystem-standard.md` normative specification

### Build Infrastructure

- **`docker-bake.hcl`**: Parallel multi-image builds with shared cache
- **`make prove*` targets**: Fast local validation (native arch parallel builds)
- **Local cache support**: `make prove CACHE=1` for faster rebuilds

### Developer Tooling

- **`make bootstrap`**: Uses sfetch -> goneat trust chain to install foundation tools
- **`.goneat/tools.yaml`**: Scoped tool definitions for reproducible local environments
- **`docs/user-guide/preflight.md`**: Prerequisites documentation

### Known Limitations

- **arm64 musl runners**: `cargo-audit` and `cargo-nextest` are not available on arm64 musl (upstream only publishes glibc binaries for aarch64). Use `-runner-glibc` for full toolchain on arm64. This is tracked for potential source-build resolution in a future patch.

Run `make bootstrap` after cloning to set up your development environment.

## v0.3.0 (2026-01-05)

**Canonical Tag Taxonomy + Application Images**

This release introduces a significant information-model evolution:

- **Canonical tags now include libc dimension**: `-runner-musl`, `-slim-musl`, `-runner-glibc`. Short-name aliases (e.g., `goneat-tools:v0.3.0`) remain for backward compatibility but are time-boxed.
- **Application image class**: New `manifests/apps.json` and `schemas/app-manifest.schema.json` for server/service images distinct from tool images.
- **valkey-server-glibc**: First application image — Valkey (Redis-compatible) key-value store as a vendor-image repack with non-root runtime, license transparency, and CLI-based configuration.

**Migration**: Image references should migrate to canonical names (e.g., `goneat-tools-runner-musl` instead of `goneat-tools`). Aliases continue to work during the transition period.

See `docs/standards/image-taxonomy.md` and `docs/adr/ADR-0006-image-taxonomy-and-governance.md` for details.
