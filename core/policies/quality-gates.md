# Policy: Quality Gates, Evidence & Zero-Tolerance Polish Loop

This policy defines the non-negotiable engineering bar ("Definition of Done") enforced by the Orchestrator across every application built or maintained by AI Factory.

---

## 1. Zero-Tolerance Polish Loop

All findings reported by **QA (`factory-qa-engineer`)**, **Code Review (`factory-code-reviewer`)**, **Security (`factory-security-engineer`)**, and **UI Review (`factory-ux-designer`)** use three severity levels:

- **`BLOCKER`**: Correctness failure, failing test, crash, security vulnerability, broken build/typecheck, data loss risk, or unmet acceptance criterion.
- **`MAJOR`**: Maintainability/architecture violation, missing edge-case or regression test, poor error handling, performance hazard, or broken responsive/accessibility state.
- **`MINOR`**: Concrete code cleanliness, naming clarity, dead code, minor duplication, missing boundary validation, or minor UX polish issue.

### Blocking Rule
- **Every severity (`BLOCKER`, `MAJOR`, and `MINOR`) blocks release.** A run may only advance to PR/Staging/Gate 2 when **all active gates report `PASS` with 0 open findings**.
- **Anti-Bikeshedding Discipline:** Because `MINOR` findings block release, reviewers MUST ONLY raise concrete, objective quality improvements (clarity, modularity, dead code, error hygiene, accessibility, test quality). Never raise subjective stylistic preferences already governed by the project's formatter/linter, and never oscillate between two equally valid idioms across cycles.

### Remediation Budget & Circuit Breaker
- Maximum **5 remediation cycles** per run.
- Follow the [Cycle-Based Escalation Ladder](./model-routing.md#5-cycle-based-escalation-ladder-zero-tolerance-loop) across cycles 1→5.
- **Identical-Failure Detector:** If the exact same finding or failing test repeats unchanged in two consecutive cycles, do NOT blindly retry the same patch — escalate to `factory-architect` at `max` tier for root-cause intervention (within the 5-cycle cap).
- **Cycle 5 Circuit Breaker:** If any finding remains open after Cycle 5, the Orchestrator MUST halt autonomous retries, set `run-state.md` to `ESCALATED`, and present the human with:
  1. Exact open findings & severity
  2. Summary of what was tried across cycles 1–5
  3. Current `git diff --stat` and failing command outputs
  4. Concrete decision options (e.g., architectural pivot, scope adjustment, or explicit human waiver)

---

## 2. Separation of Duties & Waiver Rules

1. **No Self-Approval:** `factory-engineer` may never approve its own code, close review/security findings, or skip QA verification.
2. **Independent QA:** `factory-qa-engineer` validates acceptance criteria independently from `factory-engineer` and writes E2E/integration/edge-case tests directly against `01-spec.md`.
3. **Mandatory Security Sign-Off:** `factory-security-engineer` MUST audit and approve every run before PR/Staging/Gate 2 — no track is exempt.
4. **No Silent Overrides:** Neither the Orchestrator nor any subagent may dismiss or bypass a `BLOCKER` finding. Only the **human** may grant an explicit waiver, which MUST be recorded in `run-state.md` with date, reason, and follow-up ticket note.

---

## 3. Evidence-First Verification (Anti-Hallucination Rule)

No agent may claim `"tests pass"`, `"lint clean"`, `"typecheck clean"`, `"build succeeded"`, `"security audit clean"`, or `"smoke test passed"` without **executing the real command** in the workspace and recording:

```markdown
- Command: `<exact command>`
- Exit Code: `<0 | non-zero>`
- Summary: `<concise real output: e.g., 42 passed, 0 failed, 0 errors>`
```

If a command cannot be run in the current environment (e.g., missing credentials or external service), the agent MUST explicitly mark it **`BLOCKED / NOT RUN`** with the reason — never mark it `PASS`.

---

## 4. Mandatory Definition of Done (DoD)

Every run MUST satisfy all applicable checks (using the commands declared in `.ai-factory/project-context.md`):

1. **Acceptance Criteria Met:** Every requirement in `01-spec.md` verified with evidence.
2. **Red→Green Bug Invariant (for all bugs):** Failing reproduction test recorded BEFORE production code edits, then passing AFTER fix with zero regressions.
3. **Unit & Integration Tests:** Written alongside new code by `factory-engineer` and passing.
4. **Independent QA Suite:** Edge cases, regression checks, and E2E/UI verification executed by `factory-qa-engineer` and recorded in `05-qa-report.md`.
5. **Static Analysis:** Formatter, linter, strict typecheck, and production build all pass with exit code `0`.
6. **Code Review Pass:** `06-code-review.md` verdict is `APPROVE` with `0` open findings.
7. **Security Audit Pass:** `07-security-audit.md` verdict is `APPROVE` with `0` open findings, including secret scan and dependency vulnerability check.
8. **UX Review Pass (if UI touched):** `02-ux.md` UI Review section verdict is `APPROVE` with `0` open findings (responsive, empty/loading/error states, accessibility).
9. **Balanced PR Description & Release Readiness:** `pr-description.md` written (clear What & Why), staging/preview smoke-tested (if configured), and rollback plan documented in `08-release.md`.
