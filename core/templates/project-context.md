# Project Context — <App Name>

> App-owned configuration file consumed by AI Factory. Do not copy `ai-factory` internals into this repository.

## Identity & Repository

- **App Name:** `<app-name>`
- **Description:** `<1-2 sentence purpose>`
- **Default Branch:** `main`
- **Repository URL:** `<git-remote-url or local-only>`

## Tech Stack

- **Language(s):** `<e.g., TypeScript 5.x, Python 3.12>`
- **Framework(s):** `<e.g., Next.js, FastAPI, Express, React>`
- **Database / Storage:** `<e.g., PostgreSQL + Prisma, SQLite, None>`
- **Auth / External Services:** `<e.g., Auth.js, Stripe, S3, None>`
- **UI & Styling:** `<e.g., Tailwind CSS, CSS Modules, CLI only>`

## Verification & Quality Commands

- **Install:** `<e.g., npm ci>`
- **Format Check:** `<e.g., npm run format:check>`
- **Lint:** `<e.g., npm run lint>`
- **Typecheck:** `<e.g., npm run typecheck>`
- **Unit & Integration Tests:** `<e.g., npm test>`
- **E2E Tests:** `<e.g., npm run test:e2e or N/A>`
- **Build:** `<e.g., npm run build>`
- **Dependency Audit:** `<e.g., npm audit --audit-level=moderate>`
- **Secret Scan:** `<e.g., gitleaks detect --no-git or built-in pattern scan>`

## Deployment Contract

- **Deploy Mode:** `<gitops-ci | cli-deploy | artifact-release>`
- **Staging / Preview Target:** `<URL, workflow, or N/A>`
- **Deploy Staging Command:** `<command or triggered by PR>`
- **Staging Smoke Test Command:** `<command>`
- **Production Target:** `<URL, registry, or artifact path>`
- **Deploy Production Command:** `<command or triggered by merge to main>`
- **Production Health / Smoke Command:** `<command>`
- **Rollback Command / Procedure:** `<exact rollback command>`

## AI Factory Policy Overrides

- **Model Policy:** `balanced` *(options: `cost-optimized` | `balanced` | `max-quality`)*
- **Role Tier Pins (optional):** `none` *(e.g., `engineer: strong`)*
- **Gate 1 (Plan Sign-Off):** `required` *(options: `required` | `skip-on-bugfix` | `auto`)*
- **Gate 2 (PR Merge & Prod Deploy):** `required` *(options: `required` | `auto`)*
- **Max Remediation Cycles:** `5`

## Project Conventions & Guardrails

- `<e.g., Never use raw SQL strings; always use parameterized queries>`
- `<e.g., All monetary amounts stored and computed in integer cents>`
- `<e.g., All new env vars must be documented in .env.example>`
