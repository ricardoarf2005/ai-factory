# Policy: Profile-Driven Pluggable Deployment Contract

AI Factory deploys to a wide variety of applications without assuming a single cloud provider or stack. Every application declares its exact deployment contract inside `.ai-factory/project-context.md`, configured by `factory-devops` during Track 0 (Inception or Onboard).

---

## 1. Supported Deployment Modes

| Mode | Typical Targets | Before Gate 2 (Staging / Preview) | After Gate 2 (Production Release) |
| :--- | :--- | :--- | :--- |
| **`gitops-ci`** | GitHub Actions → Vercel, Netlify, Fly.io, Render, Cloud Run, AWS/Azure/GCP, K8s | Open PR → wait for CI + preview/staging workflow (`gh run watch`) → run preview smoke checks | Merge PR → monitor prod CI/CD workflow → run live production health/smoke checks |
| **`cli-deploy`** | Direct CLI / Docker Compose / SSH / Vercel CLI / Fly CLI / Terraform / Cloud CLI | Run `deploy_staging_cmd` (if configured) → run staging smoke checks | Merge PR → run `deploy_prod_cmd` → run live production health/smoke checks |
| **`artifact-release`** | npm / PyPI / NuGet / Cargo package, CLI binary, desktop build, local container image | Build & package release candidate → install/run smoke test in isolated temp environment | Merge PR → bump version & publish/release artifact → verify published artifact smoke test |

---

## 2. Mandatory Pre-Deploy & Post-Deploy Checklist

Regardless of deployment mode, `factory-devops` MUST verify and log all items in `.ai-factory/runs/<id>/08-release.md`:

### Pre-Deploy (Before Gate 2)
1. All quality gates (`QA`, `Code Review`, `Security Audit`, and `UX Review` if UI) have `PASS` / `APPROVE` with `0` open findings.
2. Production build passes cleanly (`build_cmd`, exit code `0`).
3. Environment variables & secrets manifest checked: new required env vars are documented in `.env.example` and `project-context.md`, and **zero real secrets** are committed in git.
4. Database migrations (if any) are backward-compatible or have an explicit maintenance/rollback plan.
5. Balanced What & Why PR description generated (`pr-description.md`) and PR opened (or prepared if local-only).
6. Staging/preview deployed (when staging exists) and smoke-tested with executed command/HTTP evidence.

### Post-Deploy (After Gate 2 Approval)
1. PR merged cleanly to the default branch (`main`).
2. Production deployment triggered/monitored to green completion (command/CI run ID + exit status logged).
3. Live **post-deploy health & smoke verification** executed against the deployed target (e.g., health endpoint status, critical user path check, or installed binary/package smoke run) with exact command + output recorded.
4. Semantic version tag created (`vX.Y.Z`) and `CHANGELOG.md` updated with a clean entry referencing `[<NNNN>]`.
5. **Rollback Procedure verified & documented:** exact rollback command/steps (e.g., `git revert`, previous release tag/container digest redeploy, or platform rollback command) written in `08-release.md`.

---

## 3. Failed Deployment & Rollback Protocol

If a production deployment or post-deploy smoke check fails:
1. **Stop immediately** — never leave production silently degraded.
2. Execute the documented rollback procedure (if safe and automated) OR immediately alert the human with the exact failure logs and ready-to-run rollback command.
3. Record the incident in `08-release.md` and `.ai-factory/lessons.md`, and open a follow-up `bug` or `fix` run if remediation is needed.
