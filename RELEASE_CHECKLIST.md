# Release Checklist

This is the SOP for publishing a new `fulmen-toolbox` release (semver-driven).

## Pre-flight

- [ ] Working tree clean: `git status` shows no untracked or modified files
- [ ] **All** recent main CI is green — not just PR status checks. Scheduled workflows (`cve-scan`) and path-filtered ones (`validate-manifest`) can be silently broken on main while PRs report green. Required commands:

  ```bash
  # Last 20 runs on main across all workflows. Triage any failure or
  # cancelled within ~14 days before tagging.
  gh run list --branch main --limit 20

  # Specifically inspect the most recent cve-scan run state:
  gh run list --workflow=cve-scan.yml --branch main --limit 3
  ```

  cve-scan failures have happened from upstream action drift that PR
  status does not catch (e.g. `aquasecurity/trivy-action@0.28.0` was
  yanked from the marketplace 2026-03-20; the scheduled scan was
  silently red for ~8 cron runs before v0.4.2 surfaced it during a
  release post-mortem). Any non-success in this window must be
  understood and either resolved or explicitly accepted before tagging.

- [ ] Local image builds and scans use the Docker context set up for this repository: `docker context show` names it before any `make build-*`, `make test-*` or scan step. Set it explicitly with `docker context use <context>` after starting the VM.
- [ ] Ensure `VERSION` reflects the intended semver (`make bump-*` to adjust)
- [ ] Set release env vars (avoid cross-repo collisions):
  - `FULMEN_TOOLBOX_RELEASE_TAG` (must be `v<semver>`, e.g. `v0.2.2`)
  - `FULMEN_TOOLBOX_PGP_KEY_ID` (selects the pinned key; `release-sign` always signs with the pinned signing subkey)
  - `FULMEN_TOOLBOX_MINISIGN_KEY` (path to minisign secret key)
  - `FULMEN_TOOLBOX_GPG_HOMEDIR` (isolated gpg homedir holding the signing key; required for `make release-tag`, optional for manifest signing)
  - `FULMEN_TOOLBOX_TAGGER_NAME` (tagger name recorded on the release tag)
  - `FULMEN_TOOLBOX_TAGGER_EMAIL` (tagger email; must be a uid email on the signing key)
  - `FULMEN_TOOLBOX_IMAGES` (optional; override default image set for digests/signing)
- [ ] Ensure GitHub Packages access for verification (for local `gh api`):
  - CI publishing should use `GITHUB_TOKEN` (short-lived) with workflow `permissions: packages: write`.
  - For local `gh api` queries, use a classic PAT with `read:packages`.
  - Avoid `repo` scope for GHCR-only usage; some `gh` interactions may still require additional org access depending on visibility/policy.
- [ ] Update `CHANGELOG.md` and `RELEASE_NOTES.md` with the release entry
- [ ] Propagate the release notes to `docs/releases/v<semver>.md` (same content, expanded detail — see the previous release's file for the shape). These have drifted before: during v0.5.0 the CHANGELOG was kept current across two scope changes while `RELEASE_NOTES.md` and `docs/releases/` still carried the original values, which would have shipped wrong version numbers and omitted the headline feature. Diff the version strings in all three against `manifests/tools.json` before tagging.
- [ ] Read `README.md` end to end and update anything the release changed (tool lists, image contents, usage examples, supported-platform claims). It is the first thing a consumer sees and nothing mechanically validates it.
- [ ] Sync pins: update `manifests/tools.json`, Dockerfile ARGs, and `docs/images/goneat-tools.md`
- [ ] **Pinned npm override** — verify `NPM_VERSION` is still ≥ the npm bundled in the node base image:

  ```bash
  # What the base ships (run against the pinned NODE_IMAGE digest, not :latest)
  docker run --rm <node-base-image@sha256:...> npm --version
  # What we pin
  grep '^ARG NPM_VERSION=' images/goneat-tools/Dockerfile images/goneat-tools-glibc/Dockerfile
  ```

  Both goneat runners install `npm@${NPM_VERSION}` over the base's bundled npm. This was added in v0.5.0 because node:22 shipped npm 10.9.x whose _bundled_ dependency tree carried a CRITICAL (`tar`) plus HIGH advisories (`sigstore`, `brace-expansion`) that no change of ours could reach — those packages live under `/usr/local/lib/node_modules/npm/node_modules/`.

  **The risk this creates is a silent downgrade.** Installing npm `X` from its verified tarball sets the version absolutely, so once the base bundles an npm newer than our pin, the override starts _removing_ fixes instead of adding them — and nothing fails loudly when it does. Re-check on **every node base digest bump**, and **delete the override stage entirely** (plus its `manifests/tools.json` entry and `validate-pins` check) once the base has caught up. Carrying it longer than needed is the failure mode, not dropping it.

  **npm integrity.** The npm tarball is installed only after its sha512 matches `NPM_INTEGRITY`. When `NPM_VERSION` changes, update `NPM_INTEGRITY` in both goneat Dockerfiles and the `npm` note in `manifests/tools.json` to the registry `dist.integrity` for the new version; `validate-pins` checks they agree.

- [ ] **Cooling exceptions.** Every pin inside the 7-day cooling window has a row in a `docs/operations/<date>-cooling-exception.md` record, and the record is approved (`approved_by: "@<handle>"`). `make validate-exceptions` checks every record: front matter, approval and dates; each cooling record needs at least one window (a table row with Published and Until, or `published_at` for a single pin), each exactly 7 days, with `until` equal to the latest window end; malformed tables, and symlinked, nested or misnamed records, fail. `make release-tag` and `make release-tag-push` refuse while it fails. It cannot tell whether a pin is inside the window; check each new pin's upstream publish time.
- [ ] **Residual findings.** For every open `docs/operations/*-residual-findings-exception.md`: rescan, add a recheck-log entry, take any fix that has left the cooling window, and move `recheck`. Release tagging refuses an open record whose `recheck` date has passed.
- [ ] **Scan.** Scan every built image, on each platform, with trivy and no ignore file (`--ignorefile /dev/null`). A fixable HIGH or CRITICAL finding that no open residual-findings record lists blocks the release or needs its own record.
- [ ] If adding a new image, confirm `manifests/tools.json` includes it (release signing/digests derive from the manifest list)
- [ ] Run local checks: `make precommit` (manifest + workflows lint) and `make prepush` (quality + build + test)
  - When other branches build on the same Docker host, build and test under your own registry name (`make REGISTRY=localhost/<name> build-all test-all`) so `:local` tags cannot collide, and check the tool versions inside each image.
  - **Timing note**: `make prepush` builds and smoke-tests images cold; expect **~30 minutes** on a clean cache, **~3-5 min** when layers are warm. If running under an automation harness, set the command timeout to **at least 45 min** to avoid spurious cancellation.
- [ ] Run `make validate-licenses` (builds all images and validates license/notice paths)
  - **Timing note**: **~5-10 min cold**, **~1-2 min** if `make prepush` already populated the BuildKit cache. Same 45-min timeout guidance applies for cold runs.
- [ ] Validate docs reflect current tooling (inventory, architecture, ADRs)
- [ ] Run `make pr-final` on the release branch before pushing it. Run it in a regular clone; it fails inside a git worktree.
- [ ] Review CI cosign signing runbook: `docs/operations/ci-cosign-signing.md`

## Pre-release-push sanity (mandatory immediately before `git push origin v*`)

These gates catch issues that PR status does not. Even if all pre-flight items were green earlier, **re-run before tagging** — main moves, upstream actions get yanked, and scheduled workflows fire in between.

- [ ] Re-run the main CI sanity check from pre-flight:

  ```bash
  gh run list --branch main --limit 20
  gh run list --workflow=cve-scan.yml --branch main --limit 3
  ```

  Any non-success since the last release tag must be triaged or explicitly accepted.

- [ ] If a dry-run RC tag was used to validate workflow changes, confirm cleanup:
  - [ ] RC tag is deleted from origin: `git push origin :refs/tags/<rc-tag>`
  - [ ] RC GitHub Release page is deleted (if one was created): `gh release delete <rc-tag> --yes`
  - [ ] No leftover `:<rc-tag>` tags on GHCR are visible to consumers (the pre-release tag guard in `release.yml` prevents publishing pre-release tags to `:latest` / `:v<major>`, but per-image RC tags can linger if they were explicitly written)

- [ ] If superseding a previous partial release (e.g. v0.4.1 → v0.4.2 after a build failure left v0.4.1 incomplete), execute in this order:
  1. Run `make release-tag` and `make release-tag-verify` for the new release first
  2. Delete the prior GitHub Release page **immediately before** `make release-tag-push`: `gh release delete <prior-tag> --yes` (keep the git tag in history)
  3. Then run `make release-tag-push`
  4. This minimizes the consumer-visible window where the prior release page is missing but the new one is not yet published

## Build & Publish (CI-driven)

- [ ] Tag the release with a GPG-signed annotated tag. Each target refuses unless HEAD is a clean `main` equal to a freshly fetched `origin/main`, and the tag is `v$(cat VERSION)`:

  ```bash
  # 1. Create the signed tag on HEAD and verify it. Does not push. A tag that
  #    fails verification is deleted.
  make release-tag
  # 2. Check it before anything leaves the machine: annotated, named for
  #    VERSION, at HEAD, tagger identity as declared, one good signature by
  #    the selected key.
  make release-tag-verify
  # 3. Push only refs/tags/<tag> to origin, then confirm origin's tag object
  #    and target match the local ones. Never pushes other tags or branches.
  make release-tag-push
  ```

  `FULMEN_TOOLBOX_PGP_KEY_ID` must be a 40-hex fingerprint or 16-hex long key id. A trailing `!` forces that exact (sub)key; without it, the id must name a primary key and any of its live signing subkeys may sign.

- [ ] CI release workflow triggers on tag push:
  - Builds multi-arch images for all matrix entries
  - Manifest job composes multi-arch tags (`max-parallel: 2` + imagetools retry; do not raise concurrency without re-validating GHCR 429 behavior)
  - Pushes to GHCR (`:latest`, `:v<major>`, and semver tag)
  - Resolves `DIGESTS-<image>` (index + each platform manifest), generates one SBOM per platform manifest (`sbom-<image>-<version>-<os>-<arch>.json`) and `SHA256SUMS-<image>`
  - Uploads artifacts to a **draft** GitHub Release (created once by the `draft-release` job; the workflow refuses to add assets to an already published release)
- [ ] If a manifest job fails with an HTTP/2 `PROTOCOL_ERROR` from GHCR (the imagetools wrapper retries only 429 and 5xx), rerun the failed jobs with `gh run rerun <run-id> --failed`. The platform images are already pushed, so the index digest does not change.
- [ ] Approve the `release-signing` environment for the cosign job:
  - GitHub → Actions → **Release (build, sbom, checksums)** → “Review deployments”
  - Approve the `release-signing` job so keyless cosign signing/attestation runs once: every published name (image + aliases) gets a signature on the index and on each platform manifest, and each platform manifest an SPDX attestation of its own SBOM; the job then verifies all of them with the release workflow identity
- [ ] Verify release artifacts appear on the draft GitHub Release (it stays a draft, not public, until `make release-upload`)

## Manual Signing Workflow

CI generates artifacts but signing requires interactive authentication. Use this workflow:

### Manual Signing Env Vars (set once)

```bash
# Release tag (v<semver> convention)
export FULMEN_TOOLBOX_RELEASE_TAG=v<x.y.z> # e.g., v0.2.2

# GPG key ID (use ! suffix to force specific subkey; single quotes to avoid ! expansion) - ex: '44234232EF!' (not a real value - see gpg keyring)
export FULMEN_TOOLBOX_PGP_KEY_ID=<subkey in single quotes>

# OPTIONAL: choose which local GPG homedir to use (script sets GNUPGHOME internally)
# Useful if you keep multiple keyrings.  Default value shown but change as appropriate
export FULMEN_TOOLBOX_GPG_HOMEDIR="$HOME/.gnupg"

# Minisign secret key path - default value shown but change as appropriate
export FULMEN_TOOLBOX_MINISIGN_KEY="$HOME/.minisign/minisign.key"

# Minisign expects the public key adjacent to the secret key:
#   FULMEN_TOOLBOX_MINISIGN_KEY=/path/to/minisign.key
#   public key=/path/to/minisign.pub
[ -f "${FULMEN_TOOLBOX_MINISIGN_KEY%.key}.pub" ] || echo "⚠️ minisign pubkey missing: ${FULMEN_TOOLBOX_MINISIGN_KEY%.key}.pub"

```

### Phase 1: Automated Setup (AI/CLI friendly)

```bash
# Clean previous release artifacts (avoids stale file accumulation)
make release-clean

# Download release artifacts
make release-download FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG

# Release notes: no step needed; make release-upload stages
# docs/releases/<tag>.md itself and refuses without it.

# (optional) Get image digests for signing
# Defaults to every image in manifests/tools.json (scripts/list-images.sh). Override with FULMEN_TOOLBOX_IMAGES if needed.
make release-digests FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG
```

### Phase 2: Manual Artifact Signing (Human - REQUIRED before upload)

Cosign signing/attestation now runs in CI under the `release-signing` environment (see `docs/operations/ci-cosign-signing.md`). Manual signing is only for checksum artifacts (GPG + minisign).

> **Note:** `make release-upload` will **block** if signatures are missing. Complete all steps below first.

#### Step 2.1: Confirm env vars are set

Required:

- `FULMEN_TOOLBOX_RELEASE_TAG`
- `FULMEN_TOOLBOX_PGP_KEY_ID`
- `FULMEN_TOOLBOX_MINISIGN_KEY`

Optional:

- `FULMEN_TOOLBOX_GPG_HOMEDIR` (recommended if you use multiple keyrings)

#### Step 2.2: Run signing helper (checksums only)

```bash
make release-sign FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG
```

This wraps the interactive signing steps:

- GPG signs `dist/release/SHA256SUMS-*` (passphrase prompts)
- Minisign signs `dist/release/SHA256SUMS-*` (passphrase prompts)

Before any existing signature is touched, `release-sign` checks the operator keys against the release-key pin committed at the tag (the PGP selection must be the pinned key, the minisign key must match its anchor). It signs into a staging directory, verifies the staged signatures against the pin, and only then moves them into `dist/release`. PGP and minisign are both required; there is no partial run.

Verify signatures created:

```bash
ls dist/release/*.asc dist/release/*.minisig
```

### Phase 3: Automated Upload (AI/CLI friendly)

Requires `FULMEN_TOOLBOX_PGP_KEY_ID` and `FULMEN_TOOLBOX_MINISIGN_KEY` env vars from Phase 2.

Recommended verification before upload:

- `make verify-release-key` (verifies exported GPG public key contains no private material)
- `make verify-minisign-key` (verifies minisign public key was exported/copied)
- `make verify-release-digests FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG` (fails if any expected image tag is missing)
- `make release-verify-signatures FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG` (every `SHA256SUMS-*` manifest has exactly one good PGP signature by the pinned signing subkey and a good minisign signature by the pinned minisign key; the keys are read from `keys/expected-fingerprints.txt`, `docs/security/release-signing-keys.asc` and `docs/security/release-minisign.pub` at the release tag, never from `dist/release`, and the exported key assets must match them; also run by `make release-upload`)
- `make release-verify-digests FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG` (every image reference in the signed manifests resolves to its signed digest; `verify-release-digests` above only checks that the tags exist)
- `make release-verify-cosign FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG` (runs `release-verify-digests`, then verifies the cosign signature on the index and on each platform manifest, and each platform's SPDX attestation, for every name the signed manifests list, against the release workflow identity at the tag; reads the SBOMs downloaded by `release-download`)
- `make release-digests FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG` (prints the index digest and each platform manifest digest per image)
- `make release-verify-pin` (the committed release-key pin is self-consistent; CI runs it on every change)

`FULMEN_TOOLBOX_RELEASE_PIN_REF` reads the pin from another ref (for example a tag that predates the pin). `FULMEN_TOOLBOX_RELEASE_TRUST=env` with `FULMEN_TOOLBOX_TRUST_PGP_KEYS` and `FULMEN_TOOLBOX_TRUST_MINISIGN_PUB` (both outside `dist/release`) replaces the pin for key-rotation testing.

#### Step 3.1: Release notes

`make release-upload` copies `docs/releases/$FULMEN_TOOLBOX_RELEASE_TAG.md` into a private temporary directory (removed when it exits), uploads that copy as `release-notes-$FULMEN_TOOLBOX_RELEASE_TAG.md`, checks the uploaded asset against it and uses the same copy as the release description. Nothing is written to `dist/release`. Without the file, with an empty one, or with a symlink in its path, nothing is uploaded and the release stays a draft. `make release-notes` only checks that the file exists.

#### Step 3.2: Export public keys (recommended)

```bash
# Exports:
# - dist/release/fulmen-toolbox-release-signing-key.asc
# - dist/release/fulmenhq-release-signing.pub
#
# NOTE: minisign expects the public key adjacent to the secret key:
#   FULMEN_TOOLBOX_MINISIGN_KEY=/path/to/minisign.key
#   public key=/path/to/minisign.pub
make release-export-keys
```

(These exports are also run automatically by `make release-upload` via Makefile dependencies; this step is here to make the workflow explicit and easier to debug.)

#### Step 3.3: Upload signatures + keys, then publish

```bash
# Uploads signatures, keys and the release notes to the draft GitHub Release
# (automatically exports public keys, verifies the GPG key is safe, and
# verifies every manifest and the notes asset against what was uploaded and
# the manifests against the release-key pin), then publishes the
# release with docs/releases/<tag>.md as its notes and marks it latest
# (prereleases are not marked latest)
make release-upload FULMEN_TOOLBOX_RELEASE_TAG=$FULMEN_TOOLBOX_RELEASE_TAG
```

### Quick Reference

```bash
# Show full workflow help
make release-signing-help
```

## Verification Commands

Document these in release notes for consumers:

### Cosign (keyless)

The release workflow signs and attests, for every image, the multi-arch index digest and each platform manifest the index names. `DIGESTS-<image>` on the release lists them (`index <digest>` and `child <digest> <os>/<arch>`). Verify against the release workflow identity at the tag:

```bash
IDENTITY="https://github.com/fulmenhq/fulmen-toolbox/.github/workflows/release.yml@refs/tags/$FULMEN_TOOLBOX_RELEASE_TAG"
ISSUER="https://token.actions.githubusercontent.com"

cosign verify --certificate-identity "$IDENTITY" --certificate-oidc-issuer "$ISSUER" \
  ghcr.io/fulmenhq/goneat-tools-runner-musl@sha256:<index-or-platform-digest>
```

`scripts/image-digests.sh ghcr.io/fulmenhq/<image>:$FULMEN_TOOLBOX_RELEASE_TAG` prints the same digests from the registry.

### Cosign SBOM (attestation, recommended)

`cosign attest` is the canonical assurance mechanism.

- Note: `--type` is a predicate-type label (string); it must match the value used during attestation.
- Fulmen Toolbox standard: `--type spdxjson` for SPDX-JSON SBOM attestations.
- Attestations are on the **platform manifest** digests (`child` lines in `DIGESTS-<image>`), each with the SBOM of that platform. The index is signed but has no SBOM attestation: one SPDX document cannot describe every platform it names. Verify the index signature, then the platform you run.

```bash
cosign verify-attestation --type spdxjson \
  --certificate-identity "$IDENTITY" --certificate-oidc-issuer "$ISSUER" \
  ghcr.io/fulmenhq/goneat-tools-runner-musl@sha256:<digest>

# Extract the predicate JSON (SPDX) from the attestation:
cosign verify-attestation --type spdxjson \
  --certificate-identity "$IDENTITY" --certificate-oidc-issuer "$ISSUER" \
  ghcr.io/fulmenhq/goneat-tools-runner-musl@sha256:<digest> \
  | jq -r '.payload' \
  | base64 -d \
  | jq -r '.predicate'
```

### GPG and minisign

Take the keys from the repository at the release tag, not from the release assets. Compare `expected-fingerprints.txt` with the fingerprints in [`docs/security/release-signing.md`](docs/security/release-signing.md) before trusting it.

```bash
BASE="https://github.com/fulmenhq/fulmen-toolbox/releases/download/$FULMEN_TOOLBOX_RELEASE_TAG"
KEYS="https://raw.githubusercontent.com/fulmenhq/fulmen-toolbox/$FULMEN_TOOLBOX_RELEASE_TAG"
M=SHA256SUMS-goneat-tools-runner-musl

curl -LO "$BASE/$M"
curl -LO "$BASE/$M.asc"
curl -LO "$BASE/$M.minisig"
curl -L -o expected-fingerprints.txt "$KEYS/keys/expected-fingerprints.txt"
curl -L -o release-signing-keys.asc "$KEYS/docs/security/release-signing-keys.asc"
curl -L -o release-minisign.pub "$KEYS/docs/security/release-minisign.pub"
curl -L -o verify-release-pgp.sh "$KEYS/scripts/verify-release-pgp.sh"

# PGP: throwaway keyring; one good, unexpired, unrevoked signature by the pinned signing subkey
bash verify-release-pgp.sh expected-fingerprints.txt release-signing-keys.asc "$M.asc" "$M"

# Minisign: the trusted comment names the image and version
minisign -Vm "$M" -p release-minisign.pub
```

From a checkout, `make release-verify-signatures FULMEN_TOOLBOX_RELEASE_TAG=<tag>` checks every manifest in `dist/release` the same way.

## Post-release

- [ ] The release is published (not a draft), marked latest unless it is a prerelease, and has every asset: per image `SHA256SUMS-<image>` with `.asc` and `.minisig`, `DIGESTS-<image>` and one SBOM per platform, plus the two public keys and the release notes.
- [ ] Verify from a fresh download, not the signing directory: `make release-clean`, `make release-download`, then `make release-verify-cosign` (PGP and minisign against the pin at the tag, every image reference against its signed digest, cosign signatures and attestations for every published name).
- [ ] Pull the published runner images by tag and run the runner tests against them (`scripts/test-runner-go.sh`, `test-runner-python.sh`, `test-runner-rust.sh` with `ghcr.io/fulmenhq/<image>:<tag>`). The Go test runs as uid 1001 as well as the image user; CI jobs often run with `--user 1001:1001`.
- [ ] Update README badges if needed
- [ ] Announce release in relevant channels
- [ ] Open follow-up issue/PR for dependency/tool bumps if needed

## Notes

- **GHCR Auth (CI)**: Prefer `GITHUB_TOKEN` with workflow `permissions: packages: write` (no long-lived secrets).
  - If GHCR operations fail due to org policy, fix the org/repo Actions/Packages settings rather than introducing a classic PAT.
  - Classic PATs are still useful for local troubleshooting and `gh api` queries; use `read:packages`/`write:packages` as needed and avoid `repo` scope for GHCR-only usage.
  - Fine-grained PATs don't support packages yet.
  - Classic PAT UI workaround (pre-fills scopes; keeps `repo` unchecked/editable):
    - https://github.com/settings/tokens/new?scopes=write:packages
    - https://github.com/settings/tokens/new?scopes=write:packages,read:packages
    - https://github.com/settings/tokens/new?scopes=write:packages,read:packages,delete:packages
  - If you use the plain `https://github.com/settings/tokens/new` flow, GitHub may auto-select `repo` depending on UI state/policy.
  - Minimal local login (for troubleshooting):

    ```bash
    export FULMEN_TOOLBOX_GHCR_TOKEN=ghp_...
    # Username must match the PAT owner
    echo "$FULMEN_TOOLBOX_GHCR_TOKEN" | docker login ghcr.io -u <pat-owner-username> --password-stdin
    ```

- **Multiple Signing Subkeys**: Use `!` suffix on GPG key ID (e.g., `485823223AF!`) to force specific subkey.
- **Cosign approvals**: CI signing is gated once via the `release-signing` environment; local cosign prompts only apply if you opt into manual cosign.
