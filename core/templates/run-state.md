# Run State — [<NNNN>] <Title>

## Metadata

- **Run ID:** `<NNNN>`
- **Type:** `<init | onboard | feat | bug | fix>`
- **Track:** `<Track 0A | Track 0B | Track 1 | Track 2 | Track 3>`
- **Slug:** `<slug>`
- **Branch:** `<type>/<NNNN>-<slug>`
- **Status:** `<PLANNING | AWAITING_GATE_1 | EXECUTING | VERIFYING | REMEDIATING | AWAITING_GATE_2 | DEPLOYING | COMPLETED | ESCALATED>`
- **Current Stage:** `<stage-name>`
- **Remediation Cycle:** `0 / 5`
- **Touches UI:** `<true | false | pending>`
- **Security Sensitive:** `<true | false | pending>`
- **Created:** `<YYYY-MM-DDTHH:MM:SSZ>`
- **Last Updated:** `<YYYY-MM-DDTHH:MM:SSZ>`

## Human Gate Approvals

| Gate | Required | Status | Approved By / Timestamp | Notes / Waivers |
| :--- | :--- | :--- | :--- | :--- |
| Gate 1 (Plan Sign-Off) | `<yes | no>` | `<PENDING | APPROVED | SKIPPED>` | `—` | `—` |
| Gate 2 (PR Merge & Prod Deploy) | `yes` | `<PENDING | APPROVED>` | `—` | `—` |

## Model Routing & Token Usage Log

| Stage / Task | Role | Cycle | Abstract Tier | Harness Model | Input Tokens | Output Tokens | Total Tokens | Precision | Rationale |
| :--- | :--- | :--- | :--- | :--- | ---: | ---: | ---: | :--- | :--- |
| Triage | `orchestrator` | 0 | `max` | `inherit` | `—` | `—` | `—` | `N/A` | Active session orchestrator |

## Run Token Summary

| Abstract Tier | Tasks Run | Input Tokens | Output Tokens | Total Tokens | Precision |
| :--- | ---: | ---: | ---: | ---: | :--- |
| `light` | `0` | `0` | `0` | `0` | `—` |
| `standard` | `0` | `0` | `0` | `0` | `—` |
| `strong` | `0` | `0` | `0` | `0` | `—` |
| `max` | `0` | `0` | `0` | `0` | `—` |
| **Grand Total** | **`0`** | **`0`** | **`0`** | **`0`** | `<exact \| estimated (~chars/4) \| mixed>` |

## Stage Progress Checklist

- [ ] `01-spec.md` — Product Spec / Bug Report
- [ ] `02-ux.md` — UI/UX Design *(if `touches_ui: true`)*
- [ ] `03-plan.md` — Architecture & Task Plan
- [ ] `04-threat-model.md` — Security Threat Model *(if greenfield or `security_sensitive: true`)*
- [ ] Gate 1 Sign-Off
- [ ] Implementation & Unit/Integration Tests
- [ ] `05-qa-report.md` — QA & Verification (`PASS`, 0 findings)
- [ ] `06-code-review.md` — Code Review (`APPROVE`, 0 findings)
- [ ] `07-security-audit.md` — Security Audit (`APPROVE`, 0 findings)
- [ ] `02-ux.md` UI Review (`APPROVE`, 0 findings — *if `touches_ui: true`*)
- [ ] `pr-description.md` — Balanced What & Why PR Description
- [ ] `08-release.md` — Staging/Preview Verification
- [ ] Gate 2 Sign-Off
- [ ] Production Deploy, Smoke Verification, Tag & `CHANGELOG.md`
- [ ] `.ai-factory/lessons.md` Updated

## Escalation / Waiver Log

- *(None)*
