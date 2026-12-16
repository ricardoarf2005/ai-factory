# Security Threat Model — [<NNNN>] <Title>

> Authored by `factory-security-engineer` (`max` tier) during Planning for Greenfield Inception and `security_sensitive: true` runs.

## Assets & Trust Boundaries

- **Sensitive Assets:** `<credentials, session tokens, PII, financial data, admin capabilities>`
- **Entry Points:** `<HTTP routes, webhooks, CLI args, file uploads, background jobs>`
- **Trust Boundaries:** `<browser → API, external webhook → handler, app → DB>`

## STRIDE Threat Analysis & Mandatory Controls

| Threat ID | STRIDE Category | Attack Scenario | Risk | Mandatory Security Control | Verification Check |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TM-01` | `<Spoofing / Tampering / ...>` | `<concrete abuse scenario>` | `<High/Med/Low>` | `<required control in design/code>` | `<how QA/Sec verifies>` |

## Non-Negotiable Implementation Guardrails

- `<e.g., Enforce tenant ownership check server-side on every resource query>`
- `<e.g., Validate and bound all external payloads using strict schemas>`
