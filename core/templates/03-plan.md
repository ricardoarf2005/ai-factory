# Architecture & Task Plan — [<NNNN>] <Title>

## Technical Summary & Approach

`<Concise description of architectural approach, key trade-offs, and alignment with .ai-factory/architecture/overview.md.>`

## Root Cause Analysis *(Track 2 Bugs / Cycle 4–5 Escalations — mark N/A if standard Feature)*

- **Root Cause:** `<true underlying cause>`
- **Why Prior Safeguards Missed It:** `<gap>`
- **Blast Radius:** `<related modules checked>`

## Data Model, API & Interface Contracts

- **Data / Schema Changes:** `<tables, fields, migrations, backward compatibility>`
- **API / Function Contracts:** `<endpoints, request/response shapes, error codes>`
- **New Dependencies (if any):** `<package + justification, or None>`
- **ADRs Created / Updated:** `<links to .ai-factory/architecture/ADR-NNN-*.md or None>`

## Atomic Task Breakdown & Execution Waves

> `parallel_safe: true` is permitted ONLY when tasks within the same wave own strictly disjoint files.

| Wave | Task ID | Description | Owned Files | Complexity Signals | Suggested Tier | `parallel_safe` | Verification Check |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `T1` | `<atomic task>` | `<exact file paths>` | `<none or risk tags>` | `<light/standard/strong/max>` | `false` | `<test/check>` |

## Risks & Rollback Considerations

- `<Key technical risk and mitigation>`
