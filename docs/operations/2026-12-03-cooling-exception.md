---
title: v0.5.17 cooling exception (goneat, Alpine and Debian security pins)
date: "2026-12-03"
approved_by: "@3leapsdave"
until: "2026-12-10T20:12:23Z"
---

# v0.5.17 cooling exception

These pins are inside the 7-day cooling window. Each pin is approved until the time in its row.

| Package                              | Version                                     | Images                             | Published / built    | Until                |
| ------------------------------------ | ------------------------------------------- | ---------------------------------- | -------------------- | -------------------- |
| goneat                               | v0.6.10                                     | goneat-tools slim and both runners | 2026-12-03T20:12:23Z | 2026-12-10T20:12:23Z |
| libcrypto3 / libssl3                 | 3.5.10-r0 (Alpine 3.24)                     | goneat-tools musl images           | 2026-12-01T15:27:55Z | 2026-12-08T15:27:55Z |
| busybox / busybox-binsh / ssl_client | 1.37.0-r32 (Alpine 3.24)                    | goneat-tools musl images           | 2026-12-01T09:54:04Z | 2026-12-08T09:54:04Z |
| busybox / busybox-binsh / ssl_client | 1.37.0-r15 (Alpine 3.21)                    | sbom-tools musl images             | 2026-12-01T09:53:54Z | 2026-12-08T09:53:54Z |
| libzstd1                             | 1.5.4+dfsg2-5+deb12u1 (bookworm-security)   | both glibc runners                 | 2026-11-27T18:23:29Z | 2026-12-04T18:23:29Z |
| zlib1g                               | 1:1.2.13.dfsg-1+deb12u1 (bookworm-security) | both glibc runners                 | 2026-11-29T12:43:01Z | 2026-12-06T12:43:01Z |

- **goneat**: the publish time is the GitHub release `published_at` time. The module proxy records v0.6.10 at 2026-12-03T19:11:40Z, the commit time of the tagged commit, which is earlier, so the exception window also covers the proxy time. The image builds install this tag with `go install`.
- **libcrypto3 / libssl3**: Alpine replaced 3.5.9-r1 with 3.5.10-r0, the OpenSSL 3.5.10 security release, and no longer serves 3.5.9-r1. Without a pin the images would fall back to the base image's 3.5.8-r0.
- **busybox, busybox-binsh, ssl_client**: CVE-2026-140044 (HIGH). The pinned base digests ship 1.37.0-r31 (Alpine 3.24) and 1.37.0-r14 (Alpine 3.21). The times are the package build times in the Alpine indexes.
- **libzstd1, zlib1g**: CVE-2026-124851 and CVE-2026-85091 (HIGH). The times are when each source version first appears in the debian-security archive on snapshot.debian.org.
- The libpam pins in the glibc runners (1.5.2-6+deb12u3, CVE-2025-6020) first appear in debian-security at 2026-11-26T19:27:29Z, so they are outside the cooling window and need no exception.

## Lapse

Each row's exception elapses at its Until time; all have elapsed after 2026-12-10T20:12:23Z. The pins stay until a later release changes them.
