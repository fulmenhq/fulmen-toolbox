# sbom-tools Docker Image
# SBOM generation and vulnerability scanning: syft, grype, trivy
# Base: alpine:3.21 (minimal)
# Multi-arch: linux/amd64 + linux/arm64
#
# Build targets:
# - slim: tool payload only (no runner baseline)
# - runner (default): slim + runner baseline packages

ARG ALPINE_IMAGE=alpine:3.21@sha256:ee16d92f96db08d9d2d07da48555a27f3a69d8f0759021dbc601195ed0d2b5bd
# shellsentry is built from this image. Keep it on the same Go patch as the
# goneat-tools builder (currently 1.26.12).
ARG GO_IMAGE=golang:1.26.12-alpine@sha256:d8fb4fff81351d1107e8cf6e1e542e556dcb78bb55e70631c65813e4a4e685dd
ARG SYFT_VERSION=v1.57.2
ARG GRYPE_VERSION=v0.122.1
ARG SYFT_SHA256_AMD64=ad92bd3ec1b94a3df01d4d0aec199afa9c42b72e86da436ff5f837914d32706b
ARG SYFT_SHA256_ARM64=8efe605309c98798e1ee0cffdcf8c05ca26819b4cd44c0b03650f1e963e9bdb6
ARG GRYPE_SHA256_AMD64=f1ba7e2917ee1395618de20a98da0aa7c0fb1788927797651047c50502a37538
ARG GRYPE_SHA256_ARM64=819e5be3d9516432fedb7b6b56df7306c3a16607606dfc05826eefbb00e471da
ARG TRIVY_VERSION=v0.77.0
ARG TRIVY_SHA256_AMD64=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6
ARG TRIVY_SHA256_ARM64=fd74c0251b136a68532f1cdbe38c3a52c2da1b4f11b0b81f643babfbc36ca595
ARG SHELLSENTRY_VERSION=v0.1.7

# Runner-baseline pinned packages (subset)
ARG GIT_VERSION=2.47.3-r0
ARG CURL_VERSION=8.14.1-r3
ARG JQ_VERSION=1.8.2-r0
ARG YQ_VERSION=4.44.5-r5
# busybox/busybox-binsh/ssl_client: security pin (CVE-2026-140044); the pinned
# alpine:3.21 digest ships 1.37.0-r14.
ARG BUSYBOX_VERSION=1.37.0-r15

# Stage 1: Fetch binaries and stage licenses/notices (kept out of runtime layers)
FROM ${ALPINE_IMAGE} AS fetcher
ARG SYFT_VERSION
ARG GRYPE_VERSION
ARG SYFT_SHA256_AMD64
ARG SYFT_SHA256_ARM64
ARG GRYPE_SHA256_AMD64
ARG GRYPE_SHA256_ARM64
ARG TRIVY_VERSION
ARG TRIVY_SHA256_AMD64
ARG TRIVY_SHA256_ARM64
RUN apk add --no-cache ca-certificates curl tar gzip wget
RUN set -eux; \
    mkdir -p \
      /out/bin \
      /out/licenses/github/anchore/syft \
      /out/licenses/github/anchore/grype \
      /out/licenses/github/aquasecurity/trivy \
      /out/notices/github/anchore/syft \
      /out/notices/github/anchore/grype \
      /out/notices/github/aquasecurity/trivy; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/syft/${SYFT_VERSION}/LICENSE" \
      -o /out/licenses/github/anchore/syft/LICENSE; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/grype/${GRYPE_VERSION}/LICENSE" \
      -o /out/licenses/github/anchore/grype/LICENSE; \
    curl -fsSL "https://raw.githubusercontent.com/aquasecurity/trivy/${TRIVY_VERSION}/LICENSE" \
      -o /out/licenses/github/aquasecurity/trivy/LICENSE; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/syft/${SYFT_VERSION}/NOTICE" \
      -o /out/notices/github/anchore/syft/NOTICE || true; \
    curl -fsSL "https://raw.githubusercontent.com/anchore/grype/${GRYPE_VERSION}/NOTICE" \
      -o /out/notices/github/anchore/grype/NOTICE || true; \
    curl -fsSL "https://raw.githubusercontent.com/aquasecurity/trivy/${TRIVY_VERSION}/NOTICE" \
      -o /out/notices/github/aquasecurity/trivy/NOTICE; \
    chmod -R a+rX /out/licenses /out/notices

# Install syft/grype/trivy (arch-aware)
RUN set -eux; \
    UNAME_ARCH="$(uname -m)"; \
    case "${UNAME_ARCH}" in \
        x86_64) ARCH="amd64" ;; \
        aarch64) ARCH="arm64" ;; \
        *) echo "Unsupported arch: ${UNAME_ARCH}" && exit 1 ;; \
    esac; \
    case "${ARCH}" in \
      amd64) SYFT_SHA256="${SYFT_SHA256_AMD64}"; GRYPE_SHA256="${GRYPE_SHA256_AMD64}" ;; \
      arm64) SYFT_SHA256="${SYFT_SHA256_ARM64}"; GRYPE_SHA256="${GRYPE_SHA256_ARM64}" ;; \
    esac; \
    wget -q "https://github.com/anchore/syft/releases/download/${SYFT_VERSION}/syft_${SYFT_VERSION#v}_linux_${ARCH}.tar.gz" -O /tmp/syft.tar.gz; \
    echo "${SYFT_SHA256}  /tmp/syft.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/syft.tar.gz -C /out/bin syft; \
    rm /tmp/syft.tar.gz; \
    wget -q "https://github.com/anchore/grype/releases/download/${GRYPE_VERSION}/grype_${GRYPE_VERSION#v}_linux_${ARCH}.tar.gz" -O /tmp/grype.tar.gz; \
    echo "${GRYPE_SHA256}  /tmp/grype.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/grype.tar.gz -C /out/bin grype; \
    rm /tmp/grype.tar.gz; \
    case "${UNAME_ARCH}" in \
        x86_64) TRIVY_ARCH="64bit"; TRIVY_SHA256="${TRIVY_SHA256_AMD64}" ;; \
        aarch64) TRIVY_ARCH="ARM64"; TRIVY_SHA256="${TRIVY_SHA256_ARM64}" ;; \
    esac; \
    wget -q "https://github.com/aquasecurity/trivy/releases/download/${TRIVY_VERSION}/trivy_${TRIVY_VERSION#v}_Linux-${TRIVY_ARCH}.tar.gz" -O /tmp/trivy.tar.gz; \
    echo "${TRIVY_SHA256}  /tmp/trivy.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/trivy.tar.gz -C /out/bin trivy; \
    rm /tmp/trivy.tar.gz; \
    chmod +x /out/bin/syft /out/bin/grype /out/bin/trivy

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

# Stage 2: slim variant (tools only)
FROM ${ALPINE_IMAGE} AS slim
ARG JQ_VERSION
ARG YQ_VERSION
ARG BUSYBOX_VERSION

# Minimal runtime deps (TLS + JSON/YAML shaping)
RUN apk add --no-cache \
    ca-certificates \
    jq=${JQ_VERSION} \
    yq-go=${YQ_VERSION} \
    busybox=${BUSYBOX_VERSION} \
    busybox-binsh=${BUSYBOX_VERSION} \
    ssl_client=${BUSYBOX_VERSION}

# Standard location for license texts and notices (transparency / compliance support)
RUN set -eux; \
    mkdir -p \
      /licenses/github /licenses/alpine \
      /notices/github /notices/alpine; \
    if [ -d /usr/share/licenses ]; then \
      cp -a /usr/share/licenses/. /licenses/alpine/; \
    fi; \
    chmod -R a+rX /licenses /notices

# Copy tools
COPY --from=fetcher /out/bin/syft /usr/local/bin/syft
COPY --from=fetcher /out/bin/grype /usr/local/bin/grype
COPY --from=fetcher /out/bin/trivy /usr/local/bin/trivy

# Copy staged licenses/notices
COPY --from=fetcher /out/licenses/github/ /licenses/github/
COPY --from=fetcher /out/notices/github/ /notices/github/

# Create non-root user for security
RUN adduser -D -u 1000 tooluser && mkdir -p /work && chown tooluser:tooluser /work
WORKDIR /work
USER tooluser
ENTRYPOINT ["/bin/sh"]

# Stage 3: runner variant (default)
FROM slim AS runner
ARG GIT_VERSION
ARG CURL_VERSION

USER root

# Install runner baseline packages (pin git/curl to match manifests/tools.json)
RUN apk add --no-cache \
    bash \
    git=${GIT_VERSION} \
    curl=${CURL_VERSION} \
    build-base \
    pkgconf \
    python3 \
    yamllint \
    coreutils \
    findutils \
    diffutils \
    make \
    tar \
    gzip \
    xz \
    unzip \
    openssh-client

COPY --from=shellsentry-builder /out/bin/shellsentry /usr/local/bin/shellsentry
COPY --from=shellsentry-builder /out/licenses/github/3leaps/shellsentry/LICENSE /licenses/github/3leaps/shellsentry/LICENSE
COPY --from=shellsentry-builder /out/notices/github/3leaps/shellsentry/NOTICE /notices/github/3leaps/shellsentry/NOTICE

USER tooluser
