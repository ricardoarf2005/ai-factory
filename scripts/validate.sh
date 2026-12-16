#!/usr/bin/env bash
set -euo pipefail

# Layer 1 Automated Structural & Contract Validator for AI Factory (POSIX).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ERRORS=0
CHECKS=0

pass() {
  CHECKS=$((CHECKS + 1))
  echo "  [PASS] $1"
}

fail() {
  CHECKS=$((CHECKS + 1))
  ERRORS=$((ERRORS + 1))
  echo "  [FAIL] $1" >&2
}

echo "Running AI Factory Structural & Contract Validator..."

ROLES=(product-analyst ux-designer architect engineer qa-engineer code-reviewer security-engineer devops)
WORKFLOWS=(track-0-inception track-1-feature track-2-bugfix track-3-hotfix)
POLICIES=(model-routing quality-gates git-and-numbering deployment-contract learning-loop)
TEMPLATES=(project-context ledger lessons run-state 01-spec 02-ux 03-plan 04-threat-model 05-qa-report 06-code-review 07-security-audit 08-release pr-description)

# 1. Required files
MISSING=0
check_file() {
  if [[ ! -f "$REPO_ROOT/$1" ]]; then
    fail "Missing required file: $1"
    MISSING=$((MISSING + 1))
  fi
}

check_file "core/orchestrator.md"
for r in "${ROLES[@]}"; do check_file "core/roles/$r.md"; done
for w in "${WORKFLOWS[@]}"; do check_file "core/workflows/$w.md"; done
for p in "${POLICIES[@]}"; do check_file "core/policies/$p.md"; done
for t in "${TEMPLATES[@]}"; do check_file "core/templates/$t.md"; done
check_file "adapters/antigravity/plugins/ai-factory/plugin.json"
check_file "adapters/antigravity/plugins/ai-factory/rules/AGENTS.md"
check_file "adapters/antigravity/plugins/ai-factory/skills/factory/SKILL.md"
check_file "adapters/claude-code/commands/factory.md"
for r in "${ROLES[@]}"; do check_file "adapters/claude-code/agents/factory-$r.md"; done
check_file "scripts/install.ps1"
check_file "scripts/install.sh"
check_file "scripts/validate.ps1"
check_file "scripts/validate.sh"
check_file "scripts/count-tokens.ps1"
check_file "scripts/count-tokens.sh"
[[ "$MISSING" -eq 0 ]] && pass "All required canonical, adapter, and script files exist"

# 2. Role mandatory headings
HEADING_ERR=0
for r in "${ROLES[@]}"; do
  f="$REPO_ROOT/core/roles/$r.md"
  for h in "## Mission" "## Required Inputs" "## Responsibilities" "## Constraints & Non-Goals" "## Outputs" "## Handoff Checklist"; do
    if ! grep -Eq "^${h}[[:space:]]*$" "$f"; then
      fail "core/roles/$r.md missing heading: $h"
      HEADING_ERR=$((HEADING_ERR + 1))
    fi
  done
done
[[ "$HEADING_ERR" -eq 0 ]] && pass "All 8 role specs contain all 6 mandatory headings"

# 3. Adapter-to-core parity
PARITY_ERR=0
for r in "${ROLES[@]}"; do
  id="factory-$r"
  grep -Fq "$id" "$REPO_ROOT/core/orchestrator.md" || { fail "orchestrator.md missing $id"; PARITY_ERR=$((PARITY_ERR + 1)); }
  grep -Fq "$id" "$REPO_ROOT/adapters/antigravity/plugins/ai-factory/skills/factory/SKILL.md" || { fail "SKILL.md missing $id"; PARITY_ERR=$((PARITY_ERR + 1)); }
  grep -Fq "$id" "$REPO_ROOT/adapters/claude-code/commands/factory.md" || { fail "Claude factory.md missing $id"; PARITY_ERR=$((PARITY_ERR + 1)); }
  grep -Fq "core/roles/$r.md" "$REPO_ROOT/adapters/claude-code/agents/$id.md" || { fail "Claude $id.md missing core/roles/$r.md"; PARITY_ERR=$((PARITY_ERR + 1)); }
done
[[ "$PARITY_ERR" -eq 0 ]] && pass "100% adapter-to-core parity verified across all 8 specialist roles"

# 4. 4-tier model policy integrity
if grep -Fq '`light`' "$REPO_ROOT/core/policies/model-routing.md" && \
   grep -Fq '`standard`' "$REPO_ROOT/core/policies/model-routing.md" && \
   grep -Fq '`strong`' "$REPO_ROOT/core/policies/model-routing.md" && \
   grep -Fq '`max`' "$REPO_ROOT/core/policies/model-routing.md" && \
   grep -Fq 'Model: "inherit"' "$REPO_ROOT/adapters/antigravity/plugins/ai-factory/skills/factory/SKILL.md"; then
  pass "4-tier deterministic model ladder & max->inherit mapping verified"
else
  fail "4-tier model ladder or Antigravity max->inherit mapping incomplete"
fi

# 5. Relative link check
BROKEN=0
while IFS= read -r -d '' mf; do
  dir="$(dirname "$mf")"
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    [[ "$rel" == *"<"* || "$rel" == *">"* ]] && continue
    if [[ ! -e "$dir/$rel" ]]; then
      fail "Broken relative link in ${mf#"$REPO_ROOT"/} -> $rel"
      BROKEN=$((BROKEN + 1))
    fi
  done < <(grep -Eo '\]\(\.\.?/[^)#[:space:]]+' "$mf" | sed 's/^](//' || true)
done < <(find "$REPO_ROOT/core" "$REPO_ROOT/adapters" -name '*.md' -print0; printf '%s\0' "$REPO_ROOT/README.md")
[[ "$BROKEN" -eq 0 ]] && pass "Zero broken relative Markdown links"

echo ""
if [[ "$ERRORS" -gt 0 ]]; then
  echo "VALIDATION FAILED: $ERRORS error(s) out of $CHECKS checks." >&2
  exit 1
fi
echo "VALIDATION PASSED: All $CHECKS checks passed with 0 errors."
