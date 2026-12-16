#!/usr/bin/env bash
set -euo pipefail

# Globally registers AI Factory for Antigravity and Claude Code without copying
# factory internals into any target application repository.
# Usage:
#   ./scripts/install.sh
#   ./scripts/install.sh --check
#   ./scripts/install.sh --uninstall

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
AGY_PLUGINS_DIR="$REPO_ROOT/adapters/antigravity/plugins"
AGY_CONFIG_DIR="$HOME/.gemini/config"
AGY_PLUGINS_JSON="$AGY_CONFIG_DIR/plugins.json"

CLAUDE_COMMANDS_DIR="$HOME/.claude/commands"
CLAUDE_AGENTS_DIR="$HOME/.claude/agents"
SRC_CLAUDE_CMD="$REPO_ROOT/adapters/claude-code/commands/factory.md"
SRC_CLAUDE_AGENTS_DIR="$REPO_ROOT/adapters/claude-code/agents"

MODE="install"
if [[ "${1:-}" == "--check" ]]; then
  MODE="check"
elif [[ "${1:-}" == "--uninstall" ]]; then
  MODE="uninstall"
fi

render_file() {
  local src="$1"
  local escaped_root
  escaped_root="$(printf '%s\n' "$REPO_ROOT" | sed 's/[&/\]/\\&/g')"
  sed "s/{{AI_FACTORY_ROOT}}/$escaped_root/g" "$src"
}

upsert_agy_json() {
  mkdir -p "$AGY_CONFIG_DIR"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$AGY_PLUGINS_JSON" "$AGY_PLUGINS_DIR" <<'PY'
import json, os, sys
path, target = sys.argv[1], sys.argv[2]
data = {"entries": []}
if os.path.exists(path) and os.path.getsize(path) > 0:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
entries = data.setdefault("entries", [])
if not any(isinstance(e, dict) and e.get("path") == target for e in entries):
    entries.append({"path": target})
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  elif command -v node >/dev/null 2>&1; then
    node -e '
      const fs = require("fs");
      const [file, target] = process.argv.slice(1);
      let data = { entries: [] };
      if (fs.existsSync(file) && fs.statSync(file).size > 0) {
        data = JSON.parse(fs.readFileSync(file, "utf8"));
      }
      data.entries = Array.isArray(data.entries) ? data.entries : [];
      if (!data.entries.some(e => e && e.path === target)) {
        data.entries.push({ path: target });
      }
      fs.writeFileSync(file, JSON.stringify(data, null, 2) + "\n", "utf8");
    ' "$AGY_PLUGINS_JSON" "$AGY_PLUGINS_DIR"
  else
    if [[ ! -f "$AGY_PLUGINS_JSON" ]]; then
      printf '{\n  "entries": [\n    { "path": "%s" }\n  ]\n}\n' "$AGY_PLUGINS_DIR" > "$AGY_PLUGINS_JSON"
    elif ! grep -Fq "$AGY_PLUGINS_DIR" "$AGY_PLUGINS_JSON"; then
      echo "ERROR: Please install python3 or node, or add \"$AGY_PLUGINS_DIR\" manually to $AGY_PLUGINS_JSON" >&2
      exit 1
    fi
  fi
}

remove_agy_json() {
  [[ -f "$AGY_PLUGINS_JSON" ]] || return 0
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$AGY_PLUGINS_JSON" "$AGY_PLUGINS_DIR" <<'PY'
import json, sys
path, target = sys.argv[1], sys.argv[2]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
data["entries"] = [e for e in data.get("entries", []) if not (isinstance(e, dict) and e.get("path") == target)]
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  elif command -v node >/dev/null 2>&1; then
    node -e '
      const fs = require("fs");
      const [file, target] = process.argv.slice(1);
      const data = JSON.parse(fs.readFileSync(file, "utf8"));
      data.entries = (data.entries || []).filter(e => !(e && e.path === target));
      fs.writeFileSync(file, JSON.stringify(data, null, 2) + "\n", "utf8");
    ' "$AGY_PLUGINS_JSON" "$AGY_PLUGINS_DIR"
  fi
}

if [[ "$MODE" == "check" ]]; then
  ERRORS=0
  echo "AI Factory Doctor Check (Repo: $REPO_ROOT)"
  if [[ -f "$AGY_PLUGINS_JSON" ]] && grep -Fq "$AGY_PLUGINS_DIR" "$AGY_PLUGINS_JSON"; then
    echo "  [OK] Antigravity plugins.json registers $AGY_PLUGINS_DIR"
  else
    echo "  [FAIL] Antigravity plugins.json does not register $AGY_PLUGINS_DIR" >&2
    ERRORS=$((ERRORS + 1))
  fi

  if [[ -f "$CLAUDE_COMMANDS_DIR/factory.md" ]] && diff -q <(render_file "$SRC_CLAUDE_CMD") "$CLAUDE_COMMANDS_DIR/factory.md" >/dev/null; then
    echo "  [OK] Claude Code command synced: $CLAUDE_COMMANDS_DIR/factory.md"
  else
    echo "  [FAIL] Claude Code command missing or out of sync: $CLAUDE_COMMANDS_DIR/factory.md" >&2
    ERRORS=$((ERRORS + 1))
  fi

  for f in "$SRC_CLAUDE_AGENTS_DIR"/factory-*.md; do
    base="$(basename "$f")"
    if [[ -f "$CLAUDE_AGENTS_DIR/$base" ]] && diff -q <(render_file "$f") "$CLAUDE_AGENTS_DIR/$base" >/dev/null; then
      echo "  [OK] Claude Code agent synced: $base"
    else
      echo "  [FAIL] Claude Code agent missing or out of sync: $CLAUDE_AGENTS_DIR/$base" >&2
      ERRORS=$((ERRORS + 1))
    fi
  done

  if [[ "$ERRORS" -gt 0 ]]; then
    echo "Doctor check FAILED ($ERRORS issue(s))." >&2
    exit 1
  fi
  echo "All global AI Factory registrations are healthy and in sync."
  exit 0
fi

if [[ "$MODE" == "uninstall" ]]; then
  remove_agy_json
  rm -f "$CLAUDE_COMMANDS_DIR/factory.md"
  for f in "$SRC_CLAUDE_AGENTS_DIR"/factory-*.md; do
    rm -f "$CLAUDE_AGENTS_DIR/$(basename "$f")"
  done
  echo "Uninstall complete."
  exit 0
fi

echo "Registering AI Factory globally (Repo: $REPO_ROOT)..."
upsert_agy_json
echo "  [OK] Antigravity plugin registered in $AGY_PLUGINS_JSON"

mkdir -p "$CLAUDE_COMMANDS_DIR" "$CLAUDE_AGENTS_DIR"
render_file "$SRC_CLAUDE_CMD" > "$CLAUDE_COMMANDS_DIR/factory.md"
echo "  [OK] Installed Claude Code command: $CLAUDE_COMMANDS_DIR/factory.md"

for f in "$SRC_CLAUDE_AGENTS_DIR"/factory-*.md; do
  base="$(basename "$f")"
  render_file "$f" > "$CLAUDE_AGENTS_DIR/$base"
  echo "  [OK] Installed Claude Code agent: $base"
done

echo "AI Factory is now globally available from any app repository!"
echo "Verify anytime with: ./scripts/install.sh --check"
