---
title: v0.5.18 cooling exception (goneat, shfmt)
date: "2026-12-04"
approved_by: "@3leapsdave"
until: "2026-12-11T21:16:03Z"
---

# v0.5.18 cooling exception

These pins are inside the 7-day cooling window. Each pin is approved until the time in its row.

| Package | Version | Images                             | Published            | Until                |
| ------- | ------- | ---------------------------------- | -------------------- | -------------------- |
| goneat  | v0.6.11 | goneat-tools slim and both runners | 2026-12-04T21:16:03Z | 2026-12-11T21:16:03Z |
| shfmt   | v3.15.0 | goneat-tools slim and both runners | 2026-12-01T14:26:00Z | 2026-12-08T14:26:00Z |

- **goneat**: the publish time is the GitHub release `published_at` time. The module proxy records v0.6.11 at 2026-12-04T17:30:27Z, the commit time of the tagged commit, which is earlier, so the exception window also covers the proxy time. The image builds install this tag with `go install`.
- **shfmt**: the publish time is the GitHub release `published_at` time. The module proxy records `mvdan.cc/sh/v3` v3.15.0 at 2026-12-01T14:16:15Z, which is earlier, so the exception window also covers the proxy time. The image builds install `mvdan.cc/sh/v3/cmd/shfmt` at this tag with `go install`. goneat v0.6.11 recommends shfmt 3.15.0; the images ship the same version so formatting in the images matches local tooling.

## Lapse

Each row's exception elapses at its Until time; both have elapsed after 2026-12-11T21:16:03Z. The pins stay until a later release changes them.
