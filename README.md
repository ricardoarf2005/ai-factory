# AI Factory

**AI Factory** is a standalone, Markdown-based, multi-harness AI IT & Software Development Team system. Register it globally **once** from this repository and invoke it from **any** application repository (Greenfield or Brownfield) using a single universal command (`factory`) — without ever copying `ai-factory` internals into your apps.

## Core Design Principles

- **One Independent Factory Repo:** Canonical specs live exclusively in `core/`. Target app repos only store their own `.ai-factory/` context, architecture ADRs, sequential ticket ledger, full run audit trails, and lessons learned.
- **9-Role Delivery Squad:** Master Orchestrator (EM) + 8 specialist subagents (`product-analyst`, `ux-designer`, `architect`, `engineer`, `qa-engineer`, `code-reviewer`, `security-engineer`, `devops`).
- **Single Universal Entry Point (`factory`):** Natural-language classification routes automatically across **4 adaptive tracks** (`Track 0A Greenfield Inception` / `Track 0B Brownfield Onboard`, `Track 1 Full Feature`, `Track 2 Bug Fix`, `Track 3 Hotfix`), plus `resume` and `status`.
- **Deterministic Model Routing + Cycle Escalation:** Zero-overhead 4-tier model rubric (`light` → `standard` → `strong` → `max`, where Antigravity `max = inherit` active flagship model and Claude Code `max = opus`) with automatic tier promotion on remediation cycles 3–5.
- **Zero-Tolerance Polish Loop:** All `BLOCKER`, `MAJOR`, and `MINOR` findings block release (max 5 cycles before human circuit breaker), backed by Evidence-First verification, Red→Green bug reproduction, mandatory Security sign-off, and balanced What & Why Git PR descriptions.
- **Strategic Human Gates:** Pauses at **Gate 1 (Plan Sign-Off)** and **Gate 2 (PR Merge & Production Deploy)** with autonomous implementation, QA, review, and security loops in between.

---

## Repository Structure

```text
ai-factory/
├── core/
│   ├── orchestrator.md           # Master EM state machine & routing rules
│   ├── roles/                    # 8 canonical specialist role specs
│   ├── workflows/                # Track 0 (Inception/Onboard), Track 1, Track 2, Track 3
│   ├── policies/                 # Model routing, quality gates, git/numbering, deploy, learning
│   └── templates/                # 13 structured app & run artifact templates (incl. PR template)
├── adapters/
│   ├── antigravity/              # Native Antigravity plugin (plugin.json, rules, factory SKILL.md)
│   └── claude-code/              # Native Claude Code /factory command + 8 thin agent wrappers
└── scripts/
    ├── install.ps1 / install.sh        # One-time global registration + --check doctor mode
    ├── validate.ps1 / validate.sh      # Layer 1 structural, frontmatter, parity & link validator
    └── count-tokens.ps1 / .sh          # Auditable per-task token counter (exact or ~chars/4)
```

---

## Quickstart

### 1. Validate `ai-factory`

```powershell
# Windows (PowerShell)
.\scripts\validate.ps1
```

```bash
# macOS / Linux
./scripts/validate.sh
```

### 2. Register Globally (One-Time Setup)

```powershell
# Windows (PowerShell) — registers Antigravity (~/.gemini/config/plugins.json) & Claude Code (~/.claude/)
.\scripts\install.ps1

# Verify registration health anytime
.\scripts\install.ps1 -Check
```

```bash
# macOS / Linux
./scripts/install.sh
./scripts/install.sh --check
```

### 3. Use Inside Any App Repository

Open any empty directory (Greenfield) or existing codebase (Brownfield) in **Antigravity** or **Claude Code** and invoke `factory`:

- **Greenfield app:** `factory Build an invoice tracking SaaS with multi-currency support and PDF export`
- **New feature:** `factory Add Google OAuth login with role-based access control`
- **Bug fix:** `factory Fix split-tax rounding mismatch where checkout total is off by $0.01`
- **Hotfix:** `factory Update footer copyright year and broken support email link`
- **Resume / Status:** `factory resume` or `factory status`

Inside the app repo, AI Factory creates and commits a clean, sequentially numbered audit trail under `.ai-factory/`:

```text
<your-app>/
└── .ai-factory/
    ├── project-context.md
    ├── ledger.md                 # Monotonic ID register: 0000, 0001, 0002, ...
    ├── lessons.md
    ├── architecture/
    └── runs/
        ├── 0000-init-<app>/
        ├── 0001-feat-<slug>/
        └── 0002-bug-<slug>/
```

---

## Canonical References

- [Master Orchestrator](./core/orchestrator.md)
- [Model Routing & Cycle Escalation](./core/policies/model-routing.md)
- [Quality Gates & Zero-Tolerance Polish Loop](./core/policies/quality-gates.md)
- [Git, Ticket Numbering & PR Descriptions](./core/policies/git-and-numbering.md)
- [Deployment Contract](./core/policies/deployment-contract.md)
- [Continuous Learning Loop](./core/policies/learning-loop.md)
