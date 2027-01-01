---
title: Residual HIGH findings in npm's bundled tar (v0.5.17)
date: "2026-12-03"
approved_by: "@3leapsdave"
status: open
recheck: "2027-01-15"
---

# Residual HIGH findings in npm's bundled tar

This is not a cooling exception. The findings remain because the newest npm release still bundles the vulnerable `tar`. The images do not replace packages inside npm's bundled dependency tree.

Source of the findings: `trivy image` with no `.trivyignore`, HIGH and CRITICAL, run on 2026-12-03 against the images built for v0.5.17. No other fixable HIGH or CRITICAL findings remain after the v0.5.17 pins.

## Carrier

| Component | Installed version | Bundled by                      | Images                                                                            | Path in image                                      |
| --------- | ----------------- | ------------------------------- | --------------------------------------------------------------------------------- | -------------------------------------------------- |
| tar       | 7.5.22            | npm 12.2.3 (newest npm release) | `goneat-tools-slim-musl`, `goneat-tools-runner-musl`, `goneat-tools-runner-glibc` | `/usr/local/lib/node_modules/npm/node_modules/tar` |

The sbom-tools images do not ship npm.

## Findings

All are HIGH and were published 2026-12-01.

| Finding                                                                                                                                                                                                                                                                                                                                            | Fixed in |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| CVE-2026-140118, CVE-2026-140119, CVE-2026-140229, CVE-2026-140230, CVE-2026-140231, CVE-2026-140234, CVE-2026-140235, CVE-2026-140236, CVE-2026-140238, CVE-2026-140239, CVE-2026-140241, CVE-2026-140244, CVE-2026-140245, CVE-2026-140246, CVE-2026-140247, CVE-2026-140248, CVE-2026-140249, CVE-2026-140250, CVE-2026-140251, CVE-2026-140252 | 8.0.0    |
| CVE-2026-140240                                                                                                                                                                                                                                                                                                                                    | 8.0.2    |
| CVE-2026-140242                                                                                                                                                                                                                                                                                                                                    | 7.5.24   |

## Why the newest npm still carries them

npm 12.2.3 is the newest npm release and declares `tar` `^7.5.22`. Nineteen of the twenty findings are fixed only in the tar 8.x line, a major version npm does not yet accept. Replacing the bundled tar inside npm's tree would ship a combination npm has not released or tested, so the images keep npm's bundled tree as released.

The findings are waived in `.trivyignore` until the recheck date so the scheduled CVE scan reports new findings rather than these.

## Recheck

Recheck at every release and no later than 2027-01-15:

1. Check for an npm release that bundles a fixed tar and is outside the 7-day cooling window. If one exists, bump `NPM_VERSION` and `NPM_INTEGRITY` and rescan.
2. Rescan every image with no `.trivyignore`. Remove the waived entries that no longer appear, and update or close this document.

### Recheck log

- 2026-12-04 (v0.5.18): npm 12.2.3 (2026-11-18) is still the newest npm release and still depends on `tar` `^7.5.22`. No npm release bundles a fixed tar. The waiver stands until 2026-12-17.
- 2026-12-07 (v0.5.19): npm 12.2.3 (2026-11-18) is still the newest npm release and still depends on `tar` `^7.5.22`. No npm release bundles a fixed tar. The rescan reports one more tar 7.5.22 finding from the same 2026-12-01 batch, CVE-2026-140229 (HIGH, fixed in 8.0.0); it is added to the findings table and to `.trivyignore`. No other fixable HIGH or CRITICAL findings. The waiver stands until 2026-12-17.
- 2027-01-01 (v0.5.21): npm 12.2.3 (2026-11-18) is still the newest npm release and still depends on `tar` `^7.5.22`. No npm release bundles a fixed tar. The unwaived rescan reports two more tar 7.5.22 findings fixed in 8.0.0 (`CVE-2026-140118`, `CVE-2026-140119`); both are added to the findings table and `.trivyignore`. Upstream Go-binary findings in `syft`/`grype`/`trivy` are tracked separately in `docs/operations/2027-01-01-residual-findings-exception.md`. The waiver stands until 2027-01-15.
