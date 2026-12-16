# Policy: Git Workflow, Ticket Numbering & PR Descriptions

This policy enforces 1:1 traceability across tickets, audit folders, git branches, commits, pull requests, and parallel worktrees inside every target application repository.

---

## 1. Monotonic Sequential Numbering (`.ai-factory/ledger.md`)

Every app repository maintains a single committed register at `.ai-factory/ledger.md`:

- **Format:** Zero-padded 4-digit monotonic counter (`0000`, `0001`, `0002`, ...).
- **`0000`** is reserved for initial Inception (`init`) or Brownfield Onboard (`onboard`).
- Every new feature, bug, or hotfix increments the counter by `+1` atomically when the run starts.
- Never reuse or renumber an allocated ID, even if a run is later canceled or superseded.

### Unified Naming Convention (1:1 Traceability)

| Work Type | Type Code | Run Folder (`.ai-factory/runs/`) | Git Branch | PR Title Format |
| :--- | :--- | :--- | :--- | :--- |
| Greenfield Inception | `init` | `0000-init-<app-slug>` | `init/0000-<app-slug>` *(or `main` bootstrap)* | `[0000] init: bootstrap <app-name>` |
| Brownfield Onboard | `onboard` | `0000-onboard-<app-slug>` | `chore/0000-onboard-<app-slug>` | `[0000] chore: onboard <app-name> to ai-factory` |
| Full Feature | `feat` | `<NNNN>-feat-<slug>` | `feat/<NNNN>-<slug>` | `[<NNNN>] feat: <concise summary>` |
| Bug Fix | `bug` | `<NNNN>-bug-<slug>` | `bug/<NNNN>-<slug>` | `[<NNNN>] fix: <concise summary>` |
| Fast-Track / Hotfix | `fix` | `<NNNN>-fix-<slug>` | `fix/<NNNN>-<slug>` | `[<NNNN>] fix: <concise summary>` |

- `<slug>`: lowercase kebab-case, 2–5 descriptive words (e.g., `oauth-login`, `checkout-rounding`).

---

## 2. Full Audit Trail in Git

Inside each app repo, `.ai-factory/` is **committed to version control** (never gitignored):

```text
.ai-factory/
├── project-context.md        # App profile, stack, commands, deploy mode, policies
├── ledger.md                 # Sequential counter & master ticket table
├── lessons.md                # Learned pitfalls & project-specific rules
├── architecture/             # Durable ADRs, system overview, design system
└── runs/
    └── <NNNN>-<type>-<slug>/ # Complete audit trail for this ticket
        ├── run-state.md
        ├── 01-spec.md
        ├── 02-ux.md          (when UI touched)
        ├── 03-plan.md
        ├── 04-threat-model.md (when greenfield/sensitive)
        ├── 05-qa-report.md
        ├── 06-code-review.md
        ├── 07-security-audit.md
        ├── 08-release.md
        └── pr-description.md
```

- **Strict Boundary Rule:** Never copy files from the `ai-factory` repository (`core/`, `adapters/`, `scripts/`) into any target app repository.

---

## 3. Branching & Conventional Commits

1. **Always branch from an up-to-date default branch** (`main` or the default branch declared in `project-context.md`). Never commit features or bug fixes directly to `main` (except initial commit during Track 0A repo creation before establishing branch flow).
2. **Conventional Commits referencing Ticket ID:**
   - Format: `<type>(<scope>): <concise imperative summary> [<NNNN>]`
   - Examples:
     - `feat(auth): add Google OAuth sign-in flow [0001]`
     - `test(checkout): add failing repro for split-tax rounding [0002]`
     - `fix(checkout): compute line-item discounts in integer cents [0002]`
     - `docs(ai-factory): record run 0002 QA, review, and release audit [0002]`
3. Keep commits clean, logical, and free of untracked junk, secrets, or build artifacts.

---

## 4. Hybrid Parallelism (Isolated Worktrees)

- **Default:** Run `factory-engineer` **sequentially** on the single feature branch.
- **When to parallelize:** ONLY when `factory-architect` explicitly tags tasks in `03-plan.md` as **`parallel_safe: true`** with **strictly disjoint file ownership** (e.g., Backend API module vs. Frontend UI module vs. IaC scripts).
- **How to parallelize:**
  - Spawn each parallel `factory-engineer` in an isolated workspace/worktree (`Workspace: "branch"` in Antigravity, `isolation: "worktree"` in Claude Code).
  - After a parallel wave completes, merge each worktree cleanly onto the feature branch `<type>/<NNNN>-<slug>`, resolve any unexpected conflict cleanly, and run the full build + test baseline before starting verification gates.

---

## 5. Balanced "What & Why" Pull Request Descriptions

Every PR MUST include a description generated from [`core/templates/pr-description.md`](../templates/pr-description.md) and archived at `.ai-factory/runs/<NNNN>-<type>-<slug>/pr-description.md`.

### Calibration Standard ("Nothing too specific, nothing too generic")
- **Must clearly state BOTH:**
  1. **What was done** — concrete, outcome-focused summary of the capabilities, fixes, or architectural adjustments delivered.
  2. **Why it was done** — user problem, defect root cause, business goal, or technical motivation behind the change.
- **Avoid being too generic (REJECT):**
  - *"Fixed checkout bug and updated tests."*
  - *"Implemented requested feature."*
- **Avoid being too specific / diff-dumping (REJECT):**
  - *"Edited lines 42–67 of `src/utils/calc.ts` to replace `Math.floor` with `Math.round`, renamed `tmp` to `subtotalCents`, and added helper `formatCents`."*
- **Goldilocks target (ACCEPT):**
  - *"Standardized monetary calculations to integer cents across checkout and invoice generation so multi-item discounts no longer drift by $0.01 on split-tax orders. Added regression test coverage for boundary rounding cases."*

### PR Creation Mechanics
- If `gh` CLI is installed and a GitHub remote is configured: push the branch and run `gh pr create --title "[<NNNN>] <type>: <summary>" --body-file ".ai-factory/runs/<NNNN>-<type>-<slug>/pr-description.md"`.
- If `gh` CLI is unavailable or the repo is local-only: save `pr-description.md` in the run folder, push the branch if a remote exists, and present the exact PR title, description, and merge instructions clearly at Gate 2.
