# Workflow: Track 3 — Fast-Track / Hotfix / Small Chore

## Trigger

A tightly scoped, low-risk change (isolated 1–2 file tweak, urgent production hotfix with known root cause, copy/config update, or small chore) where full Product PRD + Architecture ADR ceremonies would be disproportionate.

> **Auto-Promotion Rule:** If during implementation or review the change touches >3 files, alters public API/DB contracts, introduces new user flows, or reveals an unclear root cause, the Orchestrator MUST immediately promote the run to **Track 1 (Feature)** or **Track 2 (Bug Fix)** and run the missing planning/Gate 1 steps.

---

## Stage-by-Stage Execution

1. **Lightweight Intake, Ledger & Branching (Orchestrator)**
   - Read `.ai-factory/project-context.md`, `lessons.md`, and `ledger.md`.
   - Increment `.ai-factory/ledger.md` → allocate `<NNNN>` and create `.ai-factory/runs/<NNNN>-fix-<slug>/run-state.md`.
   - Create branch `fix/<NNNN>-<slug>` from up-to-date default branch.
   - Write a concise inline mini-spec (`01-spec.md`) capturing goal, acceptance check, `touches_ui`, and `security_sensitive`.
   - Log initial model tiers in `run-state.md` (typically `light` or `standard` for `engineer`, `strong` for `code-reviewer`, **`max` always for `security-engineer`**).

2. **Focused Implementation (`factory-engineer`)**
   - If this hotfix addresses a bug, write and verify the failing reproduction test FIRST (Red→Green invariant still holds!).
   - Apply the minimal, clean change + tests, and run lint/typecheck/tests/build with real command evidence.
   - Commit with Conventional Commits `[<NNNN>]`.

3. **Mandatory Verification & Zero-Tolerance Polish Loop**
   - Fast-track skips upfront PRD/ADR ceremony, **never** skips quality or security verification:
     - `factory-qa-engineer` (`standard`) → execute test suite + acceptance verification → `05-qa-report.md`
     - `factory-code-reviewer` (`strong`) → audit diff → `06-code-review.md`
     - `factory-security-engineer` (`max`, **mandatory**) → security/secret/dependency audit → `07-security-audit.md`
     - `factory-ux-designer` (`strong`, if `touches_ui: true`) → UI check in `02-ux.md`
   - Resolve ALL `BLOCKER`, `MAJOR`, and `MINOR` findings using the 5-cycle escalation ladder.

4. **PR, Staging & STRATEGIC GATE 2 (`factory-devops`)**
   - Author balanced What & Why `pr-description.md`, open PR `[<NNNN>] fix: <summary>`, verify preview/staging (if configured), and prepare `08-release.md`.
   - **PAUSE at Gate 2** for human sign-off before merge & production deploy.

5. **Production Deploy & Audit Finalization (`factory-devops` → Orchestrator)**
   - Merge PR, deploy & verify live health, update `CHANGELOG.md`, tag patch release if applicable, finalize `08-release.md`, mark `ledger.md` `DONE`, and log any durable lesson to `.ai-factory/lessons.md`.

---

## Exit Criteria

- Zero open findings across QA, Code Review, and Security Audit
- Balanced What & Why PR merged, live deploy verified, and full audit trail committed in `.ai-factory/runs/<NNNN>-fix-<slug>/`
