#!/usr/bin/env bash
set -euo pipefail

# Computes auditable token usage for an AI Factory subagent run from a harness
# transcript JSONL file (Antigravity transcript_full.jsonl / transcript.jsonl or
# Claude Code session JSONL) or plain artifact file.
# Usage: ./scripts/count-tokens.sh <path-or-file-uri>

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <transcript-or-file-path>" >&2
  exit 1
fi

RAW_PATH="$1"
CLEAN_PATH="${RAW_PATH#file://}"

# Prefer sibling transcript_full.jsonl when transcript.jsonl is passed
if [[ "$CLEAN_PATH" == *transcript.jsonl ]]; then
  FULL_CANDIDATE="${CLEAN_PATH%transcript.jsonl}transcript_full.jsonl"
  [[ -f "$FULL_CANDIDATE" ]] && CLEAN_PATH="$FULL_CANDIDATE"
fi

if [[ ! -f "$CLEAN_PATH" ]]; then
  echo "File not found: $CLEAN_PATH" >&2
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  python3 - "$CLEAN_PATH" <<'PY'
import json, math, sys

path = sys.argv[1]
exact_in = exact_out = 0
has_exact = False
est_in_chars = est_out_chars = 0

with open(path, "r", encoding="utf-8", errors="replace") as f:
    for line in f:
        s = line.strip()
        if not s:
            continue
        try:
            obj = json.loads(s)
        except Exception:
            est_in_chars += len(line)
            continue

        usage = obj.get("usage") or (obj.get("message") or {}).get("usage")
        if isinstance(usage, dict):
            if "input_tokens" in usage:
                exact_in += int(usage["input_tokens"])
                has_exact = True
            exact_in += int(usage.get("cache_read_input_tokens", 0) or 0)
            exact_in += int(usage.get("cache_creation_input_tokens", 0) or 0)
            if "output_tokens" in usage:
                exact_out += int(usage["output_tokens"])
                has_exact = True
            if "prompt_tokens" in usage:
                exact_in += int(usage["prompt_tokens"])
                has_exact = True
            if "completion_tokens" in usage:
                exact_out += int(usage["completion_tokens"])
                has_exact = True

        step_type = obj.get("type", "")
        c_len = len(str(obj.get("content") or ""))
        t_len = len(str(obj.get("thinking") or ""))
        tc = obj.get("tool_calls")
        tc_len = len(json.dumps(tc)) if tc else 0

        if step_type == "PLANNER_RESPONSE":
            est_out_chars += c_len + t_len + tc_len
        else:
            est_in_chars += c_len + tc_len

if has_exact:
    in_tok, out_tok, prec = exact_in, exact_out, "exact"
else:
    in_tok = math.ceil(est_in_chars / 4)
    out_tok = math.ceil(est_out_chars / 4)
    prec = "estimated (~chars/4)"

print(json.dumps({
    "source_file": path,
    "input_tokens": in_tok,
    "output_tokens": out_tok,
    "total_tokens": in_tok + out_tok,
    "precision": prec,
}))
PY
elif command -v node >/dev/null 2>&1; then
  node -e '
    const fs = require("fs");
    const p = process.argv[1];
    const lines = fs.readFileSync(p, "utf8").split(/\r?\n/);
    let exactIn = 0, exactOut = 0, hasExact = false, estIn = 0, estOut = 0;
    for (const line of lines) {
      if (!line.trim()) continue;
      let obj;
      try { obj = JSON.parse(line); } catch { estIn += line.length; continue; }
      const u = obj.usage || (obj.message && obj.message.usage);
      if (u && typeof u === "object") {
        if (u.input_tokens != null) { exactIn += Number(u.input_tokens); hasExact = true; }
        exactIn += Number(u.cache_read_input_tokens || 0) + Number(u.cache_creation_input_tokens || 0);
        if (u.output_tokens != null) { exactOut += Number(u.output_tokens); hasExact = true; }
        if (u.prompt_tokens != null) { exactIn += Number(u.prompt_tokens); hasExact = true; }
        if (u.completion_tokens != null) { exactOut += Number(u.completion_tokens); hasExact = true; }
      }
      const cLen = obj.content ? String(obj.content).length : 0;
      const tLen = obj.thinking ? String(obj.thinking).length : 0;
      const tcLen = obj.tool_calls ? JSON.stringify(obj.tool_calls).length : 0;
      if (obj.type === "PLANNER_RESPONSE") estOut += cLen + tLen + tcLen;
      else estIn += cLen + tcLen;
    }
    const inTok = hasExact ? exactIn : Math.ceil(estIn / 4);
    const outTok = hasExact ? exactOut : Math.ceil(estOut / 4);
    console.log(JSON.stringify({
      source_file: p,
      input_tokens: inTok,
      output_tokens: outTok,
      total_tokens: inTok + outTok,
      precision: hasExact ? "exact" : "estimated (~chars/4)"
    }));
  ' "$CLEAN_PATH"
else
  BYTES=$(wc -c < "$CLEAN_PATH")
  TOT=$(( (BYTES + 3) / 4 ))
  printf '{"source_file":"%s","input_tokens":0,"output_tokens":0,"total_tokens":%d,"precision":"estimated (~chars/4)"}\n' "$CLEAN_PATH" "$TOT"
fi
