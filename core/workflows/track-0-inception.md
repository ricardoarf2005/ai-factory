# Workflow: Track 0 — Greenfield Inception & Brownfield Onboard

Track 0 prepares any application repository to run seamlessly on AI Factory without copying any factory internals into the app.

---

## Section A: Track 0A — Greenfield Inception (Primary Factory Flow)

### Trigger
Workspace is empty or contains no application source code yet, and the user asks `factory` to build a new application.

### Stage-by-Stage Execution

1. **Initialize App Repo & Audit Foundation (Orchestrator)**
   - Ensure git is initialized (`git init`, default branch `main`, clean `.gitignore`).
   - Create `.ai-factory/ledger.md` with initial ticket **`0000`** (`0000-init-<app-slug>`), `.ai-factory/lessons.md`, `.ai-factory/architecture/`, and `.ai-factory/runs/0000-init-<app-slug>/run-state.md`.
   - Record planned model tiers in `run-state.md` per [`core/policies/model-routing.md`](../policies/model-routing.md).
2. **Product Discovery (`factory-product-analyst`, tier: `strong`)**
   - Produce `01-spec.md`: problem statement, target personas, MVP scope vs. non-goals, core user journeys, testable acceptance criteria, NFRs, `touches_ui`, and `security_sensitive`.
3. **UI/UX Foundation (`factory-ux-designer`, tier: `strong` — if `touches_ui: true`)**
   - Produce `.ai-factory/architecture/design-system.md` (tokens, typography, layout, WCAG rules) and `02-ux.md` (MVP screen flows, wireframes, full state matrix).
4. **Architecture & Stack Proposal (`factory-architect`, tier: `max`)**
   - Propose pragmatic tech stack, repo layout, data model, API contracts, testing & lint/typecheck toolchain, and deployment topology.
   - Author `.ai-factory/architecture/overview.md`, `ADR-001-tech-stack.md`, and `03-plan.md` (atomic MVP scaffolding & implementation waves with `parallel_safe` flags).
5. **Proactive Threat Model (`factory-security-engineer`, tier: `max`)**
   - Produce `04-threat-model.md`: trust boundaries, assets, STRIDE threats, and mandatory MVP security controls.
6. **STRATEGIC GATE 1 — Human Inception Sign-Off**
   - Present concise summary of MVP scope, UX design system (if UI), proposed tech stack, deployment mode, security controls, task plan, and open questions.
   - **PAUSE and wait for explicit human approval** before creating application code.
7. **Bootstrap Pipeline & Project Context (`factory-devops`, tier: `strong`)**
   - Create `.ai-factory/project-context.md` (stack, lint/typecheck/test/build commands, deploy mode, smoke-test & rollback commands, cost & gate policies).
   - Create initial CI/CD workflow, `.env.example`, and container/deploy config as approved at Gate 1.
8. **MVP Implementation (`factory-engineer`, tier per task in `03-plan.md`)**
   - Scaffold app, implement MVP waves (using parallel worktrees only where `parallel_safe: true`), and write unit/integration tests alongside code.
   - Verify formatter, linter, strict typecheck, tests, and build pass locally with real evidence.
9. **Independent Verification & Zero-Tolerance Polish Loop**
   - Run `factory-qa-engineer` (`05-qa-report.md`), `factory-code-reviewer` (`06-code-review.md`, tier: `max`), `factory-security-engineer` (`07-security-audit.md`, tier: `max`), and `factory-ux-designer` UI Review (if UI).
   - Resolve ALL `BLOCKER`, `MAJOR`, and `MINOR` findings within the 5-cycle escalation ladder ([`core/policies/quality-gates.md`](../policies/quality-gates.md)).
10. **PR, Preview Deploy & STRATEGIC GATE 2 (`factory-devops`)**
    - Generate balanced What & Why `pr-description.md`, open PR (or prepare local merge payload), deploy staging/preview (if configured), run smoke tests, and write `08-release.md`.
    - **PAUSE at Gate 2** for human sign-off on initial release & production deploy.
11. **Initial Production Release & Learning (`factory-devops` → Orchestrator)**
    - Merge PR, deploy to production, run live health/smoke check, create tag `v0.1.0`, update `CHANGELOG.md`, mark `0000` `DONE` in `ledger.md`, and record initial lessons in `.ai-factory/lessons.md`.

### Exit Criteria
App is live/verified, `.ai-factory/project-context.md` + `architecture/` + `ledger.md` + `runs/0000-init-<app-slug>/` are committed cleanly, and all subsequent features/bugs run automatically on Tracks 1–3.

---

## Section B: Track 0B — Brownfield Onboard (Lightweight Existing-Repo Onboarding)

### Trigger
Target repo already contains application code, but `.ai-factory/project-context.md` does not exist yet.

### Stage-by-Stage Execution

1. **Allocate `0000-onboard-<app-slug>`** on branch `chore/0000-onboard-<app-slug>` and initialize `.ai-factory/ledger.md`, `lessons.md`, and `run-state.md`.
2. **Parallel Codebase Discovery:**
   - `factory-architect` (`max`): inspect repo structure, stack, frameworks, data layer, and patterns → draft `.ai-factory/architecture/overview.md`.
   - `factory-devops` (`standard`): inspect package scripts, CI/CD files, Docker/IaC, env vars, and deploy targets → draft `.ai-factory/project-context.md` (verify real lint/test/build commands by running them!).
   - `factory-security-engineer` (`max`): baseline scan for committed secrets, dependency vulnerabilities, and obvious security posture notes → summarize in `07-security-audit.md` (baseline).
3. **Profile Confirmation Gate (Gate 1):**
   - Present discovered `.ai-factory/project-context.md` (stack, commands, deploy mode, autonomy/cost policy) to the human for confirmation/correction.
4. **Finalize Onboard:**
   - Commit `.ai-factory/` onboarding artifacts (open PR or commit cleanly), mark `0000` `DONE` in `ledger.md`, and **immediately continue** into the user's requested Track 1 / Track 2 / Track 3 work item as `0001`.
