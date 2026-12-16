# Policy: Continuous Learning Loop

AI Factory improves reliability over time inside every application while strictly preserving the independence and stability of the `ai-factory` repository.

---

## 1. Per-App Learning (`.ai-factory/lessons.md`)

At the end of every completed (or escalated) run, the Orchestrator reviews:
- Any bugs or regressions fixed
- Any QA, Code Review, Security, or UX findings that required remediation cycles (especially Cycle 3+ escalations)
- Any deployment, environment, or tooling gotchas encountered

### Update Rules
- Append **only durable, non-obvious, actionable lessons** to the app's `.ai-factory/lessons.md`.
- Keep entries concise, categorized (e.g., `Architecture`, `Testing`, `Security`, `UX`, `DevOps`, `Tooling`), and linked to the run ID (`[<NNNN>]`).
- **Do NOT add noise:** Skip trivial one-off typos or obvious language basics.
- **Deduplicate & prune:** Merge overlapping lessons and remove obsolete ones when architecture changes.
- Every specialist subagent MUST read `.ai-factory/lessons.md` at the start of future runs in that app so mistakes are never repeated.

---

## 2. Factory-Level Improvement Suggestions (Opt-In Only)

- **Strict Immutability Rule:** While executing inside an app repository, the Orchestrator and subagents MUST NEVER automatically edit files inside the `ai-factory` repository.
- If a run exposes a recurring gap in `ai-factory` itself (for example, a missing prompt check, a template gap, or a routing edge case), the Orchestrator records a short `## Suggested AI Factory Improvements (Opt-In)` section in the final summary shown to the user.
- The user decides whether to apply those improvements directly in the `ai-factory` repository later.
