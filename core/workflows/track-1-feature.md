# Workflow: Track 1 — Full Feature Delivery

## Trigger

A new feature, significant user-facing or backend enhancement, integration, or multi-module refactor inside an initialized app repository (`.ai-factory/project-context.md` exists).

---

## Stage-by-Stage Execution

1. **Intake, Ledger & Branching (Orchestrator)**
   - Read `.ai-factory/project-context.md`, `lessons.md`, `ledger.md`, and relevant `.ai-factory/architecture/` docs.
   - Increment `.ai-factory/ledger.md` → allocate `<NNNN>` and create `.ai-factory/runs/<NNNN>-feat-<slug>/run-state.md`.
   - Create branch `feat/<NNNN>-<slug>` from up-to-date default branch.
   - Compute and log initial model tiers in `run-state.md` per [`core/policies/model-routing.md`](../policies/model-routing.md).

2. **Product Specification (`factory-product-analyst`, tier: `strong`)**
   - Author `01-spec.md`: problem/why, user stories, testable acceptance criteria, edge cases, non-goals, `touches_ui`, `security_sensitive`.

3. **UI/UX Design (`factory-ux-designer`, tier: `strong` — conditional: `touches_ui: true`)**
   - Author `02-ux.md`: user flows, component hierarchy, responsive layout, complete state matrix (default/loading/empty/error/success/unauthorized), WCAG 2.1 AA specs.

4. **Architecture & Task Plan (`factory-architect`, tier: `strong`, bumped to `max` on complexity signals)**
   - Author `03-plan.md`: technical design, data/API contracts, migrations, atomic tasks (`T1`, `T2`, ...) with exact file ownership, complexity signals, and `parallel_safe` flags.
   - Add/update `.ai-factory/architecture/ADR-NNN-*.md` if introducing a lasting architectural decision.

5. **Threat Modeling (`factory-security-engineer`, tier: `max` — conditional: `security_sensitive: true`)**
   - Author `04-threat-model.md` specifying threats and required controls that `03-plan.md` must satisfy.

6. **STRATEGIC GATE 1 — Human Plan Sign-Off**
   - Present concise summary of `01-spec.md`, `02-ux.md` (if any), `03-plan.md`, `04-threat-model.md` (if any), and the Model Routing Plan.
   - **PAUSE and wait for explicit human approval** before writing code (unless `project-context.md` overrides Gate 1).

7. **Autonomous Implementation (`factory-engineer`, tier per task in `03-plan.md`)**
   - Execute tasks in wave order:
     - Sequential on `feat/<NNNN>-<slug>` by default.
     - Parallel isolated worktrees **only** for waves marked `parallel_safe: true` with disjoint files; merge back to `feat/<NNNN>-<slug>` and verify baseline build + tests after merging.
   - Write unit & integration tests alongside every task; commit with Conventional Commits `[<NNNN>]`.

8. **Independent Verification & Zero-Tolerance Polish Loop**
   - Run verification gates (in parallel where read-only):
     - `factory-qa-engineer` (`strong`) → independent E2E/integration/edge-case tests + full suite/lint/typecheck/build → `05-qa-report.md`
     - `factory-code-reviewer` (`max`) → full diff audit → `06-code-review.md`
     - `factory-security-engineer` (`max`, **mandatory**) → OWASP + secret scan + dependency audit → `07-security-audit.md`
     - `factory-ux-designer` (`strong`, if `touches_ui: true`) → UI Review in `02-ux.md`
   - If **any** `BLOCKER`, `MAJOR`, or `MINOR` finding is open:
     - Loop back to `factory-engineer` following the Cycle-Based Escalation Ladder (max 5 cycles; `architect` at `max` on repeated failures; Circuit Breaker after Cycle 5).
     - Re-run affected gates + regression checks until ALL gates report `PASS` / `APPROVE` with `0` open findings.

9. **PR, Staging/Preview & STRATEGIC GATE 2 (`factory-devops`)**
   - Draft balanced What & Why PR description (`pr-description.md`, tier: `light`) and open PR `[<NNNN>] feat: <summary>` (`standard`).
   - Deploy to staging/preview (if configured) and run staging smoke tests, logging evidence + prod deploy & rollback plan in `08-release.md`.
   - **PAUSE at Gate 2** for human sign-off on PR merge & production deployment.

10. **Production Deploy, Tag & Learning (`factory-devops` → Orchestrator)**
    - Merge PR, execute/monitor production deployment, run post-deploy health/smoke verification, update `CHANGELOG.md`, create semantic tag (`vX.Y.Z`), and finalize `08-release.md`.
    - Update `.ai-factory/ledger.md` (`DONE`), `run-state.md` (`COMPLETED`), and append durable lessons to `.ai-factory/lessons.md`.

---

## Exit Criteria

- All acceptance criteria verified with executed test evidence
- Zero open findings across QA, Code Review, Security, and UX Review
- Balanced What & Why PR merged, production deploy health-verified, tagged, and audited in `.ai-factory/runs/<NNNN>-feat-<slug>/`
