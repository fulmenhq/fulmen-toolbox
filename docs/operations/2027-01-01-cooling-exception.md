---
title: v0.5.21 cooling exception (goneat, sqlite-libs, musl)
date: "2027-01-01"
approved_by: "@3leapsdave"
until: "2027-01-07T17:37:11Z"
---

# v0.5.21 cooling exception

These pins are inside the 7-day cooling window. Each pin is approved until the time in its row.

| Package           | Version   | Images                             | Published            | Until                |
| ----------------- | --------- | ---------------------------------- | -------------------- | -------------------- |
| goneat            | v0.6.13   | goneat-tools slim and both runners | 2026-12-31T17:37:11Z | 2027-01-07T17:37:11Z |
| sqlite-libs       | 3.54.1-r2 | goneat-tools-runner-musl           | 2026-12-30T16:22:45Z | 2027-01-06T16:22:45Z |
| musl / musl-utils | 1.2.6-r5  | goneat-tools slim and musl runner  | 2026-12-30T00:37:25Z | 2027-01-06T00:37:25Z |

- **goneat**: first-party FulmenHQ release (`v0.6.13`, Go module proxy timestamp `2026-12-31T17:37:11Z`, commit `497e07676b4b5015444d21a038e130e520c72512`). Carries the offline schema resource compilation API, Crucible `v0.5.1` assets, Syft `1.58.0` / Grype `0.124.0` floors, and cooled Go dependency updates. Installed with `go install`.
- **sqlite-libs**: Alpine 3.24 package rebuild (`3.54.1-r2`, `builddate` `1798647765` / `2026-12-30T16:22:45Z`), security pin for `python3` runtime in `goneat-tools-runner-musl`.
- **musl / musl-utils**: Alpine 3.24 package rebuild (`1.2.6-r5`, `builddate` `1798591045` / `2026-12-30T00:37:25Z`); Alpine 3.24 no longer serves `1.2.6-r3`.

## Lapse

Each row's exception elapses at its Until time; all have elapsed after 2027-01-07T17:37:11Z. The pins stay until a later release changes them.
