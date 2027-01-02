#!/usr/bin/env bash
#
# validate-pins.sh
# Ensure Dockerfiles contain the pinned versions declared in manifests/tools.json.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT/manifests/tools.json"

if [ ! -f "$MANIFEST" ]; then
	echo "Manifest not found: $MANIFEST" >&2
	exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
	echo "jq is required to validate pins (install jq or run via goneat-tools image)" >&2
	exit 1
fi

get_version() {
	local name="$1" image="$2"
	jq -r --arg name "$name" --arg image "$image" '
    (.tools[] | select(.name == $name and (.images | index($image))) | .version) // empty
  ' "$MANIFEST"
}

get_note_match() {
	local name="$1" image="$2" pattern="$3"
	jq -r --arg name "$name" --arg image "$image" --arg re "$pattern" '
    (.tools[] | select(.name == $name and (.images | index($image))) | .notes | capture("(?<m>" + $re + ")") | .m) // empty
  ' "$MANIFEST"
}

check_go_toolchains() {
	# Two Go toolchains per runner: GO_VERSION (/opt/go, default) built by
	# GO_IMAGE, and GO_SEED_VERSION (pre-loaded) whose patch GO_LINT_IMAGE carries.
	local df="$1" label="$2" image="$3" builder_name="$4" lint_name="$5" rc=0
	local builder gover lint seed h1_amd64 h1_arm64
	builder=$(get_version "$builder_name" "$image")
	gover=$(get_version "go" "$image")
	lint=$(get_version "$lint_name" "$image")
	seed=$(get_version "go-seed-toolchain" "$image")
	h1_amd64=$(get_note_match "go-seed-toolchain" "$image" "linux-amd64 h1:[A-Za-z0-9+/]+=*")
	h1_arm64=$(get_note_match "go-seed-toolchain" "$image" "linux-arm64 h1:[A-Za-z0-9+/]+=*")
	if [ -z "$lint" ] || [ -z "$seed" ] || [ -z "$h1_amd64" ] || [ -z "$h1_arm64" ]; then
		echo "❌ Missing manifest entry for $lint_name or go-seed-toolchain (hashes) ($label)"
		return 1
	fi
	check_pin "$df" "$label golangci-lint builder" "ARG GO_LINT_IMAGE=${lint}" || rc=1
	check_pin "$df" "$label seed go toolchain" "ARG GO_SEED_VERSION=${seed}" || rc=1
	check_pin "$df" "$label seed toolchain amd64 hash" "ARG GO_SEED_H1_AMD64=${h1_amd64#linux-amd64 }" || rc=1
	check_pin "$df" "$label seed toolchain arm64 hash" "ARG GO_SEED_H1_ARM64=${h1_arm64#linux-arm64 }" || rc=1
	case "$builder" in
	"golang:${gover}-"*) ;;
	*)
		echo "❌ $label: GO_IMAGE ($builder) must carry GO_VERSION $gover"
		rc=1
		;;
	esac
	case "$lint" in
	"golang:${seed}-"*) ;;
	*)
		echo "❌ $label: GO_LINT_IMAGE ($lint) must carry GO_SEED_VERSION $seed"
		rc=1
		;;
	esac
	return "$rc"
}

check_pin() {
	local file="$1" label="$2" needle="$3"
	# ARG declarations must match the whole line, so an appended character
	# fails; package pins inside RUN lines are matched as substrings.
	local mode=-qF
	case "$needle" in "ARG "*) mode=-qxF ;; esac
	if ! grep "$mode" -- "$needle" "$file"; then
		echo "❌ $label: missing pin \"$needle\" in $file"
		return 1
	fi
	return 0
}

fail=0

# sbom-tools pins
sbom_df="$ROOT/images/sbom-tools/Dockerfile"
sbom_alpine=$(get_version "alpine-base" "sbom-tools-slim-musl")
sbom_syft=$(get_version "syft" "sbom-tools-slim-musl")
sbom_grype=$(get_version "grype" "sbom-tools-slim-musl")
sbom_trivy=$(get_version "trivy" "sbom-tools-slim-musl")
sbom_jq=$(get_version "jq" "sbom-tools-slim-musl")
sbom_yq=$(get_version "yq-go" "sbom-tools-slim-musl")
sbom_git=$(get_version "git" "sbom-tools-runner-musl")
sbom_curl=$(get_version "curl" "sbom-tools-runner-musl")
sbom_shellsentry=$(get_version "shellsentry" "sbom-tools-runner-musl")
sbom_go=$(get_version "golang-builder" "sbom-tools-runner-musl")

for name in sbom_alpine sbom_syft sbom_grype sbom_trivy sbom_jq sbom_yq sbom_git sbom_curl sbom_shellsentry; do
	if [ -z "${!name:-}" ]; then
		echo "❌ Missing manifest entry for ${name#sbom_}"
		fail=1
	fi
done

check_pin "$sbom_df" "sbom-tools base image" "ARG ALPINE_IMAGE=${sbom_alpine}" || fail=1
check_pin "$sbom_df" "sbom-tools syft" "ARG SYFT_VERSION=${sbom_syft}" || fail=1
check_pin "$sbom_df" "sbom-tools grype" "ARG GRYPE_VERSION=${sbom_grype}" || fail=1
check_pin "$sbom_df" "sbom-tools trivy" "ARG TRIVY_VERSION=${sbom_trivy}" || fail=1
check_pin "$sbom_df" "sbom-tools jq" "ARG JQ_VERSION=${sbom_jq}" || fail=1
check_pin "$sbom_df" "sbom-tools yq-go" "ARG YQ_VERSION=${sbom_yq}" || fail=1
check_pin "$sbom_df" "sbom-tools git" "ARG GIT_VERSION=${sbom_git}" || fail=1
check_pin "$sbom_df" "sbom-tools curl" "ARG CURL_VERSION=${sbom_curl}" || fail=1
check_pin "$sbom_df" "sbom-tools shellsentry" "ARG SHELLSENTRY_VERSION=${sbom_shellsentry}" || fail=1
if [ -z "${sbom_go}" ]; then
	echo "❌ Missing manifest entry for sbom-tools golang builder"
	fail=1
else
	check_pin "$sbom_df" "sbom-tools golang builder" "ARG GO_IMAGE=${sbom_go}" || fail=1
fi

# sbom-tools-glibc pins
sbom_glibc_df="$ROOT/images/sbom-tools-glibc/Dockerfile"
sbom_glibc_base=$(get_version "debian-base" "sbom-tools-runner-glibc")
sbom_glibc_syft=$(get_version "syft" "sbom-tools-runner-glibc")
sbom_glibc_grype=$(get_version "grype" "sbom-tools-runner-glibc")
sbom_glibc_trivy=$(get_version "trivy" "sbom-tools-runner-glibc")
sbom_glibc_jq=$(get_version "jq" "sbom-tools-runner-glibc")
sbom_glibc_yq=$(get_version "yq-go" "sbom-tools-runner-glibc")
sbom_glibc_shellsentry=$(get_version "shellsentry" "sbom-tools-runner-glibc")
sbom_glibc_go=$(get_version "golang-builder-glibc" "sbom-tools-runner-glibc")

for name in sbom_glibc_base sbom_glibc_syft sbom_glibc_grype sbom_glibc_trivy sbom_glibc_jq sbom_glibc_yq sbom_glibc_shellsentry; do
	if [ -z "${!name:-}" ]; then
		echo "❌ Missing manifest entry for ${name#sbom_glibc_}"
		fail=1
	fi
done

check_pin "$sbom_glibc_df" "sbom-tools-glibc base image" "ARG DEBIAN_IMAGE=${sbom_glibc_base}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc syft" "ARG SYFT_VERSION=${sbom_glibc_syft}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc grype" "ARG GRYPE_VERSION=${sbom_glibc_grype}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc trivy" "ARG TRIVY_VERSION=${sbom_glibc_trivy}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc jq" "ARG JQ_VERSION=${sbom_glibc_jq}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc yq-go" "ARG YQ_VERSION=${sbom_glibc_yq}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc shellsentry" "ARG SHELLSENTRY_VERSION=${sbom_glibc_shellsentry}" || fail=1
if [ -z "${sbom_glibc_go}" ]; then
	echo "❌ Missing manifest entry for sbom-tools-glibc golang builder"
	fail=1
else
	check_pin "$sbom_glibc_df" "sbom-tools-glibc golang builder" "ARG GO_IMAGE=${sbom_glibc_go}" || fail=1
fi

# goneat-tools pins
goneat_df="$ROOT/images/goneat-tools/Dockerfile"
goneat_node=$(get_version "node-base" "goneat-tools-slim-musl")
goneat_go=$(get_version "golang-builder" "goneat-tools-slim-musl")
goneat_prettier=$(get_version "prettier" "goneat-tools-slim-musl")
goneat_biome=$(get_version "biome" "goneat-tools-slim-musl")
goneat_npm=$(get_version "npm" "goneat-tools-slim-musl")
goneat_yamlfmt=$(get_version "yamlfmt" "goneat-tools-slim-musl")
goneat_shfmt=$(get_version "shfmt" "goneat-tools-slim-musl")
goneat_checkmake=$(get_version "checkmake" "goneat-tools-slim-musl")
goneat_actionlint=$(get_version "actionlint" "goneat-tools-slim-musl")
goneat_jq=$(get_version "jq" "goneat-tools-slim-musl")
goneat_yq=$(get_version "yq-go" "goneat-tools-slim-musl")
goneat_ripgrep=$(get_version "ripgrep" "goneat-tools-slim-musl")
goneat_taplo=$(get_version "taplo" "goneat-tools-slim-musl")
goneat_minisign=$(get_version "minisign" "goneat-tools-slim-musl")
goneat_goneat=$(get_version "goneat" "goneat-tools-slim-musl")
goneat_sfetch=$(get_version "sfetch" "goneat-tools-slim-musl")
goneat_shellsentry=$(get_version "shellsentry" "goneat-tools-runner-musl")
goneat_bash=$(get_version "bash" "goneat-tools-runner-musl")
goneat_libssl=$(get_version "libssl3" "goneat-tools-slim-musl")
goneat_libcrypto=$(get_version "libcrypto3" "goneat-tools-slim-musl")
goneat_git=$(get_version "git" "goneat-tools-runner-musl")
goneat_curl=$(get_version "curl" "goneat-tools-runner-musl")
goneat_ruff=$(get_version "ruff" "goneat-tools-runner-musl")
goneat_gover=$(get_version "go" "goneat-tools-runner-musl")
goneat_rust=$(get_version "rustc" "goneat-tools-runner-musl")
goneat_pytest=$(get_version "pytest" "goneat-tools-runner-musl")
goneat_golangci=$(get_version "golangci-lint" "goneat-tools-runner-musl")

for name in goneat_node goneat_go goneat_prettier goneat_biome goneat_npm goneat_yamlfmt goneat_shfmt goneat_checkmake goneat_actionlint goneat_jq goneat_yq goneat_ripgrep goneat_taplo goneat_bash goneat_libssl goneat_libcrypto goneat_git goneat_curl goneat_minisign goneat_goneat goneat_sfetch goneat_shellsentry goneat_ruff goneat_gover goneat_rust goneat_pytest goneat_golangci; do
	if [ -z "${!name:-}" ]; then
		echo "❌ Missing manifest entry for ${name#goneat_}"
		fail=1
	fi
done

check_pin "$goneat_df" "goneat-tools node base" "ARG NODE_IMAGE=${goneat_node}" || fail=1
check_pin "$goneat_df" "goneat-tools golang builder" "ARG GO_IMAGE=${goneat_go}" || fail=1
check_pin "$goneat_df" "goneat-tools prettier" "ARG PRETTIER_VERSION=${goneat_prettier}" || fail=1
check_pin "$goneat_df" "goneat-tools biome" "ARG BIOME_VERSION=${goneat_biome}" || fail=1
check_pin "$goneat_df" "goneat-tools npm" "ARG NPM_VERSION=${goneat_npm}" || fail=1
goneat_npm_integrity=$(get_note_match "npm" "goneat-tools-slim-musl" "sha512-[A-Za-z0-9+/=]+")
goneat_uv_hashes=$(get_note_match "uv" "goneat-tools-runner-musl" "[0-9a-f]{64}( [0-9a-f]{64})*")
if [ -z "${goneat_npm_integrity}" ] || [ -z "${goneat_uv_hashes}" ]; then
	echo "❌ Missing npm integrity or uv wheel hashes in manifest notes (goneat)"
	fail=1
fi
check_pin "$goneat_df" "goneat npm integrity" "ARG NPM_INTEGRITY=${goneat_npm_integrity}" || fail=1
check_pin "$goneat_df" "goneat uv wheel hashes" "ARG UV_WHEEL_SHA256=\"${goneat_uv_hashes}\"" || fail=1
check_pin "$goneat_df" "goneat-tools yamlfmt" "ARG YAMLFMT_VERSION=${goneat_yamlfmt}" || fail=1
check_pin "$goneat_df" "goneat-tools shfmt" "ARG SHFMT_VERSION=${goneat_shfmt}" || fail=1
check_pin "$goneat_df" "goneat-tools checkmake" "ARG CHECKMAKE_VERSION=${goneat_checkmake}" || fail=1
check_pin "$goneat_df" "goneat-tools actionlint" "ARG ACTIONLINT_VERSION=${goneat_actionlint}" || fail=1
check_pin "$goneat_df" "goneat-tools jq" "ARG JQ_VERSION=${goneat_jq}" || fail=1
check_pin "$goneat_df" "goneat-tools yq-go" "ARG YQ_VERSION=${goneat_yq}" || fail=1
check_pin "$goneat_df" "goneat-tools ripgrep" "ARG RIPGREP_VERSION=${goneat_ripgrep}" || fail=1
check_pin "$goneat_df" "goneat-tools taplo" "ARG TAPLO_VERSION=${goneat_taplo}" || fail=1
check_pin "$goneat_df" "goneat-tools bash" "ARG BASH_VERSION=${goneat_bash}" || fail=1
check_pin "$goneat_df" "goneat-tools libssl3 security pin" "ARG LIBSSL_VERSION=${goneat_libssl}" || fail=1
check_pin "$goneat_df" "goneat-tools libcrypto3 security pin" "ARG LIBCRYPTO_VERSION=${goneat_libcrypto}" || fail=1
check_pin "$goneat_df" "goneat-tools git" "ARG GIT_VERSION=${goneat_git}" || fail=1
check_pin "$goneat_df" "goneat-tools curl" "ARG CURL_VERSION=${goneat_curl}" || fail=1
check_pin "$goneat_df" "goneat-tools minisign" "ARG MINISIGN_VERSION=${goneat_minisign}" || fail=1
check_pin "$goneat_df" "goneat-tools goneat" "ARG GONEAT_VERSION=${goneat_goneat}" || fail=1
check_pin "$goneat_df" "goneat-tools sfetch" "ARG SFETCH_VERSION=${goneat_sfetch}" || fail=1
check_pin "$goneat_df" "goneat-tools shellsentry" "ARG SHELLSENTRY_VERSION=${goneat_shellsentry}" || fail=1
check_pin "$goneat_df" "goneat-tools ruff" "ARG RUFF_VERSION=${goneat_ruff}" || fail=1
# The Go toolchain shipped at /opt/go. Kept in lockstep with GO_IMAGE (see the
# GO_IMAGE <-> GO_VERSION rule); unchecked until v0.5.0, during which the
# manifest silently drifted to 1.26.2 while the Dockerfiles carried 1.26.4.
check_pin "$goneat_df" "goneat-tools go toolchain" "ARG GO_VERSION=${goneat_gover}" || fail=1
check_pin "$goneat_df" "goneat-tools rust toolchain" "ARG RUST_VERSION=${goneat_rust}" || fail=1
check_pin "$goneat_df" "goneat-tools pytest" "ARG PYTEST_VERSION=${goneat_pytest}" || fail=1
check_pin "$goneat_df" "goneat-tools golangci-lint" "ARG GOLANGCI_LINT_VERSION=${goneat_golangci}" || fail=1
check_go_toolchains "$goneat_df" "goneat-tools" "goneat-tools-runner-musl" "golang-builder" "golang-lint-builder" || fail=1

# goneat-tools-glibc pins
goneat_glibc_df="$ROOT/images/goneat-tools-glibc/Dockerfile"
goneat_glibc_node=$(get_version "node-base-glibc" "goneat-tools-runner-glibc")
goneat_glibc_go=$(get_version "golang-builder-glibc" "goneat-tools-runner-glibc")
goneat_glibc_prettier=$(get_version "prettier" "goneat-tools-runner-glibc")
goneat_glibc_biome=$(get_version "biome" "goneat-tools-runner-glibc")
goneat_glibc_npm=$(get_version "npm" "goneat-tools-runner-glibc")
goneat_glibc_yamlfmt=$(get_version "yamlfmt" "goneat-tools-runner-glibc")
goneat_glibc_shfmt=$(get_version "shfmt" "goneat-tools-runner-glibc")
goneat_glibc_checkmake=$(get_version "checkmake" "goneat-tools-runner-glibc")
goneat_glibc_actionlint=$(get_version "actionlint" "goneat-tools-runner-glibc")
goneat_glibc_jq=$(get_version "jq" "goneat-tools-runner-glibc")
goneat_glibc_yq=$(get_version "yq-go" "goneat-tools-runner-glibc")
goneat_glibc_ripgrep=$(get_version "ripgrep" "goneat-tools-runner-glibc")
goneat_glibc_taplo=$(get_version "taplo" "goneat-tools-runner-glibc")
goneat_glibc_minisign=$(get_version "minisign" "goneat-tools-runner-glibc")
goneat_glibc_goneat=$(get_version "goneat" "goneat-tools-runner-glibc")
goneat_glibc_sfetch=$(get_version "sfetch" "goneat-tools-runner-glibc")
goneat_glibc_shellsentry=$(get_version "shellsentry" "goneat-tools-runner-glibc")
goneat_glibc_ruff=$(get_version "ruff" "goneat-tools-runner-glibc")
goneat_glibc_gover=$(get_version "go" "goneat-tools-runner-glibc")
goneat_glibc_rust=$(get_version "rustc" "goneat-tools-runner-glibc")
goneat_glibc_pytest=$(get_version "pytest" "goneat-tools-runner-glibc")
goneat_glibc_golangci=$(get_version "golangci-lint" "goneat-tools-runner-glibc")

for name in goneat_glibc_node goneat_glibc_go goneat_glibc_prettier goneat_glibc_biome goneat_glibc_npm goneat_glibc_yamlfmt goneat_glibc_shfmt goneat_glibc_checkmake goneat_glibc_actionlint goneat_glibc_jq goneat_glibc_yq goneat_glibc_ripgrep goneat_glibc_taplo goneat_glibc_minisign goneat_glibc_goneat goneat_glibc_sfetch goneat_glibc_shellsentry goneat_glibc_ruff goneat_glibc_gover goneat_glibc_rust goneat_glibc_pytest goneat_glibc_golangci; do
	if [ -z "${!name:-}" ]; then
		echo "❌ Missing manifest entry for ${name#goneat_glibc_}"
		fail=1
	fi
done

check_pin "$goneat_glibc_df" "goneat-tools-glibc node base" "ARG NODE_IMAGE=${goneat_glibc_node}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc golang builder" "ARG GO_IMAGE=${goneat_glibc_go}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc prettier" "ARG PRETTIER_VERSION=${goneat_glibc_prettier}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc biome" "ARG BIOME_VERSION=${goneat_glibc_biome}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc npm" "ARG NPM_VERSION=${goneat_glibc_npm}" || fail=1
goneat_glibc_npm_integrity=$(get_note_match "npm" "goneat-tools-runner-glibc" "sha512-[A-Za-z0-9+/=]+")
goneat_glibc_uv_hashes=$(get_note_match "uv" "goneat-tools-runner-glibc" "[0-9a-f]{64}( [0-9a-f]{64})*")
if [ -z "${goneat_glibc_npm_integrity}" ] || [ -z "${goneat_glibc_uv_hashes}" ]; then
	echo "❌ Missing npm integrity or uv wheel hashes in manifest notes (goneat_glibc)"
	fail=1
fi
check_pin "$goneat_glibc_df" "goneat_glibc npm integrity" "ARG NPM_INTEGRITY=${goneat_glibc_npm_integrity}" || fail=1
check_pin "$goneat_glibc_df" "goneat_glibc uv wheel hashes" "ARG UV_WHEEL_SHA256=\"${goneat_glibc_uv_hashes}\"" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc yamlfmt" "ARG YAMLFMT_VERSION=${goneat_glibc_yamlfmt}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc shfmt" "ARG SHFMT_VERSION=${goneat_glibc_shfmt}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc checkmake" "ARG CHECKMAKE_VERSION=${goneat_glibc_checkmake}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc actionlint" "ARG ACTIONLINT_VERSION=${goneat_glibc_actionlint}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc jq" "ARG JQ_VERSION=${goneat_glibc_jq}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc yq-go" "ARG YQ_VERSION=${goneat_glibc_yq}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc ripgrep" "ARG RIPGREP_VERSION=${goneat_glibc_ripgrep}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc taplo" "ARG TAPLO_VERSION=${goneat_glibc_taplo}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc minisign" "ARG MINISIGN_VERSION=${goneat_glibc_minisign}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc goneat" "ARG GONEAT_VERSION=${goneat_glibc_goneat}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc sfetch" "ARG SFETCH_VERSION=${goneat_glibc_sfetch}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc shellsentry" "ARG SHELLSENTRY_VERSION=${goneat_glibc_shellsentry}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc ruff" "ARG RUFF_VERSION=${goneat_glibc_ruff}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc go toolchain" "ARG GO_VERSION=${goneat_glibc_gover}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc rust toolchain" "ARG RUST_VERSION=${goneat_glibc_rust}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc pytest" "ARG PYTEST_VERSION=${goneat_glibc_pytest}" || fail=1
check_pin "$goneat_glibc_df" "goneat-tools-glibc golangci-lint" "ARG GOLANGCI_LINT_VERSION=${goneat_glibc_golangci}" || fail=1
check_go_toolchains "$goneat_glibc_df" "goneat-tools-glibc" "goneat-tools-runner-glibc" "golang-builder-glibc" "golang-lint-builder-glibc" || fail=1

# apt security pins (glibc runners) — inline-pinned in the apt install line,
# not an ARG. Presence enforced here; availability enforced by validate-apt-pins.sh.
libgnutls30_ver=$(get_version "libgnutls30" "goneat-tools-runner-glibc")
if [ -z "${libgnutls30_ver:-}" ]; then
	echo "❌ Missing manifest entry for libgnutls30"
	fail=1
fi
check_pin "$goneat_glibc_df" "goneat-tools-glibc libgnutls30 security pin" "libgnutls30=${libgnutls30_ver}" || fail=1
check_pin "$sbom_glibc_df" "sbom-tools-glibc libgnutls30 security pin" "libgnutls30=${libgnutls30_ver}" || fail=1

apt_ver=$(get_version "apt" "goneat-tools-runner-glibc")
libapt_ver=$(get_version "libapt-pkg6.0" "goneat-tools-runner-glibc")
if [ -z "${apt_ver:-}" ] || [ -z "${libapt_ver:-}" ]; then
	echo "❌ Missing manifest entry for apt or libapt-pkg6.0"
	fail=1
fi
for df in "$goneat_glibc_df" "$sbom_glibc_df"; do
	check_pin "$df" "apt security pin" "apt=${apt_ver}" || fail=1
	check_pin "$df" "libapt-pkg6.0 security pin" "libapt-pkg6.0=${libapt_ver}" || fail=1
done

musl_ver=$(get_version "musl" "goneat-tools-slim-musl")
musl_utils_ver=$(get_version "musl-utils" "goneat-tools-slim-musl")
if [ -z "${musl_ver:-}" ] || [ -z "${musl_utils_ver:-}" ]; then
	echo "❌ Missing manifest entry for musl or musl-utils"
	fail=1
fi
check_pin "$goneat_df" "goneat-tools musl security pin" "ARG MUSL_VERSION=${musl_ver}" || fail=1
if [ "${musl_ver}" != "${musl_utils_ver}" ]; then
	echo "❌ musl (${musl_ver}) and musl-utils (${musl_utils_ver}) manifest versions differ"
	fail=1
fi

zlib_ver=$(get_version "zlib" "goneat-tools-slim-musl")
if [ -z "${zlib_ver:-}" ]; then
	echo "❌ Missing manifest entry for zlib"
	fail=1
fi
check_pin "$goneat_df" "goneat-tools zlib security pin" "ARG ZLIB_VERSION=${zlib_ver}" || fail=1

sqlite_libs_ver=$(get_version "sqlite-libs" "goneat-tools-runner-musl")
if [ -z "${sqlite_libs_ver:-}" ]; then
	echo "❌ Missing manifest entry for sqlite-libs"
	fail=1
fi
check_pin "$goneat_df" "goneat-tools sqlite-libs security pin" "ARG SQLITE_LIBS_VERSION=${sqlite_libs_ver}" || fail=1

# busybox security pins (musl images) — one ARG drives busybox, busybox-binsh
# and ssl_client, so all three manifest rows must agree per image family.
for fam in "goneat-tools:$goneat_df" "sbom-tools:$sbom_df"; do
	fam_name="${fam%%:*}"
	fam_df="${fam#*:}"
	bb_ver=$(get_version "busybox" "${fam_name}-slim-musl")
	if [ -z "${bb_ver:-}" ]; then
		echo "❌ Missing manifest entry for busybox (${fam_name})"
		fail=1
		continue
	fi
	for bb_pkg in busybox-binsh ssl_client; do
		if [ "$(get_version "$bb_pkg" "${fam_name}-slim-musl")" != "$bb_ver" ]; then
			echo "❌ ${bb_pkg} manifest version differs from busybox ${bb_ver} (${fam_name})"
			fail=1
		fi
	done
	check_pin "$fam_df" "${fam_name} busybox security pin" "ARG BUSYBOX_VERSION=${bb_ver}" || fail=1
done

# Debian bookworm-security pins (glibc runners), inline in the apt install line.
for apt_pkg in libpam0g libpam-modules libpam-modules-bin libpam-runtime libzstd1 zlib1g bsdutils libblkid1 libmount1 libsmartcols1 libuuid1 mount util-linux util-linux-extra libexpat1 login passwd; do
	apt_pkg_ver=$(get_version "$apt_pkg" "goneat-tools-runner-glibc")
	if [ -z "${apt_pkg_ver:-}" ]; then
		echo "❌ Missing manifest entry for ${apt_pkg}"
		fail=1
		continue
	fi
	for df in "$goneat_glibc_df" "$sbom_glibc_df"; do
		check_pin "$df" "${apt_pkg} security pin" "${apt_pkg}=${apt_pkg_ver}" || fail=1
	done
done

# trivy release-binary checksums (sbom-tools images) — recorded in the manifest notes.
trivy_sha_amd64=$(get_note_match "trivy" "sbom-tools-runner-musl" "Linux-64bit [0-9a-f]{64}")
trivy_sha_arm64=$(get_note_match "trivy" "sbom-tools-runner-musl" "Linux-ARM64 [0-9a-f]{64}")
if [ -z "${trivy_sha_amd64}" ] || [ -z "${trivy_sha_arm64}" ]; then
	echo "❌ Missing trivy sha256 in manifest notes"
	fail=1
fi
for df in "$sbom_df" "$sbom_glibc_df"; do
	check_pin "$df" "trivy sha256 amd64" "ARG TRIVY_SHA256_AMD64=${trivy_sha_amd64#Linux-64bit }" || fail=1
	check_pin "$df" "trivy sha256 arm64" "ARG TRIVY_SHA256_ARM64=${trivy_sha_arm64#Linux-ARM64 }" || fail=1
done

# yq release-binary checksums (glibc runners) — recorded in the manifest notes.
yq_sha_amd64=$(get_note_match "yq-go" "goneat-tools-runner-glibc" "amd64 [0-9a-f]{64}")
yq_sha_arm64=$(get_note_match "yq-go" "goneat-tools-runner-glibc" "arm64 [0-9a-f]{64}")
if [ -z "${yq_sha_amd64}" ] || [ -z "${yq_sha_arm64}" ]; then
	echo "❌ Missing yq sha256 in manifest notes (glibc)"
	fail=1
fi
for df in "$goneat_glibc_df" "$sbom_glibc_df"; do
	check_pin "$df" "yq sha256 amd64" "ARG YQ_SHA256_AMD64=${yq_sha_amd64#amd64 }" || fail=1
	check_pin "$df" "yq sha256 arm64" "ARG YQ_SHA256_ARM64=${yq_sha_arm64#arm64 }" || fail=1
done

gpg_ver=$(get_version "gpg" "goneat-tools-runner-glibc")
if [ -z "${gpg_ver:-}" ]; then
	echo "❌ Missing manifest entry for gpg"
	fail=1
fi
check_pin "$goneat_glibc_df" "goneat-tools-glibc gpg pin" "gpg=${gpg_ver}" || fail=1

gpg_agent_ver=$(get_version "gpg-agent" "goneat-tools-runner-glibc")
if [ -z "${gpg_agent_ver:-}" ]; then
	echo "❌ Missing manifest entry for gpg-agent"
	fail=1
fi
check_pin "$goneat_glibc_df" "goneat-tools-glibc gpg-agent pin" "gpg-agent=${gpg_agent_ver}" || fail=1

if [ "$fail" -ne 0 ]; then
	echo "Pin validation failed."
	exit 1
fi

echo "All pins validated against manifests/tools.json."
