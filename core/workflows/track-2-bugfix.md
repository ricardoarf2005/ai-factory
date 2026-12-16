# Workflow: Track 2 — Bug Fix & Root Cause Analysis

## Trigger

Any defect, regression, crash, incorrect calculation, broken UI state, or security vulnerability reported inside an initialized app repository.

---

## Stage-by-Stage Execution

1. **Intake, Ledger & Branching (Orchestrator)**
   - Read `.ai-factory/project-context.md`, `lessons.md`, and `ledger.md`.
   - Increment `.ai-factory/ledger.md` → allocate `<NNNN>` and create `.ai-factory/runs/<NNNN>-bug-<slug>/run-state.md`.
   - Create branch `bug/<NNNN>-<slug>` from up-to-date default branch.
   - Log initial model tiers in `run-state.md`.

2. **Bug Specification (`factory-product-analyst`, tier: `standard` — skip only if user report is already crystal-clear and complete)**
   - Document expected vs. actual behavior, reproduction conditions, user impact, `touches_ui`, and `security_sensitive` in `01-spec.md`.

3. **Mandatory Red Reproduction Test (`factory-qa-engineer`, tier: `standard`, bumped to `strong`/`max` if intermittent or complex)**
   - **BEFORE any production code is edited:** author an automated test that reliably reproduces the bug.
   - Execute the test and record the **exact failing command, non-zero exit code, and failure output** in `05-qa-report.md` (Section: `Red Reproduction Evidence`).
   - If the bug cannot be reproduced, halt and clarify with the human rather than guessing blindly.

4. **Root Cause Analysis & Fix Plan (`factory-architect`, tier: `max` for non-obvious/cross-cutting bugs; `strong` for localized bugs)**
   - Trace the true root cause (not surface symptoms) and write `03-plan.md` with targeted fix tasks, regression blast-radius check, and any architectural/migration notes.
   - **Conditional Gate 1:** Pause for human Gate 1 approval ONLY if the fix requires a breaking API/schema change, behavioral trade-off, or multi-module architectural change; otherwise proceed autonomously to fix!

5. **Targeted Fix (`factory-engineer`, tier per complexity in `03-plan.md`)**
   - Implement the clean root-cause fix without unrelated refactors.
   - Verify the previously failing reproduction test now passes (**Green**), add any missing unit/edge-case tests, and confirm lint/typecheck/full test suite/build pass with real evidence.
   - Commit with Conventional Commits (`test(...)` / `fix(...) [<NNNN>]`).

6. **Independent Verification & Zero-Tolerance Polish Loop**
   - `factory-qa-engineer`: verify repro test is Green, run regression + E2E/edge-case checks, finalize `05-qa-report.md`.
   - `factory-code-reviewer` (`strong` for isolated fix; `max` for high-risk/cross-cutting): audit diff → `06-code-review.md`.
   - `factory-security-engineer` (`max`, **mandatory**): audit fix for security regressions, secrets, and dependencies → `07-security-audit.md`.
   - `factory-ux-designer` (`strong`, if `touches_ui: true`): verify UI fix and states → `02-ux.md`.
   - Resolve ALL `BLOCKER`, `MAJOR`, and `MINOR` findings within the 5-cycle escalation ladder ([`core/policies/quality-gates.md`](../policies/quality-gates.md)).

7. **PR, Staging/Preview & STRATEGIC GATE 2 (`factory-devops`)**
   - Generate balanced What & Why `pr-description.md` (clearly explaining root cause & fix outcome without diff-dumping), open PR `[<NNNN>] fix: <summary>`, run staging/preview smoke tests (if configured), and write `08-release.md`.
   - **PAUSE at Gate 2** for human sign-off on PR merge & production deploy.

8. **Production Deploy & Prevention Learning (`factory-devops` → Orchestrator)**
   - Merge PR, deploy to production, verify live health/fix smoke test, update `CHANGELOG.md`, tag patch release (`vX.Y.Z`), and finalize `08-release.md`.
   - Update `ledger.md` (`DONE`), `run-state.md` (`COMPLETED`), and append the root-cause prevention rule to `.ai-factory/lessons.md` so the bug class never recurs.

---

## Exit Criteria

- Both **Red (failing before fix)** and **Green (passing after fix)** evidence recorded in `05-qa-report.md`
- Zero open findings across QA, Code Review, Security, and UX Review
- Balanced What & Why PR merged, production verified, and prevention lesson recorded in `.ai-factory/lessons.md`
