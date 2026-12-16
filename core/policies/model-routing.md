# Policy: Deterministic Model Routing & Cycle Escalation

This policy acts as an **embedded deterministic Model & Token Advisor** inside the Orchestrator. It incurs **zero extra advisor LLM calls**, ensures every model selection is auditable in `run-state.md`, minimizes token spend on routine steps, and guarantees flagship reasoning whenever complexity or retry cycles demand it.

---

## 1. Abstract 4-Tier Model Ladder

Every role invocation selects one of four abstract tiers, mapped cleanly to the active harness:

| Abstract Tier | Antigravity (`invoke_subagent` `Model`) | Claude Code (agent `model`) | Intended Capability Band |
| :--- | :--- | :--- | :--- |
| **`light`** | `flash_lite` | `haiku` | Mechanical edits, boilerplate scaffolding, copy/config tweaks, formatting, changelog/PR drafts, ledger updates |
| **`standard`** | `flash` | `sonnet` | Codebase discovery, isolated single-file CRUD/UI changes, routine test execution, basic DevOps deploy/smoke runs, straightforward bug specs |
| **`strong`** | `pro` | `sonnet` | Full Product specs, UX design & UI review, multi-file feature implementation, QA E2E/edge-case test authoring, standard Code Reviews, greenfield CI/CD & IaC setup |
| **`max`** | `inherit` *(active flagship session model)* | `opus` *(or `inherit` if session is flagship)* | Orchestrator, Greenfield & complex Architecture, Threat Modeling, Security Audits, Deep Code Reviews, complex Bug RCA, high-risk implementation, and Cycle 4–5 escalations |

> **Important Antigravity Rule:** Never assume `pro` is the highest Gemini model. When the session runs on a flagship model, **`inherit`** is the true `max` tier. Use `pro` for `strong` and `inherit` for `max`.

---

## 2. Default Base Tiers by Role & Work Type (Cycles 1–2)

| Role | `light` | `standard` | `strong` | `max` |
| :--- | :--- | :--- | :--- | :--- |
| **`orchestrator`** | — | — | — | Always (active session) |
| **`product-analyst`** | — | Bug specs, Track 3 triage | Track 1 Features, Track 0 Inception | — |
| **`ux-designer`** | Copy/token tweaks | — | All UX design & UI reviews | Complex design-system inception (optional bump) |
| **`architect`** | — | — | Routine Track 1 feature plans | Track 0 Greenfield/Onboard, complex Bug RCA, breaking schema/API changes |
| **`engineer`** | Boilerplate, config, static templates | Isolated single-file CRUD/UI, simple bug fixes | Multi-file features, core business logic, refactors | Auth/crypto/payments, concurrency/state machines, DB migrations |
| **`qa-engineer`** | — | Running existing suites, simple bug repro | E2E, integration, edge-case & UI test authoring | Complex race/security/regression repros |
| **`code-reviewer`** | — | — | Track 3 Hotfix / tiny isolated changes | Track 0 Inception, Track 1 Features, high-risk Track 2 Bugs |
| **`security-engineer`** | — | — | — | **Always `max`** (hard floor — never downgrade) |
| **`devops`** | PR description & `CHANGELOG.md` drafts | Routine preview/prod deploy & smoke checks | Greenfield CI/CD, Docker/IaC, deploy pipeline creation | Complex production infra/migration rollouts |

---

## 3. Complexity Modifiers (Automatic +1 Tier Bump)

Before finalizing the Cycle 1–2 tier for any `engineer`, `architect`, `qa-engineer`, or `code-reviewer` task, check these risk signals. If **any** apply, promote the task by **+1 tier** (capped at `max`):

- Touches authentication, authorization, cryptography, secrets, billing, or PII.
- Modifies database schemas, migrations, or irreversible data transforms.
- Involves concurrency, distributed state, webhooks, retries, or caching invalidation.
- Spans **more than 5 tightly coupled modules/files** or crosses public API contracts.
- Requires diagnosing an intermittent/non-deterministic bug.

---

## 4. Per-App Cost Policy Overrides

Each app's `.ai-factory/project-context.md` may specify `model_policy`:

- **`balanced` (default):** Use Section 2 + Section 3 exactly as written.
- **`cost-optimized`:** Shift `engineer`, `qa-engineer`, and `devops` down by 1 tier on Cycles 1–2 (minimum `light`), relying on the Cycle Escalation Ladder to promote only when needed. Hard floors still apply (`security-engineer` always `max`; Greenfield `architect` always `max`).
- **`max-quality`:** Start `engineer`, `architect`, `code-reviewer`, and `security-engineer` at `max` from Cycle 1.
- **Explicit per-role locks:** If `project-context.md` pins a specific role to a minimum tier, honor the higher of the pin or the computed tier.

---

## 5. Cycle-Based Escalation Ladder (Zero-Tolerance Loop)

When any quality gate (QA, Code Review, Security, or UX Review) rejects work and triggers a remediation cycle:

| Remediation Cycle | Tier Rule | Additional Action |
| :--- | :--- | :--- |
| **Cycles 1–2** | Execute at the initially assigned tier. | Standard targeted fix & re-verification. |
| **Cycle 3** | **Auto-promote +1 tier** (`light → standard → strong → max`) for the failing `engineer` task and re-verifying reviewer/QA if below `max`. | Re-check root cause, not just symptoms. |
| **Cycles 4–5** | **Force `max` tier** (`inherit` / `opus`) for fixing and re-verification. | If the **same finding repeats twice unchanged**, summon `factory-architect` at `max` tier to produce a root-cause design directive before `factory-engineer` edits code. |
| **After Cycle 5** | **Circuit Breaker — STOP.** | Halt autonomous loop, mark run `ESCALATED` in `run-state.md`, and escalate to the human. |

---

## 6. Auditability Requirement

Every run MUST log its Model Routing Plan, Cycle Escalations, and Token Spend in `.ai-factory/runs/<id>/run-state.md` under `## Model Routing & Token Usage Log` with:
- Stage / Task ID
- Role & Cycle
- Assigned Abstract Tier & Concrete Harness Model
- Rationale (base rule, complexity modifier, or cycle escalation trigger)
- Input Tokens, Output Tokens, Total Tokens, and Precision (`exact` | `estimated (~chars/4)` | `N/A`)

---

## 7. Token Usage Accounting (Evidence-First)

At the end of **every completed specialist task/stage** — and as a final rollup at the end of the run — the Orchestrator records token spend so you can audit how well the 4-tier ladder optimizes cost without compromising quality.

### Anti-Hallucination Rule (Precision Labels Required)
- **Never guess or fabricate token counts.** Every recorded number MUST carry one of three explicit precision labels:
  1. **`exact`** — Taken directly from harness telemetry, subagent response usage footers, or session JSONL `usage` fields (e.g., Claude Code `usage.input_tokens` / `output_tokens`).
  2. **`estimated (~chars/4)`** — Computed deterministically via `scripts/count-tokens.ps1` (Windows) or `scripts/count-tokens.sh` (POSIX) against the subagent's `transcript_full.jsonl` / `transcript.jsonl` (e.g., Antigravity `logAbsoluteUri`).
  3. **`N/A`** — Recorded only if neither harness telemetry nor transcript logs are accessible in the environment.

### Where Token Counts Are Recorded
1. **Per-Stage / Per-Task (live):** Logged immediately after each subagent finishes in `.ai-factory/runs/<NNNN>-<type>-<slug>/run-state.md` under `## Model Routing & Token Usage Log`.
2. **Run Rollup by Tier:** Aggregated by abstract tier (`light`, `standard`, `strong`, `max`) + grand total in `run-state.md` (`## Run Token Summary`) AND mirrored in `.ai-factory/runs/<NNNN>-<type>-<slug>/08-release.md` (`## Token Usage Summary`).
3. **Cross-Ticket Ledger:** Final run total (e.g., `42,150 (exact)` or `~48,200 (est)`) recorded in `.ai-factory/ledger.md` under the `Tokens` column.

