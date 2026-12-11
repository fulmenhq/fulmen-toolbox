---
title: v0.5.20 cooling exception (goneat, go)
date: "2026-12-11"
approved_by: "@3leapsdave"
until: "2026-12-18T17:46:51Z"
---

# v0.5.20 cooling exception

These pins are inside the 7-day cooling window. Each pin is approved until the time in its row.

| Package | Version | Images                             | Published            | Until                |
| ------- | ------- | ---------------------------------- | -------------------- | -------------------- |
| goneat  | v0.6.12 | goneat-tools slim and both runners | 2026-12-11T17:46:51Z | 2026-12-18T17:46:51Z |
| go      | 1.26.12 | all Go builders and both runners   | 2026-12-10T18:00:00Z | 2026-12-17T18:00:00Z |
| go-seed | 1.27.5  | both goneat-tools runners          | 2026-12-10T18:00:00Z | 2026-12-17T18:00:00Z |

- **goneat**: first-party FulmenHQ release (`v0.6.12`, Go module proxy timestamp `2026-12-11T17:46:51Z`, commit `1afb7cac99723d3799ea95ac31fb4fbb3969d5dc`). Carries the Go 1.26.12 security patch, `golang.org/x/net` v0.64.0, Syft 1.57.2 / Grype 0.122.1 floors, semver managed tool resolution, and `maximum_version` policy bounds. Installed with `go install`.
- **go (1.26.12) & go-seed (1.27.5)**: upstream Go security patch releases fixing GO-2026-7039, GO-2026-7049, GO-2026-7051, GO-2026-7052 (and GO-2026-7038 in 1.27.5). Verified by official `go.dev/dl` SHA256 checksums, Docker Hub multi-arch manifest digests, and Go checksum database `h1:` hashes.

## Lapse

Each row's exception elapses at its Until time; all have elapsed after 2026-12-18T17:46:51Z. The pins stay until a later release changes them.
