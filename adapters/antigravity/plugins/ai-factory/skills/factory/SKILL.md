---
name: factory
description: >-
  Single universal entry point for the AI Factory 9-role IT & development team.
  Use this skill whenever the user invokes "factory" or asks the AI team to build
  a greenfield app, onboard an existing repository, implement a feature, fix a bug,
  ship a hotfix, resume an active run, or check factory run/ledger status.
---

# AI Factory — Universal Entry Point (Antigravity Adapter)

This is a **thin Antigravity adapter** over the canonical, harness-agnostic AI Factory specifications.

## 1. Resolve Canonical `AI_FACTORY_ROOT`

Derive `<AI_FACTORY_ROOT>` as the directory 5 levels above this `SKILL.md` file (the repository root containing `core/orchestrator.md`).

- Always read canonical role specs, workflows, policies, and templates directly from `<AI_FACTORY_ROOT>/core/`.
- Never copy `<AI_FACTORY_ROOT>/core/`, `adapters/`, or `scripts/` into the active application workspace.

## 2. Load Canonical Orchestrator & Policies

Before taking action, read using `view_file`:

1. `<AI_FACTORY_ROOT>/core/orchestrator.md`
2. `<AI_FACTORY_ROOT>/core/policies/model-routing.md`
3. `<AI_FACTORY_ROOT>/core/policies/quality-gates.md`
4. `<AI_FACTORY_ROOT>/core/policies/git-and-numbering.md`
5. `<AI_FACTORY_ROOT>/core/policies/deployment-contract.md`
6. `<AI_FACTORY_ROOT>/core/policies/learning-loop.md`

Then load the matching workflow playbook from `<AI_FACTORY_ROOT>/core/workflows/` based on your classification of the user's request (`track-0-inception.md`, `track-1-feature.md`, `track-2-bugfix.md`, or `track-3-hotfix.md`).

## 3. Antigravity Subagent Wiring

Define specialist subagents on-demand using `define_subagent` (each with `enable_write_tools: true` so it can write its assigned `.ai-factory/runs/` artifact and run verification commands, while its system prompt enforces strict role boundaries and read-only source rules for reviewers/security):

| Subagent Name | Canonical Role Spec | Role Title |
| :--- | :--- | :--- |
| `factory-product-analyst` | `<AI_FACTORY_ROOT>/core/roles/product-analyst.md` | Product & Business Analyst |
| `factory-ux-designer` | `<AI_FACTORY_ROOT>/core/roles/ux-designer.md` | UI/UX Designer |
| `factory-architect` | `<AI_FACTORY_ROOT>/core/roles/architect.md` | Solutions Architect |
| `factory-engineer` | `<AI_FACTORY_ROOT>/core/roles/engineer.md` | Software Engineer |
| `factory-qa-engineer` | `<AI_FACTORY_ROOT>/core/roles/qa-engineer.md` | QA & Verification Engineer |
| `factory-code-reviewer` | `<AI_FACTORY_ROOT>/core/roles/code-reviewer.md` | Code Reviewer |
| `factory-security-engineer` | `<AI_FACTORY_ROOT>/core/roles/security-engineer.md` | Security Engineer |
| `factory-devops` | `<AI_FACTORY_ROOT>/core/roles/devops.md` | DevOps & Release Engineer |

When calling `define_subagent`, load the role's full Markdown file from `<AI_FACTORY_ROOT>/core/roles/<role>.md` into `system_prompt`, appended with:
- "Always read the target app's `.ai-factory/project-context.md` and `.ai-factory/lessons.md` if present."
- "Use the exact template from `<AI_FACTORY_ROOT>/core/templates/` specified in your prompt."
- "Obey the Evidence-First Verification rule: never claim a check passed without executing the command and recording exit code + output."

## 4. Antigravity Model & Workspace Mapping

When calling `invoke_subagent`:

- **Model Tier Mapping** (from `core/policies/model-routing.md`):
  - `light` → `Model: "flash_lite"`
  - `standard` → `Model: "flash"`
  - `strong` → `Model: "pro"`
  - `max` → `Model: "inherit"` *(uses your active flagship session model)*
- **Workspace Mapping** (from `core/policies/git-and-numbering.md`):
  - Default → `Workspace: "inherit"`
  - Parallel engineering wave (ONLY when `03-plan.md` marks tasks `parallel_safe: true` with disjoint files) → `Workspace: "branch"`

## 5. Human-in-the-Loop Gates

- At **Gate 1 (Plan Sign-Off)** and **Gate 2 (PR Merge & Prod Deploy Sign-Off)** — and if the **Cycle 5 Circuit Breaker** triggers — present a crisp summary with clickable links to the generated `.ai-factory/runs/<NNNN>-<type>-<slug>/` artifacts and pause for explicit user confirmation before proceeding.

## 6. Token Usage Accounting

After each subagent completes, pass its returned `logAbsoluteUri` to the token counter helper in `ai-factory` to compute deterministic token usage (never guess counts):

- **Windows:** `powershell -ExecutionPolicy Bypass -File "<AI_FACTORY_ROOT>/scripts/count-tokens.ps1" -Path "<logAbsoluteUri>"`
- **macOS / Linux:** `"<AI_FACTORY_ROOT>/scripts/count-tokens.sh" "<logAbsoluteUri>"`

Record the returned `input_tokens`, `output_tokens`, `total_tokens`, and `precision` in `.ai-factory/runs/<id>/run-state.md`, mirror the final tier rollup in `08-release.md`, and log the run total in `.ai-factory/ledger.md`.

