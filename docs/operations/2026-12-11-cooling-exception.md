---
title: v0.5.20 cooling exception (goneat, go, util-linux)
date: "2026-12-11"
approved_by: "@3leapsdave"
until: "2026-12-18T17:46:51Z"
---

# v0.5.20 cooling exception

These pins are inside the 7-day cooling window. Each pin is approved until the time in its row.

| Package             | Version          | Images                                | Published            | Until                |
| ------------------- | ---------------- | ------------------------------------- | -------------------- | -------------------- |
| goneat              | v0.6.12          | goneat-tools slim and both runners    | 2026-12-11T17:46:51Z | 2026-12-18T17:46:51Z |
| go-builder-alpine   | 1.26.12 / 1.27.5 | alpine Go builders                    | 2026-12-11T10:23:10Z | 2026-12-18T10:23:10Z |
| go / go-seed        | 1.26.12 / 1.27.5 | both goneat-tools runners & bookworm  | 2026-12-08T16:43:40Z | 2026-12-15T16:43:40Z |
| util-linux (8 debs) | 2.38.1-5+deb12u4 | sbom-tools-glibc & goneat-tools-glibc | 2026-12-08T23:03:11Z | 2026-12-15T23:03:11Z |

- **goneat**: first-party FulmenHQ release (`v0.6.12`, Go module proxy timestamp `2026-12-11T17:46:51Z`, commit `1afb7cac99723d3799ea95ac31fb4fbb3969d5dc`). Carries the Go 1.26.12 security patch, `golang.org/x/net` v0.64.0, Syft 1.57.2 / Grype 0.122.1 floors, semver managed tool resolution, and `maximum_version` policy bounds. Installed with `go install`.
- **go / go-seed (1.26.12 / 1.27.5) & go-builder-alpine**: upstream Go security patch releases (tag `2026-12-08T16:43:40Z`; alpine base digest pushed `2026-12-11T10:23:10Z`) fixing GO-2026-7039, GO-2026-7049, GO-2026-7051, GO-2026-7052 (and GO-2026-7038 in 1.27.5). Verified by official `go.dev/dl` SHA256 checksums, Docker Hub multi-arch manifest digests, and Go checksum database `h1:` hashes.
- **util-linux (8 debs)**: Debian `bookworm-security` upload (`2026-12-08T23:03:11Z`, `bsdutils=1:2.38.1-5+deb12u4`, `libblkid1`, `libmount1`, `libsmartcols1`, `libuuid1`, `mount`, `util-linux`, `util-linux-extra=2.38.1-5+deb12u4`) fixing `CVE-2026-53613` (HIGH).

## Lapse

Each row's exception elapses at its Until time; all have elapsed after 2026-12-18T17:46:51Z. The pins stay until a later release changes them.
