---
title: Residual HIGH findings in upstream syft, grype, and trivy binaries (v0.5.21)
date: "2027-01-01"
approved_by: "@3leapsdave"
status: open
recheck: "2027-01-15"
---

# Residual HIGH findings in upstream syft, grype, and trivy binaries

This is not a cooling exception. The findings remain because the latest upstream releases of `syft` (`v1.58.0`), `grype` (`v0.124.0`), and `trivy` (`v0.77.0`) were built before upstream adopted `golang.org/x/net v0.64.0` (all three) and Go `1.27.5` (`trivy`).

Source of the findings: `trivy image --ignore-unfixed --severity HIGH,CRITICAL --ignorefile /dev/null` run on 2027-01-01 against the rebuilt v0.5.21 images. All OS packages and `yq` (`v4.55.1`) are clean.

## Carriers

| Binary | Installed version | Upstream latest | Images                                                                                                                               | Component / fixed in                                                                                                                                                                         |
| ------ | ----------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| syft   | v1.58.0           | v1.58.0         | `sbom-tools-slim-musl`, `sbom-tools-runner-musl`, `sbom-tools-runner-glibc`, `goneat-tools-runner-musl`, `goneat-tools-runner-glibc` | `golang.org/x/net v0.63.0` (`CVE-2026-97044`, fixed in `0.64.0`)                                                                                                                             |
| grype  | v0.124.0          | v0.124.0        | `sbom-tools-slim-musl`, `sbom-tools-runner-musl`, `sbom-tools-runner-glibc`, `goneat-tools-runner-musl`, `goneat-tools-runner-glibc` | `golang.org/x/net v0.63.0` (`CVE-2026-97044`, fixed in `0.64.0`)                                                                                                                             |
| trivy  | v0.77.0           | v0.77.0         | `sbom-tools-slim-musl`, `sbom-tools-runner-musl`, `sbom-tools-runner-glibc`                                                          | `golang.org/x/net v0.62.0` (`CVE-2026-97044`), Go `stdlib v1.27.4` (`CVE-2026-97044`, `CVE-2026-97048`, `CVE-2026-97049`, `CVE-2026-97050`, `CVE-2026-97053`, fixed in `1.26.12` / `1.27.5`) |

## Findings

All five findings are HIGH and are waived in `.trivyignore` until the recheck date so scheduled CVE scans continue to surface newly introduced findings.

| Finding        | Component                   | Fixed in                 |
| -------------- | --------------------------- | ------------------------ |
| CVE-2026-97044 | golang.org/x/net, Go stdlib | 0.64.0; 1.26.12 / 1.27.5 |
| CVE-2026-97048 | Go stdlib                   | 1.26.12 / 1.27.5         |
| CVE-2026-97049 | Go stdlib                   | 1.26.12 / 1.27.5         |
| CVE-2026-97050 | Go stdlib                   | 1.27.5                   |
| CVE-2026-97053 | Go stdlib                   | 1.26.12 / 1.27.5         |

## Recheck

Recheck at every release and no later than 2027-01-15:

1. Check for cooled upstream releases of `syft`, `grype`, and `trivy` built with Go `>= 1.27.5` and `golang.org/x/net >= v0.64.0`.
2. Bump the pins, rescan every image with no `.trivyignore`, remove cleared waivers from `.trivyignore`, and update or close this record.
