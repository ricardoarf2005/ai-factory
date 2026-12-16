<!--
PR Description Calibration Guardrail ("Nothing too specific, nothing too generic"):
- State clearly WHAT was done (capabilities, behavioral fixes, structural outcomes) and WHY it was done (user need, root cause, business or technical motivation).
- Do NOT write vague one-liners ("Fixed bug and updated tests").
- Do NOT write line-by-line diff dumps ("Renamed variable x on line 42").
-->

## Summary — What Was Done

<2–4 clear bullet points or a concise paragraph describing the concrete outcome, capabilities added, or behavior changed at a feature/system level.>

## Motivation — Why It Was Done

<1–3 concise sentences explaining the user problem, defect root cause, or technical goal driving this change.>

## Key Changes

- **<Area / Module 1>:** <High-level summary of what changed and its effect>
- **<Area / Module 2>:** <High-level summary of what changed and its effect>

## Verification & Quality Gates

- **Tests & Build:** <e.g., Unit, integration, E2E, lint, typecheck, and build all passed>
- **Reviews:** QA (`PASS`), Code Review (`APPROVE`), Security Audit (`APPROVE`), UI Review (`APPROVE` / `N/A`) — 0 open findings
- **Staging / Preview:** <Verified URL / artifact smoke check, or N/A>

## Audit Trail

- **Ticket ID:** `[<NNNN>]`
- **Run Folder:** `.ai-factory/runs/<NNNN>-<type>-<slug>/`
- **Breaking Changes / Migrations:** <None — or concise callout>
