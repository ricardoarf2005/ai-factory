# Security Audit Report — [<NNNN>] <Title>

- **Verdict:** `<PENDING | APPROVE | CHANGES_REQUESTED>`
- **Cycle:** `<1..5>`
- **Open Findings:** `<0>`
- **Threat Model Reviewed:** `<04-threat-model.md or N/A>`

## Automated Security Checks (Evidence-First)

| Check | Exact Command | Exit Code | Real Output Summary |
| :--- | :--- | :--- | :--- |
| Secret Scan | `<cmd>` | `<0>` | `<0 secrets detected>` |
| Dependency Audit | `<cmd>` | `<0>` | `<0 moderate/high/critical vulnerabilities>` |

## Manual AppSec Checklist

- [ ] Authentication & server-side authorization / tenant isolation verified
- [ ] Injection defenses verified (SQL/NoSQL/OS/XSS/SSRF/path traversal)
- [ ] Input validation, bounds, and error-handling hygiene verified
- [ ] Sensitive data protected (no secrets/PII in logs, errors, URLs, or client bundles)
- [ ] CI/CD, container, and environment variable configurations follow least privilege

## Findings

> Zero-Tolerance Rule: ALL `BLOCKER`, `MAJOR`, and `MINOR` findings block release until resolved and verified `CLOSED`.

| ID | Severity | Category (CWE/OWASP) | File : Line | Risk & Concrete Remediation | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| *(None)* | — | — | — | — | — |
