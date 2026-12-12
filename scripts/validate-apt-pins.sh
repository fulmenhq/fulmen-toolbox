#!/usr/bin/env bash
#
# validate-apt-pins.sh
# Verify that APT package versions pinned in manifests/tools.json
# are actually available in the Debian package repositories (incl. the
# bookworm-security repo).
#
# This is the apt analog of validate-apk-pins.sh. It catches the same drift
# class that bit the alpine pins in v0.4.2: a security-patched package version
# (e.g. libgnutls30 3.7.9-2+deb12u7) that we pin deterministically can be
# rotated out of the repo by a newer point release, which would otherwise only
# surface as a hard `apt-get install` failure deep in a 15-minute build.
#
# It also emits an informational hint when a *newer* candidate than the pin is
# available, so security pins don't silently fall behind upstream.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT/manifests/tools.json"

if [ ! -f "$MANIFEST" ]; then
	echo "Manifest not found: $MANIFEST" >&2
	exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
	echo "jq is required (install jq or run via goneat-tools image)" >&2
	exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
	echo "docker is required to validate APT pins" >&2
	exit 1
fi

echo "Validating APT package availability..."

# dockerfile_arg <dockerfile> <name>: print the default of ARG <name>.
dockerfile_arg() {
	local value
	value=$(sed -n "s/^ARG $2=//p" "$1" | head -n1)
	if [ -z "$value" ]; then
		echo "ARG $2 not found in $1" >&2
		exit 1
	fi
	printf '%s\n' "$value"
}

# Check against the digest-pinned base of each glibc runner's runtime stage,
# not floating tags, so a new Debian point release behind a tag does not
# change which repository is queried. goneat-tools-runner-glibc runs on
# NODE_IMAGE (its slim stage); sbom-tools-runner-glibc runs on DEBIAN_IMAGE.
GONEAT_GLIBC_BASE=$(dockerfile_arg "$ROOT/images/goneat-tools-glibc/Dockerfile" NODE_IMAGE)
SBOM_GLIBC_BASE=$(dockerfile_arg "$ROOT/images/sbom-tools-glibc/Dockerfile" DEBIAN_IMAGE)

# Version-table lines are " *** <version> <priority> [...]" (installed) or
# "     <version> <priority> [...]"; apt 2.7+ may append "(phased N%)".
# Source lines ("500 http://...", "100 /var/lib/dpkg/status") never have a
# numeric second field.
# shellcheck disable=SC2016 # awk program; $ fields expand in awk, not here
POLICY_AWK='
$1 == "Candidate:" { print p, "candidate", $2; next }
$1 == "Version" && $2 == "table:" { table = 1; next }
table && $1 == "***" && NF >= 3 && $3 ~ /^[0-9]+$/ { print p, "version", $2; next }
table && NF >= 2 && $2 ~ /^[0-9]+$/ { print p, "version", $1 }
'

fail=0
checked=0

for image_filter in goneat-tools-runner-glibc sbom-tools-runner-glibc; do
	case "$image_filter" in
	goneat-tools-runner-glibc) debian_img="$GONEAT_GLIBC_BASE" ;;
	sbom-tools-runner-glibc) debian_img="$SBOM_GLIBC_BASE" ;;
	esac

	# Get apt-sourced pins applicable to this image.
	packages=$(jq -r --arg img "$image_filter" '
    .tools[]
    | select(.source == "apt")
    | select(.images | index($img))
    | "\(.name)=\(.version)"
  ' "$MANIFEST" | sort -u)

	if [ -z "$packages" ]; then
		continue
	fi
	names=$(printf '%s\n' "$packages" | sed 's/=.*//' | tr '\n' ' ')

	for platform in linux/amd64 linux/arm64; do
		echo "  Checking $image_filter against $debian_img ($platform)..."

		# One container per base and platform: apt-get update once, then print
		# each package's candidate and every version in its version table as
		# "<pkg> candidate <v>" and "<pkg> version <v>" lines.
		# --platform selects the index; do not follow DOCKER_DEFAULT_PLATFORM.
		policy=$(docker run --rm --platform "$platform" \
			-e PKGS="$names" -e POLICY_AWK="$POLICY_AWK" "$debian_img" sh -c '
			apt-get update >/dev/null 2>&1 || exit 3
			for p in $PKGS; do
				apt-cache policy "$p" | awk -v p="$p" "$POLICY_AWK" || exit 4
			done' 2>/dev/null) || {
				echo "    ❌ apt-get update or apt-cache failed in $debian_img ($platform)"
				fail=1
				continue
			}

		for pkg_spec in $packages; do
			pkg_name="${pkg_spec%%=*}"
			pkg_version="${pkg_spec#*=}"
			checked=$((checked + 1))
			candidate=$(printf '%s\n' "$policy" | awk -v p="$pkg_name" '$1 == p && $2 == "candidate" { print $3; exit }')

			# Exact match against the version table, not a substring of the output.
			if printf '%s\n' "$policy" | awk -v p="$pkg_name" -v v="$pkg_version" '$1 == p && $2 == "version" && $3 == v { found = 1 } END { exit !found }'; then
				echo "    ✓ $pkg_name=$pkg_version ($platform)"
				# Informational: flag if a newer candidate than the pin exists.
				if [ -n "$candidate" ] && [ "$candidate" != "$pkg_version" ]; then
					echo "       ℹ newer candidate available: $candidate (pinned: $pkg_version) — review for security relevance"
				fi
			else
				echo "    ❌ $pkg_name=$pkg_version not available ($platform)"
				if [ -n "$candidate" ] && [ "$candidate" != "(none)" ]; then
					echo "       Available candidate: $candidate"
				else
					echo "       Package not found in repository"
				fi
				fail=1
			fi
		done
	done
done

if [ "$checked" -eq 0 ] && [ "$fail" -eq 0 ]; then
	echo "No apt-sourced pins found in manifests/tools.json (nothing to validate)."
	exit 0
fi

if [ "$fail" -ne 0 ]; then
	echo ""
	echo "APT pin validation failed. Update manifests/tools.json and the glibc Dockerfile apt install lines."
	exit 1
fi

echo "All APT pins validated against upstream repositories."
