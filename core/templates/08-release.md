# Release & Deployment Log — [<NNNN>] <Title>

- **Deploy Mode:** `<gitops-ci | cli-deploy | artifact-release>`
- **Branch / PR:** `<branch-name> / <PR # or local>`
- **Release Tag:** `<vX.Y.Z>`
- **Final Status:** `<STAGING_VERIFIED | DEPLOYED | ROLLED_BACK>`

## Pre-Deploy Gate Scorecard

- [ ] QA Report (`05-qa-report.md`): `PASS` (0 open findings)
- [ ] Code Review (`06-code-review.md`): `APPROVE` (0 open findings)
- [ ] Security Audit (`07-security-audit.md`): `APPROVE` (0 open findings)
- [ ] UI Review (`02-ux.md`): `APPROVE` or `N/A`
- [ ] Production Build verified (`exit code 0`)
- [ ] `.env.example` updated & zero real secrets committed
- [ ] Balanced What & Why PR Description (`pr-description.md`) created

## Staging / Preview Verification *(Before Gate 2)*

- **Target / URL:** `<staging URL, preview artifact, or N/A>`
- **Deploy Command / CI Run:** `<command or workflow run ID>`
- **Smoke Test Command:** `<exact command>`
- **Exit Code & Output:** `<0 — concise real output>`

## Production Deployment & Live Health Check *(After Gate 2 Approval)*

- **Gate 2 Approval:** `<Approved by user at YYYY-MM-DDTHH:MM:SSZ>`
- **Merge Commit:** `<commit hash>`
- **Deploy Command / CI Run:** `<exact command or CI run ID>`
- **Post-Deploy Health / Smoke Command:** `<exact command>`
- **Exit Code & Output:** `<0 — concise real output>`
- **CHANGELOG.md Updated:** `<yes>`
- **Git Tag Created:** `<vX.Y.Z>`

## Verified Rollback Procedure

- **Rollback Target:** `<previous tag / commit / container digest / deployment ID>`
- **Exact Rollback Command(s):**
  ```text
  <exact copy-pasteable rollback command(s)>
  ```
- **Rollback Verification Check:** `<health check command to confirm rollback succeeded>`

## Token Usage Summary

> Mirrored from `run-state.md` (Evidence-First: labeled `exact`, `estimated (~chars/4)`, or `N/A`).

- **Total Run Tokens:** `<total>` (`<input>` in / `<output>` out — `<exact | estimated (~chars/4) | N/A>`)
- **Breakdown by Tier:** `light`: `<0>` | `standard`: `<0>` | `strong`: `<0>` | `max`: `<0>`
- **Remediation Cycles Used:** `<0 / 5>`

